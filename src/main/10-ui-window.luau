SetGlobal("check score")
local function GetLeaderboardScore(Leaderboard, TotalLabel, DailyLabel, TotalAllowed, DailyAllowed, EventBoss)
    local SelectedLeaderboard = tostring(Leaderboard)
    if EventBoss then
        local Date = os.date("*t")
        local Year = Date["year"]
        SelectedLeaderboard = SelectedLeaderboard.. tostring(Year)
    end

    local GetScore = Remotes:WaitForChild("LeaderboardHookup_GetScore", math.huge)
    LeaderboardData = GetScore:InvokeServer(SelectedLeaderboard, 1)
    if not LeaderboardData then
        LeaderboardData = GetScore:InvokeServer(SelectedLeaderboard, 5)
    end

    if not LeaderboardData then
        TotalLabel:SetText("Total: NO DATA")
        DailyLabel:SetText("Daily: NO DATA")
        return
    end
    local TotalScore = tonumber(LeaderboardData[1])
    local DailyScore = tonumber(LeaderboardData[2])

    TotalLabel:SetText("Total: " ..FormatNumber(TotalScore))
    DailyLabel:SetText("Daily: " ..FormatNumber(DailyScore))

    if (TotalAllowed and TotalScore and TotalScore >= TotalAllowed) or (DailyAllowed and DailyScore and DailyScore >= DailyAllowed) then
        Library:Notify("Limit reached, if you update the limit please restart the dungeon to continue.")
        return true
    end
end

SetGlobal("create toggles")
local function CreateToggles(ToggleTable)
    for Index, Data in ToggleTable do
        local FunctionValue = Data.FunctionValue or nil
        local DataTable = {
            Text = Data.Text,
            Default = if Data.Button then nil else false,
            Tooltip = Data.Tooltip or nil
        }
        if Data.AttachedFunction then
            if not Data.Button then
                DataTable.Callback = function(ChangedValue)
                    Data.AttachedFunction(ChangedValue, FunctionValue)
                end
            else
                DataTable.Func = function(ChangedValue)
                    Data.AttachedFunction(FunctionValue, ChangedValue)
                end
            end
        end

        if not Data.Button then
            Data.Tab:AddToggle(tostring(Data[1]), DataTable)
        else
            Data.Tab:AddButton(DataTable)
        end
    end
end

SetGlobal("getting obsidian Library")
if SV.BadExecutor then
    Library = SaveScriptToFiles("https://raw.githubusercontent.com/arveliohub/old_obsidian_library/main/old_library", "L", 1)
else
    Library = SaveScriptToFiles("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/Library.lua", "L", 1)
end

Options = Library.Options
Toggles = Library.Toggles

SetGlobal("creating window")
local Window = Library:CreateWindow({
    Title = "World Zero",
    Footer = "Script made by: arveliohub (original by justdoingrandomstuff)",
    Icon = 17210785932,
    NotifySide = "Right",
    AutoShow = true,
    ShowCustomCursor = false,
    ToggleKeybind = Enum.KeyCode.Zero,
    EnableCompacting = true
})
Window:SetCornerRadius(20)

if not SV.GeneralTab then -- for unloaded general tab
SetGlobal("creating general tab")
local GenTab = Window:AddTab({
    Name = "General",
    Icon = "rbxassetid://9671045892"
})
if IsMainMenu or IsWorld then
    GenTab:UpdateWarningBox({
        Title = "Warning",
        Text = "Script functionality is heavily limited when outside of dungeons. Most functions have been entirely disabled for your safety.",
        IsNormal = false,
        Visible = true,
        LockSize = true
    })
end
local LeftTab = GenTab:AddLeftTabbox("Left Tabbox")
    local FirstTab = LeftTab:AddTab("Main")
    local SecondTab = LeftTab:AddTab("Settings")
local RightTab = GenTab:AddRightTabbox("Right Tabbox")
    local ThirdTab = RightTab:AddTab("Extra")
    local FourthTab = RightTab:AddTab("Settings")

local function ToggleKillaura(ChangedValue)
    if ChangedValue then
        Toggles.KillauraToggle:SetDisabled(true)
        Toggles.KillauraToggle:SetText("<font color='#FF3333'>Killaura</font>")
    else
        Toggles.KillauraToggle:SetDisabled(false)
        Toggles.KillauraToggle:SetText("<font color='#ffffff'>Killaura</font>")
    end
end
local function ToggleSafeKillaura(ChangedValue)
    if ChangedValue then
        Toggles.SafeKillauraToggle:SetDisabled(true)
        Toggles.SafeKillauraToggle:SetText("<font color='#FF3333'>Safe killaura</font>")
    else
        Toggles.SafeKillauraToggle:SetDisabled(false)
        Toggles.SafeKillauraToggle:SetText("<font color='#ffffff'>Safe killaura</font>")
    end
end

CreateToggles({
    { "KillauraToggle", Text = "Killaura", Tab = FirstTab, AttachedFunction = ToggleSafeKillaura },
    { "SafeKillauraToggle", Text = "Safe killaura", Tab = FirstTab, AttachedFunction = ToggleKillaura },
    { "AutoProgressToggle", Text = "Autofarm", Tab = FirstTab },
    { "CollectDropToggle", Text = "Auto collect drops", Tab = ThirdTab },
    { "PetKillauraToggle", Text = "Pet killaura", Tooltip = "Vulnerable to getting detected by anticheat changes! Use at your own risk!", Tab = ThirdTab },
    { "RestartStuckToggle", Text = "Rejoin if stuck", Tooltip = "if you stop doing damage for a long enough period of time this toggle will assume you're stuck and attempt to restart the dungeon.", Tab = ThirdTab },
    { "DodgeLethalToggle", Text = "Dodge lethal damage", Tooltip = "Melee classes only. Some attacks may automatically be dodged even when turned off.", Tab = ThirdTab },
    { "AutoPrestigeToggle", Text = "Auto prestige", Tooltip = "When you reach level 160 the script will teleport you to world 1, prestige, and then go to crabby crusade.", Tab = ThirdTab }
})
SecondTab:AddLabel("Account for ping", true)
SecondTab:AddSlider("PingSlider", {
    Text = "Ping",
    Suffix = "%",
    Default = 100,
    Min = 0,
    Max = 200,
    Rounding = 0,
    Compact = true,
    Tooltip = "Adds delay to when each attack is used based off your ping. May help reduce kicks.\nDOES NOT APPLY TO SAFE KILLAURA",
    Callback = function(ChangedValue)
        PingMultiplier = ChangedValue / 100
    end
})
SecondTab:AddLabel("Killaura attack delay", true)
SecondTab:AddSlider("AttackDelaySlider", {
    Text = "Seconds",
    Default = 0,
    Min = 0,
    Max = 2,
    Rounding = 2,
    Compact = true,
    Tooltip = "Adds delay to when each attack is used.\nDOES NOT APPLY TO SAFE KILLAURA",
    Callback = function(ChangedValue)
        AddedDelay = ChangedValue
    end
})
SecondTab:AddLabel("Delay between attacks", true)
SecondTab:AddSlider("DelayAttackSlider", {
    Text = "Seconds",
    Default = 0,
    Min = 0,
    Max = 0.5,
    Rounding = 2,
    Compact = true,
    Tooltip = "When time is added the script will wait that long between performing attacks. When fighting bosses this setting is ignored completely.",
    Callback = function(ChangedValue)
        if ChangedValue == 0 then
            DelayAttacks = false
        else
            DelayAttacks = ChangedValue
        end
    end
})
SecondTab:AddLabel("Mob teleport rotation speed", true)
SecondTab:AddSlider("MobRotationSpeedSliderNew", {
    Text = "Studs",
    Default = 20,
    Min = 0,
    Max = 100,
    Rounding = 0,
    Compact = true,
    Tooltip = "Controls how fast your character rotates around mobs when teleporting to them. If you set it too fast and you're using a melee class then the script may not be able to do damage to mobs effectively.",
    Callback = function(ChangedValue)
        MobRotationSpeed = ChangedValue
    end
})
FourthTab:AddLabel("Pet killaura attack delay", true)
FourthTab:AddSlider("DelayPetAttackSlider", {
    Text = "Seconds",
    Default = 0,
    Min = 0,
    Max = 2,
    Rounding = 2,
    Compact = true,
    Tooltip = "Controls the delay between pet attacks when using the `Pet killaura` toggle",
    Callback = function(ChangedValue)
        if ChangedValue == 0 then
            DelayPetAttacks = false
        else
            DelayPetAttacks = ChangedValue
        end
    end
})
FourthTab:AddLabel("Rejoin on error delay", true)
FourthTab:AddSlider("RestartStuckSlider", {
    Text = "Seconds",
    Default = StuckDelay,
    Min = 30,
    Max = 120,
    Rounding = 0,
    Compact = true,
    Tooltip = "Controls how long it takes for the script to rejoin the dungeon when something in the dungeon or script has broken causing you to be unable to complete it.",
    Callback = function(ChangedValue)
        StuckDelay = ChangedValue
    end
})
end -- for unloaded general tab

if not SV.EventTab then -- for unloaded event tab
SetGlobal("event tab")
local EventTabIconTable = {
    [1] = "rbxassetid://8202463897",
    [2] = "rbxassetid://8723477744",
    [3] = "rbxassetid://8723477744",
    [4] = "rbxassetid://9299343400",
    [5] = "rbxassetid://9299343400",
    [6] = "rbxassetid://11582306327",
    [7] = "rbxassetid://11582306327",
    [8] = "rbxassetid://124707423544340",
    [9] = "rbxassetid://124707423544340",
    [10] = "rbxassetid://5763863934",
    [11] = "rbxassetid://81638085579862",
    [12] = "rbxassetid://8202463897"
}
local EventTab = Window:AddTab({
    Name = "Events",
    Icon = EventTabIconTable[os.date("*t").month]
})
local LeftTab = EventTab:AddLeftTabbox("Left Tabbox")
    local FirstTab = LeftTab:AddTab("Boss fight")
    local SecondTab = LeftTab:AddTab("Advanced")
local RightTab = EventTab:AddRightTabbox("Right Tabbox")
    local ThirdTab = RightTab:AddTab("Wheel")
    local FourthTab = RightTab:AddTab("Battlepass")
    local FifthTab = RightTab:AddTab("Extra")

FirstTab:AddToggle("CollectBuffToggle", {
    Text = "Collect selected buffs",
    Default = false,
    Tooltip = "Pick buffs from the dropdown menu below that the script will pick up"
})
FirstTab:AddDropdown("OrbBuffDropdown", {
    Values = {
        DamageBuffOrb = "Damage Boost",
        UltChargeBuffOrb = "Ultimate",
        HealthBuffOrb = "Healing",
        DefenseBuffOrb = "Shield"
    },
    Multi = true,
    AllowNull = true,
    Default = "",
    MaxVisibleDropdownItems = 5,
    Searchable = true,
    Callback = function(ChangedValue)
        if IsDungeon and Options.OrbBuffDropdown:GetActiveValues(true) > 0 then
            SV.SelectedOrbs = ChangedValue
        else
            SV.SelectedOrbs = nil
        end
    end
})
local TotalLabel, TotalAllowed
local DailyLabel, DailyAllowed
SecondTab:AddDropdown("EventBossDropdown", {
    Values = {
        CUPID_KILLS_ = "Cupid",
        EASTERBUNNY_KILLS_ = "Easter Bunny",
        KRAKEN_KILLS_ = "Kraken",
        VANE_KILLS_ = "Vane",
        FALLENKING_KILLS_ = "Fallen King",
        SANTA_KILLS_ = "Korrupted Klaus"
    },
    Multi = false,
    AllowNull = false,
    Default = "",
    Text = "Select event boss",
    Searchable = true,
    Callback = function(ChangedValue)
        if IsWorld or IsDungeon and ChangedValue then
            task.wait(1)
            if GetLeaderboardScore(ChangedValue, TotalLabel, DailyLabel, TotalAllowed, DailyAllowed, true) then
                Library:Notify("Event boss clear limit reached.", 999999999)
                local TempStop = true
                local CanTarget = false
            end
        end
    end
})
TotalLabel = SecondTab:AddLabel("Total: ?", false)
SecondTab:AddInput("TotalEventInput", {
    Text = "Stop after X total kills",
    Default = "",
    Placeholder = "number here",
    Callback = function(ChangedValue)
        if IsDungeon then
            TotalAllowed = ChangedValue
        end
    end
})
    SecondTab:AddDivider({Margin = -5})
