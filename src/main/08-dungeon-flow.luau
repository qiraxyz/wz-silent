SetGlobal("ping once unlocked")
local function PingOnceUnlocked(UnlockedClass)
    local Success, Result = pcall(function()
        local MessageContent = {
            ["username"] = "Mastery tracker",
            ["content"] = string.format(
                "Unlocked class %s on %s\n-#%s",
                UnlockedClass, PlayerName, DiscordPingType
            )
        }
        RequestMessage(SV.DiscordWebhookLink, MessageContent, false)
    end)
end

SetGlobal("ping for cap")
local function PingForCap(PingThing)
    local Success, Result = pcall(function()
        local MessageContent = {
            ["username"] = "Limit tracker",
            ["content"] = string.format(
                "%s clear limit reached on %s\n-#%s",
                PingThing, PlayerName, DiscordPingType
            )
        }
        RequestMessage(SV.DiscordWebhookLink, MessageContent, false)
    end)
end

SetGlobal("get difficulty")
local function GetDifficulty()
    return Remotes:WaitForChild("Missions_GetDifficulty", math.huge):InvokeServer()
end

SetGlobal("get lives")
local function GetLives()
    return Remotes:WaitForChild("Missions_GetCurrentLives", math.huge):InvokeServer()
end

SetGlobal("party leader check")
local function PartyLeaderCheck()
    if SV.Parties then
        local PartyLeader = Remotes:WaitForChild("Party_GetPartyData", math.huge):InvokeServer().Leader.Value
        if PlayerName == PartyLeader then
            return true
        else
            return
        end
    end
end

SetGlobal("replay dungeon loop")
local function ReplayDungeonLoop(Mission, Difficulty)
    local Success, Result = pcall(function()
        if Mission == 49 then
            Mission = 1
        end
        CleanUpScript()
        while not ScriptUnloaded do
            if ISV.Debug then
                print(string.format(
                    "Attempting to replay %* on difficulty %*",
                    Mission, Difficulty
                ))
            end
            Remotes:WaitForChild("Teleport_StartRaid", math.huge):FireServer(Mission, Difficulty)
            task.wait(10)
        end
    end)
    if not Success then
        SaveErrorToFile("REPLAY DUNGEON", Result)
    end
end

SetGlobal("rejoin last dungeon")
local function RejoinLastDungeon(DoRejoin)
    if SV.CreatingRejoinFile then
        return
    end
    local Success, Result = pcall(function()
        local RejoinFileName = "AVH/" ..PlayerName.. "_Rejoin"
        if isfile(RejoinFileName) then
            SV.CreatingRejoinFile = true
            local RejoinData = nil
            pcall(function()
                RejoinData = HttpService:JSONDecode(readfile(RejoinFileName))
            end)
            if RejoinData and RejoinData ~= "" then
                local RejoinDungeon = RejoinData.Dungeon
                local RejoinDifficulty = RejoinData.RejoinDifficulty
                local RejoinTime = RejoinData.DisconnectedTime
                delfile(RejoinFileName)
                if RejoinTime + 300 > os.time() then
                    KillSwitch = true
                    ReplayDungeonLoop(RejoinDungeon, RejoinDifficulty)
                end
            else
                delfile(RejoinFileName)
                if IsEventDungeon then
                    ReplayDungeonLoop(ISV.CurrentDungeonID, 1)
                elseif IsDungeon then
                    ReplayDungeonLoop(ISV.CurrentDungeonID, 6)
                elseif IsTower then
                    ReplayDungeonLoop(ISV.CurrentDungeonID, false)
                end
            end
        end
        if DoRejoin then
            SV.CreatingRejoinFile = true
            local Difficulty = ISV.LoggedDifficulty
            if IsTower then
                Difficulty = nil
            end
            DungeonData = {
                Dungeon = ISV.MissionId,
                RejoinDifficulty = Difficulty,
                DisconnectedTime = os.time()
            }
            writefile(RejoinFileName, HttpService:JSONEncode(DungeonData))
            TeleportService:Teleport(tonumber("4310463616"), LocalPlayer)
            task.wait(5)
            TeleportService:Teleport(tonumber(StringPlaceID), LocalPlayer)
        end
    end)
    if not Success then
        SaveErrorToFile("REJOIN LAST DUNGEON", Result)
    end
