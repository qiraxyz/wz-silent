SetGlobal("get rarity")
local function GetRarity(Item)
    if SV.Items then
        local ItemRef = SV.Items[Item.Name]
        if ItemRef.Type and (ItemRef.Type == "Pet" or ItemRef.Type == "Weapon" or ItemRef.Type == "Armor" or ItemRef.Type == "Charm") then
            local ItemRarity
            if ItemRef.Type == "Pet" then
                ItemRarity = ItemRef.Variants[Item:WaitForChild("Variant", 10).Value][4]
            else
                ItemRarity = ItemRef.Rarity
            end
            if ItemRef.Type == "Charm" then
                if ItemRarity == 5 then
                    return 5, 1
                else
                    return 4
                end
            end
            if ItemRarity == 7 then
                return 7
            elseif ItemRarity == 5 then
                return 5, 3
            elseif ItemRarity == 4 then 
                return 4, 2
            elseif ItemRarity == 3 then
                return 3, 1
            else
                return 2
            end
        else
            return "NotEquipment"
        end
    else
        task.wait(1.5)
        local Upgrade = Item:FindFirstChild("UpgradeLimit")
        if (Upgrade and Upgrade.Value == 20) then
            return 7
        elseif Item:FindFirstChild("Perk3") then
            return 5, 3
        elseif Item:FindFirstChild("Perk2") then
            return 4, 2
        elseif Item:FindFirstChild("Perk1") then
            return 3, 1
        elseif Uograde then
            return 2
        else
            return "NotEquipment"
        end
    end
end

SetGlobal("equip new item added")
local function EquipNewItemAdded()
    local Success, Result = pcall(function()
        local ScanInventory = ProfileInventory:WaitForChild("Items")
        local EquipSlots = {
            "Armor", "Primary", "Offhand"
        }
        local PlayerEquips = ReplicatedStorage.PlayerEquips[LocalPlayer.Name]
        local EquipItem = Remotes:WaitForChild("Inventory_EquipItem", math.huge)
        ConnectionTable["ConnectEquipNewItems"] = ScanInventory.ChildAdded:Connect(function(NewItem)
            local Success1, Result1 = pcall(function()
                EquipInProgress = EquipInProgress + 1
                task.wait(1)
                if ISV.Debug then
                    print("Checking equip: ", NewItem)
                end
                if not NewItem:FindFirstChild("Level") then
                    EquipInProgress = EquipInProgress - 1
                    return
                end
                for Index, Slot in EquipSlots do
                    if NewItem and NewItem.Parent and NewItem.Parent.Name ~= "Items" then
                        return  
                    end
                    local CheckSlot = PlayerEquips[Slot]
                    local NewItemLevel = NewItem:FindFirstChild("Level")
                    local OldItem = CheckSlot:FindFirstChildWhichIsA("Folder")
                    if NewItemLevel and OldItem then
                        OldItemLevel = OldItem:FindFirstChild("Level")
                        if OldItemLevel and (NewItemLevel.Value >= OldItemLevel.Value) then
                            if NewItemLevel.Value == OldItemLevel.Value then
                                local NewItemRarity = GetRarity(NewItem)
                                local OldItemRarity = GetRarity(OldItem)
                                if typeof(NewItemRarity) == "number" and typeof(OldItemRarity) == "number" and NewItemRarity > OldItemRarity then
                                    EquipItem:FireServer(NewItem, CheckSlot)
                                    continue
                                else
                                    continue
                                end
                            end
                            EquipItem:FireServer(NewItem, CheckSlot)
                        end
                    end
                end
                task.wait(1)
                EquipInProgress = EquipInProgress - 1
            end)
            if not Success1 then
                SaveErrorToFile("SCAN ITEM TO EQUIP", tostring(Result1), NewItem)
            end
        end)
    end)
    if not Success then
        SaveErrorToFile("EQUIP NEW ITEM", Result)
    end
end

SetGlobal("get player size")
local function GetPlayerSize()
    return PlayerCollider.Size.Y / 2 or 0
end

