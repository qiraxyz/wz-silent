-- [bundle] note: AVH debug tools module (appended, not present in the original monolith)
-- Adds an in-game "Debug" tab to the main window:
--   * endpoint picker (scan stages: game tree, getgc(true), getreg(), upvalue scan, getconnections, debug constants)
--   * categorized logging to console: remote event/function invocations (Tx/Rx), executor HTTP requests, remote property reads
--   * include/exclude pattern filters, log copy/export/clear, per-event call stack capture
-- All hooks are opt-in (master toggle, default off) and are restored when disabled.
SetGlobal("AVH debug tools")

if _G.AVH_DebugWindow then
local AVH_Spy = {
    Enabled = false,                      -- master switch (mirror of AVHSpyMasterToggle)
    InHook = false,                       -- reentrancy guard for metamethod hooks
    NamecallHooked = false,               -- whether the outgoing namecall hook is currently installed
    IndexHooked = false,                  -- whether the property-read index hook is currently installed
    OldNamecall = nil,                    -- original __namecall
    OldIndex = nil,                       -- original __index
    NewNamecall = nil,                    -- our installed namecall wrapper
    NewIndex = nil,                       -- our installed index wrapper
    HttpWraps = {},                       -- wrapped executor request functions { {Env, Index, Original} }
    HookedConnections = {},               -- Rx hooks { Connection = OriginalFunction }
    Buffer = {},                          -- log lines
    Stacks = {},                          -- call stacks for buffer entries
    MaxBuffer = 400,
    SelectedEndpoints = {},               -- remote names picked in the endpoints dropdown (empty = all)
    Excludes = {},                        -- exclude patterns
    Includes = {},                        -- include patterns
    RemoteClasses = { RemoteEvent = true, RemoteFunction = true, UnreliableRemoteEvent = true },
    Categories = {
        RemoteEventTx = true, RemoteEventRx = true,
        RemoteFunctionTx = true, RemoteFunctionRx = true,
        HTTP = true, PropertyRead = false,
    },
}

local AVH_DebugLogPath = "AVH/debug_log.txt"

local function AVH_SpySplitPatterns(Input)
    local Patterns = {}
    if type(Input) ~= "string" then
        return Patterns
    end
    string.gsub(Input, "[^,]+", function(Part)
        Part = string.match(Part, "^%s*(.-)%s*$")
        if Part and Part ~= "" then
            table.insert(Patterns, Part)
        end
    end)
    return Patterns
end

local function AVH_SpyAllowed(Message)
    -- include patterns act as an allowlist when any were provided
    if next(AVH_Spy.Includes) then
        local Allowed = false
        for _, Pattern in AVH_Spy.Includes do
            if string.find(Message, Pattern) then
                Allowed = true
                break
            end
        end
        if not Allowed then
            return false
        end
    end
    for _, Pattern in AVH_Spy.Excludes do
        if string.find(Message, Pattern) then
            return false
        end
    end
    return true
end

local function AVH_SpyDebugStack(Level)
    local Ok, Result = pcall(function()
        return debug.traceback(nil, Level or 4)
    end)
    if Ok and type(Result) == "string" then
        return Result
    end
    return "<<stack trace not available in this executor>>"
end

local function AVH_SpyLog(Category, Message, WithStack)
    if not AVH_Spy.Enabled then
        return
    end
    if not AVH_SpyAllowed(Message) then
        return
    end
    if #Message > 300 then
        Message = string.sub(Message, 1, 300) .. "..."
    end
    local Line = "[AVH " .. os.date("%X") .. "][" .. Category .. "] " .. Message
    print(Line)
    table.insert(AVH_Spy.Buffer, Line)
    if WithStack then
        table.insert(AVH_Spy.Stacks, AVH_SpyDebugStack(5))
    else
        table.insert(AVH_Spy.Stacks, nil)
    end
    while #AVH_Spy.Buffer > AVH_Spy.MaxBuffer do
        table.remove(AVH_Spy.Buffer, 1)
        table.remove(AVH_Spy.Stacks, 1)
    end
