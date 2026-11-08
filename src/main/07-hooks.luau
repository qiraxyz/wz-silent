SetGlobal("create hook on function")
local function CreateHookOnFunction(Function, Enabled)
    if Enabled then
        EF.Hook(Function, EF.NewClosure(function()
            return
        end))
    else
        if EF.CheckHook(Function) then
            EF.ClearHook(Function)
        end
    end
end

SetGlobal("mob scanner")
local function MobScanner()
    CheckForCharacter()
    if not IsMainMenu then
        if SV.CanRequire and EF.Hook and EF.NewClosure then
            local PlayerRemover = require(SMobs:WaitForChild("PlayerRemover", math.huge))
            CreateHookOnFunction(PlayerRemover.AddMobToSearch, true)
            for Index, Mob in Mobs:GetChildren() do
                PlayerRemover:RemoveMobFromSearch(Mob)
            end
        end
    end
    if IsDungeon then
        local Success, Result = pcall(function()
            local FakeSpawnParts = {
                ["DireBridgeSpawn"] = true,
                ["DireBoulderSpawn"] = true,
                ["DireCaveSpawn"] = true,
                ["FakeKingSpawn"] = true,
                ["BridgeMama"] = true,
                ["CerberusSpawn1"] = true,
                ["CerberusSpawn2"] = true,
                ["FakeBoss"] = true,
                ["FakeBossSpawn"] = true
            }
            local FakeMobs = {
                ["Fake"] = true
            }
            local PriorityMobs = {
                ["EVENTBOSSEasterBunny"] = true,
                ["EVENTBOSSEasterBunnyEnraged"] = true,
                ["BabyWinterfall"] = true,
                ["BabyIgnis"] = true,
                ["BOSSSeraphiel"] = true
            }
            local ShrinkCollider = {
                ["CorruptedGreaterTree"] = Vector3.new(1, 1, 1),
                ["BOSSCrystalGolem"] = Vector3.new(52, 30, 52),
                ["EVENTBOSSZeroGuardian"] = Vector3.new(52, 30, 52),
                ["Crystal"] = Vector3.new(25, 20, 25),
                ["KrakenArm"] = Vector3.new(17, 25, 17),
                ["EVENTBOSSKrakenArm-Arm#1"] = Vector3.new(17, 25, 17),
                ["EVENTBOSSKrakenArm-Arm#2"] = Vector3.new(17, 25, 17),
                ["EVENTBOSSKrakenArm-Arm#3"] = Vector3.new(17, 25, 17),
                ["EVENTBOSSKrakenArm-Arm#4"] = Vector3.new(17, 25, 17),
                ["EVENTBOSSKrakenArm-Arm#5"] = Vector3.new(17, 25, 17),
                ["EVENTBOSSKrakenArm-Arm#6"] = Vector3.new(17, 25, 17),
                ["EVENTBOSSKrakenArm-Arm#7"] = Vector3.new(17, 25, 17),
                ["EVENTBOSSKrakenArm-Arm#8"] = Vector3.new(17, 25, 17)
            }
            local DelayBosses = {
                ["BOSSTreeEnt"] = true,
                ["HadesCerberus"] = true,
                ["EVENTBOSSEasterBunny"] = true
            }
            local DontAttackBosses = {
                ["BOSSKrakenMain"] = true,
                ["AlienMothership"] = true,
                ["AlienUFO"] = true
            }
            local Summons = {
                ["SummonerSummonWeak"] = true,
                ["SummonerSUmmonStrong"] = true,
                ["NecromancerSummon"] = true,
                ["EvilClown"] = true
            }
            local Blockers = {
                ["Pillar1"] = true, -- 1-5 blocker
                ["Pillar2"] = true, -- 1-5 blocker
                ["Pillar3"] = true, -- 1-5 blocker
                ["IceBarricade"] = true, -- 3-2 blocker
                ["Blocker1"] = true, -- 3-3 blocker
                ["Blocker2"] = true, -- 3-3 blocker
                ["Blocker3"] = true, -- 3-3 blocker
                ["Model"] = true, -- 4-1 blockers
                ["Crystal"] = true, -- tower 6 blockers
                ["EasterGiantEgg"] = true, -- easter boss blocker
                ["1"] = true, -- chad tutorial 
                ["AngelSculpture"] = true, -- heavenly boss heal
                ["SwordOfDecree"] = true, -- heavenly boss sword
                ["FallenClock"] = true -- falllen queen thing

            }
            ConnectionTable["MobInvincibilityUpdate"] = Remotes:WaitForChild("Mobs_InvincibilityUpdated", math.huge).OnClientEvent:Connect(function(Mob, Value)
                local UpdateInvincibility
                local AllocatedLoadTime = time() + 5
                repeat
                    if time() > AllocatedLoadTime then
                        break
                    end
                    UpdateInvincibility = ISV.MobTable[Mob]
                    task.wait()
                until UpdateInvincibility
                if UpdateInvincibility then
                    if Value then
                        UpdateInvincibility.Invincible = true
                    else
                        UpdateInvincibility.Invincible = false
                    end
                end
            end)
            if SV.CanRequire then
                local rMob = require(SMobs)
                local BigNumber = math.huge
                local function ValidMob(Mob, MobName)
                    local IsDebug = ISV.Debug
                    IsAliveMobs += 1
                    if Mob.Parent and Mob.Parent == Workspace.Characters then
                        if IsDebug then
                            warn("AVH:", Mob, "(is a player)")
                        end
                        IsAliveMobs -= 1
                        return
                    end
                    if not MobName then
                        MobName = Mob.Name
                    end
                    if FakeMobs[MobName] then
                        if IsDebug then
                            warn("AVH:", Mob, "(fake mob)")
                        end
                        IsAliveMobs -= 1
                        return
                    end
                    if Blockers[MobName] then
                        local BlockerHitbox = Mob:FindFirstChild("Part") or Mob:FindFirstChild("Base") or Mob:FindFirstChild("hitbox") or Mob:FindFirstChild("Hitbox") or Mob:FindFirstChild("EasterGiantEgg") or Mob:FindFirstChild("Collider") or Mob:FindFirstChild("HumanoidRootPart")
                        if not BlockerHitbox then
                            if IsDebug then
                                warn("AVH:", MobName, "(blocker has no target part)")
                            end
                            IsAliveMobs -= 1
                            return
                        end
                        BlockerHitbox.Name = "Collider"
                        ISV.MobTable[Mob] = {IsBlocker = true}
                        if IsDebug then
                            print("AVH:", MobName, "(added, blocker)")
                        end
                        return
                    end
                    if Mob.Parent then
                        local MobData
                        local AllocatedLoadTime = time()+5
                        repeat
                            if time() > AllocatedLoadTime then
                                if ISV.Debug then
                                    warn("AVH:", MobName, "(exceeded load time)")
                                end
                                break
                            end
                            MobData = rMob:GetMobData(Mob)
                            task.wait()
                        until MobData

                        if MobData and (MobData.IsHunterPet or MobData.CanAttackMobs or MobData.CanAttackEntities) then
                            if IsDebug then
                                warn("AVH:", MobName, "(familiar or summon)")
                            end
                            IsAliveMobs -= 1
                            return
                        end

                        if SV.IsRanged then
                            if MobData then
                                MobData.Collider.Size = MobData.Collider.Size/2
                            else
                                local MobCollider = Mob:WaitForChild("Collider", 5)
                                if MobCollider then
                                    MobCollider.Size = MobCollider.Size/2
                                end
                            end
                        end

                        if DelayBosses[MobName] then
                            if IsDebug then
                                print("AVH:", MobName, "(prevent stuck)")
                            end
                            task.wait(1)
                        end

                        if PriorityMobs[MobName] then
                            ISV.MobTable[Mob] = {Priority = true}
                            if IsDebug then
                                print("AVH:", MobName, "(added, priority)")
                            end
                            return
                        end
                        if MobData then
                            if MobData.Invincible then
                                ISV.MobTable[Mob] = {Invincible = true}
                                if IsDebug then
                                    print("AVH:", MobName, "(added, invincible)")
                                end
                            else
                                ISV.MobTable[Mob] = {}
                                if IsDebug then
                                    print("AVH:", MobName, "(added)")
                                end
                            end
                        else
                            ISV.MobTable[Mob] = {NoData = true}
                            if IsDebug then
                                print("AVH:", MobName, "(added, no mob data)")
                            end
                        end
                    else
                        if IsDebug then
                            warn("AVH:", MobName, "(didn't add, no parent)")
                        end
                        IsAliveMobs -= 1
                        return
                    end
                end
                ConnectionTable["ConnectMobCreated"] = Remotes:WaitForChild("Health_InstanceAdded").OnClientEvent:Connect(function(Mob)
                    repeat task.wait() until Mob.Parent ~= ReplicatedStorage
                    ValidMob(Mob)
                end)
                ConnectionTable["ConnectMobDied"] = Remotes:WaitForChild("Mobs_MobDied", math.huge).OnClientEvent:Connect(function(Name, Mob)
                    local CheckTable = ISV.MobTable[Mob]
                    if CheckTable then
                        ISV.MobTable[Mob] = nil
                        IsAliveMobs -= 1
                        if ISV.Debug then
                            warn("AVH:", Name, "(died)")
                        end
                    end
                end)
                for Index, Mob in Mobs:GetChildren() do
                    ValidMob(Mob)
                end
                while not KillSwitch do
                    if not CanTarget then
                        CurrentMob = nil
                        task.wait()
                        continue
                    end

                    local TableReference = ISV.MobTable
                    local ClosestMob = nil
                    local ClosestMobDistance = BigNumber
                    local ClosestAvoidMob = nil
                    local ClosestAvoidDistance = BigNumber
                    local ClosestNoData = nil
                    local MobPriority = nil
                    for Mob, AddedTable in TableReference do
                        if not Mob then
                            continue
                        end
                        if not Mob.Parent then
                            if ISV.Debug then
                                warn("AVH:", Mob.Name, "(no parent)")
                            end
                            TableReference[Mob] = nil
                            IsAliveMobs -= 1
                            continue
                        end
                        local HealthProperties = Mob:FindFirstChild("HealthProperties")
                        local Health = HealthProperties and HealthProperties:FindFirstChild("Health")
                        if Health and Health.Value == 0 then
                            if ISV.Debug then
                                warn("AVH:", Mob.Name, "(zero health)")
                            end
                            TableReference[Mob] = nil
                            IsAliveMobs -= 1
                            continue
                        end
                        if AddedTable.IsBlocker then
                            ClosestMob = Mob
                            break
                        end
                        local MobData = rMob:GetMobData(Mob)
                        if AddedTable.NoData then
                            if MobData then
                                AddedTable.NoData = nil
                            else
                                ClosestNoData = Mob
                            end
                        end
                        if AddedTable.Priority then
                            if MobData and not MobData.Invincible then
                                MobPriority = true
                                ClosestMob = Mob
                                continue
                            else
                                continue
                            end
                        end
                        if MobPriority then
                            continue
                        end
                        if not MobData then
                            local MobCollider = Mob:FindFirstChild("Collider")
                            if MobCollider then
                                MobData = {Collider = MobCollider}
                            else
                                continue
                            end
                        end
                        if not MobData.Invincible then
                            local MobDistance = (MobData.Collider.Position - PlayerRoot.Position).Magnitude
                            if not MobData.BossTag then
                                if MobDistance < ClosestMobDistance then
                                    ClosestMob = Mob
                                    ClosestMobDistance = MobDistance
                                end
                            else
                                if MobDistance < ClosestAvoidDistance then
                                    ClosestAvoidMob = Mob
                                    ClosestAvoidDistance = MobDistance
                                end
                            end
                        end
                    end
                    TeleportMob = ClosestMob or ClosestAvoidMob or ClosestNoData
                    if ClosestMob then
                        IsBoss = false
                        CurrentMob = ClosestMob
                    elseif ClosestAvoidMob then
                        IsBoss = true
                        CurrentMob = ClosestAvoidMob
                    elseif ClosestNoData then
                        CurrentMob = ClosestNoData
                    else
                        CurrentMob = nil
                    end
                    task.wait()
                end
            else
                PriorityMobs["BOSSSeraphiel"] = nil
                for _, CheckForRuins in SV.Parties:GetChildren() do
                    if CheckForRuins:WaitForChild("RaidID").Value == 30 then
                        FakeSpawnParts["Part"] = true
                    end
                end
                local function ValidMob(Mob, MobName)
                    local IsDebug = ISV.Debug
                    IsAliveMobs += 1
                    if Mob.Parent and Mob.Parent == Workspace.Characters then
                        if IsDebug then
                            warn("AVH:", Mob, "(is a player)")
                        end
                        IsAliveMobs -= 1
                        return
                    end
                    if not MobName then
                        MobName = Mob.Name
                    end
                    if FakeMobs[MobName] then
                        if IsDebug then
                            warn("AVH:", Mob, "(fake mob)")
                        end
                        IsAliveMobs -= 1
                        return
                    end
                    if Blockers[MobName] then
                        local BlockerHitbox = Mob:FindFirstChild("Part") or Mob:FindFirstChild("Base") or Mob:FindFirstChild("hitbox") or Mob:FindFirstChild("Hitbox") or Mob:FindFirstChild("EasterGiantEgg") or Mob:FindFirstChild("Collider")
                        if not BlockerHitbox then
                            return
                        end
                        BlockerHitbox.Name = "Collider"
                        ISV.MobTable[Mob] = {IsBlocker = true}
                        if IsDebug then
                            print("AVH:", MobName, "(added, blocker)")
                        end
                        return
                    end
                    if Mob.Parent then
                        if Summons[MobName] then
                            if IsDebug then
                                warn("AVH:", MobName, "(summon)")
                            end
                            IsAliveMobs -= 1
                            return
                        end
                        if DontAttackBosses[MobName] then
                            if IsDebug then
                                warn("AVH:", MobName, "(bad boss)")
                            end
                            IsAliveMobs -= 1
                            return
                        end
                        local FromSpawnPart = Mob:WaitForChild("FromSpawnPart", 2)
                        if FromSpawnPart and FromSpawnPart.Value and FakeSpawnParts[tostring(FromSpawnPart.Value)] then
                            if IsDebug then
                                warn("AVH:", MobName, "(fake mob)")
                            end
                            IsAliveMobs -= 1
                            return
                        end
                        local MobProperties = Mob:WaitForChild("MobProperties", 2)
                        local Owner = MobProperties and MobProperties:WaitForChild("Owner", 2)
                        if Owner and Owner.Value then
                            if IsDebug then
                                warn("AVH:", MobName, "(familiar)")
                            end
                            IsAliveMobs -= 1
                            return
                        end
                        local ShrinkMob = ShrinkCollider[MobName]
                        if ShrinkMob then
                            local MobCollider = Mob:WaitForChild("Collider", 2)
                            if MobCollider then
                                MobCollider.Size = ShrinkMob
                            end
                        end
                        if DelayBosses[MobName] then
                            task.wait(1)
                        end
                        if PriorityMobs[MobName] then
                            ISV.MobTable[Mob] = {Priority = true}
                            if IsDebug then
                                print("AVH:", MobName, "(priority)")
                            end
                            return
                        end
                        ISV.MobTable[Mob] = {}
                        if IsDebug then
                            print("AVH:", MobName, "(added)")
                        end
                    end
                end
                ConnectionTable["ConnectMobCreated"] = Remotes:WaitForChild("Health_InstanceAdded").OnClientEvent:Connect(function(Mob)
                    repeat task.wait() until Mob.Parent ~= ReplicatedStorage
                    ValidMob(Mob)
                end)
                ConnectionTable["ConnectMobDied"] = Remotes:WaitForChild("Mobs_MobDied", math.huge).OnClientEvent:Connect(function(Name, Mob)
                    local CheckTable = ISV.MobTable[Mob]
                    if CheckTable then
                        ISV.MobTable[Mob] = nil
                        IsAliveMobs -= 1
                        if ISV.Debug then
                            warn("AVH:", Name, "(died)")
                        end
                    end
                end)
                for Index, Mob in Mobs:GetChildren() do
                    task.spawn(function()
                        ValidMob(Mob)
                    end)
                end
                while not KillSwitch do
                    if not CanTarget then
                        CurrentMob = nil
                        task.wait()
                        continue
                    end
                    local TableReference = ISV.MobTable
                    local ClosestMob = nil
                    local ClosestMobDistance = math.huge
                    local ClosestAvoidMob = nil
                    local ClosestAvoidDistance = math.huge
                    local MobPriority = nil

                    for Mob, AddedTable in TableReference do
                        if not Mob.Parent then
                            TableReference[Mob] = nil
                            IsAliveMobs -= 1
                            if ISV.Debug then
                                warn("AVH:", Mob.Name, "(no parent)")
                            end
                            continue
                        end
                        local MobHealthProperties = Mob:FindFirstChild("HealthProperties")
                        local MobHealth = MobHealthProperties and MobHealthProperties:FindFirstChild("Health")
                        if MobHealth and MobHealth.Value == 0 then
                            TableReference[Mob] = nil
                            IsAliveMobs -= 1
                            if ISV.Debug then
                                warn("AVH:", Mob.Name, "(zero health)")
                            end
                            continue
                        end
                        if AddedTable.Invincible then
                            continue
                        end
                        local MobCollider = Mob:FindFirstChild("Collider")
                        if not MobCollider then
                            continue
                        end
                        if AddedTable.IsBlocker then
                            ClosestMob = Mob
                            break
                        end
                        if AddedTable.Priority then
                            MobPriority = true
                            ClosestMob = Mob
                            continue
                        end
                        if MobPriority then
                            continue
                        end
                        local MobDistance = (PlayerCollider.Position - MobCollider.Position).Magnitude
                        if AvoidMobs[Mob.Name] then
                            if MobDistance < ClosestAvoidDistance then
                                ClosestAvoidDistance = MobDistance
                                ClosestAvoidMob = Mob
                            end
                        else
                            if MobDistance < ClosestMobDistance then
                                ClosestMobDistance = MobDistance
                                ClosestMob = Mob
                            end
                        end
                    end
                    TeleportMob = ClosestMob or ClosestAvoidMob
                    if ClosestMob and ClosestMobDistance then
                        IsBoss = false
                        CurrentMob = ClosestMob
                    elseif not ClosestMob and ClosestAvoidMob and ClosestAvoidDistance then
                        IsBoss = true
                        CurrentMob = ClosestAvoidMob
                    else
                        CurrentMob = nil
                    end
                    task.wait()
                end
            end
        end)
        if not Success then
            SaveErrorToFile("MOB SCANNER", Result)
        end
    end
end