SetGlobal("collect coins")
local function CollectCoins()
    CheckForCharacter()
    if SV.CanRequire and debug and getupvalue then
        local Success, Result = pcall(function()
            local rDrops = debug.getupvalue(require(Drops).Start, 6)
            local CoinEvent = Remotes:WaitForChild("Drops_CoinEvent", math.huge)
            for DropIndex, CoinDrop in rDrops do
                CoinDrop.model:Destroy()
                CoinDrop.followPart:Destroy()
                CoinEvent:FireServer(CoinDrop.id)
            end
        end)
        if not Success then
            SaveErrorToFile("COLLECT DROP", Result)
        end
    else
        local Success, Result = pcall(function()
            local CoinFolder = Workspace:WaitForChild("Coins", math.huge)
            local PlayerSize = GetPlayerSize()
            for _, CoinChild in CoinFolder:GetChildren() do
                if CoinChild:IsA("Part") then
                    while CoinChild.Parent do
                        CoinChild.CanCollide = false
                        CoinChild.Anchored = true
                        CoinChild.CFrame = CFrame.new(PlayerRoot.Position.X, PlayerRoot.Position.Y-GetPlayerSize(), PlayerRoot.Position.Z)
                        task.wait(0.1)
                    end
                end
            end
        end)
        if not Success then
            SaveErrorToFile("COLLECT DROP FALLBACK", Result)
        end
    end
end

SetGlobal("get guild")
local function GetGuild(Player)
    return Player:GetAttribute("GuildTag") or "❌"
end

local function IsTowerEgg(Item)
    if Item and Item.Name and SV.TowerEggList and SV.TowerEggList[Item.Name] then
        return true
    end
end

SetGlobal("sell item")
local function SellItem(Item, SellContext)
    if ISV.Debug then
        if SellContext then
            warn(SellContext)
        else
            warn("Selling item: ", Item.Name)
        end
    end
    local Success, Result = pcall(function()
        Remotes:WaitForChild("Drops_SellItems", math.huge):InvokeServer({Item})
        if Library then
            Library:Notify("<font color='#FCCE7E'>Sold item:</font> " ..tostring(Item), 1)
        end
        SellItemCheck = SellItemCheck - 1
    end)
    if not Success then
        SaveErrorToFile("SELL", Result)
    end
end

SetGlobal("buy from local shop")
local function BuyFromLocalShop(ShopData, PurchaseData)
    local IsDebug = ISV.Debug
    if not PurchaseData then
        Library:Notify("No item selected")
        return
    end
    local Currency = ShopData.ShopInfo.Currency
    local ShopName = ShopData.ShopInfo.ShopName
    local Item = PurchaseData.InternalName
    local ItemName = PurchaseData.VisualName
    local ItemPrice = PurchaseData.CoinPrice
    if IsDebug then
        print(string.format(
            "AVH: attempting to buy %* (%*) for %*",
            ItemName, Item, ItemPrice
        ))
    end
    if not (Item and ItemPrice and ItemName) then
        if IsDebug then
            warn(string.format(
                "AVH: purchase failed, do these variables exist?\nItem name: %*\nInternal name: %*\nItem price: %*",
                    ItemName, Item, ItemPrice
            ))
        end
        return
    end
    local BuyLocal = Remotes:FindFirstChild("CoinShop_Buy")
    local Coins = ProfileInventory:WaitForChild("Items", math.huge):FindFirstChild(Currency)
    if not (Coins and BuyLocal) then
        if IsDebug then
            warn(string.format(
                "AVH: purchase failed, do these variables exist?\nRemote path: %*\nCurrency path: %*",
                    BuyLocal and BuyLocal:GetFullName() or nil,
                    Coins and string.gsub(Coins:GetFullName(), PlayerName, "LocalPlayer") or "does player have currency "..tostring(Currency).."?"
            ))
        end
        return
    end
    local CoinCount = Coins and Coins:FindFirstChild("Count")
    if not (CoinCount and tonumber(CoinCount.Value) >= ItemPrice) then
        if IsDebug then
            warn(string.format(
                "AVH: player doesn't have enough for %* (%*).\nItem costs %*, but player has %*",
                ItemName, Item, ItemPrice, CoinCount and CoinCount.Value or nil
            ))
        end
        return
    end
    local Success, Result = pcall(function()
        BuyLocal:InvokeServer(ShopName, Shop.LocalShops[ShopName].Items[Item])
    end)
    if not Success then
        SaveErrorToFile("BUY FROM LOCAL SHOP", Result)
        return
    end
    Library:Notify("Purchased " ..ItemName.. "!", 1)
    task.wait(0.6)
    return true
end

