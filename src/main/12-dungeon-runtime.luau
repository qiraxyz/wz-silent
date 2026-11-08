SetGlobal("discord ping type")
if IsDungeon then
    Toggles.ClassPingToggle:OnChanged(function(ChangedValue)
        if ChangedValue then
            local Success, Result = pcall(function()
                local MasteryClassTable = {
                    ["IcefireMage"] = { MasteryRequirement = 400, MasteryDisplayName = "Stormcaller" },
                    ["MageOfLight"] = { MasteryRequirement = 350, MasteryDisplayName = "Mage of Shadows" },
                    ["Archer"] = { MasteryRequirement = 200, MasteryDisplayName = "Hunter" },
                    ["Dragoon"] = { MasteryRequirement = 10000, MasteryDisplayName = "Leviathan" },
                    ["Guardian"] = { MasteryRequirement = 7500, MasteryDisplayName = "Starbreaker" },
                    ["Demon"] = { MasteryRequirement = 150, MasteryDisplayName = "Necromancer" }
                }
                local Masteries = PlayerProfile:FindFirstChild("Masteries")
                if Masteries then
                    local CurrentClass = Masteries:FindFirstChild(SV.PlayerClass)
                    local MasteryClass = MasteryClassTable[SV.PlayerClass]
                    if (CurrentClass and MasteryClass and CurrentClass.Value >= MasteryClass.MasteryRequirement) then
                        PingOnceUnlocked(MasteryClass.MasteryDisplayName)
                        TempStop = true
                        SV.Killaura = nil
                    end
                end
            end)
            if not Success then
                SaveErrorToFile("MASTERY CLASS UNLOCK", Result)
            end
        end
    end)
end
end -- for unloaded discord tab

if not SV.ConfigurationTab then -- for unloaded config tab
Toggles.AutoScriptToggle:OnChanged(function(ChangedValue) -- inject script
    local FileName = "AVH/AutoExecute"
    if ChangedValue then
        if not isfile(FileName) then
            writefile(FileName, "")
        end
        if not SV.AlreadyQueued then
            if EF.Queue then
                EF.Queue([[loadstring(game:HttpGet("https://raw.githubusercontent.com/arveliohub/World-Zero/main/autofarm"))()]])
            end
        end
    else
        EF.ClearQueue()
    end
end)
end -- for unloaded config tab

SetGlobal("getting mission id")
if IsDungeon then
    MissionObjects = Workspace:WaitForChild("MissionObjects", math.huge)
    ISV.MissionId = WaitForAttribute(Workspace, "MissionId")
end 

SetGlobal("nightmare dungeon check")
do
    if IsDungeon and (ISV.MissionId > 1004 and ISV.MissionId < 1008 ) then
        SV.IsNightmareDungeon = true
    end
end

SetGlobal("get attack data")
if IsDungeon and not KillSwitch then
    local Success, Result = pcall(function()
        ClassSkills = SaveScriptToFiles("https://raw.githubusercontent.com/arveliohub/oldobsidianlibrary/main/c", "C", 5.4)
        PetSkills = SaveScriptToFiles("https://raw.githubusercontent.com/arveliohub/oldobsidianlibrary/main/p", "P", 4.5)
        if ClassSkills and PetSkills then
            Class = GetPlayerClass()
            if Class ~= nil then
                local ClassRange = Class.Distance
                if ClassRange == "Ranged" then
                    Xdistance = 20
                    Ydistance = 50
                elseif ClassRange == "Melee" then
                    Xdistance = 13
                    Ydistance = 8
                end
            end
        else
            warn(string.format(
                "AVH: Unable to get skill data. Check variables below\nClass data: %*\nPet data: %*",
                ClassSkills and "Yes" or "No", PetSkills and "Yes" or "No"
            ))
        end
    end)
    if not Success then
        SaveErrorToFile("ATTACK DATA", Result, SV.PlayerClass)
    end
end

SetGlobal("require() check")
if not IsMainMenu then
    local Success, Result = pcall(function()
        require(LocalPlayer:WaitForChild("PlayerScripts", math.huge):WaitForChild("PlayerModule", math.huge))
    end)
    if not Success then
        SV.CanRequire = nil
        print("AVH: executor doesn't support require(). Applying fixes.")
    else
        SV.CanRequire = true
    end
end

