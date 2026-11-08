SetGlobal("save script to files")
local function SaveScriptToFiles(Link, File, Version, DeleteFile)
    local FileData
    local Success, Result = pcall(function()
        if isfile and writefile and readfile then
            local DownloadDates = HttpService:JSONDecode(readfile("AVH/ignore/DD"))
            local FileName = "AVH/ignore/" ..File
            if DeleteFile and isfile(FileName) then
                delfile(FileName)
            end

            if not isfile(FileName) then
                repeat
                    local Downloaded, DownloadError = pcall(function()
                        writefile(FileName, game:HttpGet(Link))
                    end)
                    if not DownloadError then
                        DownloadDates[File].T = os.time()+86400
                        DownloadDates[File].V = Version
                        writefile("AVH/ignore/DD", HttpService:JSONEncode(DownloadDates))
                        break
                    end
                    warn("writefile() failed or data was corrupted, trying again in 2 seconds\nReason: " ..tostring(DownloadError))
                    task.wait(2)
                until ScriptUnloaded or KillSwitch
            end

            if isfile(FileName) then
                local FileReference = DownloadDates[File]
                if FileReference.T > os.time() and FileReference.V == Version then
                    local Downloaded, DownloadError = pcall(function()
                        FileData = loadstring(readfile(FileName))()
                    end)
                    if not FileData or (FileData and (FileData == "")) then
                        warn("failed to read file, possibly corrupted. Redownloading\nReason: " ..tostring(DownloadError))
                        FileData = SaveScriptToFiles(Link, File, Version, true)
                    end
                else
                    FileData = SaveScriptToFiles(Link, File, Version, true)
                end
            end
        else
            FileData = loadstring(game:HttpGet(Link))()
        end
    end)
    if not Success then
        SaveErrorToFile("FILE MANAGER", Result, File)
    end
    task.wait()
    return FileData
end

