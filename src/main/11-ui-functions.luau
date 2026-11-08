SetGlobal("creating UI functions")

if not SV.GeneralTab then
SetGlobal("general tab functions")
if IsDungeon then
    local KillauraChanged
    Toggles.KillauraToggle:OnChanged(function(ChangedValue) -- killaura
        local TimeActivated = os.clock()
        KillauraChanged = CheckForCharacter(TimeActivated)
        if TimeActivated ~= KillauraChanged then
            return
        end
        
        if ChangedValue then
            if not Class then
                Library:Notify("CLASS NOT YET SUPPORTED", 9999999999999999)
                return
            end
            SV.Killaura = true
            local Success, Result = pcall(function()
                ConnectionTable["ConnectClass"] = LocalPlayer:GetAttributeChangedSignal("Class"):Connect(function()
                    Class = GetPlayerClass()
                end)
                if SV.CanRequire then
                    pcall(function()
                        local Actions = require(Client:WaitForChild("Actions", math.huge))
                        Actions:SetSkillDisabled("Primary", true)
                        Actions:SetSkillDisabled("Skill1", true)
                        Actions:SetSkillDisabled("Skill2", true)
                        Actions:SetSkillDisabled("Skill3", true)
                        Actions:SetSkillDisabled("Ultimate", true)
                    end)
                end
                local LowerAttack = Vector3.new(0, 3, 0)
                local CAttack = Remotes:WaitForChild("Combat_Attack", math.huge)
                local AttackArgs = {
                    Ranged = function(Skill, AttackPosition)
                        if SV.IsRanged then
                            AttackPosition = AttackPosition - LowerAttack
                        end
                        CAttack:FireServer(Skill, AttackPosition, nil, AntiCheatNumber)
                    end,
                    Melee = function(Skill, AttackPosition)
                        CAttack:FireServer(Skill, PlayerRoot.Position, (AttackPosition - PlayerRoot.Position).Unit, AntiCheatNumber)
                    end,
                    ShadowChain = function(Skill)
                        Skill:FireServer{CurrentMob, CurrentMob, CurrentMob, CurrentMob, CurrentMob}
                    end,
                    TableRemote = function(Skill)
                        Skill:FireServer(CurrentMob)
                    end,
                    Remote = function(Skill)
                        Skill:FireServer()
                    end,
                    GuardianRemote = function(Skill)
                        Skill:FireServer(1, PlayerRoot.Position)
                    end,
                    HunterRemote = function(Skill)
                        Skill:FireServer(PlayerRoot.Position, 50)
                    end,
                    HunterTrapRemote = function(Skill, AttackPosition)
                        Skill:FireServer("BearTrap", AttackPosition)
                    end,
                    PlayerPositionRemote = function(Skill)
                        Skill:FireServer(PlayerRoot.Position)
                    end,
                    MobPositionRemote = function(Skill, AttackPosition)
                        Skill:FireServer(AttackPosition)
                    end,
                    CFrameRemote = function(Skill)
                        Skill:FireServer(PlayerRoot.CFrame)
                    end,
                    PlayerRemote = function(Skill)
                        Skill:FireServer(LocalPlayer)
                    end,
                    StarbreakerWaves = function(Skill, AttackPosition)
                        task.spawn(function()
                            if IsBoss then
                                local Status = PlayerCharacter:FindFirstChild("Status")
                                if Status and Status:FindFirstChild("Starforge") then
                                    for Swing = 1, 5 do
                                        for Hit = 1, 10 do
                                            CAttack:FireServer("StarbreakerWaveSwing" ..tostring(Swing).. "Hit" ..tostring(Hit), PlayerRoot.Position, (AttackPosition - PlayerRoot.Position).Unit, AntiCheatNumber)
                                        end
                                    end
                                end
                            end
                        end)
                    end
                }
                repeat
                    for _, Attack in Class.Skills do
                        if CurrentMob then
                            local AttackCooldown = Attack.Cooldown
                            if time() - (Attack.LastUsed or 0) >= AttackCooldown+AddedDelay+PlayerPing then
                                local AttackType = Attack.Type
                                local MobCollider = CurrentMob:FindFirstChild("Collider")
                                if MobCollider then
                                    local AttackDistance = Attack.Distance
                                    local PlayerSurface = PlayerRoot:GetClosestPointOnSurface(MobCollider.Position)
                                    local MobSurface = MobCollider:GetClosestPointOnSurface(PlayerRoot.Position)
                                    local Distance = (PlayerSurface - MobSurface).Magnitude
                                    if Distance <= AttackDistance then
                                        if SV.Autofarm and IsBoss then
                                            local TpTime = CurrentMob:GetAttribute("T")
                                            if not (TpTime and TpTime+0.2 < time()) then
                                                break
                                            end
                                        end
                                        local FindAttackType = AttackArgs[AttackType]
                                        if FindAttackType then
                                            FindAttackType(Attack.Skill, MobSurface)
                                        else
                                            SV.Killaura = nil
                                            SaveErrorToFile("KILLAURA ATTACK TYPE", "invalid attack type or attack type not supported", AttackType)
                                            break
                                        end
                                        Attack.LastUsed = time()
                                        if DelayAttacks and not IsBoss then
                                            task.wait(DelayAttacks)
                                        end
                                    end
                                end
                            end
                        end
                    end
                    task.wait()
                until not SV.Killaura
            end)
            if not Success then
                SaveErrorToFile("KILLAURA", Result, SV.PlayerClass)
            end
        else
            if SV.CanRequire then
                pcall(function()
                    local Actions = require(Client:WaitForChild("Actions", math.huge))
                    Actions:SetSkillDisabled("Primary", false)
                    Actions:SetSkillDisabled("Skill1", false)
                    Actions:SetSkillDisabled("Skill2", false)
                    Actions:SetSkillDisabled("Skill3", false)
                    Actions:SetSkillDisabled("Ultimate", false)
                end)
            end
            DisconnectVariable("ConnectClass")
            SV.Killaura = nil
        end
    end)
    Toggles.SafeKillauraToggle:OnChanged(function(ChangedValue) -- killaura
        if SV.CanRequire and EF.Hook and EF.ClearHook and EF.NewClosure and EF.CheckHook then
            local Success, Result = pcall(function()
                local Actions = require(Client.Actions)
                if ChangedValue then
                    SV.SafeKillaura = true
                    if SV.IsRanged then
                        Library:Notify("adjust class distances in the \"Classes\" tab if you are too far from the mobs to do damage.", 10)
                    end
                    CreateHookOnFunction(Actions.IsBusy, true)

                    local SkillNames = {
                        "Primary", "Skill1", "Skill2", "Skill3", "Ultimate"
                    }
                    local AttackCount = 1
                    for Index, Skill in SkillNames do
                        if AttackCount == 1 then
                            task.spawn(function()
                                repeat
                                    if CurrentMob then
                                        Actions:UseSkill(Skill)
                                    end
                                    task.wait()
                                until not (SV.SafeKillaura or KillSwitch)
                            end)
                        else
                            task.spawn(function()
                                repeat
                                    if CurrentMob then
                                        Actions:UseSkill(Skill)
                                    end
                                    task.wait(.2)
                                until not (SV.SafeKillaura or KillSwitch)
                            end)
                        end
                        AttackCount = AttackCount + 1
                    end
                    while SV.SafeKillaura do
                        if Actions:IsSheathed() then
                            Actions:UseSkill("Sheath")
                        end
                        task.wait(1)
                    end
                else
                    SV.SafeKillaura = nil
                    CreateHookOnFunction(Actions.IsBusy, false)
                end
            end)
            if not Success then
                SaveErrorToFile("SAFE KILLAURA", Result)
            end
        elseif mouse1click and keyclick then
            local Success, Result = pcall(function()
                if ChangedValue then
                    while SV.SafeKillaura do
                        mouse1click(1, 1)
                        keyclick(Enum.KeyCode.E)
                        keyclick(Enum.KeyCode.R)
                        keyclick(Enum.KeyCode.F)
                        keyclick(Enum.KeyCode.X)
                        task.wait()
                    end
                else
                    SV.SafeKillaura = nil
                end
            end)
            if not Success then
                SaveErrorToFile("SAFE KILLAURA FALLBACK", Result)
            end
        else
            Library:Notify("Your executor doesn't support this", 5)
        end
    end)
    local CurrentCamera = Workspace.CurrentCamera
    local AutofarmChanged
    Toggles.AutoProgressToggle:OnChanged(function(ChangedValue)
        local TimeActivated = os.clock()
        AutofarmChanged = CheckForCharacter(TimeActivated)
        if TimeActivated ~= AutofarmChanged then
            return
        end

        if ChangedValue then
            SV.Autofarm = true
            task.spawn(function()
                local Success, Result = pcall(function()
                    local RotationAroundMob = 0
                    PlayerRoot.CanCollide = false
                    local LastCollider
                    local TeleportTween
                    while SV.Autofarm do
                        if KillSwitch then
                            break
                        end
                        if TempStop or HoldForRealTime or EventOverride then
                            if TeleportTween then
                                TeleportTween:Cancel()
                                TeleportTween = nil
                            end
                            task.wait(.1)
                            continue
                        end
                        if TeleportMob then
                            PlayerRoot.Velocity = Vector3.zero
                            local MobCollider = TeleportMob and TeleportMob:FindFirstChild("Collider")

                            if MobCollider then
                                local DistanceFromMob = (PlayerRoot.Position - MobCollider.Position).Magnitude
                                local PlayerOffset = Xdistance + (MobCollider.Size.X / 2)
                                RotationAroundMob += MobRotationSpeed / PlayerOffset

                                local TargetCFrame = CFrame.new(MobCollider.Position) * CFrame.Angles(0, math.rad(RotationAroundMob), 0) * CFrame.new(PlayerOffset, Ydistance, 0)
                                TargetCFrame = CFrame.lookAt(TargetCFrame.Position, Vector3.new(MobCollider.Position.X, TargetCFrame.Position.Y, MobCollider.Position.Z))

                                if MobCollider ~= LastCollider or DistanceFromMob > 200 then
                                    if TeleportTween then
                                        TeleportTween:Cancel()
                                        TeleportTween = nil
                                    end

                                    PlayerRoot.CFrame = TargetCFrame
                                    LastCollider = MobCollider
                                else
                                    TeleportTween = TweenService:Create(PlayerRoot, TweenInfo.new((PlayerRoot.Position - MobCollider.Position).Magnitude / 70, Enum.EasingStyle.Linear), {CFrame = TargetCFrame})
                                    TeleportTween:Play()
                                end
                                if IsBoss and not TeleportMob:GetAttribute("T") then
                                    TeleportMob:SetAttribute("T", time())
                                end

                                if IsMobCamera and CurrentCamera.CameraSubject ~= TeleportMob then
                                    CurrentCamera.CameraSubject = TeleportMob
                                end
                            end
                        else
                            if TeleportTween then
                                TeleportTween:Cancel()
                                TeleportTween = nil
                            end
                        end
                        TeleportStandPart()
                        task.wait()
                    end
                end)
                if not Success then
                    SaveErrorToFile("MOB TELEPORT", Result)
                end
            end)
            task.spawn(function()
                local Success, Result = pcall(function()
                    for Part, PartData in TeleportParts do
                        if Part and Part.Parent then
                            Part.Size = Vector3.new(1, 1, 1)
                            Part.CanCollide = false
                        end
                    end
                    while SV.Autofarm do
                        for Part, PartData in TeleportParts do
                            if not SV.StopTeleportingParts then
                                if PartData.DontTeleport then
                                    continue
                                end
                                if Part.Parent and PartData.TouchPart.Parent then
                                    task.spawn(function()
                                        Part.Position = PlayerRoot.Position
                                        task.wait(0.1)
                                        Part.Position = PartData.OriginalLocation
                                    end)
                                else
                                    if not PartData.Regenerates then
                                        TeleportParts[Part] = nil
                                    end
                                end
                            end
                        end
                        task.wait()
                    end
                end)
                if not Success then
                    SaveErrorToFile("AUTO PROGRESS", Result)
                end
            end)
            task.spawn(function()
                local Success, Result = pcall(function()
                    local ShieldDungeons = {
                        16, 21, 38, 44, 52
                    }
                    local ShieldNames = {
                        "IceWall", "IgnisShield", "ZeroShield", "ShieldEgg", "EggShield"
                    }
                    if table.find(ShieldDungeons, ISV.MissionId) or SV.PartyRaidID == 14 then
                        while SV.Autofarm do
                            for Index, Shield in ShieldNames do
                                local CheckShield = Workspace:FindFirstChild(Shield)
                                if CheckShield then
                                    if CheckShield.Name == "ShieldEgg" or CheckShield.Name == "EggShield" then
                                        local ChangeEggName = CheckShield:WaitForChild("ShieldEgg", 1) or CheckShield:WaitForChild("Blade", 1)
                                        if ChangeEggName then
                                            ChangeEggName.Name = "Ring"
                                        end
                                    end
                                    local Ring = CheckShield:WaitForChild("Ring", 5)
                                    if Ring and Ring.Parent then
                                        local PlayerSize = GetPlayerSize() + (Ring.Size.Y / 2)
                                        local ShieldPosition = Vector3.new(Ring.Position.X, Ring.Position.Y + PlayerSize, Ring.Position.Z)
                                        TempStop = true
                                        CanTarget = false
                                        while CheckShield.Parent do
                                            PlayerRoot.CFrame = CFrame.new(ShieldPosition)
                                            task.wait()
                                        end
                                        TempStop = false
                                        CanTarget = true
                                    end
                                end
                                task.wait()
                            end
                            task.wait(.5)
                        end
                    end
                end)
                if not Success then
                    SaveErrorToFile("SHIELD TELEPORT", Result)
                end
            end)
        else
            PlayerRoot.CanCollide = true
            for Part, PartData in TeleportParts do
                if Part and Part.Parent then
                    Part.Size = PartData.OriginalSize
                    Part.CanCollide = PartData.OriginalCollision
                    Part.Position = PartData.OriginalLocation
                end
            end
            if SV.PlayerCamera and SV.PlayerCamera.Parent and PlayerRoot == SV.PlayerCamera.Parent then
                workspace.CurrentCamera.CameraSubject = SV.PlayerCamera
            else
                workspace.CurrentCamera.CameraSubject = PlayerRoot:WaitForChild("Part", math.huge)
            end
            SV.Autofarm = nil
        end
    end)