SetGlobal("buy from egg shop")
local function BuyFromEggShop(Currency, Egg, EggPrice, EggName)
    if ISV.Debug then
        print("Buy egg with data: ", Currency, Egg, EggPrice, EggName)
    end
    local BuyEgg = Remotes:FindFirstChild("Pets_BuyEgg")
    if Currency == "Gold" then
        local ProfileCurrency = PlayerProfile:FindFirstChild("Currency")
        if not (BuyEgg and ProfileCurrency) then
            return
        end
        local Gold = ProfileCurrency and ProfileCurrency:FindFirstChild("Gold")
        if not (Gold and tonumber(Gold.Value) >= EggPrice) then
            return
        end
    elseif Currency == "Crystal" then
        local GetCrystals = Remotes:WaitForChild("Crystals_GetCrystals", math.huge):InvokeServer()
        if not (GetCrystals and GetCrystals >= EggPrice) then
            return
        end
    end
    BuyEgg:FireServer(Egg, Currency)
    Library:Notify("Purchased " ..EggName.. "!", 1)
    return true
end

SetGlobal("open menu")
local function OpenMenu(Menu)
    local Success, Result = pcall(function()
        require(Client.Gui):Get(Menu):Open(true)
    end)
    if not Success then
        Library:Notify("Function is unsupported by your executor", 5)
    end
end

SetGlobal("upgrade to max")
local function UpgradeToMax(Slot)
    if IsDungeon or IsWorld then
        local pUpgrade, pUpgradeFail = pcall(function()
            local EquipmentPiece = ReplicatedStorage.PlayerEquips[PlayerName][Slot]:FindFirstChildWhichIsA("Folder")
            local ItemUpgradePath = Remotes:FindFirstChild("ItemUpgrade_Upgrade")
            if not (EquipmentPiece and ItemUpgradePath) then
                return
            end
            if ISV.Debug then
                print("upgrading: ", EquipmentPiece)
            end
            for i = 1, 150 do
                ItemUpgradePath:FireServer(EquipmentPiece, false)
            end
            Library:Notify(Slot.. " has been upgraded", 1)
        end)
        if not pUpgrade then
            SaveErrorToFile("UPGRADE", tostring(pUpgradeFail))
        end
    end
end

SetGlobal("expand part size")
local function ExpandPartSize(Part)
    if ISV.Debug then
        print("Expanding part: ", Part.Name)
    end
    local PreviousTriggerSize = Part.Size
    Part.Size = Vector3.new(2048, 2048, 2048)
    task.wait(1)
    Part.Size = PreviousTriggerSize
end

SetGlobal("find part")
local function FindPart(Location, PartData)
    local MainParent
    local DeleteOnceFound
    if not Location then
        MainParent = MissionObjects
    elseif Location == "CheckpointGates" then
        MainParent = MissionObjects:WaitForChild("CheckpointGates", math.huge)
    elseif Location == "NoParent" then
        MainParent = Workspace
    elseif Location == "BossRoom" then
        MainParent = MissionObjects:WaitForChild("BossRoom", math.huge)
    elseif Location == "DeleteParts" then
        MainParent = Workspace
        DeleteOnceFound = true
    end


    for _, PartName in PartData do
        if type(PartName) == "string" then
            MainParent = MainParent:WaitForChild(PartName, math.huge)
        end
    end

    if DeleteOnceFound then
        MainParent:Destroy()
        MainParent = nil
        if PartData.MultipleExists then
            FindPart(Location, PartData)
        end
        return
    end

    local TouchInterest
    if PartData.DescendantCheck then
        for Index, Part in MainParent:GetDescendants() do
            if Part.ClassName == "TouchTransmitter" then
                MainParent = Part.Parent
                TouchInterest = Part
                break
            end
        end
    else 
        TouchInterest = MainParent:WaitForChild("TouchInterest", math.huge)
    end

    local StartingPartSize = MainParent.Size
    local StartingPartCollision = MainParent.CanCollide
    local StartingPosition = MainParent.Position
    if SV and SV.Autofarm then
        MainParent.Size = Vector3.new(1, 1, 1)
        MainParent.CanCollide = false
    end
    if SV then
        TeleportParts[MainParent] = {
            TouchPart = TouchInterest,
            OriginalLocation = StartingPosition,
            OriginalSize = StartingPartSize,
            OriginalCollision = StartingPartCollision,
            Regenerates = PartData.Regenerates or nil,
            AutoTouchTimer = PartData.AutoTouch and time()+1.5 or nil,
            DontTeleport = PartData.DontTeleport or nil
        }
        if PartData.Regenerates then
            while not KillSwitch do
                repeat
                    task.wait(0.5)
                until not TouchInterest.Parent or not TouchInterest.Parent and TouchInterest.Parent
                TouchInterest = MainParent:WaitForChild("TouchInterest", math.huge)
                if SV and SV.Autofarm then
                    MainParent.Size = Vector3.new(1, 1, 1)
                end
                MainParent.CanCollide = false
                TeleportParts[MainParent] = {
                    TouchPart = TouchInterest,
                    OriginalLocation = StartingPosition,
                    OriginalSize = StartingPartSize,
                    OriginalCollision = StartingPartCollision,
                    Regenerates = PartData.Regenerates or nil,
                    AutoTouchTimer = PartData.AutoTouch and time()+1.5 or nil,
                    DontTeleport = PartData.DontTeleport or nil
                }
                task.wait()
            end
        end
    end
