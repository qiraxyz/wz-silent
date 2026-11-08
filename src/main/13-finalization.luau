SetGlobal("clean up script")
function CleanUpScript()
    for Index in Toggles do
        local StringIndex = tostring(Index)
        if not string.find(StringIndex, "AutoScriptToggle") then
            Toggles[tostring(Index)]:SetValue(false) -- safely turn off all toggles
        end
    end
    for Index in Options do
        local StringIndex = tostring(Index)
        if string.find(StringIndex, "Dropdown") and not string.find(StringIndex, "UnloadTabDropdown") then
            Options[StringIndex]:SetValue({}) -- safely erase all dropdowns to turn attached functions off
        end
    end
    ISV.TeleportingToAnotherServer = true
    if not IsMainMenu and SV.CanRequire and EF.Hook and EF.CheckHook and EF.ClearHook and EF.NewClosure then
        local rPlayerRemover = require(SMobs:WaitForChild("PlayerRemover", math.huge))
        CreateHookOnFunction(rPlayerRemover.AddMobToSearch, false)
        for Index, Mob in Mobs:GetChildren() do
            rPlayerRemover:AddMobToSearch(Mob)
        end
        if SV.IsRanged then
            for Mob, MobData in ISV.MobTable do
                local MobCollider = Mob:WaitForChild("Collider", 5)
                if MobCollider then
                    MobCollider.Size = MobCollider.Size*2
                end
            end
        end
        rPlayerRemover = nil
        local rDrops = require(Drops)
        CreateHookOnFunction(rDrops.DropStarterpassExp, false)
        CreateHookOnFunction(rDrops.DropBattlepassExp, false)
        CreateHookOnFunction(rDrops.DropHealthOrb, false)
        CreateHookOnFunction(rDrops.SpawnCoinsLocal, false)
        rDrops = nil
        local rModelProvider = require(ModelProvider)
        CreateHookOnFunction(rModelProvider.GetModel, false)
        rModelProvider = nil
        local rEffects = require(Effects)
        CreateHookOnFunction(rEffects.RenderDamageNumber, false)
        CreateHookOnFunction(rEffects.MakeProjectile, false)
        CreateHookOnFunction(rEffects.DoEffect, false)
        CreateHookOnFunction(rEffects.PlayAt, false)
        CreateHookOnFunction(rEffects.EmitAt, false)
        rEffects = nil
        local rGui = require(Client.Gui)
        CreateHookOnFunction(rGui:Get("LootReceived")._DisplayItem, false)
        rGui = nil
        local rActions = require(Client.Actions)
        rActions:SetSkillDisabled("Primary", false)
        rActions:SetSkillDisabled("Skill1", false)
        rActions:SetSkillDisabled("Skill2", false)
        rActions:SetSkillDisabled("Skill3", false)
        rActions:SetSkillDisabled("Ultimate", false)
        CreateHookOnFunction(rActions.IsBusy, false)
        CreateHookOnFunction(rActions.Knockdown, false)
        rActions = nil
    end
    if DC then
        if EF.Queue then
            local FileName = "AVH/AutoExecute"
            if isfile(FileName) then
                delfile(FileName)
                EF.ClearQueue()
            end
        end
        if IsDungeon then
            if SV.PlayerCamera and SV.PlayerCamera.Parent and PlayerRoot == SV.PlayerCamera.Parent then
                Workspace.CurrentCamera.CameraSubject = SV.PlayerCamera
            else
                Workspace.CurrentCamera.CameraSubject = PlayerRoot:WaitForChild("Part", math.huge)
            end
        end
        if SV.WalkspeedManager then
            if ISV.IsMobile then
                SV.WalkspeedManager:SetBaseSpeed(28)
            else
                SV.WalkspeedManager:SetBaseSpeed(20)
            end
        end
        if ISV.RenderingScreen then
            ISV.RenderingScreen:Destroy()
            ISV.RenderingScreen = nil
            RunService:Set3dRenderingEnabled(true)
        end
        for Key in ISV do
            ISV[Key] = nil
        end
        for Key in EF do
            EF[Key] = nil
        end
        ISV = nil
        if PlayerRoot then
            PlayerRoot.CanCollide = true
        end
        for Part, PartData in TeleportParts do
            if Part and Part.Parent then
                Part.Size = PartData.OriginalSize
                Part.CanCollide = PartData.OriginalCollision
                Part.Position = PartData.OriginalLocation
            end
        end
        ScriptUnloaded, Remotes, SetGlobal,
        RequestMessage = nil
    end
    for Key in SV do
        SV[Key] = nil
    end
    for Index, Connection in ConnectionTable do
        Connection:Disconnect()
        ConnectionTable[Index] = nil
    end
    _G.Is_Script_Running = nil
    Library:Unload()
    SaveErrorToFile = function()
        return
    end
    if PlayerStandPart then
        PlayerStandPart:Destroy()
    end
    Library, SaveManager, MakeGuiElement, MakeErrorGui, ReturnService,
    GetShared, ReturnChild, WaitForAttribute, Workspace, Players,
    CoreGui, StarterGui, ReplicatedStorage, HttpService, VirtualUser,
    RunService, MarketplaceService, TeleportService, Shared, Battlepass,
    Charms, Chests, Drops, Effects, Health,
    Inventory, Items, Missions, SMobs, ModelProvider,
    Party, Pets, Quests, Shop, Skills,
    Teleport, Camera, Mobs, MissionObjects, LocalPlayer,
    PlayerName, PlayerID, PlayerGui, PlayerPing, PlayerProfile,
    ProfileInventory, PlayerCharacter, PlayerCollider, PlayerRoot, AddedDelay,
    Xdistance, Ydistance, TempStop, HoldForRealTime, RestartAtFloor,
    CurrentMob, IsMobCamera, KeepTier, SellItemCheck, OffsetMax,
    EquipInProgress, MobRotationSpeed, DelayPetAttacks, IsAliveMobs, DiscordPingType,
    TeleportMob, StuckDelay, DelayAttacks, IsBoss, EventOverride,
    CanTarget, PingMultiplie, StringPlaceID, IsWorld, IsMainMenu,
    IsDungeon, IsTower, SaveScriptToFiles, AvoidMobs, TeleportParts,
    FormatNumber, FormatDecimal, GetPercentage, SecondsToString, IsMissionOver,
    CheckForAvoidMobs, CheckPlayerPing, MobScanner, PingOnceUnlocked, PingForCap,
    GetDifficulty, GetLives, PartyLeaderCheck, ReplayDungeonLoop, RejoinLastDungeon,
    RestartDungeon, CollectChests, ClaimAllQuests, GetDungeonImage, ConnectMissionFinished,
    ConnectTowerFinished, GetRarity, EquipNewItemAdded, StatTotals, CollectTowerChests,
    CollectCoins, GetGuild, IsTowerEgg, SellItem, BuyFromLocalShop,
    BuyFromEggShop, OpenMenu, UpgradeToMax, ExpandPartSize, FindPart,
    ToggleMenu, DodgeCurrentAttack, TeleportToOrb, BuildAttackData, GetPlayerPet,
    GetPlayerClass, BuildShopValues, DisconnectVariable, TeleportStandPart, GetPlayerSize,
    PlayerStandPart, StandPartHeight, CreateHookOnFunction, Class, ClassSkills,
    PetSkills, ItemSellCheck, RecycleFromInventory = nil
    _G.ScriptRunning = nil