DailyLabel = SecondTab:AddLabel("Daily: ?", false)
SecondTab:AddInput("DailyEventInput", {
    Text = "Stop after X daily kills",
    Default = "",
    Placeholder = "number here",
    Callback = function(ChangedValue)
        if IsDungeon then
            DailyAllowed = ChangedValue
        end
    end
})
local CoinSpinLabel = ThirdTab:AddLabel("Coin cost: 5", true)
local SpinCount = 0
ThirdTab:AddInput("WheelSpinInput", {
    Text = "Wheel spin amount",
    Default = 1,
    Placeholder = "1",
    Tooltip = "If you enter more spins than you have in coins then the script will spin the wheel as many times as possible",
    Callback = function(ChangedValue)
        if typeof(ChangedValue) == "number" then
            CoinSpinLabel:SetText("Coin cost: " ..FormatNumber(ChangedValue*5))
            SpinCount = ChangedValue
        else
            SpinCount = 0
            CoinSpinLabel:SetText("Coin cost: <font color=\"rgb(255, 0, 0)\">invalid number</font>")
        end
    end
})
ThirdTab:AddButton({
    Text = "Spin wheel",
    Tooltip = "High amounts of spins WILL cause lag. I cannot do anything about this.",
    DoubleClick = true,
    Func = function()
        local JoinQueue = Remotes:FindFirstChild("EventSpinner_JoinQueue")
        for Spin = 1, SpinCount do
            JoinQueue:FireServer(LocalPlayer)
            task.wait()
        end
    end
})
    ThirdTab:AddDivider({Margin = -5})
local RecyclingItems
ThirdTab:AddButton({
    Text = "Recycle wheel items",
    Tooltip = "recycles all wheel items that are not locked or have a special hex\n\n<font color=\"rgb(255, 0, 0)\">you WILL crash if you have a lot of items, but they should be recycled when you rejoin</font>",
    DoubleClick = true,
    Func = function()
        if IsMainMenu or RecyclingItems then
            return
        end
        RecyclingItems = true
        if not SV.CanRequire then
            Library:Notify("Your executor doesn't support this option. Lacks require()", 5)
            return
        end

        local Profile_GetCosmetics = Remotes.Profile_GetCosmetics:InvokeServer()
        local rItems = require(Items)
        local ItemTable = {}
        local RealItemTable = {}
        local ScannedItems = {}
        local SelectedItems = {}

        -- create the table to look up items by their id's
        for Index, Item in SV.WheelItems do
            local ItemData = rItems[Item]
            if ItemData then
                ItemTable[ItemData.ID] = {
                    VisualName = tostring(ItemData.DisplayKey),
                    InternalName = tostring(Item)
                }
                SelectedItems[ItemData.DisplayKey] = true
            end
        end

        for Index, ItemData in Profile_GetCosmetics do
            if ItemData.lock or ItemData.fav then
                continue
            end
            local ItemRef = ItemTable[ItemData.id]
            if not ItemRef then
                continue
            end
            local VisualName = ItemRef.VisualName
            if not ScannedItems[VisualName] then
                ScannedItems[VisualName] = true
                RealItemTable[VisualName] = {}
            end
            if not ItemData.d then
                table.insert(RealItemTable[VisualName], {
                    UUID = ItemData.uuid,
                    Name = ItemRef.InternalName
                })
            else
                table.insert(RealItemTable[VisualName], {
                    UUID = ItemData.uuid,
                    Name = ItemRef.InternalName,
                    Dye = Color3.new(ItemData.d.r, ItemData.d.g, ItemData.d.b):ToHex()
                })
            end
        end

        SV.RealCosmeticTable = RealItemTable
        RecycleFromInventory("Recycle", SelectedItems)
        RecyclingItems = nil
    end
})
FourthTab:AddToggle("AutoClaimBattlepass", {
    Text = "Auto claim battlepass",
    Default = false,
    Tooltip = "Only works the first time it's turned on, if you gain a rank you will need to wait for the next teleport or toggle it off and on again before it attempts to claim rewards again"
})
do
    local Success, Result = pcall(function()
        if EF.Desync and EF.RaknetFunction and EF.RaknetFunction.is_enabled() then
            FifthTab:AddLabel("Can invisibly teleport: <font color='#33ff33'>Yes</font>", false)
        else
            FifthTab:AddLabel("Can invisibly teleport: <font color='#ff3333'>No</font>", false)
        end
    end)
    if not Success then
        FifthTab:AddLabel("Can invisibly teleport: <font color='#ff3333'>error</font>", false)
    end
end
    FifthTab:AddDivider({Margin = -5})
local FindingHidden
local DailyESP
FifthTab:AddLabel("Daily rewards", false)
FifthTab:AddButton({
    Text = "Teleport",
    Tooltip = "Teleports you to all of the daily rewards in the event hub such as the Obby end, Daily reward, and 3 hidden objects.\nIf you cannot invisibly teleport then you are blatantly teleported to all of them",
    Func = function()
        local Success, Result = pcall(function()
            if FindingHidden or IsMainMenu then
                return
            end
            local EventFinderReward = Workspace:FindFirstChild("EventFinderReward", true)
            if not EventFinderReward then
                Library:Notify("Go to the event hub if it is available.", 5)
                return
            end
            FindingHidden = true
            CheckForCharacter()
            local DailiesToTeleportTo = {}

            if EventFinderReward then
                for Index, Object in EventFinderReward.Models:GetChildren() do
                    table.insert(DailiesToTeleportTo, Object.PrimaryPart)
                end
            end

            local EventObbyReward = Workspace:FindFirstChild("EventObbyReward", true)
            if EventObbyReward then
                table.insert(DailiesToTeleportTo, EventObbyReward.Base)
            end
            
            local EventDailyReward = Workspace:FindFirstChild("EventDailyReward", true)
            if EventDailyReward then
                table.insert(DailiesToTeleportTo, EventDailyReward.Base)
            end
            
            if EF.Desync and EF.RaknetFunction.is_enabled() then
                EF.Desync(true)
                Remotes:WaitForChild("Health_Reset", math.huge):FireServer()
                task.wait(1)
                Remotes:WaitForChild("Health_Reset", math.huge):FireServer()
                LocalPlayer.CharacterAdded:Wait()
                task.wait(1)
            end

            Remotes:WaitForChild("SetMounted", math.huge):FireServer(true)
            task.wait(1)
            for Index, Object in DailiesToTeleportTo do
                PlayerRoot.CFrame = CFrame.new(Vector3.new(Object.Position.X, Object.Position.Y + (Object.Size.Y / 2), Object.Position.Z))
                task.wait(0.5)
            end

            local Spawn = Workspace:FindFirstChild("Spawn")
            local SpawnSize = Spawn.Size.Y / 2
            local SpawnPosition = Vector3.new(Spawn.Position.X, Spawn.Position.Y+SpawnSize, Spawn.Position.Z)
            PlayerRoot.CFrame = CFrame.new(SpawnPosition)
            task.wait(1)
            Remotes:WaitForChild("SetMounted", math.huge):FireServer(false)
            if EF.Desync and EF.RaknetFunction.is_enabled() then
                EF.Desync(false)
            end
            CollectCoins()
            FindingHidden = nil
        end)
        if not Success then
            SaveErrorToFile("TELEPORT DAILY REWARDS", Result)
        end
    end
}):AddButton({
    Text = "ESP",
    Tooltip = "Adds a highlight around all hidden daily rewards around an event hubs map if available.",
    Func = function()
        local EventFinderReward = Workspace:FindFirstChild("EventFinderReward", true)
        if not EventFinderReward then
            Library:Notify("Go to the event hub if it is available.", 5)
            return
        end
        if DailyESP then
            return
        end

        DailyESP = true
        local DailiesToESP = {}
        if EventFinderReward then
            for Index, Object in EventFinderReward.Models:GetChildren() do
                table.insert(DailiesToESP, Object)
            end
        end

        local EventObbyReward = Workspace:FindFirstChild("EventObbyReward", true)
        if EventObbyReward then
            table.insert(DailiesToESP, EventObbyReward.Base)
        end
        
        local EventDailyReward = Workspace:FindFirstChild("EventDailyReward", true)
        if EventDailyReward then
            table.insert(DailiesToESP, EventDailyReward.Base)
        end
        for i, o in DailiesToESP do
            if o.ClassName == "Model" then
                for Index, Descendant in o:GetDescendants() do
                    if Descendant.ClassName == "Highlight" and Descendant.Name ~= "ESP" then
                        Descendant:Destroy()
                        Descendant = nil
                        continue
                    end
                end
            end
            if not o:FindFirstChild("ESP") then
                local Highlight = Instance.new("Highlight")
                Highlight.FillTransparency = 0
                Highlight.Name = "ESP"
                Highlight.Parent = o
            else
                if o.ESP.Enabled then
                    o.ESP.Enabled = false
                else
                    o.ESP.Enabled = true
                end
            end
        end
        DailyESP = nil
    end
})
local TeleportingHoops
FifthTab:AddLabel("Claim flying hoops", false)
FifthTab:AddButton({
    Text = "Teleport hoops",
    Tooltip = "Teleports all the flying hoops on the map to your character and then returns them to their original position in an event hub if available.",
    Func = function()
        if TeleportingHoops or IsMainMenu then
            return
        end
        TeleportingHoops = 0
        CheckForCharacter()
        local Hoops = Workspace:FindFirstChild("Hoops")
        if Hoops then
            for Index, Hoop in Hoops:GetChildren() do
                TeleportingHoops = TeleportingHoops + 1
                task.spawn(function()
                    local PreviousPosition = Hoop:GetPivot()
                    Hoop:PivotTo(CFrame.new(PlayerRoot.Position))
                    task.wait(.1)
                    Hoop:PivotTo(PreviousPosition)
                    TeleportingHoops = TeleportingHoops - 1
                end)
            end
        else
            Library:Notify("Go to the event hub if it is available.", 5)
        end
        TeleportingHoops = nil
    end
})
local FindingEggs
local EggESP
FifthTab:AddLabel("Scavenger hunt", false)
FifthTab:AddButton({
    Text = "Teleport",
    Tooltip = "Blatantly teleports your character to all of the hidden scavenger hunt objects on the map if there is a scavenger hunt available in the world you are in.\nIf available to your executor the script will reset your character and then invisibly teleport you to all of the hidden objects.",
    Func = function()
        local Success, Result = pcall(function()
            if not IsWorld or FindingEggs then
                return
            end
            local ScavengerHunts = Workspace:FindFirstChild("ScavengerHunts")
            if not ScavengerHunts then return end
            local EggHunt = ScavengerHunts:FindFirstChild("EggHunt")
            if not EggHunt then return end
            local Spawns = EggHunt:FindFirstChild("Spawns")
            if not Spawns then return end
            FindingEggs = true
            CheckForCharacter()
            if EF.Desync and EF.RaknetFunction.is_enabled() then
                EF.Desync(true)
                Remotes:WaitForChild("Health_Reset", math.huge):FireServer()
                task.wait(1)
                Remotes:WaitForChild("Health_Reset", math.huge):FireServer()
                LocalPlayer.CharacterAdded:Wait()
                task.wait(1)
            end
            Remotes:WaitForChild("SetMounted", math.huge):FireServer(true)
            task.wait(1)
            for Index, EggSpawn in Spawns:GetChildren() do
                local EggPosition = Vector3.new(EggSpawn.Position.X, EggSpawn.Position.Y+GetPlayerSize(), EggSpawn.Position.Z)
                PlayerRoot.CFrame = CFrame.new(EggPosition)
                task.wait(.5)
            end
            local Spawn = Workspace:FindFirstChild("Spawn")
            if not Spawn then return end
            local SpawnSize = Spawn.Size.Y / 2
            local SpawnPosition = Vector3.new(Spawn.Position.X, Spawn.Position.Y+SpawnSize, Spawn.Position.Z)
            PlayerRoot.CFrame = CFrame.new(SpawnPosition)
            task.wait(1)
            Remotes:WaitForChild("SetMounted", math.huge):FireServer(false)
            if EF.Desync and EF.RaknetFunction.is_enabled() then
                EF.Desync(false)
            end
            CollectCoins()
            FindingEggs = nil
        end)
        if not Success then
            SaveErrorToFile("FIND ALL EGGS", Result)
        end
    end
}):AddButton({
    Text = "ESP",
    Tooltip = "Adds a highlight around all of the scavenger hunt objects if there is a scavenger hunt active in your current world.",
    Func = function()
        local Success, Result = pcall(function()
            if EggESP then return end
            local ScavengerHunts = Workspace:FindFirstChild("ScavengerHunts")
            if not ScavengerHunts then return end
            local EggHunt = ScavengerHunts:FindFirstChild("EggHunt")
            if not EggHunt then return end
            local HuntContainer = EggHunt:FindFirstChild("_ScavengerHuntContainer")
            if not HuntContainer then return end
            EggESP = true
            for i, o in HuntContainer:GetChildren() do
                local Highlight = o:FindFirstChild("ESP Highlight")
                if not Highlight then
                    local NewHighlight = Instance.new("Highlight")
                    NewHighlight.Name = "ESP Highlight"
                    NewHighlight.FillTransparency = 0
                    NewHighlight.Parent = o
                elseif Highlight then
                    if Highlight.Enabled then
                        Highlight.Enabled = false
                    else
                        Highlight.Enabled = true
                    end
                end
            end
            EggESP = nil
        end)
        if not Success then
            SaveErrorToFile("FIND ALL EGGS", Result)
        end
    end
})
end -- for unloaded event tab