SetGlobal("removing purchase prompt")
task.spawn(function()
    pcall(function()
        if IsDungeon and CoreGui and CoreGui:FindFirstChild("PurchasePromptApp") then
            CoreGui:FindFirstChild("PurchasePromptApp"):Destroy()
        end
    end)
end)

SetGlobal("dungeon specific checks")
if IsDungeon then
    task.spawn(function()
        CheckForCharacter()
        task.spawn(function()
            local Success, Result = pcall(function()
                local SaveRemote = {
                    ["Mob_EVENTBOSSCupidZeus_ButtonSmash"] = true,
                    ["Mob_EVENTBOSSEasterBunny_ChallengeFloorPattern"] = true,
                    ["Mob_EVENTBOSSEasterBunny_RequestGiantEggChallengeFloorIntro"] = true,
                    ["Mob_EVENTBOSSEasterBunny_DoGiantEgg"] = true,
                    ["Mob_EVENTBOSSUndeadVane_ResurrectShake"] = true,
                    ["Mob_FallenKingMinion_OnCureFountain"] = true
                }
                for Index, Descednant in Remotes:GetChildren() do
                    if Descednant:IsA("RemoteEvent") and string.find(Descednant.Name, "Mob_") then
                        if SaveRemote[Descednant.Name] then
                            continue
                        end
                        local CloneRemote = Descednant:Clone()
                        CloneRemote.Parent = Descednant.Parent
                        Descednant:Destroy()
                        Descednant = nil
                    end
                end
            end)
            if not Success then
                SaveErrorToFile("CLIENT SIDE DAMAGE", Result)
            end
        end)
        task.spawn(function()
            if ISV.MissionId == 49 then
                local Success, Result = pcall(function()
                    if SV.CanRequire and debug and getupvalue then
                        local ChestScript = debug.getupvalue(require(Chests).Start, 12)
                        local OpenChest = Remotes:WaitForChild("Chests_OpenChest", math.huge)
                        repeat
                            for ChestKey, Useless in ChestScript do
                                OpenChest:FireServer(ChestKey)
                            end
                            task.wait(.1)
                        until KillSwitch
                    else
                        local ChestNames = {
                            "RaidChestBlue", "RaidChestGold", "RaidChestSilver"
                        }
                        repeat
                            for Index, ChestName in ChestNames do
                                local Chest = Workspace:FindFirstChild(ChestName)
                                if Chest and Chest.Parent then
                                    Chest:PivotTo(CFrame.new(PlayerRoot.Position))
                                end
                                task.wait()
                            end
                            task.wait(.1)
                        until KillSwitch
                    end
                end)
                if not Success then
                    SaveErrorToFile("STARTER DUNGEON CHESTS", Result)
                end
            end
        end)
        task.spawn(function()
            if ISV.MissionId == 54 then
                local IntroDone = Remotes:WaitForChild("Tutorial_IntroDone", math.huge)
                repeat
                    IntroDone:FireServer()
                    task.wait()
                until KillSwitch
            end
            if ISV.MissionId == 53 then
                task.spawn(function()
                    local ObbyEnd = MissionObjects:WaitForChild("Room2", math.huge):WaitForChild("ObbyEnd", math.huge):WaitForChild("VFX", math.huge).Position
                    local Teleporting
                    local ObjectiveMessage = ReplicatedStorage:WaitForChild("ObjectiveMessage", math.huge)
                    local MaxJudgementThreshold = 40
                    if not SV.IsRanged then
                        MaxJudgementThreshold = 60
                    end
                    ConnectionTable["ConnectObjectiveMessage"] = ObjectiveMessage.Changed:Connect(function(NewString)
                        if Teleporting then
                            return
                        end
                        if not string.find(NewString, "together") then
                            return
                        end
                        Teleporting = true
                        task.wait(0.5)
                        local Sword = MissionObjects:WaitForChild("Room1", math.huge):WaitForChild("Sword", math.huge):WaitForChild("Blade", math.huge).Position
                        if Sword then
                            local TeleportTimer = time() + 1
                            repeat
                                PlayerRoot.CFrame = CFrame.new(Sword)
                                task.wait()
                            until time() > TeleportTimer or not SV.Autofarm
                        end
                        local TweenPlaying
                        repeat
                            local TetherPartner = LocalPlayer:GetAttribute("TetherPartner")
                            local Judgement = PlayerCharacter:GetAttribute("Judgment")
                            if Judgement and tonumber(Judgement) >= MaxJudgementThreshold and TetherPartner then
                                local Partner = Workspace:WaitForChild("Characters", math.huge):FindFirstChild(TetherPartner)
                                if Partner then
                                    local PartnerHealth = Partner:WaitForChild("HealthProperties", math.huge):WaitForChild("Health", math.huge)
                                    if PartnerHealth and PartnerHealth.Value > 0 then
                                        local PartnerCollider = Partner:WaitForChild("Collider", math.huge)
                                        TempStop = true
                                        if TweenPlaying then
                                            TweenPlaying:Cancel()
                                        end
                                        repeat
                                            if SV.Autofarm then
                                                PlayerRoot.CFrame = CFrame.new(PartnerCollider.Position + Vector3.new(0, 2, 0))
                                                TeleportStandPart()
                                            end
                                            task.wait()
                                        until (KillSwitch or not string.find(tostring(ObjectiveMessage.Value), "together") or not Partner.Parent)
                                        TempStop = false
                                    end
                                end
                            else
                                if SV.Autofarm then
                                    local EndPos = { CFrame = CFrame.new(ObbyEnd.X, ObbyEnd.Y+6, ObbyEnd.Z)}
                                    local Distance = (PlayerRoot.Position - ObbyEnd).Magnitude / 100
                                    local tweenInfo = TweenInfo.new(Distance, Enum.EasingStyle.Linear)
                                    local tween = TweenService:Create(PlayerRoot, tweenInfo, EndPos)
                                    PlayerRoot.Velocity = Vector3.new()
                                    TeleportStandPart()
                                    TweenPlaying = tween:Play()
                                end
                            end
                            task.wait()
                        until (KillSwitch or not string.find(tostring(ObjectiveMessage.Value), "together"))
                        DisconnectVariable("ConnectObjectiveMessage")
                    end)
                end)
            
                task.spawn(function()
                    local HeavenGuardianGold = Mobs:WaitForChild("HeavenGuardianGold", math.huge)
                    local GoldHealthProperties = HeavenGuardianGold:WaitForChild("HealthProperties", math.huge)
                    local GoldMaxHealth = GoldHealthProperties:WaitForChild("MaxHealth", math.huge).Value
                    local GoldPercentage = 100
                
                    local HeavenGuardianBlue = Mobs:WaitForChild("HeavenGuardianBlue", math.huge)
                    local BlueHealthProperties = HeavenGuardianBlue:WaitForChild("HealthProperties", math.huge)
                    local BlueMaxHealth = BlueHealthProperties:WaitForChild("MaxHealth", math.huge).Value
                    local BluePercentage = 100
                
                    ConnectionTable["GoldGuardian"] = GoldHealthProperties:WaitForChild("Health", math.huge).Changed:Connect(function(CurrentHealth)
                        local CurrentPercentage = GetPercentage(GoldMaxHealth, CurrentHealth)
                        if CurrentPercentage then
                            if SV.Autofarm then
                                if (CurrentPercentage + 3) <= BluePercentage then
                                    GoldPercentage = CurrentPercentage
                                    local BlueIndex = ISV.MobTable[HeavenGuardianBlue]
                                    local GoldIndex = ISV.MobTable[HeavenGuardianGold]
                                    if BlueIndex and GoldIndex then
                                        GoldIndex.Priority = nil
                                        BlueIndex.Priority = true
                                    end
                                end
                            end
                            if CurrentPercentage == 0 then
                                DisconnectVariable("GoldGuardian")
                            end
                        end
                    end)
                
                    ConnectionTable["BlueGuardian"] = BlueHealthProperties:WaitForChild("Health", math.huge).Changed:Connect(function(CurrentHealth)
                        local CurrentPercentage = GetPercentage(BlueMaxHealth, CurrentHealth)
                        if CurrentPercentage then
                            if SV.Autofarm then
                                if (CurrentPercentage + 3) <= GoldPercentage then
                                    BluePercentage = CurrentPercentage
                                    local BlueIndex = ISV.MobTable[HeavenGuardianBlue]
                                    local GoldIndex = ISV.MobTable[HeavenGuardianGold]
                                    if BlueIndex and GoldIndex then
                                        BlueIndex.Priority = nil
                                        GoldIndex.Priority = true
                                    end
                                end
                            end
                            if CurrentPercentage == 0 then
                                DisconnectVariable("BlueGuardian")
                            end
                        end
                    end)
                    if not SV.IsRanged then
                        repeat
                            MobRotationSpeed = 25.5
                            task.wait(0.1)
                        until not (HeavenGuardianGold.Parent and HeavenGuardianBlue.Parent) or KillSwitch
                        MobRotationSpeed = Options.MobRotationSpeedSliderNew.Value or 20
                    end
                end)
                
                task.spawn(function()
                    local BossRoomTrigger = MissionObjects:WaitForChild("BossRoom", math.huge):WaitForChild("BossDoorTrigger", math.huge)
                    local TouchTransmitter = BossRoomTrigger:WaitForChild("TouchInterest", math.huge)
                    BossRoomTrigger = BossRoomTrigger.Position
                    TempStop = true
                    repeat
                        if SV.Autofarm then
                            local EndPos = { CFrame = CFrame.new(BossRoomTrigger.X, BossRoomTrigger.Y, BossRoomTrigger.Z)}
                            local Distance = (PlayerRoot.Position - BossRoomTrigger).Magnitude / 100
                            local tweenInfo = TweenInfo.new(Distance, Enum.EasingStyle.Linear)
                            local tween = TweenService:Create(PlayerRoot, tweenInfo, EndPos)
                            PlayerRoot.Velocity = Vector3.new()
                            TeleportStandPart()
                            tween:Play()
                        end
                        task.wait()
                    until not TouchTransmitter.Parent or KillSwitch
                    TempStop = false
                end)
                
                task.spawn(function()
                    if SV.CanRequire and EF.Hook and EF.NewClosure then
                        local Success, Result = pcall(function()
                            SV.HeavenDisplayHook = require(Client.Gui):Get("LootReceived")._DisplayItem
                            CreateHookOnFunction(SV.HeavenDisplayHook, true)
                        end)
                        if not Success then
                            print("AVH: executor can't disable loot screen")
                        end
                    end
                    local SpawnChest = Remotes:WaitForChild("Chests_SpawnChest", math.huge)
                    local OpenChest = Remotes:WaitForChild("Chests_OpenChest", math.huge)
                    ConnectionTable["ConnectChests"] = SpawnChest.OnClientEvent:Connect(function(a, b, GUID, d, e)
                        OpenChest:FireServer(GUID)
                        CreateHookOnFunction(SV.HeavenDisplayHook, false)
                    end)
                end)

                local BOSSSeraphiel = Mobs:WaitForChild("BOSSSeraphiel", math.huge)
                if BOSSSeraphiel then
                    local ArenaCenter = MissionObjects:WaitForChild("BossRoom", math.huge):WaitForChild("ArenaCenter", math.huge)
                    local RotationAroundCenter = math.random(0, 360)
                    local ArenaRotationSpeed = 30
                    task.spawn(function()
                        repeat
                            local DistanceFromCenter = 75 + (ArenaCenter.Size.X/2)
                            RotationAroundCenter = RotationAroundCenter + (ArenaRotationSpeed / DistanceFromCenter)
                            if not CurrentMob and SV.Autofarm then
                                PlayerRoot.CFrame = CFrame.new(ArenaCenter.Position) * CFrame.Angles(0, math.rad(RotationAroundCenter), 0) * CFrame.new(DistanceFromCenter, 25, 0)
                                PlayerRoot.CFrame = CFrame.new(PlayerRoot.Position, Vector3.new(ArenaCenter.Position.X, PlayerRoot.Position.Y, ArenaCenter.Position.Z))
                                TeleportStandPart()
                            end
                            task.wait()
                        until KillSwitch
                    end)
                    task.spawn(function()
                        repeat
                            local BossRef = Mobs:WaitForChild("BOSSSeraphiel", math.huge)
                            local function GetBossAttack()
                                return Mobs:WaitForChild("BOSSSeraphiel", math.huge):WaitForChild("MobProperties", math.huge):WaitForChild("CurrentAttack", math.huge)
                            end
                            ConnectionTable["HEAVENRAIDBOSS"] = GetBossAttack().Changed:Connect(function(CurrentAttack)
                                if CurrentAttack and SV.Autofarm then
                                    if CurrentAttack == "JudgmentWalls" then
                                        DodgeCurrentAttack(1.5, 11.5, "judgment walls")
                                    elseif CurrentAttack == "BurdenOfLight" then
                                        local CharacterCheck = Workspace:WaitForChild("Characters", math.huge):GetChildren()
                                        if #CharacterCheck > 1 then
                                            CanTarget = false
                                            TeleportMob = nil
                                            task.wait(5)
                                            CanTarget = true
                                        end
                                    end
                                end
                            end)
                            repeat
                                task.wait(0.5)
                            until not BossRef.Parent or KillSwitch
                            DisconnectVariable("HEAVENRAIDBOSS")
                            GetBossAttack = nil
                        until KillSwitch
                    end)
                end
            end
            if ISV.MissionId == 22 then
                ConnectionTable["CuringWell"] = Remotes:WaitForChild("Mob_FallenKingMinion_OnCureFountain").OnClientEvent:Connect(function()
                    local Status = PlayerCharacter:WaitForChild("Status", math.huge)
                    local DeathMark = Status:WaitForChild("DeathMark", math.huge)
                    local Fountain = Workspace:WaitForChild("CureFountainFallenKing", math.huge)
                    local FountainTeleport = Fountain:WaitForChild("ArcanePanel", math.huge)
                    TempStop = true
                    repeat
                        TeleportStandPart()
                        PlayerRoot:PivotTo(CFrame.new(FountainTeleport.Position))
                        task.wait()
                    until not DeathMark.Parent
                    Fountain:Destroy()
                    Fountain = nil
                    TempStop = false
                end)
                ConnectionTable["FALLEN_KING_ATTACKS"] = Mobs:WaitForChild("BOSSFallenKing", math.huge):WaitForChild("MobProperties", math.huge):WaitForChild("CurrentAttack", math.huge).Changed:Connect(function(CurrentAttack)
                    if not SV.Autofarm or (SV.IsRanged and not SV.SafeKillaura) then
                        return
                    end
                    if CurrentAttack == "DarkOrbAttack" then
                        DodgeCurrentAttack(6, 1, "dark orb")
                    elseif CurrentAttack == "FistSlam" then
                        DodgeCurrentAttack(0, 1, "stomp")
                    end
                end)
                repeat
                    local FallenPrince = Mobs:WaitForChild("BOSSFallenPrince", math.huge):WaitForChild("MobProperties", math.huge):WaitForChild("CurrentAttack", math.huge)
                    ConnectionTable["FALLEN_PRINCE"] = FallenPrince.Changed:Connect(function(CurrentAttack)
                        if not SV.Autofarm or (SV.IsRanged and not SV.SafeKillaura) then
                            return
                        end
                        if CurrentAttack == "Spikes" then
                            DodgeCurrentAttack(3, 1, "spikes")
                        elseif CurrentAttack == "Swing1" then
                            DodgeCurrentAttack(0.25, 1, "slash")
                        end
                    end)
                    repeat task.wait() until not FallenPrince.Parent or KillSwitch
                    DisconnectVariable("FALLEN_PRINCE")
                    FallenPrince = nil
                    task.wait()
                until KillSwitch
            end
        end)
    end)