end
if not IsMainMenu then
    Toggles.CollectDropToggle:OnChanged(function(ChangedValue) -- collect drops
        if StringPlaceID == "6510868181" then
            return
        end
        if ChangedValue then
            SV.CollectDrops = true
            if SV.CanRequire and EF.Hook and EF.NewClosure then
                local rDrops = require(Drops)
                CreateHookOnFunction(rDrops.DropStarterpassExp, true)
                CreateHookOnFunction(rDrops.DropBattlepassExp, true)
                CreateHookOnFunction(rDrops.DropHealthOrb, true)
                CreateHookOnFunction(rDrops.SpawnCoinsLocal, true)
            end
            for CoinID, SpawnTime in SV.Drops do
                if time() < SpawnTime+120 then
                    Remotes:WaitForChild("Drops_CoinEvent", math.huge):FireServer(CoinID)
                end
            end
            table.clear(SV.Drops)
            CollectCoins()
        else
            SV.CollectDrops = false
            if SV.CanRequire and EF.Hook and EF.NewClosure then
                local rDrops = require(Drops)
                CreateHookOnFunction(rDrops.DropStarterpassExp, false)
                CreateHookOnFunction(rDrops.DropBattlepassExp, false)
                CreateHookOnFunction(rDrops.DropHealthOrb, false)
                CreateHookOnFunction(rDrops.SpawnCoinsLocal, false)
            end
        end
    end)