end

SetGlobal("disconnect variables")
local function DisconnectVariable(Connection)
    if ConnectionTable[Connection] then
        ConnectionTable[Connection]:Disconnect()
        ConnectionTable[Connection] = nil
    end
end

SetGlobal("teleport stand part")
local function TeleportStandPart()
    if PlayerStandPart then
        PlayerStandPart.CFrame = CFrame.new(PlayerCollider.Position.X, (PlayerCollider.Position.Y-StandPartHeight), PlayerCollider.Position.Z)
    end
end

SetGlobal("dodge current attack")
local function DodgeCurrentAttack(DelayBeforeDodge, DodgeLength, AttackName, AdjustZ)
    local Success, Result = pcall(function()
        if EventOverride then
            return
        end
        local ZOffset = AdjustZ or 0
        local AttackName = AttackName or "[no name for attack given]"
        SV.DodgingAttack = true
        task.wait(DelayBeforeDodge)

        if SV.SafeKillaura then
            CanTarget = false
        end

        local DodgeStart = time() + DodgeLength
        local DodgePosition = Vector3.new(PlayerRoot.Position.X, PlayerRoot.Position.Y+200, PlayerRoot.Position.Z+ZOffset)
        Library:Notify("Dodging attack: "..AttackName, DodgeLength)
        while time() < DodgeStart and not EventOverride do
            TempStop = true
            PlayerRoot.CFrame = CFrame.new(DodgePosition)
            TeleportStandPart()
            task.wait()
        end
        TempStop = false
        CanTarget = true
        SV.DodgingAttack = nil
    end)
    if not Success then
        SaveErrorToFile("DODGING ATTACK", Result)
    end
end

SetGlobal("teleport to orb")
local function TeleportToOrb(Orb)
    CheckForCharacter()
    local Success, Result = pcall(function()
        while SV.DodgingAttack do
            task.wait()
        end

        local OrbPart = Orb:WaitForChild("Particles", 5) or false
        if not OrbPart then
            print("Unable to locate orb part")
            return
        end

        if SV.SafeKillaura then
            CanTarget = false
        end

        local TeleportStart = time() + 0.5
        while time() < TeleportStart do
            TempStop = true
            PlayerRoot.CFrame = CFrame.new(OrbPart.Position)
            TeleportStandPart()
            task.wait()
        end
        CanTarget = true
        TempStop = false
    end)
    if not Success then
        SaveErrorToFile("TELEPORT TO ORB", Result)
    end
end

SetGlobal("build attacks")
local function BuildAttackData(TargetTable, TargetIndex)
    TargetIndex = tostring(TargetIndex)
    local AttackSkills = TargetTable[TargetIndex].Skills
    if not AttackSkills then
        TargetTable[TargetIndex].Skills = {}
        for SkillIndex, SkillInfo in TargetTable[TargetIndex].SkillInfo do
            local NumberOfAttacks = SkillInfo[1]
            local AttackName = SkillInfo[2]
            local AttackCooldown = SkillInfo[3]
            local AttackType = SkillInfo[4]
            local AttackDistance = SkillInfo[5]
            local SkipFirst = SkillInfo.SkipFirst
            local FormatSkill = SkillInfo.FormatSkill
            local IncrementDistance = SkillInfo.IncrementD
            local AddCooldown = SkillInfo.AddCd
            local Rollback = SkillInfo.Rollback
            local BuiltAttackData = {}
            local AddedAttackDistance = 0
            local IsAttackTable = if type(AttackName) == "table" then true else false
            local IsCooldownTable = if type(AttackCooldown) == "table" then true else false
            local IsDistanceTable = if type(AttackDistance) == "table" then true else false

            for Count = 1, NumberOfAttacks do
                local StartingCount = Count
                local SkillName = if IsAttackTable then AttackName[Count] else AttackName
                local SkillCooldown = if IsCooldownTable then if #AttackCooldown == 1 then AttackCooldown[1] else AttackCooldown[Count] else AttackCooldown
                local SkillDistance = if IsDistanceTable then AttackDistance[Count] else AttackDistance

                if Rollback then
                    Count -= 1
                end

                if not IsAttackTable and NumberOfAttacks > 1 then
                    if Count <= 1 and SkipFirst then
                        if Rollback then
                            if Count == 0 then
                                Count = ""
                            end
                        else
                            Count = ""
                        end
                    end
                else
                    Count = ""
                end

                if typeof(SkillName) ~= "Instance" then
                    if not FormatSkill then
                        SkillName = SkillName..Count
                    else
                        SkillName = string.gsub(SkillName, "*", Count)
                    end
                end

                if IncrementDistance and StartingCount >= IncrementDistance[1] then
                    AddedAttackDistance += IncrementDistance[2]
                    SkillDistance += AddedAttackDistance
                end

                if AddCooldown and StartingCount >= AddCooldown[1] then
                    SkillCooldown += AddCooldown[2]
                end

                table.insert(TargetTable[TargetIndex].Skills, {Skill = SkillName, Cooldown = SkillCooldown, Type = AttackType, Distance = SkillDistance})
            end
        end
        TargetTable[TargetIndex].SkillInfo = nil
    end

    return TargetTable[TargetIndex]