end

local function AVH_SpyPackArgs(...)
    local Count = select("#", ...)
    local Args = { Count = Count }
    for ArgIndex = 1, Count do
        Args[ArgIndex] = select(ArgIndex, ...)
    end
    return Args
end

local function AVH_SpyFormatArgs(Args)
    local Parts = {}
    local Length = 0
    if type(Args) == "table" then
        for ArgIndex = 1, Args.Count or #Args do
            local Part = tostring(Args[ArgIndex])
            if typeof(Args[ArgIndex]) == "Instance" then
                pcall(function()
                    Part = Args[ArgIndex]:GetFullName()
                end)
            end
            if #Part > 80 then
                Part = string.sub(Part, 1, 80) .. "..."
            end
            table.insert(Parts, Part)
            Length = Length + #Part
            if Length > 240 then
                table.insert(Parts, "...")
                break
            end
        end
    end
    return table.concat(Parts, ", ")
end

local function AVH_SpyInstancePath(Instance)
    local Ok, Result = pcall(function()
        return Instance:GetFullName()
    end)
    return Ok and Result or "?"
end

-- mirrored inside AVH_Spy for the metamethod hooks below
local function AVH_SpyEndpointSelected(Instance)
    if next(AVH_Spy.SelectedEndpoints) then
        local Names = AVH_Spy.SelectedEndpoints
        local Name = Instance.Name
        for _, Selected in Names do
            if Selected == Name then
                return true
            end
        end
        return false
    end
    return true
end

-- ================= hook installation =================
local function AVH_SpyUninstallNamecall()
    if not AVH_Spy.NamecallHooked then
        return
    end
    local Successful = false
    if hookmetamethod then
        Successful = pcall(hookmetamethod, game, "__namecall", AVH_Spy.OldNamecall)
    end
    if not Successful then
        pcall(function()
            local Mt = getrawmetatable(game)
            setreadonly(Mt, false)
            Mt.__namecall = AVH_Spy.OldNamecall
            setreadonly(Mt, true)
        end)
    end
    AVH_Spy.NamecallHooked = false
end

local function AVH_SpyUninstallIndex()
    if not AVH_Spy.IndexHooked then
        return
    end
    local Successful = false
    if hookmetamethod then
        Successful = pcall(hookmetamethod, game, "__index", AVH_Spy.OldIndex)
    end
    if not Successful then
        pcall(function()
            local Mt = getrawmetatable(game)
            setreadonly(Mt, false)
            Mt.__index = AVH_Spy.OldIndex
            setreadonly(Mt, true)
        end)
    end
    AVH_Spy.IndexHooked = false
end

local function AVH_SpyUninstallHttpWrap()
    for _, Entry in AVH_Spy.HttpWraps do
        pcall(function()
            Entry.Env[Entry.Key] = Entry.Original
        end)
    end
    AVH_Spy.HttpWraps = {}
end

local function AVH_SpyUninstallAll()
    AVH_SpyUninstallNamecall()
    AVH_SpyUninstallIndex()
    AVH_SpyUninstallHttpWrap()
    AVH_Spy.HookedConnections = {}
end

local AVH_HttpMethodNames = {
    httpget = true, httpgetasync = true, getasync = true, getasyncasync = true,
    requestasync = true, postasync = true, request = true, post = true, get = true,
}

