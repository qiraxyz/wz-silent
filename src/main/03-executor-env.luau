-- || EXECUTOR FUNCTIONS ||
SetGlobal("getting executor references")
EF.GetExecutor = identifyexecutor or getexecutorname or nil
EF.ExecutorName, EF.ExecutorVersion, EF.ExecutorBuild = EF.GetExecutor()
EF.SendRequest = http_request or request or (EF.ExecutorName and EF.ExecutorName.request) or (EF.ExecutorName and EF.ExecutorName.http_request) or (http and http.request) or nil
EF.Hook = hookfunc or hookfunction or nil
EF.ClearHook = restorefunc or restorefunction or nil
EF.Queue = queue_on_teleport or queueonteleport or queue_on_tp or queueontp or queueteleport or nil
EF.ClearQueue = clear_teleport_queue or clearqueueonteleport or clearteleportqueue or clear_tp_queue or cleartpqueue or clear_queue_on_teleport or nil
EF.RaknetFunction = rnet or raknet or RakNet or nil
EF.Desync = (EF.RaknetFunction and EF.RaknetFunction.desync) or nil
EF.HideGui = get_hidden_gui or gethui or gethiddengui or get_hidden_ui or gethiddenui or nil
EF.NewClosure = newcclosure or nil
EF.CloneRef = cloneref or clonereference or nil
EF.CheckHook = ishooked or isfunctionhooked or is_hooked or is_function_hooked or nil
EF.ASDFG = gethwid or get_hwid or get_device_id or getsystemid or "unknown"

-- || RETURN SERVICE ||
SetGlobal("return things for the script")
local function ReturnService(Service)
    local ReturnService = game:GetService(Service)
    if ReturnService then
        return EF.CloneRef(ReturnService)
    else
        warn("Unable to get service", Service)
    end
end

-- || RETURN ATTRIBUTE ||
local function WaitForAttribute(Parent, Attribute)
    repeat task.wait() until Parent:GetAttribute(Attribute)
    return Parent:GetAttribute(Attribute)
end

-- || ROBLOX SERVICES ||
SetGlobal("getting Service paths")
local Workspace = ReturnService("Workspace")
local Players = ReturnService("Players")
local CoreGui = ReturnService("CoreGui")
local StarterGui = ReturnService("StarterGui")
local ReplicatedStorage = ReturnService("ReplicatedStorage")
local HttpService = ReturnService("HttpService")
local VirtualUser = ReturnService("VirtualUser")
local RunService = ReturnService("RunService")
local MarketplaceService = ReturnService("MarketplaceService")
local TeleportService = ReturnService("TeleportService")
local TweenService = ReturnService("TweenService")

-- || RETURN CHILD ||
SetGlobal("getting ReplicatedStorage paths")
local function ReturnChild(Parent, Child)
    return EF.CloneRef(Parent:WaitForChild(Child, math.huge))
end

local Shared = ReturnChild(ReplicatedStorage, "Shared")
local SharedAssets = ReturnChild(ReplicatedStorage, "SharedAssets")
local Remotes = ReturnChild(ReplicatedStorage, "Remotes")
local Client = ReturnChild(ReplicatedStorage, "Client")

-- || GAME SCRIPTS ||
SetGlobal("getting ReplicatedStorage child paths")
local function GetShared(Script)
    return EF.CloneRef(Shared:WaitForChild(Script, math.huge))
end

local function GetSharedAsset(Script)
    return EF.CloneRef(SharedAssets:WaitForChild(Script, math.huge))
end
local Battlepass = GetShared("Battlepass")
local Charms = GetShared("Charms")
local Chests = GetShared("Chests")
local Drops = GetShared("Drops")
local Effects = GetShared("Effects")
local Health = GetShared("Health")
local Inventory = GetShared("Inventory")
local Items = GetShared("Items")
local Missions = GetShared("Missions")
local SMobs = GetShared("Mobs")
local ModelProvider = GetShared("ModelProvider")
local Party = GetShared("Party")
local Pets = GetShared("Pets")
local Quests = GetShared("Quests")
local Shop = GetSharedAsset("Shop")
local Skills = GetShared("Skills")
local Teleport = GetShared("Teleport")
local WalkspeedManager = GetShared("WalkspeedManager")