end

SetGlobal("get player pet")
local function GetPlayerPet()
    CheckForCharacter()
    local rPets = require(Pets)
    while not (KillSwitch or ScriptUnloaded) do
        local PetData = PlayerCharacter and PlayerCharacter:FindFirstChild("PetData")
        if PetData and PetSkills then
            task.wait(.5)
            local ItemName = PetData:GetAttribute("ItemName")
            if ItemName and string.find(tostring(ItemName), "Egg") then
                task.wait(1)
                continue
            end
            local PetName = ReplicatedStorage.PlayerEquips[PlayerName].Pet:FindFirstChild(ItemName)
            if not PetName then
                task.wait(1)
                continue
            end
            local PetRef = rPets:GetPetSkillFromPetRef(PetName)
            if not PetRef then
                task.wait(1)
                continue
            end
            return BuildAttackData(PetSkills, PetRef)
        end
        task.wait(1)
    end
end

SetGlobal("get player class")
local function GetPlayerClass()
    SV.PlayerClass = WaitForAttribute(LocalPlayer, "Class")
    if ConnectionTable.ClassConnection then
        DisconnectVariable("ClassConnection")
    end
    task.spawn(function()
        if SV.PlayerClass == "Summoner" then
            local OnCollected = Remotes:WaitForChild("Effect_SoulObject_OnCollected", math.huge)
            ConnectionTable["ClassConnection"] = OnCollected.OnClientEvent:Connect(function(a, b, GUID, d, e)
                OnCollected:FireServer(GUID)
            end)
        elseif SV.PlayerClass == "Necromancer" then
            local OnCollected = Remotes:WaitForChild("Effect_SoulObjectNecromancer_OnCollected", math.huge)
            ConnectionTable["ClassConnection"] = OnCollected.OnClientEvent:Connect(function(a, b, GUID, d, e)
                OnCollected:FireServer(GUID)
            end)
        elseif SV.PlayerClass == "Dragoon" then
            local EnemyMarked = Remotes:WaitForChild("Combat_EnemyMarked", math.huge)
            local LastCombo = 0
            ConnectionTable["ClassConnection"] = EnemyMarked.OnClientEvent:Connect(function(Marked, b, c, d)
                if time() < LastCombo then
                    return
                end
                Remotes:WaitForChild("Skillset_Dragoon_InfinityStrikeStart", math.huge):FireServer()
                task.wait(0.2)
                Remotes:WaitForChild("Skillset_Dragoon_InfinityStrike", math.huge):FireServer()
                task.wait(0.2)
                Remotes:WaitForChild("Skillset_Dragoon_MultiStrike", math.huge):FireServer()
                task.wait(0.2)
                Remotes:WaitForChild("Skillset_Dragoon_DragonSlam", math.huge):FireServer()
                LastCombo = time()+9
            end)
        elseif SV.PlayerClass == "Demon" then
            local LifeSteal = Remotes:WaitForChild("Skillset_Demon_LifeSteal", math.huge)
            while SV.PlayerClass == "Demon" do
                if KillSwitch then
                    break
                end
                repeat
                    task.wait()
                until CurrentMob
                LifeSteal:FireServer({CurrentMob, CurrentMob, CurrentMob})
                task.wait(8.1)
            end
        end
    end)
    if ClassSkills then
        if ClassSkills[SV.PlayerClass].Distance == "Ranged" then
            SV.IsRanged = true
        else
            SV.IsRanged = nil
        end

        return BuildAttackData(ClassSkills, SV.PlayerClass)
    else
        SaveErrorToFile("PLAYER CLASS", "Unable to identify players class. Attack data does not exist.", SV.PlayerClass)
    end