SetGlobal("creating script tables")
SV.DungeonPartList = {
    { "MissionStart", DescendantCheck = true },
    DeleteParts = {
        { "MissionObjects", "DamageDroppers" }, { "TeleportSystem", MultipleExists = true }, { "MissionObjects", "FallAreas" }
    }
}
SV.WheelItems = {
    "WebbedWings", "WispLantern", "CrowKing", "CrowQueen", "CastingShadow",
    "AstralHorns", "DreamCatcherHalo", "SpiderCrown"
}
SV.SpecialHexColors = {
	"ffffff", "000000", "e6e6e6", "1e1e1e", "d4af37",
    "ff1337", "11ccee", "ffaabb", "ddeadd", "dec0de",
    "b00000", "bbaadd", "c0aa11", "00bdae", "55eeaa",
    "ffaded", "beeeee", "ffaaee", "ac11dd", "acce55",
    "ff0011", "decade", "deeeed", "deeee1", "b1a2ed",
    "aaaaaa"
}
SV.EggList = {
    'StarEgg', 'JungleEgg', 'CrystalEgg', 'ChristmasEgg', 'DesertEgg',
    'MoltenEgg', 'OceanEgg', 'SkyEgg', 'CatEgg', 'CatEggHalloween',
    'AlligatorEgg', 'FairyEgg', 'AetherEgg', 'CabbageEgg', 'SkeletonEgg',
    'CupidEgg', 'SlimeEgg', 'TeddyEgg', 'SantaEgg', 'ArcaneEgg',
    'GhostEgg', 'PenguinEgg', 'RobloxEventEggHatchable', 'GoldenEgg', 'MiseryEgg',
    'BunnyEgg', 'RheaEgg', "SuperCrystalEgg", "SuperDesertEgg", "SuperFairyEgg",
    "SuperStarEgg", "SuperMoltenEgg", "VoidEgg", "SuperArcaneEgg", "EasterPetEgg",
    "SuperSkyEgg", "SuperAlligatorEgg", "SuperOceanEgg", "SuperJungleEgg"
}
SV.TowerEggList = {
    ["MoltenEgg"] = true,
    ["OceanEgg"] = true,
    ["SkyEgg"] = true,
    ["AlligatorEgg"] = true,
    ["FairyEgg"] = true,
    ["ArcaneEgg"] = true
}
SV.DungeonListTable = {
    { Level = 175, DungeonName = "Nightmare Portal", DungeonDelay = 60, DungeonID = 1005 },
    { Level = 135, DungeonName = "Astral Academy", DungeonDelay = 135, DungeonID = 42, SpecialPerk = true },
    { Level = 130, DungeonName = "Crystal Chaos", DungeonDelay = 115, DungeonID = 41, SpecialPerk = true },
    { Level = 120, DungeonName = "Aether Fortress", DungeonDelay = 45, DungeonID = 33 },
    { Level = 115, DungeonName = "Treetop Trouble", DungeonDelay = 90, DungeonID = 32 },
    { Level = 105, DungeonName = "Ruin Rush", DungeonDelay = 65, DungeonID = 31, SpecialPerk = true },
    { Level = 100, DungeonName = "Rescue in the Ruins", DungeonDelay = 78, DungeonID = 30, SpecialPerk = true },
    { Level = 95, DungeonName = "The Labyrinth", DungeonDelay = 20, DungeonID = 37 },
    { Level = 90, DungeonName = "The Underworld", DungeonDelay = 85, DungeonID = 26 },
    { Level = 80, DungeonName = "Treasure Hunt", DungeonDelay = 36, DungeonID = 36, SpecialPerk = true },
    { Level = 75, DungeonName = "Rough Waters", DungeonDelay = 55, DungeonID = 25, SpecialPerk = true },
    { Level = 65, DungeonName = "Konoh Inferno", DungeonDelay = 40, DungeonID = 35 },
    { Level = 60, DungeonName = "Konoh Heartlands", DungeonDelay = 45, DungeonID = 24 },
    { Level = 55, DungeonName = "Pyramid Dungeon", DungeonDelay = 40, DungeonID = 18 },
    { Level = 50, DungeonName = "Deserted Burrowmine", DungeonDelay = 40, DungeonID = 19 },
    { Level = 45, DungeonName = "Scrap Canyon", DungeonDelay = 50, DungeonID = 20 },
    { Level = 40, DungeonName = "Winter Dungeon", DungeonDelay = 60, DungeonID = 16, SpecialPerk = true },
    { Level = 35, DungeonName = "Winter Cavern", DungeonDelay = 20, DungeonID = 15, SpecialPerk = true },
    { Level = 30, DungeonName = "Mountain Pass", DungeonDelay = 35, DungeonID = 14, SpecialPerk = true },
    { Level = 26, DungeonName = "Volcano Dungeon", DungeonDelay = 40, DungeonID = 7, SpecialPerk = true },
    { Level = 22, DungeonName = "Volcano's Shadow", DungeonDelay = 59, DungeonID = 13, SpecialPerk = true },
    { Level = 18, DungeonName = "Mama Trauma", DungeonDelay = 35, DungeonID = 12, SpecialPerk = true },
    { Level = 15, DungeonName = "Temble of Ruin", DungeonDelay = 33, DungeonID = 11, SpecialPerk = true },
    { Level = 12, DungeonName = "Gravetower Dungeon", DungeonDelay = 45, DungeonID = 6 },
    { Level = 10, DungeonName = "Kingslayer", DungeonDelay = 32, DungeonID = 4 },
    { Level = 7, DungeonName = "Dire Problem", DungeonDelay = 15, DungeonID = 2 },
    { Level = 4, DungeonName = "Scarecrow Defense", DungeonDelay = 20, DungeonID = 3 },
    { Level = 1, DungeonName = "Crabby Crusade", DungeonDelay = 20, DungeonID = 1 },
    { Level = 0, DungeonName = "Celestial Tower", DungeonDelay = 580, DungeonID = 39 },
    { Level = 0, DungeonName = "Arcane Tower", DungeonDelay = 320, DungeonID = 43 },
    { Level = 0, DungeonName = "Aether Tower", DungeonDelay = 270, DungeonID = 34 },
    { Level = 0, DungeonName = "Oasis Tower", DungeonDelay = 280, DungeonID = 29 },
    { Level = 0, DungeonName = "Mezuvian Tower", DungeonDelay = 270, DungeonID = 27 },
    { Level = 0, DungeonName = "Atlantis Tower", DungeonDelay = 279, DungeonID = 23 },
    { Level = 0, DungeonName = "Prison Tower", DungeonDelay = 240, DungeonID = 21 },
    { Level = 0, DungeonName = "Infinite Tower", DungeonDelay = 0, DungeonID = 38 }
}

SetGlobal("creating script function")

SetGlobal("check for character")
local function CheckForCharacter(TimeStarted)
    if not PlayerCharacter then
        repeat task.wait() until PlayerCharacter
    end
    if not PlayerRoot then
        repeat task.wait() until PlayerRoot
    end
    if not PlayerCollider then
        repeat task.wait() until PlayerCollider
    end
    return TimeStarted