if not SV.TradingTab then -- for unloaded trading tab
SetGlobal("trading tab")
local TradeTab = Window:AddTab({
    Name = "Trading",
    Icon = "rbxassetid://9671046601"
})
local LeftTab = TradeTab:AddLeftTabbox("Left Tabbox")
    local FirstTab = LeftTab:AddTab("Player shop")
local RightTab = TradeTab:AddRightTabbox("Right Tabbox")
    local SecondTab = RightTab:AddTab("Trading")

FirstTab:AddToggle("PlacePlayerShopToggle", {
    Text = "Auto place player shop",
    Default = false,
    Tooltip = "Shop automatically gets removed if turned off",
    Callback = function(ChangedValue)
        if ChangedValue then
            local CheckForShopSpots = Workspace:FindFirstChild("ShopLocations")
            if CheckForShopSpots then
                for _, ShopSpots in CheckForShopSpots:GetChildren() do
                    if ShopSpots.PlayerOwner.Value == nil then
                        Remotes:WaitForChild("Shop_ClaimShop", math.huge):FireServer(ShopSpots)
                        Library:Notify("Placed shop!", 2)
                    end
                end
            end
        else
            Remotes:WaitForChild("Shop_StopShop", math.huge):FireServer()
        end
    end
})
FirstTab:AddDropdown("PlayerShopDropdown", {
    Values = {},
    Default = "",
    Multi = false,
    Text = "Open selected players shop",
    Callback = function(ChangedValue)
        if ChangedValue and IsWorld and SV.CanRequire then
            local rShop = require(Client.Gui):Get("Shop")
            rShop:Close()
            rShop:Open(Players[tostring(ChangedValue)])
        end
    end
})
FirstTab:AddButton({
    Text = "Scan for active player shops",
    Func = function()
        local ActivePlayerShops = {}
        local ShopLocations = Workspace:FindFirstChild("ShopLocations")
        if not ShopLocations then
            return
        end
        for Index, Descendant in ShopLocations:GetDescendants() do
            if Descendant:IsA("ObjectValue") then
                if Descendant.Name == "PlayerOwner" then
                    if Descendant.Value == PlayerName then
                        continue
                    end
                    table.insert(ActivePlayerShops, Descendant.Value)
                end
            end
        end
        Options.PlayerShopDropdown:SetValues(ActivePlayerShops)
    end
})
SecondTab:AddButton({
    Text = "Check trade for dupes",
    Func = function()
        if SV.CheckingTrade or IsMainMenu then
            return
        end

        SV.CheckingTrade = true

        local Success, Result = pcall(function()
            local pItems = ProfileInventory.Items
            local PlayerEquips = ReplicatedStorage.PlayerEquips:FindFirstChild(PlayerName)
            local CurrentTrade = nil
            local DupedItemCount = 0
            local ItemsToCheck = 0
            local StoredID = {}

            local function MarkItem(DupedItem)
                local NewFolder = Instance.new("Folder")
                    NewFolder.Name = "Explo".."ited"
                    NewFolder.Parent = DupedItem
                return
            end

            local function CheckForDupe(ItemToCheck)
                local ItemID = ItemToCheck.ID.Value
                for Index, CheckID in StoredID do
                    if CheckID.ID.Value == ItemToCheck.ID.Value then
                        MarkItem(CheckID)
                        Library:Notify("Found duped item: " ..CheckID.Name, 3)
                        DupedItemCount = DupedItemCount + 1
                        return
                    end
                end
                return
            end

            for Index, Trades in ReplicatedStorage:FindFirstChild("Trades"):GetChildren() do
                if Trades:FindFirstChild(PlayerName) then
                    CurrentTrade = Trades
                    break
                end
            end

            if not CurrentTrade then
                Library:Notify("You are not trading anyone", 3)
                SV.CheckingTrade = nil
                return
            end

            for Index, Players in CurrentTrade:GetChildren() do
                if Players.Name == LocalPlayer.Name then
                    continue
                end
                for Index, Descendant in Players:GetDescendants() do
                    if Descendant.Name == "ID" then
                        ItemsToCheck = ItemsToCheck + 1
                        table.insert(StoredID, Descendant.Parent)
                    end
                end
            end

            if ItemsToCheck == 0 then
                Library:Notify("No items to check", 3)
                SV.CheckingTrade = nil
                return
            end

            for Index, Descendant in pItems:GetDescendants() do
                if Descendant.Name =="ID" then
                    CheckForDupe(Descendant.Parent)
                end
            end

            for Index, Descendant in PlayerEquips:GetDescendants() do
                if Descendant.Name =="ID" then
                    CheckForDupe(Descendant.Parent)
                end
            end

            if DupedItemCount == 0 then
                Library:Notify("No duped items found", 3)
                SV.CheckingTrade = nil
                return
            end
        end)
        if not Success then
            SaveErrorToFile("SCAN TRADE FOR DUPE", Result)
        end
        SV.CheckingTrade = nil
    end
})
SecondTab:AddButton({
    Text = "Trade with last person",
    Func = function()
        if SV.PlayerBeingTraded ~= nil then
            local TradeAccept = Remotes:WaitForChild("Trade_Accept")
            TradeAccept:FireServer(Players[SV.PlayerBeingTraded])
            SendTrade()
        else
            Library:Notify("Last trade not found. Did YOU receive and accept a trade?", 5)
        end
    end
})
end -- for unloaded trading tab

if not SV.ClassesTab then -- for unloaded classes tab
SetGlobal("creating class tab")
local ClassTab = Window:AddTab({
    Name = "Classes",
    Icon = "rbxassetid://9671047048"
})
LeftTab = ClassTab:AddLeftTabbox("Left Tabbox")
    FirstTab = LeftTab:AddTab("Main")
RightTab = ClassTab:AddRightTabbox("Right Tabbox")
    SecondTab = RightTab:AddTab("Extra")

CreateToggles({
    { "GeneralClassBuffToggle", Text = "General class buffs", Tooltip = "Gives you Dual Wielders and Guardians buff", Tab = FirstTab },
    { "MoLBarrierToggle", Text = "MoL barrier", Tooltip = "Gives everyone else in the game a barrier instead of only yourself\nOnly Mage of Light can use this", Tab = SecondTab },
    { "DemonBloodBindingToggle", Text = "Demon Blood Binding", Tooltip = "Activates Demons Blood Binding skill that takes away health while boosting your own damage\nOnly Demon can use this", Tab = SecondTab },
    { "StormcallerSuperchargeToggle", Text = "Stormcaller Supercharge", Tooltip = "Activates Stormcallers Supercharge skill that takes away health while boosting your own damage and healing you a little when inflicting the Supercharge status\nOnly Stormcaller can use this", Tab = SecondTab },
})

local RangedClassLabel = FirstTab:AddLabel("Ranged class distance", false)
FirstTab:AddSlider("ChangedRangedXSlider", {
    Text = "X",
    Default = 25,
    Min = -100,
    Max = 100,
    Rounding = 0,
    Compact = true,
    Tooltip = "Forward and Backwards\nDefault is 20",
    Callback = function(ChangedValue)
        if Class and Class.Distance == "Ranged" then
            Xdistance = ChangedValue
        end
    end
})
FirstTab:AddSlider("ChangedRangedYSlider", {
    Text = "Y",
    Default = 55,
    Min = -100,
    Max = 100,
    Rounding = 0,
    Compact = true,
    Tooltip = "Up and Down\nDefault is 50",
    Callback = function(ChangedValue)
        if Class and Class.Distance == "Ranged" then
            Ydistance = ChangedValue
        end
    end
})
    FirstTab:AddDivider({Margin = -5})
local MeleeClassLabel = FirstTab:AddLabel("Melee class distance", false)
FirstTab:AddSlider("ChangedMeleeXSlider", {
    Text = "X",
    Default = 13,
    Min = -50,
    Max = 50,
    Rounding = 0,
    Compact = true,
    Tooltip = "Forward and Backwards\nDefault is 15",
    Callback = function(ChangedValue)
        if Class and Class.Distance == "Melee" then
            Xdistance = ChangedValue
        end
    end
})
FirstTab:AddSlider("ChangedMeleeYSlider", {
    Text = "Y",
    Default = 8,
    Min = -50,
    Max = 50,
    Rounding = 0,
    Compact = true,
    Tooltip = "Up and Down\nDefault is 8",
    Callback = function(ChangedValue)
        if Class and Class.Distance == "Melee" then
            Ydistance = ChangedValue
        end
    end
})
end -- for unloaded classes tab

if not SV.InventoryTab then -- for unloaded inventory tab
SetGlobal("creating inventory tab")
local InventoryTab = Window:AddTab({
    Name = "Inventory",
    Icon = "rbxassetid://9671046778"
})
local LeftTab = InventoryTab:AddLeftTabbox("Left Tabbox")
    local FirstTab = LeftTab:AddTab("Inventory")
    local SecondTab = LeftTab:AddTab("Settings")
    local ThirdTab = LeftTab:AddTab("Equips")