end

SetGlobal("removing mission remotes")
do
    if IsDungeon then
        local BadRemotes = {
            ["FireDart"] = true,
            ["HammerHit"] = true,
            ["CreateBolder"] = true,
            ["ToxinTrigger"] = true,
            ["RollingBoulder"] = true
        }
        local MissionScript = ReplicatedStorage:WaitForChild("MissionScripts", math.huge):FindFirstChildWhichIsA("ModuleScript")
        if MissionScript then
            for Index, Remote in MissionScript:GetChildren() do
                if Remote and Remote.Parent then
                    if BadRemotes[Remote.Name] then
                        Remote:Destroy()
                        Remote = nil
                    end
                end
            end
        end
        MissionObjects = Workspace:WaitForChild("MissionObjects", math.huge)
        ISV.MissionId = WaitForAttribute(Workspace, "MissionId")
    end
end

SetGlobal("looking for teleport parts")
if IsDungeon then
    local Success, Result = pcall(function()
        local FindDungeonParts = {
            ["49"] = { -- tutorial
                { "CutsceneTrigger" }, { "MinibossTrigger" }, { "Cabbages", "1", "Main" }, { "Cabbages", "2", "Main" }, { "CaveTrigger" }, { "ChadCaveTrigger" }
            },
            ["54"] = { -- chad tutorial
                { "Markers", "ChadIntroTrigger" }, { "Markers", "Area2StartTrigger" }, { "Markers", "Area2_Blockage" }, { "Markers", "Area3StartTrigger" }, { "BossTrigger" }
            },
            ["47"] = { -- returning player dungeon
                { "BossTrigger" }
            },
            ["1"] = { -- Crabby crusade
                { "CutsceneTrigger" }, { "Cabbages", "1", "Main" }, { "Cabbages", "2", "Main" }, { "CaveTrigger" }
            },
            ["3"] = {}, -- Scarecrown defense 
            ["2"] = { -- Dire problem
                { "TownTalkPart" }, { "BridgeTrigger" }, { "CaveTrigger" }, { "BoulderTrigger" }, { "BoulderStopTrigger" }, { "BossIntroTrigger" }
            },
            ["4"] = { -- Kingslayer
                { "CannonTrigger" }, { "CastleTrigger" },
                NoParent = {
                    { "Cage2Marker", "Collider" }, { "Cage1Marker", "Collider" }
                }
            },
            ["6"] = {}, -- Gravetower dungeon
            ["11"] = { -- Temple of ruin
                { "Room1Trigger" }, { "Room2Trigger" }, { "Room3Trigger" }, { "Room4Trigger" }, { "WallsTrigger" }, { "WallsFinalTrigger" },
                NoParent = {
                    { "TreasureMarker", "Collider" }
                }
            },
            ["12"] = { -- Mama trauma
                { "PreBridgeTrigger" }, { "BridgeTrigger" }, { "CaveSpawnTrigger" }, { "CliffsideEndTrigger"},
                DeleteParts = {
                    { "CheckpointTriggers" }, { "MissionObjects", "TempleTrigger" }
                }
            },
            ["13"] = { -- Volcanos shadow
                { "VineRoomTrigger" }, { "CheckpointTrigger" }, { "CannonTrigger" }, { "ObbyTrigger" }, { "BossTrigger" },
                DeleteParts = {
                    { "MissionObjects", "LavaTriggers" }, { "MissionObjects", "LavaTrigger" }
                }
            },
            ["7"] = {}, -- Volcano dungeon
            ["14"] = { -- Mountain pass
                { "CaveTrigger" }, { "DropTrigger" }
            },
            ["15"] = { -- Winter cavern
                { "BossTrigger" }
            },
            ["16"] = { -- Winter dungeon
                { "CastleGateTrigger" }, { "BossTrigger" }
            },
            ["20"] = { -- Scrap canyon
                { "SceneTrigger" }
            },
            ["19"] = {}, -- Deserted burrowmine
            ["18"] = { -- Pyramid dungeon
                { "OutsideBossTrigger" }, { "BossTrigger" },
                DeleteParts = {
                    { "MissionObjects", "WaterKillPart" }, { "MissionObjects", "BossKillPart" }
                }
            },
            ["24"] = {}, -- Konoh heartlands
            ["35"] = {}, -- Konoh inferno
            ["21"] = { -- Prison tower
                { "WaveStarter", Regenerates = true }, { "WaveExit"}, { "BossDoorTrigger" }
            },
            ["25"] = { -- Rough waters
                { "Area1Trigger" }, 
                CheckpointGates = {
                    { "Checkpoint4", "VentButton", "FinishRing" }
                }
            },
            ['36'] = { -- Treasure hunt
                CheckpointGates = {
                    { "Checkpoint1", "FinishRing" }, { "Checkpoint3", "TriggerObjective" }, { "Checkpoint3", "ObbyTrigger" }, { "Checkpoint7", "ObbyTrigger" }
                },
                { "StartWaveDefense" },
                DeleteParts = {
                    { "MissionObjects", "DamageCeiling" }
                }
            },
            ["23"] = { -- Atlantis tower
                { "WaveStarter", Regenerates = true }, { "WaveExit"}, { "BossDoorTrigger" }
            },
            ["26"] = { -- The underworld
                { "Trigger1" }, { "Trigger2" }, { "Trigger3" }
            },
            ["37"] = { -- The labyrinth
                CheckpointGates = {
                    { "Checkpoint5", "ObbyTrigger" }
                },
                { "BossCutsceneTrigger" }
            },
            ["27"] = { -- Mexuvian tower
                { "WaveStarter", Regenerates = true }, { "WaveExit"}, { "BossDoorTrigger" }
            },
            ["30"] = { --Rescue in the ruin
                { "FloorTrigger" }, { "Trigger1" }, { "BottomElevatorTrigger" }, { "MiddleElevatorTrigger" }, { "TopElevatorTrigger" }
            },
            ["31"] = {}, -- Ruin rush
            ["29"] = { -- Oasis tower
                { "WaveStarter", Regenerates = true }, { "WaveExit"}, { "BossDoorTrigger" }
            },
            ["32"] = { -- Treetop trouble
                { "ObbyTrigger5" }
            },
            ["33"] = {
                CheckpointGates = { -- Aether fortress
                    { "Checkpoint3", "ObbyTrigger" }, { "Checkpoint7", "ObbyTrigger" }
                }
            },
            ["34"] = { -- Aether tower
                { "WaveStarter", Regenerates = true }, { "WaveExit"}, { "BossDoorTrigger" }
            },
            ["41"] = { -- Crystal chaos
                CheckpointGates = {
                    { "Checkpoint3", "ObbyTrigger" }, { "Checkpoint5", "EnterArena" }, { "Checkpoint6", "ObbyTrigger" }
                },
                { "BossTrigger" }
            },
            ["42"] = { -- Crystal academy
                CheckpointGates = {
                    { "Checkpoint3", "ObbyTrigger" }, { "Checkpoint6", "ObbyTrigger" }
                },
                { "BossTrigger" }
            },
            ["43"] = { -- Arcane tower
                { "WaveStarter", Regenerates = true }, { "WaveExit"}, { "BossDoorTrigger" }
            },
            ["39"] = { -- Celestial tower
                NoParent = {
                    { "LobbyTeleport", "Interaction" }, { "Boss_Gate", "Interactions", "Bounds" }
                }
            },
            ["38"] = { -- Infinite tower
                NoParent = {
                    { "LobbyTeleport", "Interaction" }, { "Boss_Gate", "Interactions", "Bounds" }
                }
            },
            ["53"] = {}, -- heavenly raid
            ["45"] = {}, -- kraken raid
            ["56"] = {
                { "BackTeleporter" }, { "Teleporter", AutoTouch = true }, { "BossDoorTrigger" }, { "MinibossExit" }
            },
            ["22"] = {} -- fallen throne
        }

        local CurrentDungeon = FindDungeonParts[tostring(ISV.CurrentDungeonID)]
        if not CurrentDungeon then
            SaveErrorToFile("DUNGEON UNSUPPORTED", "an update to the script is required for this dungeon to work", "if this is a new dungeon please wait until I can update the script")
            return
        end

        for Index, Parts in CurrentDungeon do
            if type(Index) == "number" then
                table.insert(SV.DungeonPartList, Parts)
            else
                SV.DungeonPartList[Index] = {}
                for _, Part in Parts do
                    table.insert(SV.DungeonPartList[Index], Part)
                    task.wait()
                end
            end
            task.wait()
        end

        FindDungeonParts = nil

        for Index, Parts in SV.DungeonPartList do
            if type(Index) == "number" then
                task.spawn(function()
                    FindPart(nil, Parts)
                end)
            else
                for TableRef, Part in Parts do
                    task.spawn(function()
                        FindPart(tostring(Index), Part)
                    end)
                    task.wait()
                end
            end
            task.wait()
        end
        SV.DungeonPartList = nil
        if IsTower then
            task.spawn(function()
                if ISV.MissionId ~= 56 then
                    local WaveExitPart = nil
                    ConnectionTable["ConnectTower"] = Remotes:WaitForChild("Towers_UpdateChests", math.huge).OnClientEvent:Connect(function(RandomTable, KilledMobs, TotalMobs, Progress, RandomBoolean)
                        if WaveExitPart then
                            if KilledMobs == TotalMobs then
                                TeleportParts[WaveExitPart].DontTeleport = nil
                            else
                                TeleportParts[WaveExitPart].DontTeleport = true
                            end
                        end
                    end)
                    ConnectionTable["ConnectTowerPrint"] = Remotes:WaitForChild("Towers_Print").OnClientEvent:Connect(function(Text)
                        if WaveExitPart then
                            if string.find(Text, "false") then
                                DisconnectVariable("ConnectTower")
                                TeleportParts[WaveExitPart].DontTeleport = true
                                DisconnectVariable("ConnectTowerPrint")
                            end
                        end
                    end)
                    WaveExitPart = MissionObjects:WaitForChild("WaveExit", math.huge)
                end
            end)
        end
    end)
    if not Success then
        SaveErrorToFile("FIND TELEPORT PARTS", Result)
    end