end

SetGlobal("wait for game crash")
do
    CoreGui:WaitForChild("RobloxPromptGui", math.huge):WaitForChild("promptOverlay", math.huge).ChildAdded:Once(function()
        RejoinLastDungeon(true)
    end)
end

SetGlobal("restart dungeon")
local function RestartDungeon(RestartBypass)
    if not (SV.ReplayMission or SV.DoingGuildDungeon or RestartBypass) then 
        return
    end
    if SV.TowerChestDelay then
        task.wait(6)
    end
    local Difficulty = GetDifficulty()
    if not PartyLeaderCheck() then
        Remotes:WaitForChild("Missions_LeaveChoice", math.huge):FireServer(true)
        Remotes:WaitForChild("Missions_NotifyReadyToLeave", math.huge):FireServer()
        return
    end
    Library:Notify("Teleporting...", SV.RestartDungeonDelay)
    KillSwitch = true
    task.wait(SV.RestartDungeonDelay)
    if IsTower then
        Difficulty = nil
    end
    if GetLives() == 0 then
        ReplayDungeonLoop(ISV.MissionId, Difficulty)
    end
    if SV.DoingGuildDungeon and not SV.IsNightmareDungeon then
        if not (ISV.MissionId == 42 and Difficulty == 5) then
            if Difficulty == 1 and not IsTower then
                Library:Notify("Moving to challenge mode", 1)
                ReplayDungeonLoop(ISV.MissionId, 5)
            else
                local NextDungeon
                for DungeonIndex, Dungeon in SV.DungeonListTable do
                    if Dungeon.DungeonID == ISV.MissionId then
                        NextDungeon = DungeonIndex - 1
                        break
                    end
                end
                local NextDungeonReference = SV.DungeonListTable[NextDungeon]
                Library:Notify("Moving to " ..NextDungeonReference.DungeonName, 1)
                if NextDungeonReference.Level > 0 then
                    ReplayDungeonLoop(NextDungeonReference.DungeonID, 1)
                else
                    ReplayDungeonLoop(NextDungeonReference.DungeonID, nil)
                end
            end
        else
            local RestartChoice = Options.DoAllDropdown.Value
            if RestartChoice == "Stop" then
                Library:Notify("Finished doing all dungeons", 9999999999999999)
                return
            elseif RestartChoice == "Loop" then
                ReplayDungeonLoop(38, nil)
            elseif RestartChoice == "Loop w/o inf" then
                ReplayDungeonLoop(21, nil)
            elseif RestartChoice == "Loop w/o towers" then
                ReplayDungeonLoop(1, 1)
            elseif RestartChoice == "Play nightmare dungeons" then
                ReplayDungeonLoop(1005, 6)
            end
        end
    end
    if SV.IsNightmareDungeon and SV.PrioNmDCount and ISV.PlayerLevel == 175 then
        local GetCurrentDailyDungeon = Remotes:WaitForChild("Missions_GetCurrentDailyDungeon", math.huge):InvokeServer()
        local SelectedDungeon = ISV.MissionId
        local SelectedDungeonSpecialPerk
        local SelectedDungeonLength = 9999
        for Index, Data in GetCurrentDailyDungeon do
            local InternalID = Data.InternalID
            for DungeonIndex in Options.PrioNmDropdown.Value do
                local DungeonData = SV.PrioritizedNightmareDungeons[DungeonIndex]
                if InternalID == DungeonData.ID then
                    if DungeonData.SpecialPerk then
                        if not SelectedDungeonSpecialPerk then
                            SelectedDungeonSpecialPerk = true
                            SelectedDungeon = Data.ID
                            SelectedDungeonLength = DungeonData.Length
                        elseif DungeonData.Length < SelectedDungeonLength then
                            SelectedDungeon = Data.ID
                            SelectedDungeonLength = DungeonData.Length
                        end
                    elseif not SelectedDungeonSpecialPerk and DungeonData.Length < SelectedDungeonLength then
                        SelectedDungeon = Data.ID
                        SelectedDungeonLength = DungeonData.Length
                    end
                end
            end
        end
        ReplayDungeonLoop(SelectedDungeon, Difficulty)
    end
    if SV.AutoLeveling and not IsEventDungeon then
        local CheckPartySize = Players:GetChildren()
        local LowestLevel = math.huge
        if #CheckPartySize > 1 then
            for Index, Player in CheckPartySize do
                local MemberLevel = Player:GetAttribute("Level")
                if MemberLevel and MemberLevel < LowestLevel then
                    LowestLevel = MemberLevel
                end
            end
        else
            LowestLevel = LocalPlayer:GetAttribute("Level")
        end
        for Index, AutoLevelingDungeon in SV.DungeonListTable do
            if LowestLevel >= AutoLevelingDungeon.Level then
                if AutoLevelingDungeon.DungeonID == ISV.MissionId then
                    Library:Notify("Replaying: " ..AutoLevelingDungeon.DungeonName, 2)
                else
                    Library:Notify("Moving to: " ..AutoLevelingDungeon.DungeonName, 2)
                end
                ReplayDungeonLoop(AutoLevelingDungeon.DungeonID, 5)
            end
        end
    end
    if SV.RandomNightmareDungeon and SV.IsNightmareDungeon then
        ISV.MissionId = SV.RandomNightmareDungeon
    end
    ReplayDungeonLoop(ISV.MissionId, Difficulty)