end

SetGlobal("obsidian save manager")
SaveManager = SaveScriptToFiles("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/addons/SaveManager.lua", "S", 1)

print("Script took", FormatDecimal(os.clock() - ScriptLoadingStart), "seconds to fully load from execution time")
ScriptLoadingStart = nil

SetGlobal("loading configs")
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ "MenuKeybind" })
SaveManager:SetFolder("AVH/saved_configs")
SaveManager:BuildConfigSection(ConfigTab)
SaveManager:LoadAutoloadConfig()

do
    SetGlobal("checking platform")
    local GetPlatform = game:GetService("UserInputService"):GetPlatform()
    if GetPlatform ~= Enum.Platform.Android and GetPlatform ~= Enum.Platform.IOS then
        Library:Notify("You can press 0 (zero key) to open/close the menu", 10)
    else
        ISV.IsMobile = true
    end
end

SetGlobal("checking for old obsidian")
if not ISV.IsMobile and EF.HideGui and not SV.BadExecutor then
    local MainUI = EF.HideGui():WaitForChild("Obsidian", math.huge):WaitForChild("Main", math.huge)
    ConnectionTable["obsidianguihandler"] = UserInputService.InputBegan:Connect(function(Key)
        if Key.KeyCode == Enum.KeyCode.Zero then
            if MainUI.Visible then
                MainUI.Visible = false
            else
                MainUI.Visible = true
            end
        end
    end)
end

SetGlobal("toggle menu")
if Toggles.HideGuiToggle.Value then
    Library:Toggle()
end

SetGlobal("leaderboard info set up")
if IsWorld or IsDungeon then
    task.spawn(function()
        local Success, Result = pcall(function()
            local GetScore = Remotes:WaitForChild("LeaderboardHookup_GetScore", math.huge)
            if not SV.DungeonsTab then
                if GetLeaderboardScore("C_NP1", SV.TotalNightmareLabel, SV.DailyNightmareLabel, SV.StopAfterTotalNightmare, SV.StopAfterDailyNightmare) then
                    Library:Notify("Nightmare portal clear limit reached.", 999999999)
                    local TempStop = true
                    local CanTarget = false
                    if SV.NightmarePing then
                        PingForCap("Nightmare portal")
                    end
                end
            end -- for unloaded dungeons tan
            if not SV.GuildTab then
                local TotalPointData = GetScore:InvokeServer("G_POINTS22", 1)
                local DailyPointData = Remotes:WaitForChild("Profile_GetOwnCollectionValue", math.huge):InvokeServer("GuildPointsEarnedToday")
                local GuildPointTotal = TotalPointData[1]
                local GuildPointTotalLimit = tonumber(SV.StopAfterTotalPoints)
                local GuildPointDaily = DailyPointData
                local GuildPointDailyLimit = tonumber(SV.StopAfterDailyPoints)
                SV.TotalGuildPointLabel:SetText("Total Guild Points: " ..FormatNumber(GuildPointTotal))
                SV.DailyGuildPointLabel:SetText("Daily Guild Points: " ..FormatNumber(GuildPointDaily))
                if (GuildPointTotalLimit and (GuildPointTotal >= GuildPointTotalLimit)) or (GuildPointDailyLimit and (GuildPointDaily >= GuildPointDailyLimit)) then
                    Library:Notify("Guild point limit reached.", 999999999)
                    CanTarget = false
                    TempStop = true
                    if SV.GuildPing then
                        PingForCap("Guild Point")
                    end
                end
            end -- for unloaded guild tab
        end)
        if not Success then
            print(Result)
        end
    end)
end

if GetLives() == 0 then
    RestartDungeon()
end

SetGlobal("end")