end

SetGlobal("build shop values")
local function BuildShopValues(TargetDropdown, TargetShop)
    if type(TargetShop) == "table" then
        local ShopDisplay = {}
        local ShopReal = {}
        for Index, Data in TargetShop do
            local DisplayName = Data.VisualName.." (" .. FormatNumber(Data.CoinPrice) .. ", " ..Data.CurrencyType.. ")"
            table.insert(ShopDisplay, DisplayName)
            ShopReal[DisplayName] = { InternalName = Data.InternalName, VisualName = Data.VisualName, CoinPrice = Data.CoinPrice, CurrencyType = Data.CurrencyType}
        end
        table.sort(ShopDisplay, function(a, b)
            return ShopReal[a].CoinPrice < ShopReal[b].CoinPrice
        end)

        Options[TargetDropdown]:SetValues(ShopDisplay)
        return ShopReal
    end
    local rItems
    if SV.CanRequire then
        rItems = require(Items)
    end
    local FoundShopName = TargetShop
    local FoundShop = Shop.LocalShops:FindFirstChild(TargetShop) or nil
    if not FoundShop then
        warn("Shop \"" ..TargetShop.. "\" does not exist")
        return
    end

    local CurrencyItem = FoundShop:FindFirstChild("CurrencyItem") or nil
    if not CurrencyItem then
        warn("Could not find currency for shop \"" ..TargetShop.. "\"")
    end

    FoundShop = FoundShop:FindFirstChild("Items") or nil
    if not FoundShop then
        warn("Could not find items for \"" ..TargetShop.. "\"")
        return
    end

    local ShopDisplay = {}
    local ShopReal = {}
    for Index, Item in FoundShop:GetChildren() do
        local ItemPrice = Item.AskingPrice.Value
        local ItemName
        if rItems then
            ItemName = rItems[Item.Name].DisplayKey
        else
            ItemName = Item.Name
        end
        if #ItemName > 20 then
            ItemName = string.sub(ItemName, 1, 20):gsub("%s+$", "") .. "..."
        end
        local DisplayName = ItemName.." (" .. FormatNumber(ItemPrice) .. ")"
        table.insert(ShopDisplay, DisplayName)
        ShopReal[DisplayName] = { InternalName = Item.Name, VisualName = ItemName, CoinPrice = ItemPrice }
    end

    table.sort(ShopDisplay, function(a, b)
        return ShopReal[a].CoinPrice < ShopReal[b].CoinPrice
    end)

    ShopReal.ShopInfo = { ShopName = FoundShopName, Currency = CurrencyItem.Value }

    Options[TargetDropdown]:SetValues(ShopDisplay)
    return ShopReal
end

