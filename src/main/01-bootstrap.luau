if not game:IsLoaded() then game.Loaded:Wait() end

-- || CHECK IF IN WORLD ZERO ||
if tostring(game.GameId) ~= "985731078" then -- set to string or obfuscation can mess it up
    game:Shutdown()
end

if _G.ScriptRunning then
    return
end
_G.ScriptRunning = true -- prevent script from being loaded twice

local ScriptLoadingStart = os.clock()
-- || CHECK STEP || - turn on to see scripts loading progress
do
    local TrackProgress = false
    if TrackProgress then
        task.spawn(function()
            repeat
                print(_G.ScriptStep)
                task.wait(1)
            until _G.ScriptStep == "end"
            print("loaded everything")
        end)
    end
end

local GlobalCount = 0
local function SetGlobal(Text)
    if GlobalCount == 5 then
        task.wait()
    end

    _G.ScriptStep = Text
    GlobalCount += 1
end

-- || CREATE GUI ELEMENTS ||
local function MakeGuiElement(Type, ...)
    local NewUI = Instance.new(Type)
    local GuiTable = ...
    for Element, Data in GuiTable do
        NewUI[Element] = Data
    end
    return NewUI
end