end
if IsDungeon then
    local PetKillaura
    local PetKillauraChanged
    Toggles.PetKillauraToggle:OnChanged(function(ChangedValue) -- use pet skill
        local TimeActivated = os.clock()
        PetKillauraChanged = CheckForCharacter(TimeActivated)
        if TimeActivated ~= PetKillauraChanged then
            return
        end

        if ChangedValue then
            PetKillaura = true
            if SV.CanRequire then
                local Success, Result = pcall(function()
                    local UseSkill = Remotes:WaitForChild("PetSkills_UseSkill", math.huge)
                    local PetSkill = GetPlayerPet()

                    ConnectionTable["ConnectCharacter"] = PlayerCharacter.ChildAdded:Connect(function(NewChild)
                        if NewChild.Name == "PetData" then
                            PetSkill = GetPlayerPet()
                        end
                    end)

                    local CAttack = Remotes:WaitForChild("Combat_Attack", math.huge)
                    local AttackArgs = {
                        Ranged = function(Skill, AttackPosition)
                            CAttack:FireServer(Skill, AttackPosition, nil, AntiCheatNumber)
                        end,
                        Self = function()
                            UseSkill:FireServer(PlayerCharacter, PlayerRoot.Position)
                        end,
                        MobPosition = function(Skill, AttackPosition)
                            UseSkill:FireServer(PlayerCharacter, AttackPosition)
                        end
                    }
                    while PetKillaura and not KillSwitch do
                        for _, Attack in PetSkill.Skills do
                            if CurrentMob then
                                local AttackCooldown = Attack.Cooldown
                                if tick() - (Attack.LastUsed or 0) >= AttackCooldown+AddedDelay then
                                    local AttackType = Attack.Type
                                    local MobCollider = CurrentMob:FindFirstChild("Collider")
                                    if MobCollider then
                                        local AttackDistance = Attack.Distance
                                        local PlayerSurface = PlayerRoot:GetClosestPointOnSurface(MobCollider.Position)
                                        local MobSurface = MobCollider:GetClosestPointOnSurface(PlayerRoot.Position)
                                        local Distance = (PlayerSurface - MobSurface).Magnitude
                                        if Distance <= AttackDistance then
                                            local TpTime = CurrentMob:GetAttribute("T")
                                            if SV.Autofarm and IsBoss and not (TpTime and TpTime+0.2 < time()) then
                                                break
                                            end
                                            local FindAttackType = AttackArgs[AttackType]
                                            if FindAttackType then
                                                FindAttackType(Attack.Skill, MobSurface)
                                            else
                                                SV.PetKillaura = nil
                                                SaveErrorToFile("PET ATTACK TYPE", "invalid attack type or attack type not supported", AttackType)
                                                break
                                            end
                                            Attack.LastUsed = tick()
                                            if DelayPetAttacks then
                                                task.wait(DelayPetAttacks)
                                            end
                                        end
                                    end
                                end
                            end
                        end
                        task.wait(.1)
                    end
                end)
                if not Success then
                    local PetData = PlayerCharacter and PlayerCharacter:FindFirstChild("PetData")
                    if PetData and PetSkills and SV.CanRequire then
                        task.wait(.5)
                        local rPets = require(Pets)
                        local ItemName = PetData:GetAttribute("ItemName")
                        local PetName = ReplicatedStorage.PlayerEquips[PlayerName].Pet[ItemName]
                        local PetRef = rPets:GetPetSkillFromPetRef(PetName)
                        local SkillExists = PetSkills[tostring(PetRef)]
                        if SkillExists then
                            SkillExists = "pet skill is supported."
                        else
                            SkillExists = "skill data for " ..tostring(PetRef).. " was not found, skill not supported"
                        end
                        SaveErrorToFile("PET KILLAURA", Result, SkillExists)
                        return
                    end
                    SaveErrorToFile("PET KILLAURA", Result)
                end
            else
                local Success, Result = pcall(function()
                    local UseSkill = Remotes:WaitForChild("PetSkills_UseSkill", math.huge)
                    while PetKillaura and not KillSwitch do
                        if CurrentMob then
                            local MobCollider = CurrentMob:FindFirstChild("Collider", true)
                            if MobCollider then
                                UseSkill:FireServer(CurrentMob, MobCollider.Position)
                            end
                        end
                        task.wait(1)
                    end
                end)
                if not Success then
                    SaveErrorToFile("PET KILLAURA FALLBACK", Result)
                end
            end
        else
            DisconnectVariable("ConnectCharacter")
            PetKillaura = nil
        end
    end)
    local CheckForRejoin
    local RestartChanged
    Toggles.RestartStuckToggle:OnChanged(function(ChangedValue) -- stuck restart
        local TimeActivated = time()
        RestartChanged = TimeActivated
        CheckForCharacter()
        if not TimeActivated == RestartChanged then
            return
        end
        if ChangedValue then
            local Success, Result = pcall(function()
                ISV.LoggedDifficulty = GetDifficulty()
                CheckForRejoin = true
                RejoinLastDungeon(false)
                local CombatTimer = 0
                repeat
                    if not HoldForRealTime then
                        task.wait(1)
                        local Healthproperties = PlayerCharacter:FindFirstChild("HealthProperties", true)
                        local OutOfCombat = Healthproperties and Healthproperties:FindFirstChild("OutOfCombat", true)
                        if Healthproperties and OutOfCombat then
                            if OutOfCombat.Value == 0 then
                                CombatTimer += 1
                            else
                                CombatTimer = 0
                            end
                        end
                        if CombatTimer >= StuckDelay then
                            KillSwitch = true
                            task.wait(2)
                            task.spawn(function()
                                RejoinLastDungeon(true)
                            end)
                            break
                        end
                    end
                    task.wait(.1)
                until not CheckForRejoin
            end)
            if not Success then
                SaveErrorToFile("RESTART STUCK", Result)
            end
        else
            CheckForRejoin = nil
        end
    end)
    local DodgeAttacks
    local DodgeChanged
    Toggles.DodgeLethalToggle:OnChanged(function(ChangedValue) -- dodge lethal damage
        local TimeActivated = os.clock()
        DodgeChanged = CheckForCharacter(TimeActivated)
        if TimeActivated ~= DodgeChanged then
            return
        end
        if ChangedValue and Class.Distance == "Melee" then
            DodgeAttacks = true 
            local Success, Result = pcall(function()
                local LingeringMobAttacks = {
                    "FireBase", "FireRings", "PoisonRings", "PoisonMeteorSpecialMedium", "MeteorSpecialSuper"
                }
                local LethalAttacks = {
                    ["DownwardIceFire"] = {AttackLength = 5.9, Delay = 1.5, AttackName = "downward ice"},
                    ["JumpAttack"] = {AttackLength = 2.5, Delay = 2, AttackName = "jump"},
                    ["Howl"] = {AttackLength = 4.2, Delay = 3.5, AttackName = "howl"},
                    ["DarkOrbAttack"] = {AttackLength = 8.2, Delay = 7.5, AttackName = "dark orb"},
                    ["WingFlap"] = {AttackLength = 6, Delay = 1, AttackName = "wing flap"},
                    ["Flyby"] = {AttackLength = 15, Delay = 0, AttackName = "flyby"},
                    ["FlybyX3"] = {AttackLength = 23, Delay = 0, AttackName = "long flyby"},
                    ["EggBomb"] = {AttackLength = 10, Delay = 3, AttackName = "egg bombs"},
                    ["SlamJump"] = {AttackLength = 5, Delay = 1, AttackName = 'slam jump'},
                    ["PrismSlam"] = {AttackLength = 3, Delay = 2, AttackName = "prism slam" }
                }
                while DodgeAttacks and not KillSwitch do
                    if CurrentMob then
                        local MobProperties = CurrentMob:FindFirstChild("MobProperties")
                        if MobProperties then
                            local CurrentAttack = MobProperties and MobProperties:FindFirstChild("CurrentAttack")
                            if (CurrentAttack and CurrentAttack.Value ~= "") then
                                local AttackToDodge = LethalAttacks[CurrentAttack.Value] or false
                                if AttackToDodge then
                                    DodgeCurrentAttack(AttackToDodge.Delay, AttackToDodge.AttackLength-AttackToDodge.Delay, AttackToDodge.AttackName)
                                end
                            end
                        end
                    end
                    for Index, LingeringAttack in LingeringMobAttacks do
                        local CheckAttack = Workspace:FindFirstChild(LingeringAttack)
                        if CheckAttack then
                            if Workspace:FindFirstChild("AnubisRing") or Workspace:FindFirstChild("AnubisRingPurple") then
                                break
                            end
                            local IsVane = Mobs:FindFirstChild("VaneAetherDragon") or Mobs:FindFirstChild("EVENTBOSSVane")
                            local SafeDistance = Vector3.new(PlayerRoot.Position.X+1000, PlayerRoot.Position.Y+1000, PlayerRoot.Position.Z)
                            if IsVane then
                                SafeDistance = Vector3.new(PlayerRoot.Position.X, PlayerRoot.Position.Y+1000, PlayerRoot.Position.Z)
                            end
                            TempStop = true
                            repeat
                                PlayerRoot.CFrame = CFrame.new(SafeDistance)
                                TeleportStandPart()
                                if not CheckAttack.Parent then
                                    break
                                end 
                                task.wait()
                            until not DodgeAttacks or KillSwitch
                            TempStop = false
                        end
                    end
                    task.wait(.1)
                end
            end)
            if not Success then
                SaveErrorToFile("DODGE LETHAL DAMAGE", Result)
            end
        else
            DodgeAttacks = nil
        end
    end)
