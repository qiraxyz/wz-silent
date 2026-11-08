-- || GAME VARIABLES ||
SetGlobal("getting Workspace child paths")
local Camera = ReturnChild(Workspace, "Camera")
local Mobs = ReturnChild(Workspace, "Mobs")
local MissionObjects

-- || SCRIPT VARIABLES ||
SetGlobal("setting up script dependencies")
local Library
local SaveManager
local Options
local Toggles
local ScriptUnloaded
local SV = {}
SV.Drops = {}
local ISV = {}
ISV.MobTable = {}
local ConnectionTable = {}
local AvoidMobs = {}
local TeleportParts = {}
local StatTotals = {}
local AntiCheatNumber = 67
local Class
local ClassSkills
local PetSkills
local LocalPlayer = Players.LocalPlayer
local PlayerName = LocalPlayer.Name
local PlayerID = LocalPlayer.UserId
local PlayerGui = ReturnChild(LocalPlayer, "PlayerGui")
local PlayerPing = 0
local PlayerProfile
local ProfileInventory
local PlayerCharacter
local PlayerCollider
local PlayerRoot
local AddedDelay = 0
local Xdistance = 0
local Ydistance = 0
local TempStop
local HoldForRealTime
local RestartAtFloor = 200
local CurrentMob
local IsMobCamera
local KillSwitch
local KeepTier = 5
local SellItemCheck = 0
local OffsetMax = 0
local EquipInProgress = 0
local MobRotationSpeed = 20
local DelayPetAttacks
local IsAliveMobs = 0
local DiscordPingType = "@everyone"
local TeleportMob
local StuckDelay = 60
local DelayAttacks
local IsBoss
local EventOverride
local CanTarget = true
local PingMultiplier = 1
local PlayerStandPart = nil
local StandPartHeight = nil

do
    ConnectionTable["ConnectNewCharacter"] = LocalPlayer.CharacterAdded:Connect(function(NewCharacter)
        PlayerCharacter = NewCharacter
        PlayerRoot = NewCharacter:WaitForChild("HumanoidRootPart", math.huge)
        PlayerCollider = NewCharacter:WaitForChild("Collider", math.huge)
    end)
    if LocalPlayer.Character then
        PlayerCharacter = LocalPlayer.Character
    end
    if PlayerCharacter and PlayerCharacter:FindFirstChild("HumanoidRootPart") then
        PlayerRoot = PlayerCharacter.HumanoidRootPart
    end
    if PlayerCharacter and PlayerCharacter:FindFirstChild("Collider") then
        PlayerCollider = PlayerCharacter.Collider
    end
end

SetGlobal("setting up auto execute")
if EF.Queue then
    local FileName = "AVH/AutoExecute"
    if isfile(FileName) then
        EF.Queue([[loadstring(game:HttpGet("https://raw.githubusercontent.com/arveliohub/World-Zero/main/autofarm"))()]])
        SV.AlreadyQueued = true
    end
end

SetGlobal("identify bad executor")
if (EF.ExecutorName == "Xeno" or EF.ExecutorName == "Solara" or EF.ExecutorName == "Velocity") then
    SV.BadExecutor = true
end

SetGlobal("checking for tabs to skip loading")
do
    local FileName = "AVH/SkipTabs"
    if isfile(FileName) and isfile("AVH/saved_configs/settings/autoload.txt") then
        for Index, Tab in pairs(HttpService:JSONDecode(readfile(FileName))) do
            SV[Tab] = true
        end
    end
end

-- || IDENTIFY LOCATION ||
SetGlobal("setting up location identifier")
local StringPlaceID = tostring(game.PlaceId)
local IsWorld = false
local IsMainMenu = false
local IsDungeon = false
local IsTower = false