local function AVH_SpyNamecallMaybeLog(Self, MethodName, ...)
    if AVH_Spy.InHook then
        return
    end
    local Lower = string.lower(MethodName)
    if typeof(Self) ~= "Instance" then
        return
    end
    local PackedArgs = AVH_SpyPackArgs(...)
    AVH_Spy.InHook = true
    pcall(function()
        local Ok, InstanceClass = pcall(function()
            return Self.ClassName
        end)
        if not Ok then
            return
        end
        if AVH_Spy.RemoteClasses[InstanceClass] then
            if not AVH_SpyEndpointSelected(Self) then
                return
            end
            if Lower == "fireserver" and AVH_Spy.Categories.RemoteEventTx then
                AVH_SpyLog("RemoteEvent Tx", AVH_SpyInstancePath(Self) .. ":FireServer(" .. AVH_SpyFormatArgs(PackedArgs) .. ")", AVH_Spy.StackPerLog)
            elseif Lower == "invokeserver" and AVH_Spy.Categories.RemoteFunctionTx then
                AVH_SpyLog("RemoteFunction Tx", AVH_SpyInstancePath(Self) .. ":InvokeServer(" .. AVH_SpyFormatArgs(PackedArgs) .. ")", AVH_Spy.StackPerLog)
            end
        elseif AVH_Spy.Categories.HTTP and AVH_HttpMethodNames[Lower] then
            AVH_SpyLog("HTTP", tostring(MethodName) .. "(" .. AVH_SpyFormatArgs(PackedArgs) .. ")", AVH_Spy.StackPerLog)
        end
    end)
    AVH_Spy.InHook = false
end

local function AVH_SpyInstallNamecall()
    if AVH_Spy.NamecallHooked or AVH_Spy.NamecallUnsupported then
        return
    end
    local OldNamecall
    local NewNamecall = function(Self, ...)
        if AVH_Spy.Enabled then
            local Ok, MethodName = pcall(function()
                return getnamecallmethod and getnamecallmethod() or nil
            end)
            if Ok and type(MethodName) == "string" then
                AVH_SpyNamecallMaybeLog(Self, MethodName, ...)
            end
        end
        return OldNamecall(Self, ...)
    end
    pcall(function()
        OldNamecall = hookmetamethod(game, "__namecall", NewNamecall)
    end)
    if type(OldNamecall) ~= "function" then
        pcall(function()
            local Mt = getrawmetatable(game)
            if not Mt then
                error("no metatable")
            end
            OldNamecall = Mt.__namecall
            if setreadonly then
                setreadonly(Mt, false)
            end
            Mt.__namecall = NewNamecall
            if setreadonly then
                setreadonly(Mt, true)
            end
        end)
    end
    if type(OldNamecall) == "function" then
        AVH_Spy.OldNamecall = OldNamecall
        AVH_Spy.NewNamecall = NewNamecall
        AVH_Spy.NamecallHooked = true
    else
        AVH_Spy.NamecallUnsupported = true
        print("AVH: namecall hooking not supported in this executor, remote Tx logging unavailable")
    end
end

local function AVH_SpyIndexMaybeLog(Tab, Key)
    if AVH_Spy.InHook then
        return
    end
    if typeof(Tab) ~= "Instance" then
        return
    end
    AVH_Spy.InHook = true
    pcall(function()
        local Ok, InstanceClass = pcall(function()
            return Tab.ClassName
        end)
        if Ok and AVH_Spy.RemoteClasses[InstanceClass] and AVH_Spy.Categories.PropertyRead then
            AVH_SpyLog("PropertyRead", AVH_SpyInstancePath(Tab) .. "." .. tostring(Key), AVH_Spy.StackPerLog)
        end
    end)
    AVH_Spy.InHook = false
end

local function AVH_SpyInstallIndex()
    if AVH_Spy.IndexHooked or AVH_Spy.IndexUnsupported then
        return
    end
    local OldIndex
    local NewIndex = function(Tab, Key)
        if AVH_Spy.Enabled then
            AVH_SpyIndexMaybeLog(Tab, Key)
        end
        return OldIndex(Tab, Key)
    end
    pcall(function()
        OldIndex = hookmetamethod(game, "__index", NewIndex)
    end)
    if type(OldIndex) ~= "function" then
        pcall(function()
            local Mt = getrawmetatable(game)
            if not Mt then
                error("no metatable")
            end
            OldIndex = Mt.__index
            if setreadonly then
                setreadonly(Mt, false)
            end
            Mt.__index = NewIndex
            if setreadonly then
                setreadonly(Mt, true)
            end
        end)
    end
    if type(OldIndex) == "function" then
        AVH_Spy.OldIndex = OldIndex
        AVH_Spy.NewIndex = NewIndex
        AVH_Spy.IndexHooked = true
    else
        AVH_Spy.IndexUnsupported = true
        print("AVH: index hooking not supported in this executor, property read logging unavailable")
    end