end
if not IsMainMenu then
    Toggles.AutoPrestigeToggle:OnChanged(function(ChangedValue)
        if ChangedValue then
            if ISV.PlayerLevel >= 160 and ISV.PlayerPrestige < 4 then
                local Successm, Result = pcall(function()
                    KillSwitch = true
                    Library:Notify("Prestiging...", 5)
                    task.wait(5)
                    local PrestigeFile = "AVH/" ..LocalPlayer.Name.. "_Prestige.txt"
                    if isfile(PrestigeFile) and StringPlaceID == "4310463616" and not IsDungeon then
                        delfile(PrestigeFile)
                        Remotes:WaitForChild("Profile_Prestige"):FireServer()
                        task.wait(1)
                        ReplayDungeonLoop(1, 5)
                    else
                        if not isfile(PrestigeFile) then
                            writefile(PrestigeFile, "haha txt file")
                        end
                        Remotes:WaitForChild("Teleport_TeleportToHub", math.huge):FireServer(13)
                    end
                end)
            end
        end
    end)
end
end -- for unloaded general tab
if not SV.EventTab then -- for unloaded event tab
SetGlobal("event stuff")
if IsDungeon then
    local CollectBuffs
    Toggles.CollectBuffToggle:OnChanged(function(ChangedValue)
        if ChangedValue then
            CollectBuffs = true
            while CollectBuffs and not KillSwitch do
                if SV.SelectedOrbs then
                    for Index, Orb in SV.SelectedOrbs do
                        if not Orb then
                            continue
                        end
                        local FoundOrb = Workspace:FindFirstChild(Orb)
                        if FoundOrb then
                            TeleportToOrb(FoundOrb)
                        end
                        task.wait()
                    end
                end
                task.wait(1)
            end
        else
            CollectBuffs = nil
        end
    end)
end
if not IsMainMenu then
    local ClaimingBattlepass = false
    Toggles.AutoClaimBattlepass:OnChanged(function(ChangedValue)
        if ChangedValue then
            if SV.CanRequire then
                if ClaimingBattlepass then
                    return
                else
                    ClaimingBattlepass = true
                end
                local rBattlepass = require(Battlepass)
                local RedeemedItem = Remotes:WaitForChild("Battlepass_RedeemedItem", math.huge)
                local RedeemItem = Remotes:WaitForChild("Battlepass_RedeemItem", math.huge)
                local HasPremiumTrack = Remotes:WaitForChild("Battlepass_HasPremium", math.huge):InvokeServer()

                local FreeClaimed, PaidClaimed = false
                local LastFree, LastPaid = -1

                if not HasPremiumTrack then
                    PaidClaimed = true
                end

                local function ClaimRank(Rank, Paid)
                    local ClaimStart = time() + 3
                    if not Paid then
                        repeat
                            if time() > ClaimStart then
                                break
                            end
                            RedeemItem:FireServer(Rank)
                            task.wait()
                        until RedeemedItem:InvokeServer(Rank)
                    else
                        repeat
                            if time() > ClaimStart then
                                break
                            end
                            RedeemItem:FireServer(Rank, true)
                            task.wait()
                        until RedeemedItem:InvokeServer(Rank, true)
                    end
                end

                repeat
                    local Tracks = { Remotes:WaitForChild("Battlepass_GetItemRanks", math.huge):InvokeServer() }
                    for Track = 1, #Tracks do
                        local Rank = Tracks[Track]
                        local NextTier = rBattlepass:FindNextItemTier(Tracks[Track])
                        if Track == 1 and not FreeClaimed then
                            if Rank == 0 or Rank ~= LastFree then
                                ClaimRank(NextTier)
                                LastFree = Rank
                            else
                                FreeClaimed = true
                            end
                        end
                        if Track == 2 and not PaidClaimed then
                            if Rank == 0 or Rank ~= LastPaid then
                                ClaimRank(NextTier, true)
                                LastPaid = Rank
                            else
                                PaidClaimed = true
                            end
                        end
                        task.wait()
                    end
                    task.wait()
                until FreeClaimed and PaidClaimed
                ClaimingBattlepass = false
            else
                Library:Notify("Your executor doesn't support this option")
            end
        end
    end)
end
end -- for unloaded event tab

