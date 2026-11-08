-- [bundle] note: AVH trading module (appended, not present in the original monolith)
-- Ports the "purchase detection" feature (source: liomarket.luau, wz-trading repo) into
-- the hub UI: listens to Remotes.Shop_PurchasedFromShop and sends a Discord embed to up
-- to two user webhooks with filters (Own Booth / Capture All), optional live gold reading
-- from PlayerGui.Inventory.CoinDisplay and an optional coin icon thumbnail.
-- Rebranded to AVH conventions: no Rayfield (uses the hub window), webhook sends go
-- through RequestMessage, settings persist to AVH/trading.json, logs prefix "AVH Trading".
SetGlobal("AVH trading tools")

local AVH_Trading = {
    Webhook = {
        [1] = { Url = "", OwnBooth = false, CaptureAll = false },
        [2] = { Url = "", OwnBooth = false, CaptureAll = false },
    },
    GoldSuffix = "gold",
    DecimalSeparator = ".",
    ShowCurrentGold = false,
    ShowCoinImage = false,
    SaveScheduled = false,
}

local AVH_TradingConfigPath = "AVH/trading.json"

local function AVH_TradingNotify(Message, Duration)
    pcall(function()
        Library:Notify("AVH Trading: " .. Message, Duration or 4)
    end)
end

-- ================= utils (ported from liomarket 02_utils) =================
local function AVH_TradingHasFileAPI()
    return type(writefile) == "function"
        and type(isfile) == "function"
        and type(readfile) == "function"
end

local function AVH_TradingTrim(Value)
    return (tostring(Value):gsub("^%s+", ""):gsub("%s+$", ""))
end