end

local function AVH_SpyWrapHttpGlobal(Env, Key)
    local Ok, Original = pcall(function()
        return Env[Key]
    end)
    if not Ok or type(Original) ~= "function" then
        return
    end
    pcall(function()
        Env[Key] = function(...)
            local PackedArgs = AVH_SpyPackArgs(...)
            if AVH_Spy.Enabled and AVH_Spy.Categories.HTTP and not AVH_Spy.InHook then
                AVH_Spy.InHook = true
                pcall(function()
                    AVH_SpyLog("HTTP", tostring(Key) .. " " .. AVH_SpyFormatArgs(PackedArgs), AVH_Spy.StackPerLog)
                end)
                AVH_Spy.InHook = false
            end
            return Original(...)
        end
    end)
    if Env[Key] ~= Original then
        table.insert(AVH_Spy.HttpWraps, { Env = Env, Key = Key, Original = Original })
    end
end

local function AVH_SpyInstallHttpWrap()
    pcall(function()
        local Globals = getgenv and getgenv() or _G
        AVH_SpyWrapHttpGlobal(Globals, "request")
        AVH_SpyWrapHttpGlobal(Globals, "http_request")
        if type(syn) == "table" then
            AVH_SpyWrapHttpGlobal(syn, "request")
        end
        if type(http) == "table" then
            AVH_SpyWrapHttpGlobal(http, "request")
        end
    end)
end

local function AVH_SpyHookEndpointRx(Instance)
    if not (getconnections or hookfunction) then
        return false
    end
    local ClassName = Instance.ClassName
    local Signal
    if ClassName == "RemoteEvent" then
        Signal = Instance.OnClientEvent
    elseif ClassName == "RemoteFunction" then
        Signal = Instance.OnClientInvoke
    else
        return false
    end
    local Hooked = false
    if getconnections then
        local Ok, Connections = pcall(getconnections, Signal)
        if Ok and type(Connections) == "table" then
            for _, Connection in Connections do
                pcall(function()
                    if AVH_Spy.HookedConnections[Connection] then
                        return
                    end
                    local Original = Connection.Function
                    if type(Original) ~= "function" then
                        return
                    end
                    local Wrapped = function(...)
                        if AVH_Spy.Enabled and not AVH_Spy.InHook then
                            local Category = ClassName == "RemoteEvent" and "RemoteEvent Rx" or "RemoteFunction Rx"
                            if (Category == "RemoteEvent Rx" and AVH_Spy.Categories.RemoteEventRx)
                                or (Category == "RemoteFunction Rx" and AVH_Spy.Categories.RemoteFunctionRx) then
                                if AVH_SpyEndpointSelected(Instance) then
                                    local PackedArgs = AVH_SpyPackArgs(...)
                                    AVH_Spy.InHook = true
                                    pcall(function()
                                        AVH_SpyLog(Category, AVH_SpyInstancePath(Instance) .. (ClassName == "RemoteEvent" and ":OnClientEvent(" or ":OnClientInvoke(")
                                            .. AVH_SpyFormatArgs(PackedArgs) .. ")", AVH_Spy.StackPerLog)
                                    end)
                                    AVH_Spy.InHook = false
                                end
                            end
                        end
                        return Original(...)
                    end
                    AVH_Spy.HookedConnections[Connection] = Original
                    Connection.Function = Wrapped
                    Hooked = true
                end)
            end
        end
    end
    return Hooked
end

-- ================= endpoint scanning =================
local function AVH_SpyAddEndpoint(Found, Seen, Object, Category)
    if typeof(Object) ~= "Instance" then
        return
    end
    local Ok, InstanceClass = pcall(function()
        return Object.ClassName
    end)
    if not Ok or not AVH_Spy.RemoteClasses[InstanceClass] or Seen[Object] then
        return
    end
    Seen[Object] = Category
    table.insert(Found, Object)
end