if not SV.ClassesTab then -- for unloaded classes tab
SetGlobal("class tab functions")
if IsDungeon then
    local ClassBuffs
    Toggles.GeneralClassBuffToggle:OnChanged(function(ChangedValue) -- general class buffs
        if ChangedValue then
            ClassBuffs = true
            local AttackBuff = Remotes:WaitForChild("Skillset_DualWielder_AttackBuff", math.huge)
            local AggroDraw = Remotes:WaitForChild("Skillset_Guardian_AggroDraw", math.huge)
            while ClassBuffs and not KillSwitch do
                if IsAliveMobs > 0 then
                    AttackBuff:FireServer()
                    AggroDraw:FireServer()
                end
                task.wait(1)
            end
        else
            ClassBuffs = nil
        end
    end)
    local MolBuff
    Toggles.MoLBarrierToggle:OnChanged(function(ChangedValue) -- mol barrier
        if ChangedValue then
            local Success, Result = pcall(function()
                if SV.PlayerClass == "MageOfLight" then
                    MolBuff = true
                    local Barrier = Remotes:WaitForChild("Skillset_MageOfLight_Barrier")
                    while MolBuff do
                        if KillSwitch then
                            break
                        end
                        local AllPlayers = Players:GetChildren()
                        for _, BarrierAllPlayers in AllPlayers do
                            if BarrierAllPlayers.Name ~= PlayerName then
                                Barrier:FireServer(BarrierAllPlayers)
                            end
                            task.wait()
                        end
                        task.wait(2)
                    end
                end
            end)
            if not Success then
                SaveErrorToFile("MAGE OF LIGHT BARRIER", Result)
            end
        else
            MolBuff = nil
        end
    end)
    local DemonBuff
    Toggles.DemonBloodBindingToggle:OnChanged(function(ChangedValue) -- demon blood binding
        if ChangedValue then
            local Success, Result = pcall(function()
                if SV.PlayerClass == "Demon" then
                    DemonBuff = true
                    local BloodBinding = Remotes:WaitForChild("Skillset_Demon_BloodBinding")
                    while DemonBuff do
                        if KillSwitch then
                            break
                        end
                        if IsAliveMobs > 0 and CurrentMob then
                            BloodBinding:FireServer()
                            task.wait(7)
                        end
                        task.wait(.5)
                    end
                end
            end)
            if not Success then
                SaveErrorToFile("DEMON BLOOD BINDING", Result)
            end
        else
            DemonBuff = nil
        end
    end)
    local StormcallerBuff
    Toggles.StormcallerSuperchargeToggle:OnChanged(function(ChangedValue) -- stormcaller supercharge
        if ChangedValue then
            local Success, Result = pcall(function()
                if SV.PlayerClass == "Stormcaller" then
                    StormcallerBuff = true
                    local Supercharge = Remotes:WaitForChild("Skillset_Stormcaller_Supercharge", math.huge)
                    while StormcallerBuff do
                        if KillSwitch then
                            break
                        end
                        if IsAliveMobs > 0 then
                            Supercharge:FireServer()
                            task.wait(8)
                        end
                        task.wait(.5)
                    end
                end
            end)
            if not Success then
                SaveErrorToFile("STORMCALLER SUPERCHARGE", Result)
            end
        else
            StormcallerBuff = true
        end
    end)
end
end -- for unloaded classes tab

if not SV.DungeonsTab then -- for unloaded dungeons tab
SetGlobal("dungeon tab functions")
if IsDungeon then
    Toggles.CollectChestToggle:OnChanged(function(ChangedValue) -- collect chests
        if ChangedValue then
            if IsMissionOver() then
                CollectChests()
                return
            end
            if IsTower then
                SV.TowerChestDelay = true
                SV.CollectChests = true
                local OpenChest = Remotes:WaitForChild("Chests_OpenChest", math.huge)
                local CheckChest = Remotes:WaitForChild("Chests_CheckCondition", math.huge)
                for _, ChestID in SV.Chests do
                    if CheckChest:InvokeServer(ChestID) then
                        OpenChest:FireServer(ChestID)
                    end
                end
                table.clear(SV.Chests)
                CollectTowerChests()
            else
                SV.CollectDungeonChest = true
            end
        else
            DisconnectVariable("ConnectChests")
            SV.CollectDungeonChest = nil
            SV.TowerChestDelay = nil
        end
    end)
    Toggles.HighestDungeonToggle:OnChanged(function(ChangedValue)
        if ChangedValue then
            task.spawn(EquipNewItemAdded)
            SV.AutoLeveling = true
            if IsMissionOver() then
                ClaimAllQuests()
            end
        else
            DisconnectVariable("ConnectEquipNewItems")
            EquipInProgress = 0
            SV.AutoLeveling = nil
        end
    end)
    Toggles.ReplayMissionToggle:OnChanged(function(ChangedValue) -- replay dropdown
        if ChangedValue then
            SV.ReplayMission = true
            if IsMissionOver() then
                RestartDungeon()
                return
            end
        else
            SV.ReplayMission = nil
        end
    end)
    Toggles.ReplayInfiniteTowerToggle:OnChanged(function(ChangedValue) -- replay inf tower
        if ChangedValue then
            local ReplicateTowerFloor = ReplicatedStorage:FindFirstChild("ReplicateTowerFloor")
            if ReplicateTowerFloor then
                ConnectionTable["ConnectInfTower"] = ReplicateTowerFloor.Changed:Connect(function(NewFloor)
                    if (NewFloor >= RestartAtFloor+1) then
                        Library:Notify("Sending restart")
                        RestartDungeon(true)
                    end
                end)
            end
            if GetLives() == 0 then
                RestartDungeon(true)
            end
        else
            DisconnectVariable("ConnectInfTower")
        end
    end)
end
end -- for unloaded dungeons tab