end

--SetGlobal("waiting for character")
--if not IsMainMenu then
--    local IsDead = false
--    local AlreadyCheckingLives = false
--    repeat
--        if IsDungeon then
--            task.spawn(function()
--                if AlreadyCheckingLives then
--                    return
--                end
--                AlreadyCheckingLives = true
--                if GetLives() == 0 then
--                    IsDead = true
--                    LoadingStep(true)
--                    RejoinLastDungeon(false)
--                    RestartDungeon(true)
--                    return
--                end
--                AlreadyCheckingLives = false
--            end)
--        elseif IsWorld then
--            RejoinLastDungeon(false)
--        end
--        task.wait(0.2)
--    until LocalPlayer.Character
--    if IsDead then
--        return
--    end
--    PlayerCharacter = LocalPlayer.Character
--    PlayerCollider = PlayerCharacter:WaitForChild("Collider")
--    PlayerRoot = PlayerCharacter:WaitForChild("HumanoidRootPart")
--    print("AVH: local player character found")
--end

SetGlobal("prevent falling part")
if IsDungeon then
    task.spawn(function()
        CheckForCharacter()
        PlayerStandPart = Instance.new("Part")
        PlayerStandPart.Size = Vector3.new(3, 1, 3)
        PlayerStandPart.Parent = Workspace
        PlayerStandPart.Anchored = true
        PlayerStandPart.Transparency = 1
        PlayerStandPart.CanCollide = true
        PlayerStandPart.CanTouch = false
        PlayerStandPart.CanQuery = false
        StandPartHeight = GetPlayerSize() + PlayerStandPart.Size.Y/2.75
    end)