local RightTab = InventoryTab:AddRightTabbox("Right Tabbox")
    local FourthTab = RightTab:AddTab("Cosmetics")
    local FifthTab = RightTab:AddTab("Hexes")

local function ToggleValue(ChangedValue, ToggleValue)
    if ChangedValue and not IsMainMenu then
        SV[tostring(ToggleValue)] = true
    else
        SV[tostring(ToggleValue)] = nil
    end
end

CreateToggles({
    { "AutoSellToggle", Text = "Auto sell items", Tooltip = "Only applies to new items. Eggs are not sold.", Tab = FirstTab },
    { "SellPetToggle", Text = "Sell pets", Tooltip = "Allow the auto sell functionalities to apply to pets as well", Tab = SecondTab, AttachedFunction = ToggleValue, FunctionValue = "IncludePets" },
    { "SellTowerEggToggle", Text = "Sell tower eggs", Tooltip = "Automatically sell eggs from towers if you are able to collect them", Tab = SecondTab, AttachedFunction = ToggleValue, FunctionValue = "SellTowerEggs" },
    { "SellCharmToggle", Text = "Sell tower eggs", Tooltip = "Automatically sell eggs from towers if you are able to collect them", Tab = SecondTab, AttachedFunction = ToggleValue, FunctionValue = "IncludeCharms" },
    { Button = true, Text = "Upgrade Primary", Tab = ThirdTab, AttachedFunction = UpgradeToMax, FunctionValue = "Primary" },
    { Button = true, Text = "Upgrade Offhand", Tab = ThirdTab, AttachedFunction = UpgradeToMax, FunctionValue = "Offhand" },
    { Button = true, Text = "Upgrade Armor", Tab = ThirdTab, AttachedFunction = UpgradeToMax, FunctionValue = "Armor" }
})
    FirstTab:AddDivider()
FirstTab:AddDropdown("AutoSellDropdown", {
    Values = {
        ["0"] = "none",
        ["3"] = "3-5",
        ["4"] = "4-5",
        ["5"] = "5"
    },
    Multi = false,
    Text = "Keep tiers",
    AllowNull = false,
    Default = "5",
    Callback = function(ChangedValue)
        ChangedValue = tonumber(ChangedValue)
        if ChangedValue and not IsMainMenu and ChangedValue > 0 then
            KeepTier = ChangedValue
        else
            KeepTier = nil
        end
    end
})
    FirstTab:AddDivider()
CreateToggles({
    { "KeepSelectedPerkToggle", Text = "Keep selected perks", Tooltip = "By default only S+ perks are kept", Tab = FirstTab, AttachedFunction = ToggleValue, FunctionValue = "KeepPerks" }
})
local SavePerkTable = {
    ["Gold Hoarder"] = { PerkValue = 0.2, PetPerkValue = 0.2, PerkName = "GoldDrop" },
    ["Lucky Looter"] = { PerkValue = 0.1, PetPerkValue = 0.1, PerkName = "PetFoodDrop" },
    ["Energized"] = { PerkValue = 0.15, PetPerkValue = 0.15, PerkName = "UltCharge" },
    ["HP UP"] = { PerkValue = 0.12, PetPerkValue = 0.07, PerkName = "BonusHP" },
    ["Attack Up"] = { PerkValue = 0.08, PetPerkValue = 0.05, PerkName = "BonusAttack" },
    ["Agility"] = { PerkValue = 0.1, PetPerkValue = 0.1, PerkName = "BonusWalkspeed" },
    ["Burn Resistance"] = { PerkValue = 0.9, PetPerkValue = 0.9, PerkName = "ResistBurn" },
    ["Poison Resistance"] = { PerkValue = 0.9, PetPerkValue = 0.9, PerkName = "ResistPoison" },
    ["Frost Resistance"] = { PerkValue = 0.9, PetPerkValue = 0.9, PerkName = "ResistFrost" },
    ["Knockdown Resistance"] = { PerkValue = 0.9, PetPerkValue = 0.9, PerkName = "ResistKockdown" },
    ["Untouchable"] = { PerkValue = 0.2, PerkName = "DodgeChance" },
    ["Rough Skin"] = { PerkValue = 0.1, PerkName = "RoughSkin" },
    ["Damage Reduction"] = { PerkValue = 0.08, PerkName = "DamageReduction" },
    ["Life Drain"] = { PerkValue = 0.06, PerkName = "LifeDrain" },
    ["Burn Chance"] = { PerkValue = 0.15, PerkName = "BurnChance" },
    ["Frost Chance"] = { PerkValue = 0.15, PerkName = "FrostChance" },
    ["Poison Chance"] = { PerkValue = 0.15, PerkName = "PoisonChance" },
    ["Crit Stack"] = { PerkValue = 0.15, PerkName = "CritStack" },
    ["Poisonous Thorns"] = { PerkValue = 0.6, PerkName = "PoisonThorns" },
    ["Elemental Resistance"] = { PerkValue = 0.4, PetPerkValue = 0.15, PerkName = "Elemental" },
    ["Ferocious"] = { PerkValue = 0.4, PetPerkValue = 0.15, PerkName = "Ferocious" },
    ["Vampiric"] = { PerkValue = 0.15, PetPerkValue = 0.05, PerkName = "Vampiric" },
    ["Boss Bane"] = { PerkValue = 0.3, PetPerkValue = 0.1, PerkName = "TestTier5" },
    ["Mob Slayer"] = { PerkValue = 0.3, PetPerkValue = 0.1, PerkName = "MobBoss" },
    ["Elite Assassin"] = { PerkValue = 0.3, PetPerkValue = 0.1, PerkName = "EliteBoss" },
    ["Opening Strike"] = { PerkValue = 0.25, PerkName = "OpeningStrike" },
    ["Self Destruct"] = { PerkValue = 0.5, PerkName = "Destruction" },
    ["Fortress"] = { PerkValue = 0.4, PerkName = "Fortress" },
    ["Glass"] = { PerkValue = 1, PerkName = "Glass" },
    ["Master Thief"] = { PerkValue = 0.35, PerkName = "MasterThief" },
    ["Oblivion"] = { PerkValue = 0.05, PetPerkValue = 0.05, PerkName = "Oblivion" },
    ["Reckless"] = { PerkValue = 0.25, PetPerkValue = 0.25, PerkName = "Reckless" },
    ["Comeback"] = { PerkValue = 0.3, PerkName = "Comeback" },
    ["Relentless"] = { PerkValue = 0.15, PerkName = "Relentless" },
    ["Duelist"] = { PerkValue = 0.3, PerkName = "Duelist" },
    ["Unstoppable"] = { PerkValue = 0.15, PerkName = "Unstoppable" },
    ["Survivor"] = { PerkValue = 0.2, PerkName = "Survivor" },
    ["Executioner"] = { PerkValue = 0.5, PetPerkValue = 0.5, PerkName = "Executioner" },
    ["Adrenaline"] = { PerkValue = 0.3, PerkName = "Adrenaline" },
    ["Cooldown Reduction"] = { PerkValue = 0.1, PerkName = "CooldownReduction" },
    ["Attack Speed"] = { PerkValue = 0.15, PerkName = "AttackSpeed" },
    ["Water Bubble"] = { PerkValue = 0.4, PerkName = "WaterBubble", LowerMax = true },
    ["Blessing"] = { PerkValue = 0.3, PerkName = "Blessing" },
    ["Deaths Door"] = { PerkValue = 0.5, PerkName = "DeathsDoor" },
    ["Protector"] = { PerkValue = 0.1, PerkName = "Protector" }
}
FirstTab:AddDropdown("PerkListDropdown", {
    Values = {},
    Text = "Perks to keep",
    Multi = true,
    AllowNull = true,
    Default = "",
    MaxVisibleDropdownItems = 5,
    Searchable = true,
    Callback = function(ChangedValue)
        if not IsMainMenu and Options.PerkListDropdown:GetActiveValues(true) > 0 then
            if not SV.SelectedPerks then
                SV.SelectedPerks = {}
            else
                table.clear(SV.SelectedPerks)
            end
            for Key in ChangedValue do
                local PerkData = SavePerkTable[Key]
                PerkData.VisualName = tostring(Key)
                SV.SelectedPerks[PerkData.PerkName] = PerkData
            end
        else
            if SV.SelectedPerks then
                table.clear(SV.SelectedPerks)
            end
        end
    end
})
local DropdownReference = {}
for Key in SavePerkTable do
    table.insert(DropdownReference, tostring(Key))
end
table.sort(DropdownReference, function(a,b)
    return a < b
end)
Options.PerkListDropdown:SetValues(DropdownReference)
FirstTab:AddButton({
    Text = "Sell inventory",
    DoubleClick = true,
    Tooltip = "all options including perk filtering are taken into account when selling your inventory",
    Func = function()
        local pItems = ProfileInventory:WaitForChild("Items")
        for Index, NewItem in pItems:GetChildren() do
            ItemSellCheck(NewItem, true)
        end
    end
})
SecondTab:AddLabel("Perfect perk offset", true)
SecondTab:AddSlider("PerkPercentSlider", {
    Text = "Offset",
    Default = 0,
    Min = 0,
    Max = 5,
    Rounding = 0,
    Compact = true,
    Tooltip = "Allows you to increase the range at which perks are kept. For example if you want Attack Up 7% and 8% then you would add 1 to the offset",
    Callback = function(ChangedValue)
        if not ChangedValue then
            ChangedValue = 0
        end
        OffsetMax = FormatDecimal(ChangedValue / 100)
    end
})
FourthTab:AddDropdown("CosmeticDropdown", {
    Values = {},
    Text = "Cosmetics",
    Multi = true,
    AllowNull = true,
    Default = "",
    MaxVisibleDropdownItems = 5,
    Searchable = true
})
FourthTab:AddButton({
    Text = "Clear selection",
    DoubleClick = true,
    Func = function()
        Options.CosmeticDropdown:SetValue(nil)
    end
})
FourthTab:AddButton({
    Text = "Scan cosmetics",
    Func = function()
        if IsDungeon or IsWorld then
            if not SV.CanRequire then
                Library:Notify("Your executor doesn't support this option. Lacks require()", 5)
                return
            end

            local Profile_GetCosmetics = Remotes.Profile_GetCosmetics:InvokeServer()
            local rItems = require(Items)
            local ItemTable = {}
            local VisualItemTable = {}
            local RealItemTable = {}
            local ScannedItems = {}

            -- create the table to look up items by their id's
            for Index, ItemData in rItems do
                if ItemData.Type == "Emote" or ItemData.Type == "Title" or ItemData.Type == "Furniture" or ItemData.Type == "Consumable" then
                    continue
                end
                ItemTable[ItemData.ID] = {
                    VisualName = tostring(ItemData.DisplayKey),
                    InternalName = tostring(Index)
                }
            end

            for Index, ItemData in Profile_GetCosmetics do
                if ItemData.lock or ItemData.fav then
                    continue
                end
                local ItemRef = ItemTable[ItemData.id]
                if not ItemRef then
                    continue
                end
                local VisualName = ItemRef.VisualName
                if not ScannedItems[VisualName] then
                    ScannedItems[VisualName] = true
                    RealItemTable[VisualName] = {}
                    table.insert(VisualItemTable, VisualName)
                end
                if not ItemData.d then
                    table.insert(RealItemTable[VisualName], {
                        UUID = ItemData.uuid,
                        Name = ItemRef.InternalName
                    })
                else
                    table.insert(RealItemTable[VisualName], {
                        UUID = ItemData.uuid,
                        Name = ItemRef.InternalName,
                        Dye = Color3.new(ItemData.d.r, ItemData.d.g, ItemData.d.b):ToHex()
                    })
                end
            end
            
            Options.CosmeticDropdown:SetValues(VisualItemTable)
            SV.RealCosmeticTable = RealItemTable
        end
    end
})
    FourthTab:AddDivider()