if not SV.GuildTab then
SetGlobal("guild tab functions")
if IsDungeon then
    local GuildWait
    local PreviousWaitPosition
    local WaitNotification
    local WaitChanged
    Toggles.WaitTimeToggle:OnChanged(function(ChangedValue) -- wait for legit time
        local TimeActivated = os.clock()
        WaitChanged = CheckForCharacter(TimeActivated)
        if TimeActivated ~= WaitChanged then
            return
        end

        if ChangedValue then
            GuildWait = true
            local GuildTimePassed = 0
            local Success, Result = pcall(function()
                local DungeonWaitTime = 120
                for DungeonIndex, Dungeon in SV.DungeonListTable do
                    if Dungeon.DungeonID == ISV.MissionId then
                        DungeonWaitTime = Dungeon.DungeonDelay
                        break
                    end
                end

                local MissionStart = Workspace:FindFirstChild("MissionStart", true)
                local StartGateTime = 0
                if MissionStart then
                    MissionStart:PivotTo(CFrame.new(PlayerRoot.Position))
                    StartGateTime = 5
                end

                HoldForRealTime = true
                task.wait(.2)
                local GuildWaitPosition = Vector3.new(PlayerRoot.Position.X+25000, PlayerRoot.Position.Y+25000, PlayerRoot.Position.Z)
                local PreviousWaitPosition = PlayerRoot.Position
                PlayerRoot.CFrame = CFrame.new(GuildWaitPosition)
                TeleportStandPart()
                local TimeToWait = DungeonWaitTime + (SV.AddedGuildTime or 0) + StartGateTime
                WaitNotification = Library:Notify("Waiting for legit time", TimeToWait)

                local StartTime = time() + TimeToWait
                while GuildWait do
                    if KillSwitch then
                        break
                    end
                    if time() >= StartTime then
                        HoldForRealTime = false
                        PlayerRoot.CFrame = CFrame.new(PreviousWaitPosition)
                        TeleportStandPart()
                        PreviousWaitPosition = nil
                        break
                    end
                    PlayerRoot.CFrame = CFrame.new(GuildWaitPosition)
                    TeleportStandPart()
                    task.wait(.1)
                end
            end)
            if not Success then
                SaveErrorToFile("WAIT FOR LEGIT TIME", Result)
            end
        else
            GuildWait = nil
            HoldForRealTime = false
            if WaitNotification then
                WaitNotification:Destroy()
                WaitNotification = nil
            end
            if PreviousWaitPosition then
                PlayerRoot.CFrame = CFrame.new(PreviousWaitPosition)
            end
            TeleportStandPart()
        end
    end)
    Toggles.DoAllDungeonsToggle:OnChanged(function(ChangedValue) -- do all dungeons
        if ChangedValue then
            Library:Notify("Doing all dungeons", 10)
            SV.DoingGuildDungeon = true
        else
            SV.DoingGuildDungeon = nil
        end
    end)
    local InfNotification
    local InfDelay
    local InfWait
    local InfChanged
    Toggles.DelayInfFloorToggle:OnChanged(function(ChangedValue) -- delay inf tower
        local TimeActivated = os.clock()
        InfChanged = CheckForCharacter(TimeActivated)
        if TimeActivated ~= InfChanged then
            return
        end

        if ChangedValue then
            InfWait = true
            InfDelay = InfDelay or 25
            local Success, Result = pcall(function()
                if ISV.MissionId == 38 then
                    local DungeonScript = ReplicatedStorage:WaitForChild("MissionScripts", math.huge):FindFirstChildWhichIsA("ModuleScript")
                    if DungeonScript then
                        local IsBossFloor
                        ConnectionTable["UpdateMobTracker"] = DungeonScript:WaitForChild("UpdateMobTracker", math.huge).OnClientEvent:Connect(function(KilledMobs, TotalMobs)
                            if TotalMobs < 10 then
                                IsBossFloor = true
                            else
                                IsBossFloor = false
                                return
                            end
                            if KilledMobs == TotalMobs then
                                InfDelay = InfDelay + SV.IncrementInfiniteDelay
                                IsBossFloor = false
                            end
                        end)
                        ConnectionTable["UpdateTowerFloor"] = DungeonScript:WaitForChild("UpdateTowerFloor", math.huge).OnClientEvent:Connect(function(CurrentFloor)
                            HoldForRealTime = true
                            local GuildWaitPosition = Vector3.new(PlayerRoot.Position.X+25000, PlayerRoot.Position.Y+25000, PlayerRoot.Position.Z)
                            local PreviousPosition = PlayerRoot.Position
                            InfNotification = Library:Notify("Delaying floor", InfDelay)

                            local StartTime = time() + InfDelay
                            while InfWait do
                                if KillSwitch then
                                    break
                                end
                                if IsBossFloor or time() >= StartTime then
                                    if InfNotification then
                                        InfNotification:Destroy()
                                        InfNotification = nil
                                    end
                                    HoldForRealTime = false
                                    PlayerRoot.CFrame = CFrame.new(PreviousPosition)
                                    TeleportStandPart()
                                    break
                                end
                                PlayerRoot.CFrame = CFrame.new(GuildWaitPosition)
                                TeleportStandPart()
                                task.wait(.1)
                            end
                            HoldForRealTime = false
                        end)
                    end
                end
            end)
            if not Success then
                SaveErrorToFile("DELAY INF TOWER FLOORS", Result)
            end
        else
            if InfNotification then
                InfNotification:Destroy()
                InfNotification = nil
            end
            InfWait = nil
            DisconnectVariable("UpdateMobTracker")
            DisconnectVariable("UpdateTowerFloor")
        end
    end)
    Toggles.GuildQuestToggle:OnChanged(function(ChangedValue) -- claim guild quests
        if ChangedValue then
            if not SV.CanRequire then
                Library:Notify("Your executor doesn't support claiming guild quests", 3)
                return
            end
            SV.ClaimGuildQuests = true
        else
            SV.ClaimGuildQuests = nil
        end
    end)
end
end -- for unloaded guild tab

if not SV.ShopsTab then -- for unloaded shops tab
SetGlobal("shop tab functions")
if not IsMainMenu then
    local AutoHatch
    Toggles.AutoHatchEggToggle:OnChanged(function(ChangedValue) -- auto hatch eggs
        if ChangedValue then
            AutoHatch = true
            local Success, Result = pcall(function()
                local PetSlot = ReplicatedStorage.PlayerEquips[PlayerName].Pet
                local EquipItem = Remotes:WaitForChild("Inventory_EquipItem", math.huge)
                local Hatch = Remotes:WaitForChild("Pets_Hatch", math.huge)
                local pItems = ProfileInventory.Items
                repeat
                    local TableReference = SV.SelectedEggItem
                    if not TableReference then
                        Library:Notify("No egg is selected", 3)
                        task.wait(3)
                        if not AutoHatch then
                            break
                        end
                        continue
                    end
                    local CurrentPet = PetSlot:FindFirstChildWhichIsA("Folder")
                    if CurrentPet and string.find(CurrentPet.Name, "Egg") then
                        task.wait(.1)
                        continue
                    end
                    task.wait(SV.HatchDelay)
                    if not BuyFromEggShop(TableReference.CurrencyType, TableReference.InternalName, TableReference.CoinPrice, TableReference.VisualName) then
                        Library:Notify("You do not have enough gold", 3)
                        task.wait(3)
                        if not AutoHatch then
                            break
                        end
                        continue
                    else
                        local BoughtEgg = pItems:WaitForChild(TableReference.InternalName, 5)
                        if BoughtEgg then
                            EquipItem:FireServer(BoughtEgg, PetSlot)
                            repeat
                                task.wait()
                            until PetSlot:FindFirstChild(TableReference.InternalName)
                            Hatch:FireServer()
                        end
                    end
                    task.wait()
                until not AutoHatch
            end)
            if not Success then
                SaveErrorToFile("AUTO HATCH", Result)
            end
        else
            AutoHatch = nil
        end
    end)
    local AutoHatchInventory
    Toggles.AutoHatchInventoryEggToggle:OnChanged(function(ChangedValue) -- auto hatch inventory  eggs
        if ChangedValue then
            AutoHatchInventory = true
            local Success, Result = pcall(function()
                local EggTable = {}
                for Index, Egg in SV.EggList do
                    EggTable[Egg] = true
                end
                local PetSlot = ReplicatedStorage.PlayerEquips[PlayerName].Pet
                local EquipItem = Remotes:WaitForChild("Inventory_EquipItem", math.huge)
                local Hatch = Remotes:WaitForChild("Pets_Hatch", math.huge)
                local pItems = ProfileInventory.Items
                repeat
                    local CurrentPet = PetSlot:FindFirstChildWhichIsA("Folder")
                    if CurrentPet and CurrentPet.Parent and EggTable[CurrentPet.Name] then
                        task.wait(.1)
                        continue
                    end
                    local HatchingPet = false
                    for Index, Item in pItems:GetChildren() do
                        if Item and Item.Parent and EggTable[Item.Name] then
                            task.wait(SV.HatchDelay)
                            EquipItem:FireServer(Item, PetSlot)
                            local EquippedEgg = PetSlot:WaitForChild(Item.Name, 5)
                            if EquippedEgg then
                                task.wait(.5)
                                Hatch:FireServer()
                                task.wait(5)
                                HatchingPet = true
                                break
                            end
                        end
                    end
                    if not HatchingPet then
                        task.wait(5)
                    end
                    task.wait()
                until not AutoHatchInventory
            end)
            if not Success then
                SaveErrorToFile("INVENTORY HATCH", Result)
            end
        else
            AutoHatchInventory = nil
        end
    end)
end
end -- for unloaded shops tab
task.wait()

