-- || CREATE GUI FOR SCRIPT ERRORS ||
SetGlobal("error gui")
local EF = {}
local function MakeErrorGui(MessageTitle, Message, Extra)

    if not Extra or Extra == "" or Extra == "nil" then
        Extra = "Extra: <font color='#ff3333'>no extra info</font>"
    else
        Extra = string.format("Extra: <font color='#ff3333'>%*</font>", Extra)
    end

  local obj1 = Instance.new("ScreenGui")
    obj1.IgnoreGuiInset = true
    obj1.Name = "Script_Error"
    obj1.Parent = EF.HideGui() or game:GetService("CoreGui")

    local obj2 = Instance.new("Frame")
        obj2.Size = UDim2.new(1, 0, 1, 0)
        obj2.BackgroundTransparency = 1
        obj2.Position = UDim2.new(0.5, 0, 0.5, 0)
        obj2.Name = "Script_Error"
        obj2.AnchorPoint = Vector2.new(0.5, 0.5)
        obj2.Parent = obj1

        local obj3 = Instance.new("Frame")
            obj3.BackgroundColor3 = Color3.fromHex("e2e2ff")
            obj3.Size = UDim2.new(0.459500968, 0, 0.488323361, 0)
            obj3.Position = UDim2.new(0.5, 0, 0.5, 0)
            obj3.Name = "Error_Frame"
            obj3.AnchorPoint = Vector2.new(0.5, 0.5)
            obj3.Parent = obj2

            local obj4 = Instance.new("UICorner")
                obj4.Name = "UICorner"
                obj4.CornerRadius = UDim.new(0.0500000007, 0)
                obj4.Parent = obj3

            local obj5 = Instance.new("TextLabel")
                obj5.TextWrapped = true
                obj5.Size = UDim2.new(0.421533257, 0, 0.112499997, 0)
                obj5.BackgroundTransparency = 1
                obj5.Position = UDim2.new(0.0144872097, 0, 0.0152609488, 0)
                obj5.Name = "Error_Occurred"
                obj5.TextScaled = true
                obj5.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
                obj5.Text = "A script error has occurred"
                obj5.TextSize = 37
                obj5.Parent = obj3

            local obj6 = Instance.new("ImageButton")
                obj6.BackgroundColor3 = Color3.fromHex("5650f6")
                obj6.Image = ""
                obj6.Size = UDim2.new(0.25, 0, 0.150000006, 0)
                obj6.Position = UDim2.new(0.739221275, 0, 0.828954279, 0)
                obj6.Name = "Join_Button"
                obj6.Selectable = true
                obj6.Parent = obj3

                local obj7 = Instance.new("UICorner")
                    obj7.Name = "UICorner"
                    obj7.CornerRadius = UDim.new(0.25, 0)
                    obj7.Parent = obj6

                local obj8 = Instance.new("TextLabel")
                    obj8.TextWrapped = true
                    obj8.Size = UDim2.new(1, 0, 1, 0)
                    obj8.BackgroundTransparency = 1
                    obj8.Position = UDim2.new(0.5, 0, 0.5, 0)
                    obj8.RichText = true
                    obj8.Name = "Join"
                    obj8.TextScaled = true
                    obj8.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
                    obj8.AnchorPoint = Vector2.new(0.5, 0.5)
                    obj8.TextColor3 = Color3.fromHex("e2e2e2")
                    obj8.Text = "Join discord"
                    obj8.TextSize = 35
                    obj8.Parent = obj6

                local obj9 = Instance.new("UIPadding")
                    obj9.PaddingTop = UDim.new(0.174999997, 0)
                    obj9.PaddingLeft = UDim.new(0.150000006, 0)
                    obj9.Name = "UIPadding"
                    obj9.PaddingBottom = UDim.new(0.174999997, 0)
                    obj9.PaddingRight = UDim.new(0.150000006, 0)
                    obj9.Parent = obj6

            local obj10 = Instance.new("ImageButton")
                obj10.BackgroundColor3 = Color3.fromHex("919191")
                obj10.Image = ""
                obj10.Size = UDim2.new(0.25, 0, 0.150000006, 0)
                obj10.BackgroundTransparency = 0.75
                obj10.Position = UDim2.new(0.466563225, 0, 0.828954279, 0)
                obj10.Name = "Close_Button"
                obj10.Selectable = true
                obj10.ImageColor3 = Color3.fromHex("ff3333")
                obj10.Parent = obj3

                local obj11 = Instance.new("UICorner")
                    obj11.Name = "UICorner"
                    obj11.CornerRadius = UDim.new(0.25, 0)
                    obj11.Parent = obj10

                local obj12 = Instance.new("TextLabel")
                    obj12.TextWrapped = true
                    obj12.Size = UDim2.new(1, 0, 1, 0)
                    obj12.BackgroundTransparency = 1
                    obj12.Position = UDim2.new(0.5, 0, 0.5, 0)
                    obj12.Name = "Close"
                    obj12.TextScaled = true
                    obj12.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
                    obj12.AnchorPoint = Vector2.new(0.5, 0.5)
                    obj12.Text = "close"
                    obj12.TextSize = 25
                    obj12.Parent = obj10

                local obj13 = Instance.new("UIPadding")
                    obj13.PaddingTop = UDim.new(0.174999997, 0)
                    obj13.PaddingLeft = UDim.new(0.150000006, 0)
                    obj13.Name = "UIPadding"
                    obj13.PaddingBottom = UDim.new(0.174999997, 0)
                    obj13.PaddingRight = UDim.new(0.150000006, 0)
                    obj13.Parent = obj10

            local obj14 = Instance.new("Frame")
                obj14.BackgroundColor3 = Color3.fromHex("d0d0eb")
                obj14.Size = UDim2.new(0.45655039, 0, 0.114407644, 0)
                obj14.BackgroundTransparency = 0.25
                obj14.Position = UDim2.new(0.5, 0, 0.16990459, 0)
                obj14.Name = "Error_Location"
                obj14.AnchorPoint = Vector2.new(0.5, 0.5)
                obj14.Parent = obj3

                local obj15 = Instance.new("TextLabel")
                    obj15.TextWrapped = true
                    obj15.Size = UDim2.new(1.00000012, 0, 1.00000024, 0)
                    obj15.BackgroundTransparency = 1
                    obj15.Position = UDim2.new(0.50000006, 0, 0.500000119, 0)
                    obj15.RichText = true
                    obj15.Name = "Location"
                    obj15.TextScaled = true
                    obj15.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
                    obj15.AnchorPoint = Vector2.new(0.5, 0.5)
                    obj15.TextColor3 = Color3.fromHex("ff3333")
                    obj15.Text = MessageTitle
                    obj15.TextSize = 35
                    obj15.Parent = obj14

                local obj16 = Instance.new("UICorner")
                    obj16.Name = "UICorner"
                    obj16.CornerRadius = UDim.new(0.200000003, 0)
                    obj16.Parent = obj14

                local obj17 = Instance.new("UIPadding")
                    obj17.PaddingTop = UDim.new(0.100000001, 0)
                    obj17.PaddingLeft = UDim.new(0.100000001, 0)
                    obj17.Name = "UIPadding"
                    obj17.PaddingBottom = UDim.new(0.100000001, 0)
                    obj17.PaddingRight = UDim.new(0.100000001, 0)
                    obj17.Parent = obj14

            local obj18 = Instance.new("Frame")
                obj18.BackgroundColor3 = Color3.fromHex("d0d0eb")
                obj18.Size = UDim2.new(0.899999857, 0, 0.566264868, 0)
                obj18.BackgroundTransparency = 0.25
                obj18.Position = UDim2.new(0.5, 0, 0.525351286, 0)
                obj18.Name = "Error_Text"
                obj18.AnchorPoint = Vector2.new(0.5, 0.5)
                obj18.Parent = obj3

                local obj19 = Instance.new("TextLabel")
                    obj19.TextWrapped = true
                    obj19.Size = UDim2.new(0.995358765, 0, 0.876286268, 0)
                    obj19.BackgroundTransparency = 1
                    obj19.Position = UDim2.new(0.502320588, 0, 0.438143224, 0)
                    obj19.RichText = true
                    obj19.Name = "Error_Main"
                    obj19.TextScaled = true
                    obj19.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
                    obj19.AnchorPoint = Vector2.new(0.5, 0.5)
                    obj19.TextColor3 = Color3.fromHex("ff3333")
                    obj19.Text = Message
                    obj19.TextSize = 35
                    obj19.Parent = obj18

                local obj20 = Instance.new("UICorner")
                    obj20.Name = "UICorner"
                    obj20.CornerRadius = UDim.new(0.0500000007, 0)
                    obj20.Parent = obj18

                local obj21 = Instance.new("TextLabel")
                    obj21.TextWrapped = true
                    obj21.Size = UDim2.new(1.00000012, 0, 0.11999999, 0)
                    obj21.BackgroundTransparency = 1
                    obj21.Position = UDim2.new(0.5, 0, 0.936286449, 0)
                    obj21.RichText = true
                    obj21.Name = "Error_Extra"
                    obj21.TextScaled = true
                    obj21.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
                    obj21.AnchorPoint = Vector2.new(0.5, 0.5)
                    obj21.Text = Extra
                    obj21.TextSize = 35
                    obj21.Parent = obj18

                local obj22 = Instance.new("UIPadding")
                    obj22.PaddingTop = UDim.new(0.00999999978, 0)
                    obj22.PaddingLeft = UDim.new(0.00999999978, 0)
                    obj22.Name = "UIPadding"
                    obj22.PaddingBottom = UDim.new(0.00999999978, 0)
                    obj22.PaddingRight = UDim.new(0.00999999978, 0)
                    obj22.Parent = obj18

        local obj23 = Instance.new("Frame")
            obj23.ZIndex = -1
            obj23.Size = UDim2.new(0.459500939, 0, 0.488323361, 0)
            obj23.BackgroundTransparency = 1
            obj23.Position = UDim2.new(0.5, 0, 0.5, 0)
            obj23.Name = "Gui_Glow"
            obj23.AnchorPoint = Vector2.new(0.5, 0.5)
            obj23.Parent = obj2

            local obj24 = Instance.new("ImageButton")
                obj24.ZIndex = -1
                obj24.BackgroundColor3 = Color3.fromHex("e2e2ff")
                obj24.ImageTransparency = 0.5
                obj24.Image = "rbxassetid://136878391730807"
                obj24.Size = UDim2.new(1.09508789, 0, 1.11842096, 0)
                obj24.BackgroundTransparency = 1
                obj24.Position = UDim2.new(0.5, 0, 0.5, 0)
                obj24.Name = "Glow_Image"
                obj24.Selectable = true
                obj24.ImageColor3 = Color3.fromHex("e2e2ff")
                obj24.AnchorPoint = Vector2.new(0.5, 0.5)
                obj24.Parent = obj23

	local Error_Blur = MakeGuiElement("BlurEffect", {
		Size = 50,
		Parent = game:GetService("Lighting")
	})

    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(obj1, "OnTopOfCoreBlur", true)
        elseif setscriptable then
            setscriptable(obj1, "OnTopOfCoreBlur", true)
            obj1.OnTopOfCoreBlur = Enabled
            setscriptable(obj1, "OnTopOfCoreBlur", false)
        end
    end)

    local ErrorGuiDiscordButton = obj6.MouseButton1Click:Connect(function()
        if setclipboard then
            setclipboard("https://discord.gg/782gpXHVvd")
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "Copied!",
                Text = "The invite to the discord has been copied to your devices clipboard!",
                Duration = 5,
                Icon = "rbxasset://textures/ui/LuaApp/ExternalSite/discord@3x.png",
                DisplayOrder = math.huge
            })
        end
    end)

    local ErrorGuiClosed
	obj10.MouseButton1Click:Once(function()
		Error_Blur:Destroy()
        Error_Blur = nil
		obj1:Destroy()
        obj1 = nil
        ErrorGuiDiscordButton:Disconnect()
        ErrorGuiDiscordButton = nil
        ErrorGuiClosed = true
	end)

    repeat
        task.wait()
    until ErrorGuiClosed
end