local AVH_ScanStages = {
    "game tree",
    "getgc(true)",
    "getreg()",
    "getconnections",
    "upvalue scan",
    "debug constants",
}

local function AVH_SpyScan(SelectedStages)
    local Found = {}
    local Seen = {}
    local BasedOn = {}
    local function StageMarked(Stage)
        if type(SelectedStages) ~= "table" or next(SelectedStages) == nil then
            return true -- empty selection = scan every stage
        end
        for _, Selected in SelectedStages do
            if Selected == Stage then
                return true
            end
        end
        return false
    end

    if StageMarked("game tree") then
        local Ok = pcall(function()
            for _, Child in ReplicatedStorage:GetDescendants() do
                AVH_SpyAddEndpoint(Found, Seen, Child, "game tree")
            end
            for _, Child in Workspace:GetDescendants() do
                AVH_SpyAddEndpoint(Found, Seen, Child, "game tree")
            end
        end)
        if Ok then
            table.insert(BasedOn, "game tree")
        end
    end
    if getgc and StageMarked("getgc(true)") then
        local Ok, Objects = pcall(getgc, true)
        if Ok and type(Objects) == "table" then
            for _, Object in Objects do
                AVH_SpyAddEndpoint(Found, Seen, Object, "getgc(true)")
            end
            table.insert(BasedOn, "getgc(true)")
        end
    end
    if getreg and StageMarked("getreg()") then
        local Ok, Registry = pcall(getreg)
        if Ok and type(Registry) == "table" then
            for _, Object in Registry do
                AVH_SpyAddEndpoint(Found, Seen, Object, "getreg()")
                if type(Object) == "table" and Object.Instance then
                    AVH_SpyAddEndpoint(Found, Seen, Object.Instance, "getreg()")
                end
            end
            table.insert(BasedOn, "getreg()")
        end
    end
    if getconnections and StageMarked("getconnections") then
        -- find remotes reachable through the signals the game already listens to on Remotes meta events
        local Ok = pcall(function()
            for _, EventSignal in { ReplicatedStorage.ChildAdded, Workspace.ChildAdded } do
                for _, Connection in getconnections(EventSignal) do
                    if typeof(Connection.Instance) == "Instance" then
                        AVH_SpyAddEndpoint(Found, Seen, Connection.Instance, "getconnections")
                    end
                end
            end
        end)
        if Ok then
            table.insert(BasedOn, "getconnections")
        end
    end
    local GetUpvalues = (function()
        if getupvalues then
            return getupvalues
        elseif debug and debug.getupvalues then
            return debug.getupvalues
        else
            return nil
        end
    end)()
    if GetUpvalues and getreg and StageMarked("upvalue scan") then
        local Ok = pcall(function()
            local Inspected = 0
            for _, Object in getreg() do
                if typeof(Object) == "function" then
                    Inspected = Inspected + 1
                    if Inspected > 500 then
                        break
                    end
                    local UpOk, Upvalues = pcall(GetUpvalues, Object)
                    if UpOk and type(Upvalues) == "table" then
                        for _, Upvalue in Upvalues do
                            AVH_SpyAddEndpoint(Found, Seen, Upvalue, "upvalue scan")
                        end
                    end
                end
            end
        end)
        if Ok then
            table.insert(BasedOn, "upvalue scan")
        end
    end
    if (getdebugconstant or getkvalue) and StageMarked("debug constants") then
        local Ok = pcall(function()
            if typeof(Remotes) == "Instance" then
                for _, Child in Remotes:GetChildren() do
                    AVH_SpyAddEndpoint(Found, Seen, Child, "debug constants")
                end
            end
        end)
        pcall(function()
            if getdebugconstant then
                for Index = 1, 2000 do
                    local Ok2, Value = pcall(getdebugconstant, Index)
                    if not Ok2 or Value == nil then
                        break
                    end
                    AVH_SpyAddEndpoint(Found, Seen, Value, "debug constants")
                end
            end
        end)
        if Ok then
            table.insert(BasedOn, "debug constants")
        end
    end

    return Found, Seen, BasedOn
end

