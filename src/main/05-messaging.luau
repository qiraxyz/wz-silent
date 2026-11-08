SetGlobal("request message")
local function RequestMessage(WebsiteLink, MessageContent, HighRiskRequest)
    if not WebsiteLink and not HighRiskRequest then
        warn("No webhook link provided")
        return
    end
    if not EF.SendRequest then
        return
    end
    EF.SendRequest({
        Url = WebsiteLink,
        Method = "POST",
        Headers = {
            ["Content-Type"] = "application/json"
        },
        Body = HttpService:JSONEncode(MessageContent)
    })
end

SetGlobal("save error to file")
local function SaveErrorToFile(ErrorLocation, ErrorMessage, ExtraInfo)
    if ISV.TeleportingToAnotherServer then
        return
    end
    ErrorLocation = tostring(ErrorLocation)
    ErrorMessage = tostring(ErrorMessage)
    ExtraInfo = tostring(ExtraInfo)
    local ErrorFileName = "AVH_script_error.txt"
    appendfile(ErrorFileName, string.format(
        "Error: %*\nLocation: %*Extra info: %*\nDate: %*\n\n",
        ErrorMessage, ErrorLocation, ExtraInfo, os.date()
    ))
    MakeErrorGui(ErrorLocation, ErrorMessage, ExtraInfo, nil)
end

SetGlobal("identifying executor")
do
    local Success, Result = pcall(function()
        print("AVH: player is using", EF.ExecutorName, EF.ExecutorVersion)
    end)
    if not Success then
        if not EF.GetExecutor then
            print("AVH: couldn't identify executor, identity function missing.")
        else
            print("AVH: couldn't identify executor,", Result)
        end
    end
end

SetGlobal("setting up ignore file download dates")
do
    local Success, Result = pcall(function()
        local FileName = "AVH/ignore/DD"
        if not isfile(FileName) then
            writefile(FileName, HttpService:JSONEncode(
                {
                    P = { T = os.clock(), V = 0 },
                    L = { T = os.clock(), V = 0 },
                    C = { T = os.clock(), V = 0 },
                    S = { T = os.clock(), V = 0 }
                }
            ))
        end
    end)
    if not Success then
        SaveErrorToFile("FILE DATA", Result)
    end
end