FourthTab:AddLabel("Pressing either of these buttons will either attempt to Recycle or Sell all the cosmetics you have selected above", true)
FourthTab:AddButton({
    Text = "Recycle",
    DoubleClick = true,
    Func = function()
        if IsDungeon or IsWorld then
            local SelectedItems = {}
            for Key in Options.CosmeticDropdown.Value do
                SelectedItems[Key] = true
            end
            RecycleFromInventory("Recycle", SelectedItems)
        end
    end
}):AddButton({
    Text = "Sell",
    DoubleClick = true,
    Func = function()
        if IsDungeon or IsWorld then
            local SelectedItems = {}
            for Key in Options.CosmeticDropdown.Value do
                SelectedItems[Key] = true
            end
            RecycleFromInventory("Gold", SelectedItems)
        end
    end
})
FifthTab:AddLabel("<font color='#FF3333'>ALL USER ENTERED HEXES MUST BE SEPARATED WITH COMMAS</font>\nAdding hexes example:\n<font color='#33FF33'>00ff00, a.a.b., [a-b].[1-2].e</font>", true)
    FifthTab:AddDivider()
local NumberOfEnteredHexes = FifthTab:AddLabel("Number of saved hexes: " ..FormatNumber(#SV.SpecialHexColors))
local UserEnteredHexes = FifthTab:AddLabel("Saved hexes:\nn/a\n+ (all special hexes)", true)
    FifthTab:AddDivider()
FifthTab:AddInput("SaveUserHexesInput", {
    Text = "Enter hexes to save",
    Default = "",
    ClearTextOnFocus = false,
    Placeholder = "hexes here",
    Callback = function(ChangedValue)
        if IsWorld or IsDungeon then
            ChangedValue = tostring(ChangedValue)
            ChangedValue = string.lower(ChangedValue)
            if ChangedValue == "" or ChangedValue == " " then
                NumberOfEnteredHexes:SetText("Number of saved hexes: " ..FormatNumber(#SV.SpecialHexColors))
                UserEnteredHexes:SetText("Saved hexes:\nn/a\n+ (all special hexes)")
                return
            end
            local StandardizeCommas = string.gsub(Options.SaveUserHexesInput.Value, ", ", ",")
            local RemoveHashTags = string.gsub(StandardizeCommas, "#", "")
            local SplitHexes = string.split(RemoveHashTags, ",")
            NumberOfEnteredHexes:SetText("Number of saved hexes: " ..FormatNumber(#SV.SpecialHexColors + #SplitHexes))
            UserEnteredHexes:SetText("Saved hexes:\n<font color='#33FF33'>" ..ChangedValue.. "</font>\n+ (all special hexes)")
            return
        end
    end
})
end -- for unloaded inventory tab

SetGlobal("creating dungeon tab")

if not SV.DungeonsTab then -- for unloaded classes tab
local DungeonTab = Window:AddTab({
    Name = "Dungeons",
    Icon = "rbxassetid://18739736091"
})
local LeftTab = DungeonTab:AddLeftTabbox("Left Tabbox")
    local FirstTab = LeftTab:AddTab("Main")
    local SecondTab = LeftTab:AddTab("Settings")
local RightTab = DungeonTab:AddRightTabbox("Right Tabbox")
    local ThirdTab = RightTab:AddTab("Advanced\n(nightmare challenge)")

local function ToggleNightmare(ChangedValue, FunctionValue)
    if ChangedValue and IsDungeon then
        SV[tostring(FunctionValue)] = math.random(1005, 1007)
    else
        SV[tostring(FunctionValue)] = nil
    end
end

CreateToggles({
    { "ReplayMissionToggle", Text = "Auto restart mission", Tab = FirstTab },
    { "CollectChestToggle", Text = "Collect chests", Tab = FirstTab },
    { "HighestDungeonToggle", Text = "Do highest level dungeon", Tooltip = "Useful if you are leveling up as it moves to the highest level dungeon you're able to play and auto equips new gear if it's a higher level.", Tab = FirstTab },
    { "RandomNightmareDungeonToggle", Text = "Random nightmare dungeon", Tooltip = "Instead of replaying the current dungeon it will pick a random nightmare dungeon.", Tab = FirstTab, AttachedFunction = ToggleNightmare, FunctionValue = "RandomNightmareDungeon" },
    { "ReplayInfiniteTowerToggle", Text = "Limit infinite tower", Tooltip = "Allows you to restart infinite tower once a predetermined floor has been reached.", Tab = FirstTab }
})
SV.RestartDungeonDelay = 3
SecondTab:AddLabel("Restart dungeon delay", true)
SecondTab:AddSlider("ReplayMissionSlider", {
    Text = "Restart delay",
    Default = 3,
    Min = 1,
    Max = 60,
    Rounding = 0,
    Compact = true,
    Tooltip = "Changes the scripts delay when restarting the dungeon when `Auto restart mission` is selected.",
    Callback = function(ChangedValue)
        SV.RestartDungeonDelay = ChangedValue
    end
})
SV.CollectChestsDelay = 0.1
SecondTab:AddLabel("Collect chest delay", true)
SecondTab:AddSlider("ChestDelaySlider", {
    Text = "Collect chest delay",
    Default = 0.1,
    Min = 0.01,
    Max = 5,
    Rounding = 2,
    Compact = true,
    Tooltip = "Changes the scripts delay between chests being collected.",
    Callback = function(ChangedValue)
        SV.CollectChestsDelay = ChangedValue
    end
})
SecondTab:AddLabel("Infinite tower reset floor", true)
SecondTab:AddSlider("InfResetSlider", {
    Text = "Floor",
    Default = 200,
    Min = 155,
    Max = 400,
    Rounding = 0,
    Compact = true,
    Tooltip = "Allows you to change the floor that infinite tower restarts at when the `Periodically reset inf tower` option is selected.",
    Callback = function(ChangedValue)
        RestartAtFloor = ChangedValue
    end
})
SecondTab:AddLabel("Prioritize nightmare dungeons", true)
SecondTab:AddDropdown("PrioNmDropdown", {
    Values = {},
    Multi = true,
    AllowNull = true,
    Default = nil,
    MaxVisibleDropdownItems = 5,
    Searchable = true,
    Callback = function(ChangedValue)
        if not IsMainMenu and Options.PrioNmDropdown:GetActiveValues(true) > 0 then
            SV.PrioNmDCount = true
        else
            SV.PrioNmDCount = nil
        end
    end
})
SV.PrioritizedNightmareDungeons = {}
local NMDisplayValues = {}
for Index, Data in SV.DungeonListTable do
    if Data.Level > 0 and Data.Level < 175 then
        SV.PrioritizedNightmareDungeons[Data.DungeonName] = { ID = Data.DungeonID, Length = Data.DungeonDelay, SpecialPerk = Data.SpecialPerk or nil }
        table.insert(NMDisplayValues, Data.DungeonName)
    end
end
Options["PrioNmDropdown"]:SetValues(NMDisplayValues)
NMDisplayValues = nil
SV.TotalNightmareLabel = ThirdTab:AddLabel("Total nightmare clears: ?", false)
ThirdTab:AddInput("TotalNightmareInput", {
    Text = "Stop after X total clears",
    Default = "",
    Placeholder = "number here",
    Callback = function(ChangedValue)
        if IsDungeon then
            SV.StopAfterTotalNightmare = ChangedValue
        end
    end
})
    ThirdTab:AddDivider({Margin = -5})
SV.DailyNightmareLabel = ThirdTab:AddLabel("Daily nightmare clears: ?", false)
ThirdTab:AddInput("DailyNightmareInput", {
    Text = "Stop after X daily clears",
    Default = "",
    Placeholder = "number here",
    Callback = function(ChangedValue)
        if IsDungeon then
            SV.StopAfterDailyNightmare = ChangedValue
        end
    end
})
end -- for unloaded classes tab

if not SV.InventoryTab then
SetGlobal("equipment tab function")
if IsWorld or IsDungeon then
    Toggles.AutoSellToggle:OnChanged(function(ChangedValue) -- auto sell
        if ChangedValue then
            local Success, Result = pcall(function()
                local pItems = ProfileInventory:WaitForChild("Items")
                ConnectionTable["ConnectInventory"] = pItems.ChildAdded:Connect(function(NewItem)
                    ItemSellCheck(NewItem)
                end)
            end)
            if not Success then
                SaveErrorToFile("AUTO SELL", Result)
            end
        else
            DisconnectVariable("ConnectInventory")
            SellItemCheck = 0
        end
    end)
end
end -- for unloaded inventory tab

if not SV.GuildTab then -- for unloaded guild tab
SetGlobal("creating guild tab")
local GuildTab = Window:AddTab({
    Name = "Guild",
    Icon = "rbxassetid://9671046895"
})
local GuildTabLeft = GuildTab:AddLeftTabbox("Left Tabbox")
    local FirstTab = GuildTabLeft:AddTab("Main")
    local SecondTab = GuildTabLeft:AddTab("Settings")
local GuildTabRight = GuildTab:AddRightTabbox("Right Tabbox")
    local ThirdTab = GuildTabRight:AddTab("Advanced")
    local FourthTab = GuildTabRight:AddTab("Guild spy")

CreateToggles({
    { "WaitTimeToggle", Text = "Wait for legit time", Tooltip = "Starts the dungeon and then waits a predetermined amount of time before continuing to clear the dungeon", Tab = FirstTab },
    { "DoAllDungeonsToggle", Text = "Do all dungeons", Tooltip = "Starts from whatever dungeon you're currently in and goes to the next dungeon once it's completed. Does not go back for previous dungeons!\n\nOrder dungeons are started in:\ninf -> towers 1-6 -> celestial -> all dungeons", Tab = FirstTab },
    { "DelayInfFloorToggle", Text = "Delay inf tower floors", Tooltip = "When doing infinite tower the script no longer automatically teleports to the next floor and will let the default countdown teleport you to the next floor.", Tab = FirstTab },
    { "GuildQuestToggle", Text = "Auto claim guild quests", Tab = FirstTab }
})

    FirstTab:AddDivider({Margin = -5})
FirstTab:AddDropdown("DoAllDropdown", {
    Values = {
        "Stop",
        "Loop",
        "Loop w/o inf",
        "Loop w/o towers",
        "Play nightmare dungeons"
    },
    Multi = false,
    Text = "Action when finished",
    AllowNull = false,
    Default = "Stop"
})
SecondTab:AddLabel("Add extra wait time", true)
SecondTab:AddSlider("AddExtraTimeSlider", {
    Text = "Seconds",
    Default = 0,
    Min = 0,
    Max = 180,
    Rounding = 0,
    Compact = true,
    Tooltip = "Adds more time to the `Wait for a legit time` option if you don't think the scirpt is waiing long enough, or you want to wait longer for safety.",
    Callback = function(ChangedValue)
        SV.AddedGuildTime = ChangedValue
    end
})
SecondTab:AddLabel("Increment inf tower delay ", true)
SecondTab:AddSlider("IncrementInfiniteSlider", {
    Text = "Seconds",
    Default = 0,
    Min = 0,
    Max = 10,
    Rounding = 0,
    Compact = true,
    Tooltip = "When using `Delay inf tower floors` this toggle will add increasingly more tine to wait after each boss floor has been completed.",
    Callback = function(ChangedValue)
        SV.IncrementInfiniteDelay = ChangedValue
    end
})
SV.TotalGuildPointLabel = ThirdTab:AddLabel("Total Guild Points: ?", false)
ThirdTab:AddInput("TotalKillInput", {
    Text = "Stop after X total points",
    Default = "",
    Placeholder = "number here",
    Callback = function(ChangedValue)
        if IsDungeon then
            SV.StopAfterTotalPoints = ChangedValue
        end
    end
})
    ThirdTab:AddDivider({Margin = -5})
SV.DailyGuildPointLabel = ThirdTab:AddLabel("Daily Guild Points: ?", false)
ThirdTab:AddInput("DailyKillInput", {
    Text = "Stop after X daily points",
    Default = "",
    Placeholder = "number here",
    Callback = function(ChangedValue)
        if IsDungeon then
            SV.StopAfterDailyPoints = ChangedValue
        end
    end
})
local SpyOnGuild = FourthTab:AddLabel("No guild to spy on", true)
    FourthTab:AddDivider()
local StoredPoints
local StoredChatLogs
local StoredDescription
local function ClipboardCheck(Copy, Data)
    if IsMainMenu then
        return true
    end

    if not Options.GuildNamesDropdown.Value then
        SpyOnGuild:SetText("No guild selected")
        return true
    end

    if Copy and Data then
        setclipboard(Data)
        return true
    end
end
local function GetGuildPoints(Copy)
    if ClipboardCheck(Copy, StoredPoints) then
        return
    end

    local GetCache = Remotes:WaitForChild("Guilds_GetCache", math.huge)
    local CachedGuild = GetCache:InvokeServer(string.upper(Options.GuildNamesDropdown.Value))
    local CachedMembers = CachedGuild and CachedGuild.Members
    if not CachedMembers then
        SV.SpyOnGuild:SetText("This guilds data is no longer available")
    end

    local PlayerPoints = {}
    local TotalPoints = 0
    for Index, Data in CachedMembers do
        table.insert(PlayerPoints, string.format(
            "%* - %s",
            Data.UserName, FormatNumber(Data.Points)
        ))
        TotalPoints += tonumber(Data.Points)
    end
    StoredPoints = string.format(
        "Total guild points: %s\n%*",
        FormatNumber(TotalPoints), table.concat(PlayerPoints, "\n")
    )
    if not Copy then
        SpyOnGuild:SetText(StoredPoints)
    else
        setclipboard(StoredPoints)
    end
end
local function GetGuildDescription(Copy)
    if ClipboardCheck(Copy, StoredDescription) then
        return
    end

    local GetCache = Remotes:WaitForChild("Guilds_GetCache", math.huge)
    local CachedGuild = GetCache:InvokeServer(string.upper(Options.GuildNamesDropdown.Value))
    local CachedDescription = CachedGuild and CachedGuild.Description
    if not CachedDescription then
        SpyOnGuild:SetText("This guilds data is no longer available")
    end
    if not Copy then
        SpyOnGuild:SetText(CachedDescription)
        StoredDescription = CachedDescription
    else
        setclipboard(CachedDescription)
    end
end
FourthTab:AddDropdown("GuildNamesDropdown", {
    Values = {},
    Text = "Guilds",
    Multi = false,
    AllowNull = true,
    Default = "",
    MaxVisibleDropdownItems = 5,
    Searchable = true,
    Callback = function()
        StoredPoints = nil
        StoredDescription = nil
        StoredChatLogs = nil
    end
})
FourthTab:AddButton({
    Text = "Scan for guilds",
    Func = function()
        local ScannedGuilds = {}
        local UniqueGuilds = {}
        for Index, Player in Players:GetChildren() do
            local PlayersGuild = GetGuild(Player)
            if PlayersGuild ~= "❌" and not ScannedGuilds[PlayersGuild] then
                ScannedGuilds[PlayersGuild] = true
                table.insert(UniqueGuilds, PlayersGuild)
            end
        end
        Options.GuildNamesDropdown:SetValues(UniqueGuilds)
    end
})
FourthTab:AddButton({
    Text = "Players points",
    Func = function()
        GetGuildPoints()
    end
}):AddButton({
    Text = "Clipboard",
    Func = function()
        GetGuildPoints(true)
    end
})
FourthTab:AddButton({
    Text = "Description",
    Func = function()
        GetGuildDescription()
    end
}):AddButton({
    Text = "Clipboard",
    Func = function()
        GetGuildDescription(true)
    end
})
end -- for unloaded guild tab

if not SV.ShopsTab then -- for unloaded shops tab
SetGlobal("creating shop tab")
local ShopTab = Window:AddTab({
    Name = "Shops",
    Icon = "rbxassetid://12281229733"
})
local LeftTab = ShopTab:AddLeftTabbox("Left Tabbox")
    local FirstTab = LeftTab:AddTab("Egg")
    local SecondTab = LeftTab:AddTab("Nightmare")
    local ThirdTab = LeftTab:AddTab("PVP")
local RightTab = ShopTab:AddRightTabbox("Left Tabbox")
    local FourthTab = RightTab:AddTab("Guild")
    local FifthTab = RightTab:AddTab("Event")

local BuyEggList = {
    { InternalName = "StarEgg", VisualName = "Star egg", CoinPrice = 2000, CurrencyType = "Gold" },
    { InternalName = "JungleEgg", VisualName = "Jungle egg", CoinPrice = 5000, CurrencyType = "Gold" },
    { InternalName = "CrystalEgg", VisualName = "Crystal egg", CoinPrice = 7500, CurrencyType = "Gold" },
    { InternalName = "DesertEgg", VisualName = "Pharaoh's egg", CoinPrice = 10000, CurrencyType = "Gold" },
    { InternalName = "ChristmasEgg", VisualName = "Holiday egg", CoinPrice = 400, CurrencyType = "Crystal" }
}
FirstTab:AddDropdown("EggShopDropdown", {
    Values = {},
    Multi = false,
    Text = "egg name (price)",
    AllowNull = true,
    Default = nil,
    Searchable = true,
    Callback = function(ChangedValue)
        if ChangedValue and IsWorld or IsDungeon then
            SV.SelectedEggItem = BuyEggList[ChangedValue]
        else
            SV.SelectedEggItem = nil
        end
    end
})
BuyEggList = BuildShopValues("EggShopDropdown", BuyEggList)
FirstTab:AddButton({
    Text = "Buy egg",
    Func = function()
        local TableReference = SV.SelectedEggItem
        if not TableReference then
            Library:Notify("No egg is selected", 3)
            return
        end
        if not BuyFromEggShop(TableReference.CurrencyType, TableReference.InternalName, TableReference.CoinPrice, TableReference.VisualName) then
            Library:Notify("You do not have enough gold", 3)
        end
    end
})
CreateToggles({
    { "AutoHatchEggToggle", Text = "Auto hatch selected egg", Tooltip = "Recommended to do this in dungeons where no one else can see you (lag is also reduced)", Tab = FirstTab },
    { "AutoHatchInventoryEggToggle", Text = "Hatch eggs in inventory", Tooltip = "Hatch eggs in inventory", Tab = FirstTab}
})
FirstTab:AddSlider("EggHatchDelaySlider", {
    Text = "Egg hatch delay",
    Default = 0,
    Min = 0,
    Max = 10,
    Rounding = 0,
    Callback = function(ChangedValue)
        if IsWorld or IsDungeon then
            SV.HatchDelay = ChangedValue
        end
    end
})
for Dropdown, Info in ipairs{
    { "NightmareShopDropdown", ShopList = "NightmarePortals", Currency = "Nightmare", RequiredWorld = "14914684761", ReqName = "world 10", ToggleName = "AutoNightmareToggle", Tab = SecondTab },
    { "PVPShopDropdown", ShopList = "PVPShop", Currency = "PvP", RequiredWorld = "6510868181", ReqName = "pvp arena", ToggleName = "AutoPvpToggle", Tab = ThirdTab },
    { "GuildShopDropdown", ShopList = "GuildShop", Currency = "Guild", RequiredWorld = "139316833473171", ReqName = "guild hub", ToggleName = "AutoGuildToggle", Tab = FourthTab },
    { "EventShopDropdown", ShopList = "Halloween2026", Currency = "Halloween", RequiredWorld = "5862275930", ReqName = "event hub", ToggleName = "AutoEventToggle", Tab = FifthTab }
} do
    local SelectedItem
    Info.Tab:AddDropdown(tostring(Info[1]), {
        Values = {},
        Multi = false,
        Text = "item name ("..Info.Currency.." coins)",
        AllowNull = true,
        Default = nil,
        MaxVisibleDropdownItems = 5,
        Searchable = true,
        Callback = function(ChangedValue)
            if ChangedValue and IsWorld then
                SelectedItem = Info.ShopList[ChangedValue]
            else
                SelectedItem = nil
            end
        end
    })
    Info.ShopList = BuildShopValues(tostring(Info[1]), Info.ShopList)
    Info.Tab:AddButton({
        Text = "Buy item",
        Func = function()
            if Info.RequiredWorld then
                if StringPlaceID ~= Info.RequiredWorld then
                    Library:Notify(string.format(
                        "Go to %* to do this",
                        Info.ReqName
                    ), 5)
                    return
                end
            end
            BuyFromLocalShop(Info.ShopList, SelectedItem)
        end
    })
    local AutoBuy
    Info.Tab:AddToggle(Info.ToggleName, {
        Text = "Buy max selected item",
        Default = false,
        Callback = function(ChangedValue)
            if ChangedValue and (IsWorld or IsDungeon) and StringPlaceID == Info.RequiredWorld then
                AutoBuy = true
                local Success, Result = pcall(function()
                    repeat
                        BuyFromLocalShop(Info.ShopList, SelectedItem)
                        task.wait()
                    until not AutoBuy
                end)
                if not Success then
                    SaveErrorToFile(Info.Currency, Result)
                end
            else
                AutoBuy = nil
            end
        end
    })
end
end -- for unloaded shops tab

if not SV.QuickMenusTab then -- for unloaded quick menus tab
SetGlobal("creating quick menu tab")
local OpenMenuTab = Window:AddTab({
    Name = "Quick menus",
    Icon = "rbxassetid://13534579488"
})
local LeftTab = OpenMenuTab:AddLeftTabbox("Left Tabbox")
    local FirstTab = LeftTab:AddTab("Main")
local RightTab = OpenMenuTab:AddRightTabbox("Left Tabbox")
    local SecondTab = RightTab:AddTab("Extra")

CreateToggles({
    { Button = true, Text = "Teleport menu (old)", Tab = FirstTab, AttachedFunction = OpenMenu, FunctionValue = "HubTeleport" },
    { Button = true, Text = "Bank", Tab = FirstTab, AttachedFunction = OpenMenu, FunctionValue = "Bank" },
    { Button = true, Text = "Upgrade station", Tab = FirstTab, AttachedFunction = OpenMenu, FunctionValue = "ItemUpgrade" },
    { Button = true, Text = "Sell station", Tab = FirstTab, AttachedFunction = OpenMenu, FunctionValue = "Sell" },
    { Button = true, Text = "Zero altar", Tab = FirstTab, AttachedFunction = OpenMenu, FunctionValue = "Fusion" },
    { Button = true, Text = "Pet fusion", Tab = FirstTab, AttachedFunction = OpenMenu, FunctionValue = "FusePets" },
    { Button = true, Text = "Salon", Tab = SecondTab, AttachedFunction = OpenMenu, FunctionValue = "NewCharacterCustomizer" },
    { Button = true, Text = "Recycler", Tab = SecondTab, AttachedFunction = OpenMenu, FunctionValue = "Recycler" },
    { Button = true, Text = "Furniture shop", Tab = SecondTab, AttachedFunction = OpenMenu, FunctionValue = "FurnitureShop" },
    { Button = true, Text = "Pet adventures", Tab = SecondTab, AttachedFunction = OpenMenu, FunctionValue = "PetExpeditions" },
})
end -- for unloaded quick menus tab

if not SV.MiscellaneousTab then -- for unloaded miscellaneous
local MiscTab = Window:AddTab({
    Name = "Miscellaneous",
    Icon = "rbxassetid://4801326994"
})
local LeftTab = MiscTab:AddLeftTabbox("Left Tabbox")
    local FirstTab = LeftTab:AddTab("Main")
    local SecondTab = LeftTab:AddTab("Hide ui's")
local RightTab = MiscTab:AddRightTabbox("Right Tabbox")
    local ThirdTab = RightTab:AddTab("Extra")
    local FourthTab = RightTab:AddTab("Performance")

local function ToggleMenu(ChangedValue, FirstMenu)
    local Success, Result = pcall(function()
        local FoundMenu = PlayerGui:FindFirstChild(FirstMenu)
        if FoundMenu and ChangedValue then
            FoundMenu.Enabled = false
        elseif FoundMenu and not ChangedValue then
            FoundMenu.Enabled = true
        end
    end)
    if not Success then
        SaveErrorToFile("MENU TOGGLE", Result)
    end
end
ThirdTab:AddInput("JoinPlayerInput", {
    Text = "Enter name",
    Default = "",
    Placeholder = "username",
    Tooltip = "Enter a players exact actual name (not display) and teleport to them if they are currently in game and not in a dungeon.",
})
ThirdTab:AddButton({
    Text = "Join player",
    Tooltip = "Attempts to join the players name entered into the field above",
    Func = function()
        if not Options.JoinPlayerInput.Value or IsMainMenu or Options.JoinPlayerInput.Value == "" then
            return
        end
        if SV.CanRequire then
            local rTeleport = require(Teleport)
            rTeleport:TeleportToPlayer(LocalPlayer, Players:GetUserIdFromNameAsync(Options.JoinPlayerInput.Value), nil, true)
            Library:Notify("Attempting to join player: " ..Options.JoinPlayerInput.Value, 5)
        else
            Library:Notify("Your executor doesn't support this", 5)
        end
    end
})
    ThirdTab:AddDivider({Margin = -5})
CreateToggles({
    { "MobCameraToggle", Text = "Camera on mob", Tooltip = "Positions the players camera on the current target mob", Tab = FirstTab },
    { "DamageNumbersToggle", Text = "Remove damage numbers", Tooltip = "Prevents damage numbers from being rendered", Tab = FirstTab },
    { "DamageFlashToggle", Text = "Hide damage flash", Tooltip = "Hides the red flash when mobs are damaged", Tab = FirstTab },
    { "DeathEffectToggle", Text = "Remove death effects", Tooltip = "Prevents all death effects from being rendered", Tab = FirstTab },
    { "KnockdownToggle", Text = "Disable knockdown", Tooltip = "Prevents the knockdown status from working (everyone can see this if they look at your statuses)", Tab = FirstTab },
    { "ShowEndTimeToggle", Text = "Display end time", Tooltip = "Show the dungeons clear time when finished", Tab = FirstTab },
    { "WaystoneToggle", Text = "Closest waystone", Tooltip = "Hide the icon for the closest waystone", Tab = SecondTab },
    { "MissionObjectiveToggle", Text = "Mission objective", Tooltip = "Hide the text on your screen telling you what to do", Tab = SecondTab, AttachedFunction = ToggleMenu, FunctionValue = "MissionObjective" },
    { "BossBarToggle", Text = "Boss bar", Tooltip = "Hide boss bars on your screen", Tab = SecondTab, AttachedFunction = ToggleMenu, FunctionValue = "BossHealthbar" },
    { "PlayerHotbarToggle", Text = "Hotbar", Tooltip = "Hide your health and skill ui", Tab = SecondTab, AttachedFunction = ToggleMenu, FunctionValue = "Hotbar" },
    { "MobilePlayerSkills", Text = "Mobile skills", Tooltip = "Hide the mobile skill ui", Tab = SecondTab, AttachedFunction = ToggleMenu, FunctionValue = "TouchInput" },
    { "MainGuiToggle", Text = "Event icon", Tooltip = "Hide the event icon", Tab = SecondTab, AttachedFunction = ToggleMenu, FunctionValue = "MainGui" },
    { "HideMenuToggle", Text = "Menu", Tooltip = "Hide the in-game gui tab", Tab = SecondTab, AttachedFunction = ToggleMenu, FunctionValue = "Menu" },
    { "DevKickToggle", Text = "Kick on dev join", Tooltip = "Kick you from the game if a dev joins you", Tab = ThirdTab },
    { "ProfilerToggle", Text = "Show account info", Tooltip = "Display basic information about the account being used", Tab = ThirdTab },
    { "AFKToggle", Text = "Anti AFK", Tooltip = "Prevents you from being AFk kicked (may not work on all executors)", Tab = ThirdTab },
    { "MainMenuPlay", Text = "Auto click play", Tooltip = "Automatically clicks \"PLAY\" when on the main menu", Tab = ThirdTab },
    { "AutoJoinDungeon", Text = "Auto join dungeon", Tooltip = "Automatically join a nightmare dungeon if available", Tab = ThirdTab },
    { "MobESPToggle", Text = "Mob ESP", Tooltip = "Adds a highlight to mobs", Tab = ThirdTab },
    { "NoclipCameraToggle", Text = "Noclip camera", Tooltip = "Allows your camera to clip through walls", Tab = ThirdTab },
    { "DisableAutoJumpToggle", Text = "Disable autojump", Tooltip = "Prevents you from auto-jumping on mobile devices", Tab = ThirdTab },
    { "RemoveOtherPlayersToggle", Text = "Remove other players", Tooltip = "Removes all other players including their pets", Tab = FourthTab },
    { "DisableRenderingToggle", Text = "Disable rendering", Tooltip = "Sigificantly reduces the load on your GPU by disabling 3d rendering", Tab = FourthTab },
    { "PreventEffectsToggle", Text = "Don't render new effects", Tooltip = "Stops the game from rendering new effects such as projectiles!\nDO NOT USE IF PLAYING NORMALLY", Tab = FourthTab },
    { "PreventMobToggle", Text = "Don't render new models", Tooltip = "Stops the game from rendering most new models your game hasn't already rendered", Tab = FourthTab }
})
    FirstTab:AddDivider({Margin = -5})
local rWalkspeedManager
FirstTab:AddSlider("WalkspeedSlider", {
    Text = "Change walkspeed",
    Default = 28,
    Min = 28,
    Max = 200,
    Rounding = 0,
    Tooltip = "Does exactly what you think it does",
    Callback = function(ChangedValue)
        if SV.CanRequire then
            if not rWalkspeedManager then
                rWalkspeedManager = require(rWalkspeedManager)
            end
            rWalkspeedManager:SetBaseSpeed(tonumber(ChangedValue))
        end
    end
})
    ThirdTab:AddDivider({Margin = -5})
ThirdTab:AddInput("ChangeClassColor", {
    Text = "Change class colors",
    Default = "",
    Placeholder = "FFFFFF",
    Tooltip = "Changes the colors of your classes attacks on your client only",
    Callback = function(ChangedValue)
        if IsDungeon or IsWorld then
            LocalPlayer:SetAttribute("ClassColor", ChangedValue)
        end
    end
})
    FourthTab:AddDivider({Margin = -5})
FourthTab:AddSlider("FPSSlider", {
    Text = "Change FPS",
    Default = 60,
    Min = 20,
    Max = 240,
    Rounding = 0,
    Callback = function(ChangedValue)
        if setfpscap then
            setfpscap(tonumber(ChangedValue))
        end
    end
})
end -- for unloaded miscellaneous

if not SV.DiscordTab then -- for unloaded discord tab
local DiscTab = Window:AddTab({
    Name = "Discord",
    Icon = "rbxasset://textures/ui/LuaApp/ExternalSite/discord@3x.png"
})
local LeftTab = DiscTab:AddLeftTabbox("Left Tabbox")
    local FirstTab = LeftTab:AddTab("Main")
    local SecondTab = LeftTab:AddTab("Settings")
local RightTab = DiscTab:AddRightTabbox("Right Tabbox")
    local ThirdTab = RightTab:AddTab("Join the discord")

FirstTab:AddInput("WebhookLinkInput", {
    Text = "Webhook link",
    Default = "",
    Placeholder = "https://discord.com/api/webhooks/",
    Callback = function(ChangedValue)
        if string.find(ChangedValue, "https://discord.com/api/webhooks/") then
            SV.DiscordWebhookLink = ChangedValue
        else
            SV.DiscordWebhookLink = nil
        end
    end
})

local function ToggleValue(ChangedValue, ToggleValue)
    if ChangedValue and not IsMainMenu then
        SV[tostring(ToggleValue)] = true
    else
        SV[tostring(ToggleValue)] = nil
    end
end

CreateToggles({
    { "DungeonLoggerToggle", Text = "Log dungeons", Tooltip = "Send a message to the webhook provided going over the details of the dungeon after it's finished", Tab = FirstTab, AttachedFunction = ToggleValue, FunctionValue = "DungeonPing" },
    { "PerkPingToggle", Text = "Ping for perk drops", Tooltip = "Sends a ping to the webhook provided if you've received an item with a perk you are wanting to keep", Tab = FirstTab, AttachedFunction = ToggleValue, FunctionValue = "PerkPing" },
    { "ClassPingToggle", Text = "Ping for class mastery", Tooltip = "Sends a ping to the webhook provided once you've unlocked the Mastery Class for the class you're currently using if one is available", Tab = FirstTab },
    { "NightmarePingToggle", Text = "Ping for nightmare cap", Tooltip = "Sends a ping to the webhook provided once you've reached your limits on Nightmare Dungeon clears", Tab = FirstTab, AttachedFunction = ToggleValue, FunctionValue = "NightmarePing" },
    { "GuildPingToggle", Text = "Ping for guild cap", Tooltip = "Sends a ping to the webhook provided once you've reached your point limits on Guild Points", Tab = FirstTab, AttachedFunction = ToggleValue, FunctionValue = "GuildPing" },
    { "EventBossPingToggle", Text = "Ping for event boss cap", Tooltip = "Sends a ping to the webhook provided once you've reached your limits on event boss clears", Tab = FirstTab, AttachedFunction = ToggleValue, FunctionValue = "EventPing" },
    { "ShowPlayersToggle", Text = "Party member details", Tooltip = "Shows everyone inside of the party instead of only showing the number of players in the party", Tab = SecondTab }
})
SecondTab:AddDropdown("PingDropdown", {
    Values = {
        [""] = "none",
        ["@here"] = "@here",
        ["@everyone"] = "@everyone"
    },
    Multi = false,
    Text = "Ping options",
    AllowNull = false,
    Default = "@everyone",
    Callback = function(ChangedValue)
        DiscordPingType = tostring(ChangedValue)
    end
})
SecondTab:AddButton({
    Text = "Send test message",
    Tooltip = "Useful for checking if your webhook provided is working properly",
    DoubleClick = true,
    Func = function()
        if not request then
            Library:Notify("Your executor doesn't allow requests", 5)
        end
        pcall(function()
            local MessageContent = {
                ["username"] = "test",
                ["content"] = "test " ..DiscordPingType
            }
            RequestMessage(SV.DiscordWebhookLink, MessageContent, false)
        end)
    end
})
ThirdTab:AddLabel("if you wish to get news about <font color='#33FF33'>updates</font> and <font color='#33FF33'>changes</font> to the script, or <font color='#ff3333'>report issues</font>, then consider joining the <font color='#5650F6'>discord</font>!", true)
ThirdTab:AddButton({
    Text = "Copy discord invite link",
    Tooltip = "The invite will be copied to your devices clipboard!",
    Func = function()
        local Success, Result = pcall(function()
            setclipboard("https://discord.gg/782gpXHVvd")
        end)
        if not Success then
            Library:Notify("Your executor doesn't allow this", 5)
        end
    end
})
end -- for unloaded discord tab

if not SV.ConfigurationTab then -- for unloaded config tab
SetGlobal("creating config tab")
ConfigTab = Window:AddTab({
    Name = "Configurations",
    Icon = "rbxassetid://9671045892"
})
local LeftTab = ConfigTab:AddLeftTabbox("Left Tabbox")
    local FirstTab = LeftTab:AddTab("Main")
    local SecondTab = LeftTab:AddTab("debug")

CreateToggles({
    { "HideGuiToggle", Text = "Hide menu when executed", Tab = FirstTab },
    { "AutoScriptToggle", Text = "Auto execute script", Tab = FirstTab }
})

    FirstTab:AddDivider({Margin = -5})
local LastUpdated
FirstTab:AddDropdown("UnloadTabDropdown", {
    Values = {
        ["GeneralTab"] = "General",
        ["EventTab"] = "Events",
        ["TradingTab"] = "Trading",
        ["ClassesTab"] = "Classes",
        ["InventoryTab"] = "Inventory",
        ["DungeonsTab"] = "Dungeons",
        ["GuildTab"] = "Guild",
        ["ShopsTab"] = "Shops",
        ["QuickMenusTab"] = "Quick menus",
        ["MiscellaneousTab"] = "Miscellaneous",
        ["DiscordTab"] = "Discord"
    },
    Multi = true,
    AllowNull = true,
    Default = "",
    MaxVisibleDropdownItems = 5,
    Searchable = true,
    Tooltip = "Any selected tab and its respective functions will not be loaded the next time the script is run. Unselecting a tab will allow it and its functions to load when the script is next ran.\n<font color='#ff3333'>IF YOU SELECT A TAB <u>NOTHING</u> FROM IT WILL BE LOADED AND IF YOU HAVE ANYTHING FROM THOSE TABS SAVED THEN ANY CHANGES TO THE CONFIG AFTER THEY ARE UNLOADED WILL NOT BE SAVED</font>",
    Text = "Don't load tabs",
    Callback = function(ChangedValue)
        if ChangedValue then
            local LastChanged = time()+2
            LastUpdated = LastChanged
            if LastChanged == LastUpdated then
                local TabsToUnload = {}
                for Tab in ChangedValue do
                    table.insert(TabsToUnload, tostring(Tab))
                end
                writefile("AVH/SkipTabs", HttpService:JSONEncode(TabsToUnload))
            end
            LastUpdated = nil
        end
    end
})
    FirstTab:AddDivider({Margin = -5})
FirstTab:AddButton({
    Text = "Stop script from executing",
    Func = function()
        print("running delete")
        local FileName = "AVH/AutoExecute"
        if isfile(FileName) then
            delfile(FileName)
        end
        if EF.ClearQueue then
            Library:Notify("Script will not be ran when you teleport. Hopefully you enjoyed using it without encountering any issues!\n -AVH", 10)
            EF.ClearQueue()
        end
    end
})
FirstTab:AddButton({
    Text = "<font color='#ff3333'>Kill the script</font>",
    Tooltip = "unloads the script and garbage collects it, if you see errors in the console after doing this you can ignore them.",
    DoubleClick = true,
    Func = function()
        KillSwitch = true
        CleanUpScript(true)
        print("AVH: script has been unloaded")
    end
})
        SecondTab:AddLabel("These options should only be used when attempting to report issues with the script, they are intentionally vague as I know what they are referring to.", true)
        SecondTab:AddDivider({Margin = -5})
        SecondTab:AddToggle("MobDebugToggle", {
            Text = "print debugs",
            Tooltip = "prints what the script does when a mob is created",
            Default = false,
            Callback = function(ChangedValue)
                if ChangedValue and (IsDungeon or IsWorld) then
                    ISV.Debug = true
                    Library:Notify("Tracked debugs will now be printed to the f9 console")
                else
                    ISV.Debug = nil
                end
            end
        })
        SecondTab:AddButton({
            Text = "print current mob",
            Tooltip = "prints the mob that the script is currently trying to target",
            Func = function()
                if not IsDungeon then
                    warn("No mobs are being targeted, not in dungeon.")
                    return
                end
                local TargetMob = CurrentMob
                if not TargetMob then
                    print("AVH: no mob is a target")
                    return
                end
                local TargetMobReference = ISV.MobTable[TargetMob]
                local MobString = "AVH: current target is " .. TargetMob.Name
                if TargetMobReference then
                    if TargetMobReference.Invincible then
                        MobString = MobString .. " (invincible)"
                    end
                    if TargetMobReference.IsBlocker then
                        MobString = MobString .. " (blocker, highest priority)"
                    end
                    if TargetMobReference.Priority then
                        MobString = MobString .. " (priority)"
                    end
                    if TargetMobReference.NoData then
                        MobString = MobString .. " (no data)"
                    end
                    MobString = MobString .. " Path: " ..tostring(TargetMob:GetFullName())
                end
                print(MobString)
                Library:Notify("Printed current target to console")
            end
        })
        SecondTab:AddButton({
            Text = "print target mobs",
            Tooltip = "prints the mobs the script is targeting",
            Func = function()
                if not IsDungeon then
                    warn("No mobs are being targeted, not in dungeon.")
                    return
                end
                local MobString = "AVH current mobs: " ..tostring(IsAliveMobs).. "\n"
                for Mob, Info in ISV.MobTable do
                    MobString = MobString .. tostring(Mob)
                    if Info.Invincible then
                        MobString = MobString .. " (invincible)"
                    end
                    if Info.IsBlocker then
                        MobString = MobString .. " (blocker, highest priority)"
                    end
                    if Info.Priority then
                        MobString = MobString .. " (priority)"
                    end
                    if Info.NoData then
                        MobString = MobString .. " (no data)"
                    end
                    MobString = MobString .. " Path: " .. tostring(Mob:GetFullName())
                    if Mob == CurrentMob then
                        MobString = MobString .. " (current target)"
                    end
                    MobString = MobString .."\n"
                end
                print(MobString)
                Library:Notify("Printed targets to console")
            end
        })
        SecondTab:AddButton({
            Text = "print target objects",
            Tooltip = "prints the objects the script is trying to teleport",
            Func = function()
                if not IsDungeon then
                    warn("No objects are being teleported, not in dungeon.")
                    return
                end
                local ObjString = "AVH current objects:\n"
                for Part, Info in TeleportParts do
                    ObjString = ObjString .. string.format(
                        "%* %*Path: %*\n",
                        Part, Info and Info.Regenerates and "(regenerates) " or "", Part:GetFullName()
                    ) 
                end
                print(ObjString)
                Library:Notify("Printed objects to console")
            end
        })
        SecondTab:AddButton({
            Text = "open console",
            Tooltip = "Opens the roblox console if you can't use the chat or don't want to.",
            Func = function()
                StarterGui:SetCore("DevConsoleVisible", true)
            end
        })
        SecondTab:AddButton({
            Text = "remote spy",
            Tooltip = "Loads a script used to view remote events/remote functions.\n(if closed you might crash)\n\n<font color='#FCCE7E'>Script credits:</font> upio and deivid",
            Func = function()
                Library:Notify("Cobalt is being loaded")
                loadstring(game:HttpGet("https://gitlab.com/upio/cobalt/-/releases/permalink/latest/downloads/Cobalt.luau"))()
            end
        })
        SecondTab:AddButton({
            Text = "dex",
            Tooltip = "Loads a script used to view the games workspace.\n\n<font color='#FCCE7E'>Script credits:</font> chillz",
            Func = function()
                Library:Notify("Dex is being loaded")
                loadstring(game:HttpGet("https://github.com/AZYsGithub/DexPlusPlus/releases/latest/download/out.lua"))()
            end
        })
        SecondTab:AddButton({
            Text = "force restart dungeon",
            DoubleClick = true,
            Func = function()
                if IsDungeon then
                    ReplayDungeonLoop(ISV.MissionId, ISV.LoggedDifficulty)
                end
            end
        })
        CompatibilityButton = SecondTab:AddButton({
            Text = "check compatibility",
            Tooltip = "Creates a bunch of text labels in place of this button showing compatibility of important functions used by the script",
            Func = function()
                    SecondTab:AddDivider({Margin = -5})
                local RequireLabel = SecondTab:AddLabel("require: ?", true)
                local HookfunctionLabel = SecondTab:AddLabel("hookfunction: ?", true)
                local RestorefunctionLabel = SecondTab:AddLabel("restorefunction: ?", true)
                local UpvalueLabel = SecondTab:AddLabel("getupvalue: ?", true)
                local NewcclosureLabel = SecondTab:AddLabel("newcclosure: ?", true)
                local AutoInjectLabel = SecondTab:AddLabel("queueonteleport: ?", false)
                local RequestLabel = SecondTab:AddLabel("request: ?", true)
                local InvisTeleportLabel = SecondTab:AddLabel("invisible teleport: ?", true)
                if SV.CanRequire then
                    RequireLabel:SetText("require: <font color='#33ff33'>Yes</font>")
                else
                    RequireLabel:SetText("require: <font color='#ff3333'>No</font>")
                end

                if EF.Hook then
                    HookfunctionLabel:SetText("hookfunction: <font color='#33ff33'>Yes</font>")
                else
                    HookfunctionLabel:SetText("hookfunction: <font color='#ff3333'>No</font>")
                end

                if EF.ClearHook then
                    RestorefunctionLabel:SetText("restorefunction: <font color='#33ff33'>Yes</font>")
                else
                    RestorefunctionLabel:SetText("restorefunction: <font color='#ff3333'>No</font>")
                end

                if debug and debug.getupvalue then
                    UpvalueLabel:SetText("getupvalue: <font color='#33ff33'>Yes</font>")
                else
                    UpvalueLabel:SetText("getupvalue: <font color='#ff3333'>No</font>")
                end

                if EF.NewClosure then
                    NewcclosureLabel:SetText("newcclosure: <font color='#33ff33'>Yes</font>")
                else
                    NewcclosureLabel:SetText("newcclosure: <font color='#ff3333'>No</font>")
                end

                if EF.Queue then
                    AutoInjectLabel:SetText("queueonteleport: <font color='#33ff33'>Yes</font>")
                else
                    AutoInjectLabel:SetText("queueonteleport: <font color='#ff3333'>No</font>")
                end

                if EF.SendRequest then
                    RequestLabel:SetText("request: <font color='#33ff33'>Yes</font>")
                else
                    RequestLabel:SetText("request: <font color='#ff3333'>No</font>")
                end

                if EF.Desync and EF.RaknetFunction.is_enabled() then
                    InvisTeleportLabel:SetText("Can invisibly teleport: <font color='#33ff33'>Yes</font>", false)
                else
                    InvisTeleportLabel:SetText("invisible teleport: <font color='#ff3333'>No</font>")
                end
                CompatibilityButton:Destroy()
                CompatibilityButton = nil
            end
        })
end -- for unloaded config tab