-- ================= master switch =================
local function AVH_SpyEnsureEndpointCache()
    if type(AVH_Spy.LastEndpoints) == "table" and next(AVH_Spy.LastEndpoints) then
        return
    end
    local Ok, Found = pcall(function()
        local FoundOnly, Seen, BasedOn = AVH_SpyScan({ "game tree" })
        return FoundOnly
    end)
    if Ok and type(Found) == "table" then
        AVH_Spy.LastEndpoints = Found
    else
        AVH_Spy.LastEndpoints = {}
    end
end

local function AVH_SpyHookAllRx()
    local HookedCount = 0
    pcall(function()
        AVH_SpyEnsureEndpointCache()
        for _, Remote in AVH_Spy.LastEndpoints do
            if AVH_SpyHookEndpointRx(Remote) then
                HookedCount = HookedCount + 1
            end
        end
    end)
    return HookedCount
end

local function AVH_SpySetEnabled(Enable)
    if AVH_Spy.Enabled == Enable then
        return
    end
    AVH_Spy.Enabled = Enable
    if Enable then
        AVH_SpyInstallNamecall()
        if AVH_Spy.Categories.PropertyRead then
            AVH_SpyInstallIndex()
        end
        AVH_SpyInstallHttpWrap()
        local RxCount = AVH_SpyHookAllRx()
        print("AVH: debug spy enabled (console logging active), incoming hooks:", RxCount)
    else
        AVH_SpyUninstallAll()
        print("AVH: debug spy disabled, hooks restored")
    end
end