local Locations = {
    MainMenu = {
        ["2727067538"] = true -- main menu
    },
    WorldHubs = {
        ["4310463616"] = true, -- world 1
        ["4310463940"] = true, -- world 2
        ["4465987684"] = true, -- world 3
        ["4646472003"] = true, -- world 4
        ["5703355191"] = true, -- world 5
        ["6075083204"] = true, -- world 6
        ["6847035264"] = true, -- world 7
        ["9944262922"] = true, -- world 8
        ["10651517727"] = true, -- world 9
        ["14914684761"] = true, -- world 10
        ["7499964980"] = true, -- market
        ["6510868181"] = true, -- pvp
        ["139316833473171"] = true, -- guild hub
        ["105045973347410"] = true, -- guild hall
        ["87656507991995"] = true, -- valentines hub
        ["100868012981049"] = true, -- easter hub
        ["18567064955"] = true, -- vane hub
        ["125645867930579"] = true, -- kraken hub
        ["5862275930"] = true, -- halloween hub
        ["4526768266"] = true, -- holiday hub
        ["111346137875750 "] = true, -- market house
        ["73832225581864"] = true, -- w1 house
        ["84106607802351"] = true, -- w2 house
        ["136326194224398"] = true, -- w3 house
        ["73334696605120"] = true, -- w7 house
        ["104886402902960"] = true -- og world 1
    },
    Dungeons = {
        ["107701891477606"] = 49, -- 1-1 tutorial
        ["83712338696299"] = 54, -- chad tutorial
        ["2978696440"] = 1, -- 1-1
        ["4310476380"] = 3, -- 1-2
        ["4310464656"] = 2, -- 1-3
        ["4310478830"] = 4, -- 1-4
        ["3383444582"] = 6, -- 1-5
        ["3885726701"] = 11, -- 2-1
        ["3994953548"] = 12, -- 2-2
        ["4050468028"] = 13, -- 2-3
        ["3165900886"] = 7, -- 2-4
        ["4465988196"] = 14, -- 3-1
        ["4465989351"] = 15, -- 3-2
        ["4465989998"] = 16, -- 3-3
        ["4646473427"] = 20, -- 4-1
        ["4646475342"] = 19, -- 4-2
        ["4646475570"] = 18, -- 4-3
        ["6386112652"] = 24, -- 5-1
        ["11466514043"] = 35, -- 5-2
        ["6510862058"] = 25, -- 6-1
        ["11533444995"] = 36, -- 6-2
        ["6847034886"] = 26,  -- 7-1
        ["11644048314"] = 37, -- 7-2
        ["9944263348"] = 30, -- 8-1
        ["10014664329"] = 31, -- 8-2
        ["10651527284"] = 32, -- 9-1
        ["10727165164"] = 33, -- 9-2
        ["14914700740"] = 41, -- 10-1
        ["14914855930"] = 42, -- 10-2
        ["128961185668563"] = 53 -- heavenly raid
    },
    EventDungeons = {
        ["93889085342251"] = 51, -- graffiti beach
        ["102111805987017"] = 47, -- hunt 2025
        ["81373988789544"] = 46, -- cupid arena
        ["109614960834199"] = 50, -- alien invasion arena
        ["138178936582742"] = 48, -- zero arena
        ["110769392907898"] = 52, -- easter arena
        ["75540798045662"] = 45, -- kraken arena
        ["18567068844"] = 44, -- vane arena
        ["5862277651"] = 22, -- fallen anrea
        ["4526768588"] = 17 -- klaus arena
    },
    Towers = {
        ["5703353651"] = 21, -- tower 1
        ["6075085184"] = 23, -- tower 2
        ["7071564842"] = 27, -- tower 3
        ["10089970465"] = 29, -- tower 4
        ["10795158121"] = 34, -- tower 5
        ["15121292578"] = 43, -- tower 6
        ["14400549310"] = 39, -- celestial tower
        ["13988110964"] = 38 -- infinite tower
        --["130171241672058"] = 56 -- og tower
    }
}
if Locations.MainMenu[StringPlaceID] then
    IsMainMenu = true
    print("AVH: player in main menu")
elseif Locations.WorldHubs[StringPlaceID] then
    IsWorld = true
    print("AVH: player in lobby")
elseif Locations.Dungeons[StringPlaceID] then
    IsDungeon = true
    print("AVH: player in dungeon")
elseif Locations.Towers[StringPlaceID] then
    IsDungeon = true
    IsTower = true
    print("AVH: player in tower")
elseif Locations.EventDungeons[StringPlaceID] then
    IsEventDungeon = true
    IsDungeon = true
    print("AVH: player is in event dungeon")
else
    IsWorld = true
    print("AVH: cannot determine where player is located... placeid: " ..StringPlaceID)
end

-- || FIND CURRENT DUNGEON AND DELETE TABLE ||
if not (IsWorld or IsMainMenu) then
    ISV.CurrentDungeonID = Locations.EventDungeons[StringPlaceID] or Locations.Dungeons[StringPlaceID] or Locations.Towers[StringPlaceID] or nil
end
Locations = nil