end

SetGlobal("collect chests")
local function CollectChests()
    local ExtraChestCheck = true
    local ChestDrops = {}
    local rItems = false
    local Success, Result = pcall(function()
        if SV.CanRequire then
            rItems = require(Items)
        end
        local Success1, Result1 = pcall(function()
            ExtraChestCheck = MarketplaceService:UserOwnsGamePassAsync(PlayerID, 8136250)
        end)
        if not Success1 then
            warn("unable to check if user owns extra chest gamepass")
        end
        local MissionPrize = Remotes:WaitForChild("Missions_GetMissionPrize", math.huge)
        for ChestIndex = 1, 4 do
            if ChestIndex == 4 and not ExtraChestCheck then
                break
            end

            local ChestPrize
            if ChestIndex == 1 then
                ChestPrize = MissionPrize:InvokeServer(true)
            else
                ChestPrize = MissionPrize:InvokeServer()
            end

            if ChestPrize then
                if rItems then
                    ChestPrize = rItems[tostring(ChestPrize)].DisplayKey
                end
                if Library then
                    Library:Notify("Chest reward: " ..tostring(ChestPrize), 1)
                end
                table.insert(ChestDrops, ChestPrize)
            end
        end
        task.wait(.5)
    end)
    if not Success then
        SaveErrorToFile("COLLECT DUNGEON CHESTS", Result)
    end
    return ChestDrops
end

SetGlobal("collect tower chests")
local function CollectTowerChests()
    CheckForCharacter()
    if IsTower then
        local Success, Result = pcall(function()
            local OpenChest = Remotes:WaitForChild("Chests_OpenChest", math.huge)
            if SV.CanRequire and debug and getupvalue then
                local ChestScript = debug.getupvalue(require(Chests).Start, 12)
                for ChestKey, ChestPath in ChestScript do
                    OpenChest:FireServer(ChestKey)
                end
            else
                local ChestNames = {
                    "RaidChestBlue", "RaidChestGold", "RaidChestSilver", "HeavenlyRaidChest"
                }
                for Index, ChestName in ChestNames do
                    local Chest = Workspace:FindFirstChild(ChestName)
                    if Chest and Chest.Parent then
                        task.spawn(function()
                            while Chest.Parent do
                                Chest:PivotTo(CFrame.new(PlayerRoot.Position))
                                task.wait()
                            end
                        end)
                    end
                end
            end
        end)
        if not Success then
            SaveErrorToFile("COLLECT TOWER CHEST", Result)
        end
    end
end