if not SV.MiscellaneousTab then -- for unloaded miscellaneous tab
SetGlobal("misc tab functions")
if IsDungeon then
    SV.PlayerCamera = Camera.CameraSubject
    local CameraChanged
    Toggles.MobCameraToggle:OnChanged(function(ChangedValue) -- mob camera
        local TimeActivated = os.clock()
        CameraChanged = CheckForCharacter(TimeActivated)
        if TimeActivated ~= CameraChanged then
            return
        end

        if ChangedValue then
            task.spawn(function()
                Toggles.NoclipCameraToggle:SetValue(true)
            end)
            IsMobCamera = true
        else
            IsMobCamera = false
            task.wait(.1)
            if SV.PlayerCamera and SV.PlayerCamera.Parent and PlayerRoot == SV.PlayerCamera.Parent then
                workspace.CurrentCamera.CameraSubject = SV.PlayerCamera
            else
                workspace.CurrentCamera.CameraSubject = PlayerRoot:WaitForChild("Part", math.huge)
            end
        end
    end)
end
if not IsMainMenu then
    Toggles.DamageNumbersToggle:OnChanged(function(ChangedValue) -- remove damage numbers
        if SV.CanRequire and EF.Hook and EF.ClearHook and EF.NewClosure and EF.CheckHook then
            local Success, Result = pcall(function()
                local RenderDamageNumber = require(Effects).RenderDamageNumber
                if ChangedValue then
                    CreateHookOnFunction(RenderDamageNumber, true)
                else
                    CreateHookOnFunction(RenderDamageNumber, false)
                end
            end)
            if not Success then
                SaveErrorToFile("REMOVE DAMAGE NUMBERS", Result)
            end
        else
            local Success, Result = pcall(function()
                local DamageNumbers = Remotes:FindFirstChild("Effects_RenderDamageNumber")
                if ChangedValue and DamageNumbers then
                    SV.RemovedDamageNumbers = true
                    DamageNumbers:Destroy()
                    DamageNumbers = nil
                else
                    if SV.RemovedDamageNumbers then
                        Library:Notify("Rejoin to see damage numbers", 5)
                    end
                end
            end)
            if not Success then
                SaveErrorToFile("REMOVE DAMAGE NUMBERS FALLBACK", Result)
            end
        end
    end)
    Toggles.DamageFlashToggle:OnChanged(function(ChangedValue) -- hide damage flash
        if ChangedValue then
            SharedAssets.Combat.HitHighlight.Enabled = false
        else
            SharedAssets.Combat.HitHighlight.Enabled = true
        end
    end)
    Toggles.DeathEffectToggle:OnChanged(function(ChangedValue) -- hide damage flash
        if SV.CanRequire and EF.Hook and EF.ClearHook and EF.NewClosure and EF.CheckHook then
            local Success, Result = pcall(function()
                local DoEffect = require(Effects).DoEffect
                if ChangedValue then
                    local OldFunction
                    OldFunction = EF.Hook(DoEffect, EF.NewClosure(function(a, Effect, ...)
                        if Effect == "DeathEffect" then
                            return
                        else
                            return OldFunction(a, Effect, ...)
                        end
                    end))
                else
                    CreateHookOnFunction(DoEffect, false)
                end
            end)
            if not Success then
                SaveErrorToFile("REMOVE DEATH EFFECTS", Result)
            end
        else
            local Success, Result = pcall(function()
                if ChangedValue then
                    SV.RemovedDeathEffects = true
                    local DeathEffect = Effects.EffectScripts:FindFirstChild("DeathEffect")
                    if DeathEffect then
                        DeathEffect:Destroy()
                        DeathEffect = nil
                    end
                else
                    if SV.RemovedDeathEffects then
                        Library:Notify("Rejoin to see death effects", 5)
                    end
                end
            end)
            if not Success then
                SaveErrorToFile("REMOVE DEATH EFFECTS FALLBACK", Result)
            end
        end
    end)
    Toggles.KnockdownToggle:OnChanged(function(ChangedValue) -- stops player from being knocked down
        if SV.CanRequire and EF.Hook and EF.ClearHook and EF.NewClosure and EF.CheckHook then
            local Success, Result = pcall(function()
                local Knockdown = require(Client.Actions).Knockdown
                if ChangedValue then
                    CreateHookOnFunction(Knockdown, true)
                else
                    CreateHookOnFunction(Knockdown, false)
                end
            end)
            if not Success then
                SaveErrorToFile("DISABLE KNOCKDOWN", Result)
            end
        end
    end)
end
if IsWorld then
    Toggles.WaystoneToggle:OnChanged(function(ChangedValue)
        local Success, Result = pcall(function()
            if ChangedValue then
                SV.WaystonesHidden = true
                ConnectionTable["ConnectWaystones"] = PlayerGui.ChildAdded:Connect(function(AddedChild)
                    if AddedChild.Parent and AddedChild.Name == "WaystoneDiscoveryIcon" then
                        AddedChild.PlayerToHideFrom = LocalPlayer
                    end
                end)
                for Index, Gui in PlayerGui:GetChildren() do
                    if Gui.Name == "WaystoneDiscoveryIcon" then
                        Gui.PlayerToHideFrom = LocalPlayer
                    end
                end
            else
                if SV.WaystonesHidden then
                    DisconnectVariable("ConnectWaystones")
                    for Index, Gui in PlayerGui:GetChildren() do
                        if Gui.Parent and Gui.Name == "WaystoneDiscoveryIcon" then
                            Gui.PlayerToHideFrom = nil
                        end
                    end
                    SV.WaystonesHidden = nil
                end
            end
        end)
        if not Success then
            SaveErrorToFile("HIDE WAYSTONES", Result)
        end
    end)
end
if IsDungeon then
    Toggles.ShowEndTimeToggle:OnChanged(function(ChangedValue) -- display end time
        if ChangedValue then
            SV.ShowTime = true
            if IsMissionOver() then
                Library:Notify("Completed in " ..SV.DungeonCompletionTime)
            end
        else
            SV.ShowTime = nil
        end
    end)
end
if IsDungeon then
    local ProfilerGui
    local ShowAccountInfo
    Toggles.ProfilerToggle:OnChanged(function(ChangedValue) -- show account information
        if ChangedValue then
            ShowAccountInfo = true
            ProfilerGui = Library:AddDraggableLabel("account info")
            ProfilerGui:SetVisible(true)
            local Gold = PlayerProfile:WaitForChild("Currency"):WaitForChild("Gold")
            local Success, Result = pcall(function()
                repeat
                    ProfilerGui:SetText(string.format(
                        "Account: %*\nClass: %*\nGold %*\nCrystals: %*\nGuild: %*",
                        LocalPlayer.Name.. " ("..LocalPlayer.DisplayName..")",
                        ClassSkills[SV.PlayerClass].DisplayName,
                        FormatNumber(Gold.Value),
                        FormatNumber(Remotes.Crystals_GetCrystals:InvokeServer()),
                        GetGuild(LocalPlayer)
                    ))
                    task.wait(5)
                until not ShowAccountInfo
            end)
            if not Success then
                local GuildLog = GetGuild(LocalPlayer)
                if GuildLog ~= "❌" then
                    GuildLog = "Yes"
                else
                    GuildLog = "No"
                end
                SaveErrorToFile("DISPLAY ACCOUNT INFO", Result, string.format(
                    "P: %*, C: %*, G: %*, C: %*, G: %*",
                    string.gsub(LocalPlayer:GetFullName(), PlayerName, "LocalPlayer"),
                    ClassSkills[SV.PlayerClass].DisplayName,
                    FormatNumber(Gold.Value),
                    FormatNumber(Remotes.Crystals_GetCrystals:InvokeServer()),
                    GuildLog
                ))
            end
        else
            if ProfilerGui then
                ProfilerGui:Destroy()
                ProfilerGui = nil
            end
            ShowAccountInfo = nil
        end
    end)