-- ================= UI =================
local Window = _G.AVH_DebugWindow
local DebugTab = Window:AddTab({
    Name = "Debug",
    Icon = "rbxassetid://9671045892"
})
if DebugTab then
    local LeftTabbox = DebugTab:AddLeftTabbox("Left Tabbox")
    local RightTabbox = DebugTab:AddRightTabbox("Right Tabbox")
    if LeftTabbox and RightTabbox then
        local SpyTab = LeftTabbox:AddTab("Spy")
        local EndpointTab = LeftTabbox:AddTab("Endpoints")
        local LogTab = RightTabbox:AddTab("Log")
        if SpyTab and EndpointTab and LogTab then

            SpyTab:AddLabel("Spy categories (log to console)", true)
            local function CategoryIdChanged()
                if not AVH_Spy.Enabled then
                    return
                end
                if AVH_Spy.Categories.PropertyRead then
                    AVH_SpyInstallIndex()
                else
                    AVH_SpyUninstallIndex()
                end
            end
            SpyTab:AddToggle("AVHSpyMasterToggle", {
                Text = "Enable debug spy (master)",
                Tooltip = "Installs read-only spy hooks (namecall/all outgoing calls, connection callbacks + HTTP requests). Turn off to restore everything.",
                Callback = function(Value)
                    AVH_SpySetEnabled(Value == true)
                end
            })
            local function CategoryToggle(Name, Key)
                SpyTab:AddToggle(Name, {
                    Text = Name,
                    Default = AVH_Spy.Categories[Key],
                    Callback = function(Value)
                        AVH_Spy.Categories[Key] = Value == true
                        CategoryIdChanged()
                    end
                })
            end
            CategoryToggle("Spy remote events", "RemoteEventTx")
            CategoryToggle("Spy remote events (incoming)", "RemoteEventRx")
            CategoryToggle("Spy remote functions", "RemoteFunctionTx")
            CategoryToggle("Spy remote functions (incoming)", "RemoteFunctionRx")
            SpyTab:AddToggle("SpyHTTP", {
                Text = "Spy HTTP",
                Default = AVH_Spy.Categories.HTTP,
                Callback = function(Value)
                    AVH_Spy.Categories.HTTP = Value == true
                end
            })
            SpyTab:AddToggle("SpyPropertyReads", {
                Text = "Spy remote property reads",
                Default = AVH_Spy.Categories.PropertyRead,
                Tooltip = "Higher overhead: hooks instance indexing. Only enable when needed.",
                Callback = function(Value)
                    AVH_Spy.Categories.PropertyRead = Value == true
                    CategoryIdChanged()
                end
            })
            SpyTab:AddToggle("AVHSpyStackPerLog", {
                Text = "Log call stack for each entry",
                Tooltip = "Slower: captures debug.traceback at call time. View stacks via Log tab buttons.",
                Default = false,
                Callback = function(Value)
                    AVH_Spy.StackPerLog = Value == true
                end
            })
            SpyTab:AddToggle("AVHSpyFileLog", {
                Text = "Also write AVH/debug_log.txt",
                Default = false,
                Tooltip = "Appends every logged line to the executor workspace file.",
                Callback = function(Value)
                    AVH_Spy.FileLog = Value == true
                    if AVH_Spy.FileLog then
                        pcall(function()
                            if makefolder and not isfolder("AVH") then
                                makefolder("AVH")
                            end
                            if appendfile then
                                appendfile(AVH_DebugLogPath, "-- AVH debug log -- " .. os.date() .. " --\n")
                            end
                        end)
                    end
                end
            })

            -- per-line file append hook
            local AVH_OriginalLog = AVH_SpyLog
            AVH_SpyLog = function(Category, Message, WithStack)
                AVH_OriginalLog(Category, Message, WithStack)
                if AVH_Spy.FileLog == true then
                    pcall(function()
                        if appendfile then
                            appendfile(AVH_DebugLogPath, AVH_Spy.Buffer[#AVH_Spy.Buffer] .. "\n")
                        end
                    end)
                end
            end

            -- ================= endpoint picker =================
            EndpointTab:AddLabel("Endpoint scan stages", true)
            local StagesDropdown
            pcall(function()
                StagesDropdown = EndpointTab:AddDropdown("AVHSpyStagesDropdown", {
                    Text = "Scan stages (empty = all)",
                    Values = AVH_ScanStages,
                    Multi = true,
                    AllowNull = true,
                    Tooltip = "Select only executor/memory sources to scan; empty scans everything.",
                })
            end)
            local EndpointsDropdown
            pcall(function()
                EndpointsDropdown = EndpointTab:AddDropdown("AVHSpyEndpointsDropdown", {
                    Text = "Spy scope (empty = all)",
                    Values = {},
                    Multi = true,
                    AllowNull = true,
                    Tooltip = "After a scan, pick which endpoints to log; empty logs every endpoint.",
                })
            end)
            local EndpointCountDisplay
            pcall(function()
                EndpointCountDisplay = EndpointTab:AddLabel("Endpoints: 0", true)
            end)
            EndpointTab:AddButton({
                Text = "Scan endpoints",
                Tooltip = "Fills the spy scope dropdown with discovered remotes",
                Callback = function()
                    local Ok, Found, BasedOn = pcall(function()
                        local Found2, Seen, BasedOn2
                        if StagesDropdown and StagesDropdown.Value then
                            Found2, Seen, BasedOn2 = AVH_SpyScan(StagesDropdown.Value)
                        else
                            Found2, Seen, BasedOn2 = AVH_SpyScan({})
                        end
                        return Found2, BasedOn2
                    end)
                    if not Ok or type(Found) ~= "table" then
                        print("AVH: endpoint scan failed")
                        return
                    end
                    AVH_Spy.LastEndpoints = Found
                    local Names = {}
                    local NameCounts = {}
                    for _, Instance in Found do
                        local Name = Instance.Name
                        NameCounts[Name] = (NameCounts[Name] or 0) + 1
                        if NameCounts[Name] == 1 then
                            table.insert(Names, Name)
                        end
                    end
                    table.sort(Names)
                    if EndpointsDropdown and EndpointsDropdown.SetValues then
                        pcall(function()
                            EndpointsDropdown:SetValues(Names)
                        end)
                    end
                    if EndpointCountDisplay and EndpointCountDisplay.SetText then
                        pcall(function()
                            EndpointCountDisplay:SetText("Endpoints: " .. #Found)
                        end)
                    end
                    if AVH_Spy.Enabled then
                        local HookedCount = 0
                        for _, Remote in Found do
                            if AVH_SpyHookEndpointRx(Remote) then
                                HookedCount = HookedCount + 1
                            end
                        end
                        print("AVH: incoming hooks installed on", HookedCount, "endpoints")
                    end
                    print("AVH: endpoint scan found", #Found, "endpoints (", table.concat(BasedOn or {}, ", "), ")")
                    print("AVH: endpoint names:")
                    for _, Name in Names do
                        print("   -", Name, NameCounts[Name] > 1 and ("(x" .. NameCounts[Name] .. ")") or "")
                    end
                end
            })
            pcall(function()
                if EndpointsDropdown then
                    EndpointsDropdown.Callback = function(Value)
                        local Selected = {}
                        if type(Value) == "table" then
                            for _, Name in Value do
                                if type(Name) == "string" then
                                    table.insert(Selected, Name)
                                end
                            end
                        end
                        AVH_Spy.SelectedEndpoints = Selected
                    end
                end
            end)

            -- ================= filters =================
            EndpointTab:AddLabel("Pattern filters (regex; comma separated)", true)
            pcall(function()
                EndpointTab:AddInput("AVHSpyExcludeInput", {
                    Text = "Exclude",
                    Placeholder = "e.g. Heartbeat, Update%w*$",
                    Callback = function(Value)
                        AVH_Spy.Excludes = AVH_SpySplitPatterns(type(Value) == "table" and Value.Value or Value)
                    end
                })
            end)
            pcall(function()
                EndpointTab:AddInput("AVHSpyIncludeInput", {
                    Text = "Include",
                    Placeholder = "only names matching these are logged",
                    Callback = function(Value)
                        AVH_Spy.Includes = AVH_SpySplitPatterns(type(Value) == "table" and Value.Value or Value)
                    end
                })
            end)

            -- ================= log actions =================
            LogTab:AddLabel("Debug log (max " .. AVH_Spy.MaxBuffer .. " lines)", true)
            LogTab:AddButton({
                Text = "Copy log",
                Tooltip = "Copies all buffered log lines to the clipboard",
                Callback = function()
                    pcall(function()
                        if setclipboard then
                            setclipboard(table.concat(AVH_Spy.Buffer, "\n"))
                            print("AVH: log copied to clipboard (" .. #AVH_Spy.Buffer .. " lines)")
                        end
                    end)
                end
            })
            LogTab:AddButton({
                Text = "Export log",
                Tooltip = "Writes the buffered log to AVH/debug_log.txt",
                Callback = function()
                    pcall(function()
                        if writefile then
                            if makefolder and not isfolder("AVH") then
                                makefolder("AVH")
                            end
                            writefile(AVH_DebugLogPath, table.concat(AVH_Spy.Buffer, "\n"))
                            print("AVH: log exported to " .. AVH_DebugLogPath)
                        end
                    end)
                end
            })
            LogTab:AddButton({
                Text = "Clear log",
                Callback = function()
                    AVH_Spy.Buffer = {}
                    AVH_Spy.Stacks = {}
                    print("AVH: log cleared")
                end
            })
            LogTab:AddButton({
                Text = "Dump call stack (last entry)",
                Callback = function()
                    local Last = AVH_Spy.Stacks[#AVH_Spy.Stacks]
                    print("AVH: last log call stack:")
                    print(type(Last) == "string" and Last or "<<no stack captured, enable 'Log call stack for each entry'>>")
                end
            })
            LogTab:AddButton({
                Text = "Dump call stack (now)",
                Callback = function()
                    print("AVH: current call stack:")
                    print(AVH_SpyDebugStack(1))
                end
            })
            print("AVH: debug tools ready, configure in the Debug tab and toggle the master enable")
        else
            print("AVH: debug tab sub-tabs unavailable in this UI library")
        end
    else
        print("AVH: debug tab tabboxes unavailable in this UI library")
    end
else
    print("AVH: debug tab could not be added to the window")
end
end -- closes the _G.AVH_DebugWindow guard
SetGlobal("AVH debug tools loaded")