SetGlobal("claim all quests")
local function ClaimAllQuests()
    local Success, Result = pcall(function()
        local ProfileQuests = PlayerProfile:WaitForChild("Quests", math.huge)
        local Active = ProfileQuests:WaitForChild("Active", math.huge)
        if SV.ClaimGuildQuests then
            local GetDailyGuildQuests = require(Quests):GetDailyGuildQuests()
            for Difficulty, Data in GetDailyGuildQuests do
                local QuestID = Data.ID
                if not Remotes:WaitForChild("Quests_GuildDailyIsClaimed", math.huge):InvokeServer(QuestID) then
                    if Active:FindFirstChild(QuestID) then
                        for i = 1, 2 do
                            Remotes:WaitForChild("Quests_ClaimDailyGuildQuest", math.huge):FireServer(QuestID)
                        end
                        task.wait(1.5)
                    end
                end
            end
        end
        local ClaimQuest = Remotes:WaitForChild("Quests_ClaimQuest", math.huge)
        if ClaimQuest then
            for _, ActiveQuest in Active:GetChildren() do
                ClaimQuest:FireServer(tonumber(ActiveQuest.Name))
            end
        end
    end)
    if not Success then
        local ExtraMessage
        if Result:find("IsSeasonActive") then
            ExtraMessage = "\"IsSeasonActive\" is a in-game error not caused by the script"
        end
        SaveErrorToFile("CLAIM QUESTS", Result, ExtraMessage)
    end
end

SetGlobal("getting current dungeon")
local function GetDungeonImage()
    local Success, Result = pcall(function()
        if not SV.CanRequire then
            ISV.DungeonImage = ""
            return
        end
        local ImageURL = ""
        local GetCurrentMissionData = require(Missions):GetCurrentMissionData() 
        local ImageID = GetCurrentMissionData.DungeonID or GetCurrentMissionData.ImageID or "3815150377"
        ImageID = tostring(ImageID):match("%d+")
        if ISV.MissionId == 43 then
            ImageID = tonumber("15046578670")
        end
        local ImageFile = "AVH/DungeonImages"
        if not isfile(ImageFile) then
            local ReturnedImage = game:HttpGet(("https://thumbnails.roblox.com/v1/assets?assetIds="..ImageID.."&size=420x420&format=Png"))
            ReturnedImage = HttpService:JSONDecode(ReturnedImage).data[1]
            writefile(ImageFile, HttpService:JSONEncode({Images = { [tostring(ImageID)] = {ReturnedImage.imageUrl, os.time()+604800}}}))
            ImageURL= ReturnedImage.imageUrl
        else
            local ReadImageFile = HttpService:JSONDecode(readfile(ImageFile)).Images
            local ImageCached = ReadImageFile[ImageID]
            if not ImageCached or ImageCached[2] <= os.time() or string.find(tostring(ImageCached[1]), "token") then
                local RemakeTable = {}
                for i, o in ReadImageFile do
                    RemakeTable[i] = {table.unpack(o)}
                end
                local ReturnedImage = game:HttpGet(("https://thumbnails.roblox.com/v1/assets?assetIds="..ImageID.."&size=420x420&format=Png"))
                ReturnedImage = HttpService:JSONDecode(ReturnedImage).data[1]
                RemakeTable[tostring(ImageID)] = { ReturnedImage.imageUrl, os.time()+604800}
                writefile(ImageFile, HttpService:JSONEncode({Images = RemakeTable}))
                ImageURL= ReturnedImage.imageUrl
            else
                ImageURL = ImageCached[1]
            end
        end
        if string.find(tostring(ImageURL), "token") then
            ImageURL = ""
        end
        ISV.DungeonImage = ImageURL
    end)
    if not Success then
         ISV.DungeonImage = ""
    end
end