SetGlobal("mass item sell")
local function RecycleFromInventory(Method, SelectedItems)
    local HexesToSave = {}
    local AddHexes = Options.SaveUserHexesInput.Value
    if AddHexes then
        if AddHexes ~= "" and AddHexes ~= " " then
            local StandardizeCommas = string.gsub(AddHexes, ", ", ",")
            local RemoveHashTags = string.gsub(StandardizeCommas, "#", "")
            local SplitHexes = string.split(RemoveHashTags, ",")
            for Index, Hex in SplitHexes do
                if Hex ~= "" and Hex ~= " " then
                    table.insert(HexesToSave, string.lower(Hex))
                end
            end
        end
        for Index, Hex in SV.SpecialHexColors do
            table.insert(HexesToSave, Hex)
        end
    end

    local ItemsToRecycle = {}
    for ItemName, GroupedData in SV.RealCosmeticTable do
        if SelectedItems[ItemName] then
            for Index, ItemData in GroupedData do
                local CheckDye = ItemData.Dye
                if CheckDye then
                    local GoodDye
                    for Index, Dye in HexesToSave do
                        if string.match(CheckDye, "^"..Dye) then
                            GoodDye = true
                            break
                        end
                    end
                    if not GoodDye then
                        table.insert(ItemsToRecycle, {
                            UUID = ItemData.UUID,
                            Name = ItemData.Name
                        })
                        GroupedData[Index] = nil
                    end
                else
                    table.insert(ItemsToRecycle, {
                        UUID = ItemData.UUID,
                        Name = ItemData.Name
                    })
                    GroupedData[Index] = nil
                end
            end
        end
    end

    if Method == "Recycle" then
        Library:Notify("Attempting to recycle " ..tostring(#ItemsToRecycle).. " items", 5)
        Remotes:WaitForChild("Recycler_Recycle", math.huge):FireServer(ItemsToRecycle)
    elseif Method == "Gold" then
        Library:Notify("Attempting to sell " ..tostring(#ItemsToRecycle).. " items", 5)
        Remotes:WaitForChild("Drops_SellItems", math.huge):InvokeServer(ItemsToRecycle)
    end
end

SetGlobal("item sell check")
local function ItemSellCheck(NewItem, ManualSell) -- only called NewItem because I didn't want to change it all
    local IsDebug = ISV.Debug
    local Success, Result = pcall(function()
        SellItemCheck = SellItemCheck + 1
        if IsDebug then
            print(string.format(
                "Sending item %s through sell process",
                NewItem and NewItem.Name or "[UNABLE TO GET NAME, ITEM DOES NOT EXIST?]"
            ))
        end

        if SV.CanRequire then
            if not SV.Charms then
                SV.Charms = require(Charms:WaitForChild("Charms"))
            end
            if not SV.Items then
                SV.Items = require(Items)
            end
        end

        if EquipInProgress ~= 0 then
            repeat task.wait() until EquipInProgress == 0
            if not NewItem or not NewItem.Parent or not NewItem.Parent.Name then
                SellItemCheck = SellItemCheck - 1
                return
            end
            if NewItem.Parent.Name ~= "Items" then
                SellItemCheck = SellItemCheck - 1
                return
            end
        end

        local Count = NewItem:FindFirstChild("Count")
        local Locked = NewItem:FindFirstChild("Locked")
        local Favorited = NewItem:FindFirstChild("Favorited")
        local GiftWrap = NewItem:FindFirstChild("GiftWrap")
        if Count or Locked or Favorited or GiftWrap then
            if IsDebug then
                print(string.format(
                    "AVH: Didn't sell %*, %*",
                    NewItem, Count or Locked or Favorited or GiftWrap
                ))
            end
            SellItemCheck = SellItemCheck - 1
            return
        end

        if not NewItem or not NewItem.Name then
            if IsDebug then
                print("AVH: item had no name")
            end
            SellItemCheck = SellItemCheck - 1
            return
        end

        local NewItemName = tostring(NewItem.Name)
        local XP  = NewItem:FindFirstChild("XP") or string.find(NewItemName, "Pet")
        if XP and not SV.IncludePets then
            if IsDebug then
                print(string.format(
                    "AVH: didn't sell %*, pet",
                    NewItem
                ))
            end
            SellItemCheck = SellItemCheck - 1
            return
        end

        local IsCharm
        if SV.Charms and SV.Charms[NewItem.Name] then
            IsCharm = true
            if not SV.IncludeCharms then
                if IsDebug then
                    print(string.format(
                        "AVH: didn't sell %*, charm",
                        NewItem
                    ))
                end
                SellItemCheck = SellItemCheck - 1
                return
            end
        end

        local KeepItem = false
        local ItemRarity, AmountOfPerks = GetRarity(NewItem)
        if not IsCharm and tostring(ItemRarity) ~= "NotEquipment" then
            if ItemRarity == 7 then
                if IsDebug then
                    print(string.format(
                        "AVH: didn't sell %*, Zero Gear",
                        NewItem
                    ))
                end
                return
            elseif not KeepTier then
                SellItem(NewItem, string.format(
                    "Selling %* because no tier is selected to be saved (%*)",
                    NewItem, KeepTier
                ))
                return
            elseif ItemRarity < KeepTier then
                SellItem(NewItem, string.format(
                    "Selling %* because it is tier %* and tier %* or above is selected",
                    NewItem, ItemRarity, KeepTier
                ))
                return
            end
            KeepItem = true
        end

        if SV.SellTowerEggs and IsTowerEgg(NewItem) then
            SellItem(NewItem, string.format(
                "Selling %* because it is listed as a tower egg",
                NewItem
            ))
            return
        end

        local Egg = table.find(SV.EggList, NewItemName) or false
        local SavedPerkName = false
        local SavedPerkValue = false
        local FoundPerfectPerk = false
        local ItemPerks = {}
        if not Egg and AmountOfPerks and AmountOfPerks > 0 then
            if SV.KeepPerks and SV.SelectedPerks then
                for PerkNumber = 1, AmountOfPerks do
                    if FoundPerfectPerk then break end
                    local PerkString = "Perk" ..tostring(PerkNumber)
                    local PerkName = NewItem:WaitForChild(PerkString, 10)
                    if PerkName then
                        repeat 
                            task.wait()
                        until PerkName.Value and PerkName.Value ~= ""
                        local PerkValue = PerkName:WaitForChild("PerkValue", 10)
                        if PerkValue then
                            repeat 
                                task.wait()
                            until PerkValue.Value and PerkValue.Value ~= ""
                            PerkValue = FormatDecimal(PerkValue.Value)
                            if IsDebug then
                                table.insert(ItemPerks, string.sub(PerkName.Value, 1, 7) .. ": " ..PerkValue)
                            end

                            local IsSelectedPerk = SV.SelectedPerks[PerkName.Value]
                            if IsSelectedPerk then
                                local PerkPercentage = IsSelectedPerk.PerkValue
                                local PetPerkPercentage = IsSelectedPerk.PetPerkValue or nil
                                if IsSelectedPerk.LowerMax then
                                    PerkPercentage = FormatDecimal(PerkPercentage + OffsetMax)
                                    if PetPerkPercentage then
                                        PetPerkPercentage = FormatDecimal(PetPerkPercentage + OffsetMax)
                                    else
                                        PetPerkPercentage = PerkPercentage
                                    end
                                else
                                    PerkPercentage = FormatDecimal(PerkPercentage - OffsetMax)
                                    if PetPerkPercentage then
                                        PetPerkPercentage = FormatDecimal(PetPerkPercentage - OffsetMax)
                                    else
                                        PetPerkPercentage = PerkPercentage
                                    end
                                end

                                --print(IsSelectedPerk.PerkName, PerkName.Value, PerkName.Value == IsSelectedPerk.PerkName, PerkValue, PerkPercentage, PerkValue >= PerkPercentage)
                                local PerkMatches = (not IsSelectedPerk.LowerMax and PerkValue >= PerkPercentage) or (IsSelectedPerk.LowerMax and PerkValue <= PerkPercentage)
                                local PetPerkMatches = (XP or IsCharm) and (not IsSelectedPerk.LowerMax and PerkValue >= PetPerkPercentage) or (IsSelectedPerk.LowerMax and PerkValue <= PetPerkPercentage)
                                if PerkMatches or PetPerkMatches then
                                    SavedPerkName = IsSelectedPerk.VisualName
                                    SavedPerkValue = math.round(PerkValue * 100)
                                    FoundPerfectPerk = true
                                    KeepItem = true
                                    break
                                else
                                    KeepItem = nil
                                end
                            else
                                KeepItem = nil
                            end
                        end
                    else
                        SaveErrorToFile("UNABLE TO FIND PERK", string.format(
                            "Waiting for perk #%d exceeded maximum allowed time of 10 seconds, does %s, have %d perks?",
                            PerkNumber, NewItemName, AmountOfPerks
                        ), string.format(
                            "Item is tier %d and was flagged as having %d perks",
                            ItemRarity, AmountOfPerks
                        ))
                    end
                end
            end
        end

        if not (Egg or KeepItem or FoundPerfectPerk) then
            SellItem(NewItem, string.format(
                "Selling %*, %*",
                NewItem, ItemPerks and #ItemPerks > 0 and table.concat(ItemPerks, ", ") or "item type not defined in script"
            ))
            return
        else
            if not ManualSell then
                Library:Notify("<font color='#80FF80'>Kept item:</font> " ..NewItemName, 1)
            end
            SellItemCheck = SellItemCheck - 1
        end

        if ManualSell then
            return
        end

        Egg = table.find({ "AetherEgg", "CupidEgg", "SkeletonEgg", "SantaEgg" }, NewItemName) or false
        if Egg or FoundPerfectPerk and SV.DiscordWebhookLink and SV.PerkPing then
            local Message
            if Egg then
                Message = "Kept item **" ..NewItemName.. "**! " ..DiscordPingType
            elseif FoundPerfectPerk then
                Message = "Kept **" ..NewItemName.. "** because **" ..tostring(SavedPerkName).. " " ..tostring(SavedPerkValue).. "%** was found!" ..DiscordPingType
            end
            pcall(function()
                local MessageContent = {
                    ["username"] = "Drop Logger",
                    ["content"] = Message
                }
                RequestMessage(SV.DiscordWebhookLink, MessageContent, false)
            end)
            return
        end
    end)
    if not Success then
        local ExtraMessage
        if not SV then
            ExtraMessage = "script unloaded before an item could be sold"
        end
        SaveErrorToFile("FAILURE TO SELL ITEM", Result, ExtraMessage)
    end
end