--[[
    FormatAngka(40000) -> "40.000"
]]
local function AVH_TradingFormatAngka(Nilai, Separator)
    Separator = Separator or "."
    local Teks = tostring(Nilai):gsub("[^%d%-]", "")
    local Negatif = string.sub(Teks, 1, 1) == "-"
    if Negatif then
        Teks = string.sub(Teks, 2)
    end
    local Bulat, Desimal = string.match(Teks, "^(%d+)%.(%d+)$")
    Bulat = Bulat or Teks
    local Hasil = ""
    for I = 1, #Bulat do
        if I > 1 and (#Bulat - I + 1) % 3 == 0 then
            Hasil = Hasil .. Separator
        end
        Hasil = Hasil .. string.sub(Bulat, I, I)
    end
    if Desimal then
        Hasil = Hasil .. "," .. Desimal
    end
    if Negatif then
        Hasil = "-" .. Hasil
    end
    return Hasil
end

local function AVH_TradingFormatGold(Nilai, Suffix, Separator)
    Suffix = Suffix or "gold"
    if Nilai == nil then
        return "Unknown"
    end
    return AVH_TradingFormatAngka(Nilai, Separator) .. " " .. Suffix
end

local function AVH_TradingResolveName(Value)
    if Value == nil then
        return nil
    end
    if typeof(Value) == "Instance" then
        return Value.Name
    end
    if type(Value) == "string" then
        local Bersih = AVH_TradingTrim(Value)
        if Bersih == "" then
            return nil
        end
        return Bersih
    end
    return nil
end

local function AVH_TradingResolveItemName(Value)
    if Value == nil then
        return "Unknown"
    end
    if typeof(Value) == "Instance" then
        local Nama = Value.Name
        if Nama == "" then
            return "Unknown"
        end
        return Nama
    end
    if type(Value) == "string" then
        local Bersih = AVH_TradingTrim(Value)
        if Bersih == "" then
            return "Unknown"
        end
        return Bersih
    end
    return tostring(Value)
end

local function AVH_TradingWebhookMode(Index)
    local W = AVH_Trading.Webhook[Index]
    if not W then
        return "Off"
    end
    if W.CaptureAll then
        return "All"
    end
    if W.OwnBooth then
        return "OwnBooth"
    end
    return "Off"
end

local function AVH_TradingFilterPasses(Mode, SellerName)
    if Mode == "All" then
        return true
    end
    if Mode == "OwnBooth" then
        return SellerName == PlayerName
    end
    return false
end

-- ================= current gold reader (ported from liomarket) =================
local AVH_COIN_PATH = { "Inventory", "Inventory", "CoinDisplay" }
local AVH_GOLD_MULTIPLIER = { k = 1e3, m = 1e6, b = 1e9, t = 1e12 }
local AVH_GoldLabel = nil
local AVH_GoldCache = nil
local AVH_CoinImageLabel = nil
local AVH_CoinImageUrl = nil

local function AVH_TradingFindCoinNode(Name)
    local Ok, Result = pcall(function()
        local Gui = LocalPlayer:FindFirstChild("PlayerGui")
        if not Gui then
            return nil
        end
        local Node = Gui
        for _, Step in AVH_COIN_PATH do
            Node = Node:FindFirstChild(Step)
            if not Node then
                return nil
            end
        end
        return Node:FindFirstChild(Name)
    end)
    return Ok and Result or nil
end

local function AVH_TradingParseGoldText(Text)
    local S = AVH_TradingTrim(Text)
    if S == "" then
        return nil
    end
    S = string.match(S, "^(%S+)") or S
    local Multiplier = 1
    local NumPart, MultPart = string.match(S, "^(.-)([kKmMbBtT])$")
    if NumPart then
        local M = AVH_GOLD_MULTIPLIER[string.lower(MultPart)]
        if not M then
            return nil
        end
        Multiplier = M
        S = string.gsub(NumPart, "[,%s]", "")
    else
        S = string.gsub(S, "[^%d]", "")
    end
    local Value = tonumber(S)
    if not Value then
        return nil
    end
    return Value * Multiplier
end

local function AVH_TradingGetGoldLabel()
    if AVH_GoldLabel and AVH_GoldLabel.Parent then
        return AVH_GoldLabel
    end
    AVH_GoldLabel = AVH_TradingFindCoinNode("AmountLabel")
    return AVH_GoldLabel
end

local function AVH_TradingGetCoinImageLabel()
    if AVH_CoinImageLabel and AVH_CoinImageLabel.Parent then
        return AVH_CoinImageLabel
    end
    AVH_CoinImageLabel = AVH_TradingFindCoinNode("ImageLabel")
    AVH_CoinImageUrl = nil -- asset can change, drop the cached URL
    return AVH_CoinImageLabel
end

local function AVH_TradingResolveCoinImageUrl()
    if AVH_CoinImageUrl then
        return AVH_CoinImageUrl
    end
    local Label = AVH_TradingGetCoinImageLabel()
    if not Label then
        return nil
    end
    local Raw = Label.Image
    if type(Raw) ~= "string" or Raw == "" then
        return nil
    end
    local Id = string.match(Raw, "rbxassetid://(%d+)")
    if not Id then
        return nil
    end
    AVH_CoinImageUrl = "https://assetdelivery.roblox.com/v1/asset/?id=" .. Id
        .. "&width=128&height=128&format=Png"
    return AVH_CoinImageUrl
end

local function AVH_TradingReadCurrentGold()
    local Label = AVH_TradingGetGoldLabel()
    if not Label then
        return AVH_GoldCache
    end
    local Ok, Text = pcall(function()
        return Label.Text
    end)
    if Ok and type(Text) == "string" then
        local Value = AVH_TradingParseGoldText(Text)
        if Value then
            AVH_GoldCache = Value
        end
    end
    return AVH_GoldCache
end

-- background cache warmer (ported from liomarket)
task.spawn(function()
    AVH_TradingReadCurrentGold()
    while LocalPlayer and LocalPlayer.Parent and not ScriptUnloaded do
        task.wait(10)
        if AVH_Trading.ShowCurrentGold then
            AVH_TradingReadCurrentGold()
        end
        if AVH_Trading.ShowCoinImage and AVH_CoinImageUrl and not AVH_TradingGetCoinImageLabel() then
            AVH_CoinImageUrl = nil
        end
    end
end)

-- ================= persistence =================
local function AVH_TradingSnapshot()
    return {
        version = 1,
        savedAt = os.time(),
        webhook1 = {
            url = AVH_Trading.Webhook[1].Url,
            ownBooth = AVH_Trading.Webhook[1].OwnBooth,
            captureAll = AVH_Trading.Webhook[1].CaptureAll,
        },
        webhook2 = {
            url = AVH_Trading.Webhook[2].Url,
            ownBooth = AVH_Trading.Webhook[2].OwnBooth,
            captureAll = AVH_Trading.Webhook[2].CaptureAll,
        },
        goldSuffix = AVH_Trading.GoldSuffix,
        decimalSeparator = AVH_Trading.DecimalSeparator,
        showCurrentGold = AVH_Trading.ShowCurrentGold,
        showCoinImage = AVH_Trading.ShowCoinImage,
    }
end

local function AVH_TradingSave()
    if not AVH_TradingHasFileAPI() then
        return
    end
    pcall(function()
        if makefolder and not isfolder("AVH") then
            makefolder("AVH")
        end
        writefile(AVH_TradingConfigPath, HttpService:JSONEncode(AVH_TradingSnapshot()))
    end)
end

--[[
    Debounced save: HTTP-URL inputs fire a callback per keystroke, so writing
    on every change would hammer the disk. Mark dirty, flush 2s after the
    last change instead.
]]
local function AVH_TradingScheduleSave()
    if AVH_Trading.SaveScheduled or not AVH_TradingHasFileAPI() then
        return
    end
    AVH_Trading.SaveScheduled = true
    task.delay(2, function()
        AVH_Trading.SaveScheduled = false
        AVH_TradingSave()
    end)
end

local function AVH_TradingApplyLoaded(Data)
    if type(Data) ~= "table" then
        return
    end
    for I = 1, 2 do
        local W = Data["webhook" .. I]
        if type(W) == "table" then
            if type(W.url) == "string" then
                AVH_Trading.Webhook[I].Url = AVH_TradingTrim(W.url)
            end
            if W.ownBooth ~= nil then
                AVH_Trading.Webhook[I].OwnBooth = W.ownBooth == true
            end
            if W.captureAll ~= nil then
                AVH_Trading.Webhook[I].CaptureAll = W.captureAll == true
            end
        end
    end
    if type(Data.goldSuffix) == "string" and AVH_TradingTrim(Data.goldSuffix) ~= "" then
        AVH_Trading.GoldSuffix = AVH_TradingTrim(Data.goldSuffix)
    end
    if type(Data.decimalSeparator) == "string" and AVH_TradingTrim(Data.decimalSeparator) ~= "" then
        AVH_Trading.DecimalSeparator = AVH_TradingTrim(Data.decimalSeparator)
    end
    if Data.showCurrentGold ~= nil then
        AVH_Trading.ShowCurrentGold = Data.showCurrentGold == true
    end
    if Data.showCoinImage ~= nil then
        AVH_Trading.ShowCoinImage = Data.showCoinImage == true
    end
end

do
    local Ok, Raw = pcall(function()
        return AVH_TradingHasFileAPI() and isfile(AVH_TradingConfigPath) and readfile(AVH_TradingConfigPath) or nil
    end)
    if Ok and type(Raw) == "string" then
        local Decoded
        local DecodeOk = pcall(function()
            Decoded = HttpService:JSONDecode(Raw)
        end)
        if DecodeOk then
            AVH_TradingApplyLoaded(Decoded)
            print("AVH Trading: settings loaded from " .. AVH_TradingConfigPath)
        end
    end
end

-- ================= message builder (ported from liomarket 05_message) =================
local AVH_EMBED_COLOR_GOLD = 0xF5C518

local function AVH_TradingSafeValue(Value)
    local Text = tostring(Value or "")
    if AVH_TradingTrim(Text) == "" then
        return "-"
    end
    return Text
end

local function AVH_TradingEmbedField(Name, Value, Inline)
    return {
        name = AVH_TradingSafeValue(Name),
        value = AVH_TradingSafeValue(Value),
        inline = Inline == true,
    }
end

local function AVH_TradingBuildMessage(Data)
    local Suffix = AVH_Trading.GoldSuffix
    local Separator = AVH_Trading.DecimalSeparator

    local UnitPrice = AVH_TradingFormatGold(Data.UnitPrice, Suffix, Separator)
    local Total = AVH_TradingFormatGold(Data.Total, Suffix, Separator)
    local Remaining = AVH_TradingFormatGold(Data.Remaining, Suffix, Separator)
    local Quantity = AVH_TradingFormatAngka(Data.Quantity, Separator)

    local CurrentGold = nil
    if Data.CurrentGold ~= nil then
        CurrentGold = AVH_TradingFormatAngka(Data.CurrentGold, Separator) .. " " .. Suffix
    end

    local Embed = {
        title = "Purchase Detected",
        description = AVH_TradingSafeValue(Data.Item),
        color = AVH_EMBED_COLOR_GOLD,
        fields = {
            AVH_TradingEmbedField("Buyer", "`" .. Data.Buyer .. "`", true),
            AVH_TradingEmbedField("Seller", "`" .. Data.Seller .. "`", true),
            AVH_TradingEmbedField("Quantity", "`" .. Quantity .. "`", true),
            AVH_TradingEmbedField("Unit Price", "`" .. UnitPrice .. "`", true),
            AVH_TradingEmbedField("Total", "`" .. Total .. "`", true),
            AVH_TradingEmbedField("Remaining", "`" .. Remaining .. "`", true),
        },
    }
    if Data.CoinImageUrl then
        Embed.thumbnail = { url = Data.CoinImageUrl }
    end

    local Lines = {
        "**Purchase Detected**",
        "",
        string.format("**Buyer**  : `%s`", Data.Buyer),
        string.format("**Seller** : `%s`", Data.Seller),
        string.format("**Item**   : `%s`", Data.Item),
        "",
        string.format("**Quantity**   : `%s`", Quantity),
        string.format("**Unit Price** : `%s`", UnitPrice),
        string.format("**Total**      : `%s`", Total),
        string.format("**Remaining**  : `%s`", Remaining),
    }
    if CurrentGold then
        table.insert(Lines, string.format("**Current Gold** : `%s`", CurrentGold))
    end

    return table.concat(Lines, "\n"), Embed
end

local function AVH_TradingSendMessage(Pesan, Embed, SellerName)
    local Results = { false, false }
    for I = 1, 2 do
        local W = AVH_Trading.Webhook[I]
        local Mode = AVH_TradingWebhookMode(I)
        if Mode ~= "Off" and AVH_TradingTrim(W.Url) ~= "" then
            if AVH_TradingFilterPasses(Mode, SellerName) then
                local Ok = pcall(function()
                    RequestMessage(W.Url, { embeds = { Embed } }, false)
                end)
                Results[I] = Ok
            end
        end
    end
    return Results
end

-- ================= purchase event =================
local AVH_MIN_ARGS = 6

local function AVH_TradingOnPurchase(...)
    if AVH_TradingWebhookMode(1) == "Off" and AVH_TradingWebhookMode(2) == "Off" then
        return
    end
    local Args = { ... }
    if #Args < AVH_MIN_ARGS then
        return
    end
    local BuyerName = AVH_TradingResolveName(Args[1])
    local SellerName = AVH_TradingResolveName(Args[2])
    if not BuyerName or not SellerName then
        return
    end
    local ItemName = AVH_TradingResolveItemName(Args[3])

    local IsOwnBooth = (SellerName == PlayerName)
    local Data = {
        Buyer = BuyerName,
        Seller = IsOwnBooth and PlayerName or SellerName,
        Item = ItemName,
        Quantity = Args[4],
        UnitPrice = Args[5],
        Total = nil,
        Remaining = Args[6],
        CurrentGold = AVH_Trading.ShowCurrentGold and AVH_TradingReadCurrentGold() or nil,
        CoinImageUrl = AVH_Trading.ShowCoinImage and AVH_TradingResolveCoinImageUrl() or nil,
    }
    local QuantityNumber = tonumber(Args[4])
    local PriceNumber = tonumber(Args[5])
    if QuantityNumber and PriceNumber then
        Data.Total = QuantityNumber * PriceNumber
    end

    local Pesan, Embed = AVH_TradingBuildMessage(Data)
    print(Pesan)
    local Results = AVH_TradingSendMessage(Pesan, Embed, Data.Seller)
    if Results[1] or Results[2] then
        local Qty = AVH_TradingFormatAngka(Data.Quantity, AVH_Trading.DecimalSeparator)
        local Total = AVH_TradingFormatGold(Data.Total, AVH_Trading.GoldSuffix, AVH_Trading.DecimalSeparator)
        AVH_TradingNotify(string.format("%s beli %s x%s - %s", BuyerName, ItemName, Qty, Total), 5)
    end
end

task.spawn(function()
    local Ok, PurchaseEvent = pcall(function()
        return Remotes:WaitForChild("Shop_PurchasedFromShop", math.huge)
    end)
    if Ok and PurchaseEvent then
        ConnectionTable["avhtradingpurchase"] = PurchaseEvent.OnClientEvent:Connect(AVH_TradingOnPurchase)
        print("AVH Trading: listening to Shop_PurchasedFromShop")
    else
        print("AVH Trading: Shop_PurchasedFromShop not found, feature inactive")
    end
end)

-- ================= UI =================
local Window = _G.AVH_DebugWindow
if not Window then
    print("AVH Trading: no window reference, UI skipped (event listener stays active)")
else
    local Ok, TradingTab = pcall(function()
        return Window:AddTab({
            Name = "Trading",
            Icon = "rbxassetid://9671045892"
        })
    end)
    if Ok and TradingTab then
        local OkLeft, LeftTabbox = pcall(function()
            return TradingTab:AddLeftTabbox("Left Tabbox")
        end)
        local OkRight, RightTabbox = pcall(function()
            return TradingTab:AddRightTabbox("Right Tabbox")
        end)
        if OkLeft and LeftTabbox and OkRight and RightTabbox then
            local OkMain, WebhookTab = pcall(function()
                return LeftTabbox:AddTab("Webhooks")
            end)
            local OkInfo, InfoTab = pcall(function()
                return LeftTabbox:AddTab("Message info")
            end)
            local OkStatus, StatusTab = pcall(function()
                return RightTabbox:AddTab("Status")
            end)
            if OkMain and WebhookTab and OkInfo and InfoTab and OkStatus and StatusTab then

                WebhookTab:AddLabel("Purchase detection webhooks", true)
                local WebhookInputs = {}
                local OwnBoothToggles = {}
                local CaptureAllToggles = {}

                local function ModeLabel(Index)
                    local Mode = AVH_TradingWebhookMode(Index)
                    if Mode == "Off" then
                        return "Nonaktif"
                    elseif Mode == "All" then
                        return "Capture All"
                    end
                    return "Own Booth"
                end

                for I = 1, 2 do
                    WebhookTab:AddLabel("Webhook " .. I, false)
                    pcall(function()
                        WebhookInputs[I] = WebhookTab:AddInput("AVHTradingWebhookUrl" .. I, {
                            Text = "Webhook " .. I,
                            Placeholder = "https://discord.com/api/webhooks/",
                            Default = AVH_Trading.Webhook[I].Url,
                            Callback = function(Value)
                                AVH_Trading.Webhook[I].Url = AVH_TradingTrim(type(Value) == "table" and Value.Value or Value)
                                AVH_TradingScheduleSave()
                            end
                        })
                    end)
                end

                WebhookTab:AddButton({
                    Text = "Test webhook 1",
                    Tooltip = "Sends a test message to webhook 1",
                    Callback = function()
                        if AVH_TradingTrim(AVH_Trading.Webhook[1].Url) == "" then
                            return AVH_TradingNotify("Webhook 1 belum diisi.", 3)
                        end
                        local OkTest = pcall(function()
                            RequestMessage(AVH_Trading.Webhook[1].Url, { content = "AVH Trading test message!" }, false)
                        end)
                        AVH_TradingNotify(OkTest and "Webhook 1: terkirim." or "Webhook 1: gagal.", 3)
                    end
                })
                WebhookTab:AddButton({
                    Text = "Test webhook 2",
                    Tooltip = "Sends a test message to webhook 2",
                    Callback = function()
                        if AVH_TradingTrim(AVH_Trading.Webhook[2].Url) == "" then
                            return AVH_TradingNotify("Webhook 2 belum diisi.", 3)
                        end
                        local OkTest = pcall(function()
                            RequestMessage(AVH_Trading.Webhook[2].Url, { content = "AVH Trading test message!" }, false)
                        end)
                        AVH_TradingNotify(OkTest and "Webhook 2: terkirim." or "Webhook 2: gagal.", 3)
                    end
                })

                for I = 1, 2 do
                    WebhookTab:AddLabel("Webhook " .. I .. " (" .. ModeLabel(I) .. ")", false)
                    pcall(function()
                        OwnBoothToggles[I] = WebhookTab:AddToggle("AVHTradingOwnBooth" .. I, {
                            Text = "Own booth only",
                            Default = AVH_Trading.Webhook[I].OwnBooth,
                            Tooltip = "Only log purchases made in your own booth",
                            Callback = function(Value)
                                AVH_Trading.Webhook[I].OwnBooth = Value == true
                                AVH_TradingScheduleSave()
                            end
                        })
                    end)
                    pcall(function()
                        CaptureAllToggles[I] = WebhookTab:AddToggle("AVHTradingCaptureAll" .. I, {
                            Text = "Capture all",
                            Default = AVH_Trading.Webhook[I].CaptureAll,
                            Tooltip = "Log every purchase (overrides Own booth only)",
                            Callback = function(Value)
                                AVH_Trading.Webhook[I].CaptureAll = Value == true
                                AVH_TradingScheduleSave()
                            end
                        })
                    end)
                end

                InfoTab:AddLabel("Extra info in the message", true)
                pcall(function()
                    InfoTab:AddToggle("AVHTradingShowCurrentGold", {
                        Text = "Show current gold",
                        Default = AVH_Trading.ShowCurrentGold,
                        Tooltip = "Adds your live gold amount (from the inventory UI) to the message",
                        Callback = function(Value)
                            AVH_Trading.ShowCurrentGold = Value == true
                            if AVH_Trading.ShowCurrentGold then
                                local Gold = AVH_TradingReadCurrentGold()
                                if Gold then
                                    AVH_TradingNotify("Gold lu: " .. AVH_TradingFormatAngka(Gold, AVH_Trading.DecimalSeparator), 4)
                                else
                                    AVH_TradingNotify("Label gold belum ketemu, buka Inventory dulu lalu coba lagi.", 5)
                                end
                            end
                            AVH_TradingScheduleSave()
                        end
                    })
                end)
                pcall(function()
                    InfoTab:AddToggle("AVHTradingShowCoinImage", {
                        Text = "Show coin image",
                        Default = AVH_Trading.ShowCoinImage,
                        Tooltip = "Adds a coin icon thumbnail to the Discord embed",
                        Callback = function(Value)
                            AVH_Trading.ShowCoinImage = Value == true
                            if AVH_Trading.ShowCoinImage then
                                local Url = AVH_TradingResolveCoinImageUrl()
                                if Url then
                                    AVH_TradingNotify("Icon coin akan ditempel di embed.", 4)
                                else
                                    AVH_TradingNotify("ImageLabel coin belum ketemu / bukan rbxassetid. Embed tetap terkirim tanpa gambar.", 6)
                                end
                            end
                            AVH_TradingScheduleSave()
                        end
                    })
                end)
                pcall(function()
                    InfoTab:AddInput("AVHTradingGoldSuffix", {
                        Text = "Gold suffix",
                        Placeholder = AVH_Trading.GoldSuffix,
                        Default = AVH_Trading.GoldSuffix,
                        Callback = function(Value)
                            local Bersih = AVH_TradingTrim(type(Value) == "table" and Value.Value or Value)
                            AVH_Trading.GoldSuffix = Bersih == "" and "gold" or Bersih
                            AVH_TradingScheduleSave()
                        end
                    })
                end)
                pcall(function()
                    InfoTab:AddInput("AVHTradingDecimalSeparator", {
                        Text = "Decimal separator",
                        Placeholder = AVH_Trading.DecimalSeparator,
                        Default = AVH_Trading.DecimalSeparator,
                        Callback = function(Value)
                            local Bersih = AVH_TradingTrim(type(Value) == "table" and Value.Value or Value)
                            AVH_Trading.DecimalSeparator = Bersih == "" and "." or Bersih
                            AVH_TradingScheduleSave()
                        end
                    })
                end)

                StatusTab:AddLabel("Event: Shop_PurchasedFromShop", true)
                StatusTab:AddButton({
                    Text = "Show active modes",
                    Tooltip = "Prints the current mode of both webhooks",
                    Callback = function()
                        print("AVH Trading: webhook 1 =", ModeLabel(1), "| webhook 2 =", ModeLabel(2))
                        if WebhookInputs[1] and #AVH_Trading.Webhook[1].Url == 0 then
                            print("AVH Trading: webhook 1 URL masih kosong")
                        end
                        if WebhookInputs[2] and #AVH_Trading.Webhook[2].Url == 0 then
                            print("AVH Trading: webhook 2 URL masih kosong")
                        end
                    end
                })
            else
                print("AVH Trading: debug tab sub-tabs unavailable in this UI library")
            end
        else
            print("AVH Trading: the tabboxes are unavailable in this UI library")
        end
    else
        print("AVH Trading: could not add the Trading tab to the window")
    end
end

SetGlobal("AVH trading tools loaded")