SetGlobal("connect mission finished")
local function ConnectMissionFinished()
    if IsDungeon then
        local MissionFinished = Remotes:WaitForChild("Missions_MissionFinished", math.huge)
        ConnectionTable["MissionFinished"] = MissionFinished.OnClientEvent:Once(function(EndTime, PlayersInDungeon, Lost)
            SV.DungeonCompletionTime = SecondsToString(EndTime)
            if SV.ShowTime then
                Library:Notify("Completed in " ..SV.DungeonCompletionTime)
            end
            if ISV.Debug then
                print("AutoLeveling check")
            end
            if SV.AutoLeveling then
                ClaimAllQuests()
            end
            if ISV.Debug then
                print("Collect chest check")
            end
            local ChestDrops = {"none"}
            if SV.CollectDungeonChest then
                ChestDrops = CollectChests()
            end
            if SV.DungeonPing then
                local EmbedColor = 65280
                local CompletionStatus = "completed"
                local DungeonName = "unknown"
                local PlayersInDungeon = Players:GetChildren()
                if Lost then
                    EmbedColor = 16711680
                    CompletionStatus = "failed"
                end
                if SV.CanRequire then
                    DungeonName = require(Missions):GetCurrentMissionData().NameTag
                else
                    DungeoName = DungeonName.. "(missing require())"
                end
                if Toggles.ShowPlayersToggle.Value then
                    local PlayerTable = {}
                    for Index, Player in PlayersInDungeon do
                        table.insert(PlayerTable, Player.Name)
                    end
                    PlayersInDungeon = table.concat(PlayerTable, "`, `")
                else
                    PlayersInDungeon = #PlayersInDungeon
                end
                if not ISV.DungeonImage then
                    GetDungeonImage()
                end
                local MessageContent = {
                    ["username"] = "Dungeon logger",
                    ["embeds"] = {
                        {
                            ["description"] = string.format(
                                "**Dungeon** `%s`\n**Time:** `%s`\n**Party size:** `%*`\n**Chest drops:** `%*`",
                                DungeonName, SV.DungeonCompletionTime, PlayersInDungeon, table.concat(ChestDrops, "`, `")
                            ),
                            ["type"] = "rich",
                            ["color"] = EmbedColor,
                            ["thumbnail"] = { url = ISV.DungeonImage },
                        }
                    }
                }
                RequestMessage(SV.DiscordWebhookLink, MessageContent, false)
            end
            repeat
                task.wait(1)
                if ISV.Debug then
                    print(string.format(
                        "Sell check: %d, Equip check: %d",
                        SellItemCheck, EquipInProgress
                    ))
                end
            until SellItemCheck == 0 and EquipInProgress == 0
            RestartDungeon()
        end)
    end
end

SetGlobal("connect tower finished")
local function ConnectTowerFinished()
    local TowerFinished 
    if ISV.MissionId == 39 then
        TowerFinished = ReplicatedStorage:WaitForChild("MissionScripts", math.huge):WaitForChild("39", math.huge):WaitForChild("TowerFinished", math.huge)
    elseif ISV.MissionId == 56 then
        TowerFinished = ReplicatedStorage:WaitForChild("MissionScripts", math.huge):WaitForChild("56", math.huge):WaitForChild("TowerFinished", math.huge)
    else
        TowerFinished = Remotes:WaitForChild("Towers_TowerFinished", math.huge)
    end
    ConnectionTable["TowerFinished"] = TowerFinished.OnClientEvent:Once(function(Countdown, EndTime)
        SV.DungeonCompletionTime = SecondsToString(EndTime)
        if SV.ShowTime then
            Library:Notify("Completed in " ..SV.DungeonCompletionTime)
        end
        if SV.DungeonPing then
            local EmbedColor = 65280
            local CompletionStatus = "completed"
            local DungeonName = "unknown"
            local PlayersInDungeon = Players:GetChildren()
            if Lost then
                EmbedColor = 16711680
                CompletionStatus = "failed"
            end
            if SV.CanRequire then
                DungeonName = require(Missions):GetCurrentMissionData().NameTag
            else
                DungeoName = DungeonName.. "(missing require())"
            end
            if Toggles.ShowPlayersToggle.Value then
                local PlayerTable = {}
                for Index, Player in PlayersInDungeon do
                    table.insert(PlayerTable, Player.Name)
                end
                PlayersInDungeon = table.concat(PlayerTable, "`, `")
            else
                PlayersInDungeon = #PlayersInDungeon
            end
            if not ISV.DungeonImage then
                GetDungeonImage()
            end
            local MessageContent = {
                ["username"] = "Dungeon logger",
                ["embeds"] = {
                    {
                        ["description"] = string.format(
                            "**Dungeon** `%s`\n**Time:** `%s`\n**Party size:** `%*`",
                            DungeonName, SV.DungeonCompletionTime, PlayersInDungeon
                        ),
                        ["type"] = "rich",
                        ["color"] = EmbedColor,
                        ["thumbnail"] = { url = ISV.DungeonImage },
                    }
                }
            }
            RequestMessage(SV.DiscordWebhookLink, MessageContent, false)
        end
        RestartDungeon()
    end)
end