end
local PreventAfk
Toggles.AFKToggle:OnChanged(function(ChangedValue) -- anti afk
    if ChangedValue then
        PreventAfk = true
        while PreventAfk do
            if KillSwitch then
                break
            end
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
            task.wait(10)
        end
    else
        PreventAfk = nil
    end
end)
if IsMainMenu then
    Toggles.MainMenuPlay:OnChanged(function(ChangedValue)
        if ChangedValue then
            if firesignal then
                local PlayButton = PlayerGui:WaitForChild("MainMenuGui", math.huge):WaitForChild("Main", math.huge):WaitForChild("Play", math.huge):WaitForChild("Play", math.huge)
                if not ChangedValue then
                    return
                end
                while not (KillSwitch or ScriptUnloaded) do
                    firesignal(PlayButton.MouseButton1Click)
                    task.wait(.5)
                end
            else
                Library:Notify("Your executor doesn't support this option")
            end
        end
    end)
end
if IsWorld then
    Toggles.AutoJoinDungeon:OnChanged(function(ChangedValue)
        if ChangedValue and ISV.PlayerLevel == 175 then
            ReplayDungeonLoop(1005, 6)
        end
    end)
end
if not IsMainMenu then
    Toggles.RemoveOtherPlayersToggle:OnChanged(function(ChangedValue) -- remove other players
        if ChangedValue then
            local CharacterFolder = Workspace:FindFirstChild("Characters")
            for _, CheckCharacters in CharacterFolder:GetChildren() do
                if CheckCharacters.Name == PlayerName then continue end

                CheckCharacters:Destroy()
                CheckCharacters = nil
            end
            ConnectionTable["ConnectCharacterFolder"] = CharacterFolder.ChildAdded:Connect(function(AddedCharacter)
                task.wait(0.1)
                if AddedCharacter.Name == PlayerName then return end
                
                AddedCharacter:Destroy()
                AddedCharacter = nil
            end)
        else
            DisconnectVariable("ConnectCharacterFolder")
        end
    end)
    Toggles.MobESPToggle:OnChanged(function(ChangedValue) -- mob esp
        if ChangedValue then
            for _, Mob in Mobs:GetChildren() do
                if Mob then
                    local Highlight = Instance.new("Highlight")
                    Highlight.FillTransparency = 0
                    Highlight.Parent = Mob
                end
            end
            ConnectionTable["ConnectMobFolder"] = Mobs.ChildAdded:Connect(function(NewMob)
                if NewMob then
                    local Highlight = Instance.new("Highlight")
                    Highlight.FillTransparency = 0
                    Highlight.Parent = NewMob
                end
            end)
        else
            DisconnectVariable("ConnectMobFolder")
            for _, MobFolder in Mobs:GetChildren() do
                local MobHighlight = MobFolder and MobFolder:FindFirstChild("Highlight", true)
                if MobHighlight then
                    MobHighlight:Destroy()
                    MobHighlight = nil
                end
            end
        end
    end)
    Toggles.NoclipCameraToggle:OnChanged(function(ChangedValue) -- noclip camera
        if ChangedValue then
            LocalPlayer.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
        else
            LocalPlayer.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Zoom
        end
    end)
    local JumpChanged
    Toggles.DisableAutoJumpToggle:OnChanged(function(ChangedValue) -- disable auto jump
        local TimeActivated = os.clock()
        JumpChanged = CheckForCharacter(TimeActivated)
        if TimeActivated ~= JumpChanged then
            return
        end
        if ChangedValue then
            PlayerCharacter.Humanoid.AutoJumpEnabled = false
        end
    end)
    ISV.RenderingScreen = MakeGuiElement("ScreenGui", {
        IgnoreGuiInset = true,
        DisplayOrder = -1,
    })
        MakeGuiElement("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, 0, 2, 0),
            Parent = ISV.RenderingScreen
        })
        MakeGuiElement("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            BackgroundTransparency = 1,
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(0.5, 0, 0.1, 0),
            TextColor3 = Color3.new(255, 255, 255),
            FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json"),
            Text = "3d rendering disabled",
            TextScaled = true,
            Parent = ISV.RenderingScreen
        })
    Toggles.DisableRenderingToggle:OnChanged(function(ChangedValue) -- disable rendering
        if IsDungeon then
            local Success, Result = pcall(function()
                if ChangedValue then
                    RunService:Set3dRenderingEnabled(false)
                    ISV.RenderingScreen.Parent = EF.HideGui() or CoreGui
                else
                    RunService:Set3dRenderingEnabled(true)
                    ISV.RenderingScreen.Parent = nil
                end
            end)
            if not Success then
                SaveErrorToFile("DISABLE RENDERING", Result)
            end
        end
    end)
    local SetUpFakeModel
    Toggles.PreventMobToggle:OnChanged(function(ChangedValue) -- stop rendering new things
        if SV.CanRequire and EF.Hook and EF.ClearHook and EF.NewClosure and EF.CheckHook then
            local Success, Result = pcall(function()
                local GetModel = require(ModelProvider).GetModel
                if ChangedValue then
                    local Shockball = SharedAssets.Effects.Models.Shockball
                    if not SetUpFakeModel then
                        if not Shockball:FindFirstChild("HumanoidRootPart") then
                            Shockball.Part.Color = Color3.fromRGB(255, 0, 0)
                            Shockball.Part.Material = "Neon"
                            Shockball.Part.Transparency = 0.7
                            Shockball.Part.Name = "HumanoidRootPart"
                        end
                        SetUpFakeModel = true
                    end

                    local ModelHook
                    ModelHook = EF.Hook(GetModel, EF.NewClosure(function(self, model)
                        if not string.find(model, "Pet") then
                            return Shockball:Clone()
                        else
                            return ModelHook(self, model)
                        end
                    end))
                else
                    CreateHookOnFunction(GetModel, false)
                end
            end)
            if not Success then
                SaveErrorToFile("PREVENT MODELS FROM LOADING", Result)
            end
        else
            local Success, Result = pcall(function()
                local GetModel = Remotes:FindFirstChild("ModelProvider_GetModel")
                if ChangedValue and GetModel then
                    SV.RemovedModels = true
                    GetModel:Destroy()
                    GetModel = nil
                else
                    if SV.RemovedModels then
                        Library:Notify("Rejoin to see assets", 5)
                    end
                end
            end)
            if not Success then
                SaveErrorToFile("PREVENT MODELS FROM LOADING FALLBACK", Result)
            end
        end
    end)
    Toggles.PreventEffectsToggle:OnChanged(function(ChangedValue)
        if SV.CanRequire and EF.Hook and EF.ClearHook and EF.NewClosure and EF.CheckHook then
            local Success, Result = pcall(function()
                local rEffects = require(Effects)
                if ChangedValue then
                    CreateHookOnFunction(rEffects.MakeProjectile, true)
                    CreateHookOnFunction(rEffects.DoEffect, true)
                    CreateHookOnFunction(rEffects.PlayAt, true)
                    CreateHookOnFunction(rEffects.EmitAt, true)
                else
                    CreateHookOnFunction(rEffects.MakeProjectile, false)
                    CreateHookOnFunction(rEffects.DoEffect, false)
                    CreateHookOnFunction(rEffects.PlayAt, false)
                    CreateHookOnFunction(rEffects.EmitAt, false)
                end
            end)
            if not Success then
                SaveErrorToFile("PREVENT NEW EFFECTS", Result)
            end
        else
            Library:Notify("Your executor doesn't support this option", 5)
        end
    end)
end
end -- for unloaded miscellaneous tab

if not SV.DiscordTab then