end

SetGlobal("spawning function")
if not IsMainMenu then
    SpawnFunctions = {
        CheckForAvoidMobs, MobScanner, CheckPlayerPing,
        ConnectMissionFinished, ConnectTowerFinished,
    }
    for _, SpawnFunction in SpawnFunctions do
        task.spawn(function()
            SpawnFunction()
        end)
    end
end

SetGlobal("getting class variables")
if not IsMainMenu then
    ISV.PlayerClass = WaitForAttribute(LocalPlayer, "Class")
    ISV.PlayerLevel = WaitForAttribute(LocalPlayer, "Level")
    ISV.PlayerPrestige = WaitForAttribute(LocalPlayer, "Prestige")
    PlayerProfile = ReturnChild(PlayerGui, "Profile")
    ProfileInventory = ReturnChild(PlayerProfile, "Inventory")
    SV.Parties = ReturnChild(ReplicatedStorage, "Parties")
end

SetGlobal("equipment pop up screen")
if IsTower and SV.CanRequire and EF.Hook and EF.NewClosure then
    local Success, Result = pcall(function()
        local DisplayItem = require(Client.Gui):Get("LootReceived")._DisplayItem
        CreateHookOnFunction(DisplayItem, true)
    end)
    if not Success then
        print("AVH: executor can't disable loot screen")
    end
end

SetGlobal("connecting drops/chests")
do
    local CoinEvent = Remotes:WaitForChild("Drops_CoinEvent", math.huge)
    ConnectionTable["CollectDrops"] = CoinEvent.OnClientEvent:Connect(function(DropData)
        if SV.CollectDrops then
            CoinEvent:FireServer(DropData.id)
        else
            SV.Drops[DropData.id] = time()
        end
    end)
    local SpawnChest = Remotes:WaitForChild("Chests_SpawnChest", math.huge)
    local OpenChest = Remotes:WaitForChild("Chests_OpenChest", math.huge)
    ConnectionTable["ConnectChests"] = SpawnChest.OnClientEvent:Connect(function(ChestName, Location, GUID, d, e)
        if SV.CollectChests then
            OpenChest:FireServer(GUID)
        else
            table.insert(SV.Chests, GUID)
        end
    end)
end