end

SetGlobal("format number")
local function FormatNumber(n)
    n = tostring(n)
    return n:reverse():gsub("...","%0,",math.floor((#n-1)/3)):reverse()
end

SetGlobal("format decimal")
local function FormatDecimal(decimal)
	return tonumber(string.format("%.2f", decimal))
end

SetGlobal("get percentage")
local function GetPercentage(initial, current)
	return (current/initial)*100
end

SetGlobal("seconds to string")
local function SecondsToString(seconds)
    local StartingSeconds = seconds
    local days = math.floor(seconds / 86400)
    local hours = math.floor(seconds % 86400 / 3600)
    local minutes = math.floor(seconds % 3600 / 60)
    seconds = math.floor(seconds % 60)
    if StartingSeconds < 60 then
        return tostring(math.floor(StartingSeconds)).. "s"
    elseif StartingSeconds < 3600 then
        return string.format("%d:%02d", minutes, seconds)
    elseif StartingSeconds < 86400 then
        return string.format("%d:%02d:%02d", hours, minutes, seconds)
    else
        return string.format("%d:%02d:%02d:%02d", days, hours, minutes, seconds)
    end
end

SetGlobal("is mission over")
local function IsMissionOver()
    return Workspace:GetAttribute("MissionCleared") or false
end

SetGlobal("check for avoid mobs")
local function CheckForAvoidMobs()
    if IsDungeon and not SV.CanRequire then
        local Success, Result = pcall(function()
            local GetPartyData = Remotes:WaitForChild("Party_GetPartyData", math.huge):InvokeServer()
            SV.PartyRaidID = GetPartyData.RaidID.Value
            if SV.PartyRaidID == 1 then AvoidMobs["BOSSDireBoarwolf"] = true; AvoidMobs["BOSSTreeEnt"] = true end -- World 1
            if SV.PartyRaidID == 20 then AvoidMobs["BOSSAnubis"] = true; AvoidMobs["BOSSHogRider"] = true end -- World 4
            if SV.PartyRaidID == 22 then AvoidMobs["BOSSFallenKing"] = true end -- The Fallen Throne
            if SV.PartyRaidID == 24 then AvoidMobs["CorruptedGreaterTree"] = true end -- World 5
            if SV.PartyRaidID == 25 then AvoidMobs["BOSSKrakenMain"] = true; AvoidMobs["DavyJones"] = true; AvoidMobs["Nautilus"] = true; AvoidMobs["PirateCrab"] = true end -- World 6
            if SV.PartyRaidID == 26 then AvoidMobs["HadesCerberus"] = true; AvoidMobs["SentryOfCerberus"] = true; AvoidMobs["MinotaurDungeonBoss"] = true end -- World 7
            if SV.PartyRaidID == 28 then AvoidMobs["BOSSEvilSanta"] = true end -- North Pole 
            if SV.PartyRaidID == 32 then AvoidMobs["RustyCommander"] = true; AvoidMobs["AetherKing"] = true end -- World 9
            if SV.PartyRaidID == 41 then AvoidMobs["MiniBossCrystalWeaver"] = true; AvoidMobs["DungeonBOSSCrystalWolf"] = true; AvoidMobs["BOSSKandrix"] = true end -- World 10
            if SV.PartyRaidID == 44 then AvoidMobs["EVENTBOSSVane"] = true; AvoidMobs["BOSSDarkriseDarkDragon"] = true end -- Vane's Lair
            if SV.PartyRaidID == 45 then AvoidMobs["EVENTBOSSKraken"] = true; AvoidMobs["EVENTBOSSDavyJones"] = true end -- The Depths
            if SV.PartyRaidID == 46 then AvoidMobs["EVENTBOSSCupid"] = true end -- Cradle of Hearts
        end)
        if not Success then
            SaveErrorToFile("BOSS MOBS", Result)
        end
    else
        AvoidMobs = nil
    end
end

SetGlobal("check player ping")
local function CheckPlayerPing()
    local Success, Result = pcall(function()
        while not KillSwitch do
            if PingMultiplier ~= 0 then
                PlayerPing = LocalPlayer:GetNetworkPing() * PingMultiplier
            else
                PlayerPing = 0
            end
            task.wait(1)
        end
    end)
    if not Success then
        SaveErrorToFile("PLAYER PING", Result)
    end
end

