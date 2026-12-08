--[[
    VYRE Hub — Roblox UI foundation
    Place this LocalScript in StarterPlayerScripts or execute it in a client context.
    Feature modules can be connected to the tab callbacks as they are implemented.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local COLORS = {
    Background = Color3.fromRGB(9, 5, 10),      -- #09050A
    Panel = Color3.fromRGB(22, 11, 20),         -- #160B14
    PanelAlt = Color3.fromRGB(31, 15, 28),
    Crimson = Color3.fromRGB(241, 38, 85),      -- #F12655
    Pink = Color3.fromRGB(255, 71, 120),        -- #FF4778
    Violet = Color3.fromRGB(168, 85, 247),      -- #A855F7
    Text = Color3.fromRGB(245, 237, 243),
    Muted = Color3.fromRGB(153, 135, 149),
    Stroke = Color3.fromRGB(67, 34, 54),
    Off = Color3.fromRGB(76, 57, 70),
}

local function create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return create("UICorner", { CornerRadius = UDim.new(0, radius or 10) }, parent)
end

local function stroke(parent, color, transparency)
    return create("UIStroke", {
        Color = color or COLORS.Stroke,
        Transparency = transparency or 0,
        Thickness = 1,
    }, parent)
end

local function tween(object, properties, duration)
    local info = TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local animation = TweenService:Create(object, info, properties)
    animation:Play()
    return animation
end

local old = playerGui:FindFirstChild("VYREHub")
if old then old:Destroy() end

local gui = create("ScreenGui", {
    Name = "VYREHub",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local shell = create("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(760, 500),
    BackgroundColor3 = COLORS.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, gui)
corner(shell, 22)
stroke(shell, COLORS.Crimson, 0.35)

local scale = create("UIScale", { Scale = 1 }, shell)
local function fitToScreen()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    scale.Scale = math.min(1, (viewport.X - 24) / 760, (viewport.Y - 24) / 500)
end
fitToScreen()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitToScreen)
end

-- Header
local header = create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
}, shell)
create("Frame", {
    Position = UDim2.new(0, 0, 1, -2),
    Size = UDim2.new(1, 0, 0, 2),
    BackgroundColor3 = COLORS.Crimson,
    BorderSizePixel = 0,
}, header)

local brand = create("TextLabel", {
    Position = UDim2.fromOffset(20, 8),
    Size = UDim2.fromOffset(170, 25),
    BackgroundTransparency = 1,
    Text = "VYRE HUB",
    TextColor3 = COLORS.Text,
    Font = Enum.Font.GothamBlack,
    TextSize = 19,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

create("TextLabel", {
    Position = UDim2.fromOffset(21, 32),
    Size = UDim2.fromOffset(220, 15),
    BackgroundTransparency = 1,
    Text = "CONTROL CENTER  •  BETA",
    TextColor3 = COLORS.Muted,
    Font = Enum.Font.GothamMedium,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local statusDot = create("Frame", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -48, 0.5, 0),
    Size = UDim2.fromOffset(7, 7),
    BackgroundColor3 = COLORS.Pink,
    BorderSizePixel = 0,
}, header)
corner(statusDot, 10)

create("TextLabel", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -62, 0.5, 0),
    Size = UDim2.fromOffset(95, 20),
    BackgroundTransparency = 1,
    Text = "SYSTEM READY",
    TextColor3 = COLORS.Muted,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Right,
}, header)

local close = create("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -15, 0.5, 0),
    Size = UDim2.fromOffset(25, 25),
    BackgroundColor3 = COLORS.PanelAlt,
    Text = "×",
    TextColor3 = COLORS.Text,
    Font = Enum.Font.GothamMedium,
    TextSize = 19,
    AutoButtonColor = false,
}, header)
corner(close, 10)
close.MouseButton1Click:Connect(function()
    gui.Enabled = false
end)

-- Sidebar
local sidebar = create("Frame", {
    Name = "Sidebar",
    Position = UDim2.fromOffset(0, 60),
    Size = UDim2.new(0, 176, 1, -60),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
}, shell)

create("TextLabel", {
    Position = UDim2.fromOffset(18, 17),
    Size = UDim2.fromOffset(130, 16),
    BackgroundTransparency = 1,
    Text = "MENU",
    TextColor3 = COLORS.Muted,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, sidebar)

local navList = create("Frame", {
    Position = UDim2.fromOffset(10, 43),
    Size = UDim2.new(1, -20, 0, 240),
    BackgroundTransparency = 1,
}, sidebar)
create("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, navList)

local content = create("Frame", {
    Name = "Content",
    Position = UDim2.fromOffset(176, 60),
    Size = UDim2.new(1, -176, 1, -60),
    BackgroundTransparency = 1,
}, shell)

local pageTitle = create("TextLabel", {
    Position = UDim2.fromOffset(24, 18),
    Size = UDim2.new(1, -48, 0, 28),
    BackgroundTransparency = 1,
    Text = "Home",
    TextColor3 = COLORS.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    TextXAlignment = Enum.TextXAlignment.Left,
}, content)

local pageSubtitle = create("TextLabel", {
    Position = UDim2.fromOffset(25, 47),
    Size = UDim2.new(1, -50, 0, 18),
    BackgroundTransparency = 1,
    Text = "Welcome to VYRE Hub.",
    TextColor3 = COLORS.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
}, content)

local pageBody = create("ScrollingFrame", {
    Name = "PageBody",
    Position = UDim2.fromOffset(24, 78),
    Size = UDim2.new(1, -48, 1, -98),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.Crimson,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, content)
create("UIListLayout", {
    Padding = UDim.new(0, 10),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, pageBody)

local function clearPage()
    for _, child in ipairs(pageBody:GetChildren()) do
        if not child:IsA("UIListLayout") then child:Destroy() end
    end
end

local function introCard(card, delay)
    local target = card.Position
    card.Position = target + UDim2.fromOffset(0, 12)
    card.BackgroundTransparency = 1
    task.delay(delay or 0, function()
        if not card.Parent then return end
        tween(card, { Position = target, BackgroundTransparency = 0 }, 0.32)
    end)
end

local function sectionCard(title, description, parent, position, size)
    parent = parent or pageBody
    local card = create("Frame", {
        Position = position or UDim2.new(),
        Size = size or UDim2.new(1, -4, 0, 82),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
    }, parent)
    corner(card, 16)
    local outline = stroke(card, COLORS.Stroke, 0.35)
    create("Frame", {
        Position = UDim2.fromOffset(0, 13),
        Size = UDim2.new(0, 3, 0, 34),
        BackgroundColor3 = COLORS.Crimson,
        BorderSizePixel = 0,
    }, card)
    create("TextLabel", {
        Position = UDim2.fromOffset(16, 15),
        Size = UDim2.new(1, -30, 0, 20),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = COLORS.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, card)
    create("TextLabel", {
        Position = UDim2.fromOffset(16, 39),
        Size = UDim2.new(1, -30, 0, 26),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = COLORS.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, card)
    introCard(card, 0.04)
    return card
end

local function infoCard(title, rows, parent, position, size)
    parent = parent or pageBody
    local rowHeight, rowGap = 29, 6
    local cardHeight = 42 + (#rows * (rowHeight + rowGap))
    local card = create("Frame", {
        Position = position or UDim2.new(),
        Size = size or UDim2.new(1, -4, 0, cardHeight),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
    }, parent)
    corner(card, 10)
    local outline = stroke(card, COLORS.Stroke, 0.35)
    create("TextLabel", {
        Position = UDim2.fromOffset(15, 10),
        Size = UDim2.new(1, -30, 0, 18),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = COLORS.Pink,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, card)
    for index, item in ipairs(rows) do
        local line = create("Frame", {
            Position = UDim2.fromOffset(12, 34 + ((index - 1) * (rowHeight + rowGap))),
            Size = UDim2.new(1, -24, 0, rowHeight),
            BackgroundColor3 = COLORS.PanelAlt,
            BorderSizePixel = 0,
        }, card)
        corner(line, 11)
        stroke(line, COLORS.Stroke, 0.65)
        create("TextLabel", {
            Position = UDim2.fromOffset(9, 0),
            Size = UDim2.new(0.38, -9, 1, 0),
            BackgroundTransparency = 1,
            Text = item[1],
            TextColor3 = COLORS.Muted,
            Font = Enum.Font.Gotham,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, line)
        create("TextLabel", {
            Position = UDim2.new(0.38, 0, 0, 0),
            Size = UDim2.new(0.62, -9, 1, 0),
            BackgroundTransparency = 1,
            Text = tostring(item[2]),
            TextColor3 = COLORS.Text,
            Font = Enum.Font.GothamSemibold,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Right,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, line)
    end
    introCard(card, 0.08)
    return card
end

local function discordCard(parent, position, size)
    local card = create("Frame", {
        Position = position or UDim2.new(),
        Size = size or UDim2.new(1, -4, 0, 94),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
    }, parent or pageBody)
    corner(card, 10)
    local outline = stroke(card, COLORS.Stroke, 0.35)
    create("TextLabel", {
        Position = UDim2.fromOffset(15, 12),
        Size = UDim2.new(1, -30, 0, 18),
        BackgroundTransparency = 1,
        Text = "JOIN THE DISCORD",
        TextColor3 = COLORS.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, card)
    create("TextLabel", {
        Position = UDim2.fromOffset(15, 34),
        Size = UDim2.new(1, -30, 0, 24),
        BackgroundTransparency = 1,
        Text = "News, updates, support and community.",
        TextColor3 = COLORS.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, card)
    local join = create("TextButton", {
        Position = UDim2.fromOffset(15, 65),
        Size = UDim2.new(1, -30, 0, 27),
        BackgroundColor3 = COLORS.Crimson,
        Text = "COPY LINK",
        TextColor3 = COLORS.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        AutoButtonColor = false,
    }, card)
    corner(join, 11)
    join.MouseEnter:Connect(function() tween(join, { BackgroundColor3 = COLORS.Pink }, 0.15) end)
    join.MouseLeave:Connect(function() tween(join, { BackgroundColor3 = COLORS.Crimson }, 0.15) end)
    join.MouseButton1Click:Connect(function()
        local copied = false
        if typeof(setclipboard) == "function" then
            copied = pcall(setclipboard, "https://discord.gg/gJBqkcGbj")
        elseif typeof(toclipboard) == "function" then
            copied = pcall(toclipboard, "https://discord.gg/gJBqkcGbj")
        end
        if copied then
            join.Text = "COPIED!"
            task.delay(1.5, function()
                if join.Parent then join.Text = "COPY LINK" end
            end)
        else
            join.Text = "CLIPBOARD UNSUPPORTED"
            task.delay(1.5, function()
                if join.Parent then join.Text = "COPY LINK" end
            end)
        end
    end)
    introCard(card, 0.12)
    return card
end

local function settingRow(title, description, initial, onChanged)
    local row = create("Frame", {
        Size = UDim2.new(1, -4, 0, 64),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
    }, pageBody)
    corner(row, 13)
    stroke(row, COLORS.Stroke, 0.45)

    create("TextLabel", {
        Position = UDim2.fromOffset(14, 10),
        Size = UDim2.new(1, -100, 0, 18),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = COLORS.Text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    create("TextLabel", {
        Position = UDim2.fromOffset(14, 31),
        Size = UDim2.new(1, -100, 0, 18),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = COLORS.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local enabled = initial == true
    local toggle = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(42, 23),
        BackgroundColor3 = enabled and COLORS.Crimson or COLORS.Off,
        Text = "",
        AutoButtonColor = false,
    }, row)
    corner(toggle, 20)

    local knob = create("Frame", {
        Position = enabled and UDim2.new(1, -20, 0, 3) or UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(17, 17),
        BackgroundColor3 = COLORS.Text,
        BorderSizePixel = 0,
    }, toggle)
    corner(knob, 20)

    toggle.MouseButton1Click:Connect(function()
        enabled = not enabled
        tween(toggle, { BackgroundColor3 = enabled and COLORS.Crimson or COLORS.Off })
        tween(knob, { Position = enabled and UDim2.new(1, -20, 0, 3) or UDim2.fromOffset(3, 3) })
        if onChanged then onChanged(enabled) end
    end)
    return row
end

local pages = {
    Home = {
        subtitle = "Your hub, your controls.",
        render = function()
            local dashboard = create("Frame", {
                Name = "HomeDashboard",
                Size = UDim2.new(1, -4, 0, 610),
                BackgroundTransparency = 1,
            }, pageBody)

            sectionCard(
                "WELCOME TO VYRE",
                "Your control center for the game. Check your player and game details below, and join our Discord for news and support.",
                dashboard,
                UDim2.fromOffset(0, 0),
                UDim2.new(1, 0, 0, 82)
            )

            discordCard(
                dashboard,
                UDim2.new(0, 0, 0, 94),
                UDim2.new(0.43, -6, 0, 128)
            )

            local accountType = player.MembershipType == Enum.MembershipType.Premium and "Premium" or "Standard"
            infoCard("YOUR PROFILE", {
                {"Display name", player.DisplayName},
                {"Username", "@" .. player.Name},
                {"User ID", player.UserId},
                {"Account age", tostring(player.AccountAge) .. " days"},
                {"Membership", accountType},
            }, dashboard, UDim2.new(0.43, 6, 0, 94), UDim2.new(0.57, -6, 0, 217))

            local gameName = "Unknown experience"
            local creatorName = "Unknown creator"
            local success, productInfo = pcall(function()
                return MarketplaceService:GetProductInfo(game.PlaceId)
            end)
            if success and productInfo then
                gameName = productInfo.Name or gameName
                creatorName = (productInfo.Creator and productInfo.Creator.Name) or creatorName
            end
            infoCard("CURRENT GAME", {
                {"Experience", gameName},
                {"Creator", creatorName},
                {"Place ID", game.PlaceId},
                {"Universe ID", game.GameId},
                {"Players here", #Players:GetPlayers()},
            }, dashboard, UDim2.new(0, 0, 0, 321), UDim2.new(1, 0, 0, 217))

            sectionCard(
                "VYRE HUB",
                "Version: UI foundation • Theme: Crimson / Pink / Violet",
                dashboard,
                UDim2.new(0, 0, 0, 548),
                UDim2.new(1, 0, 0, 52)
            )
        end,
    },
    Combat = {
        subtitle = "Combat module settings will live here.",
        render = function()
            sectionCard("COMBAT", "This section is ready for combat features and their controls.")
        end,
    },
    Farming = {
        subtitle = "Choose the stat you want to focus on.",
        render = function()
            local stats = {
                { Name = "Fist Strength", Short = "FS", Description = "Train your fist strength." },
                { Name = "Body Toughness", Short = "BT", Description = "Train your body toughness." },
                { Name = "Psychic Power", Short = "PSY", Description = "Train your psychic power." },
                { Name = "Movement Speed", Short = "MS", Description = "Train your movement speed." },
                { Name = "Jump Force", Short = "JF", Description = "Train your jump force." },
                { Name = "Body Chains", Short = "BC", Description = "Use body chains while training." },
                { Name = "Fist Weights", Short = "FW", Description = "Use fist weights while training." },
            }
            local selectedStat = stats[1]

            sectionCard("CHOOSE A STAT", "Select one stat below. The list follows the requested farming order.")

            local selectedCard = create("Frame", {
                Size = UDim2.new(1, -4, 0, 58),
                BackgroundColor3 = COLORS.PanelAlt,
                BorderSizePixel = 0,
                LayoutOrder = 2,
            }, pageBody)
            corner(selectedCard, 13)
            stroke(selectedCard, COLORS.Crimson, 0.25)

            local selectedLabel = create("TextLabel", {
                Position = UDim2.fromOffset(14, 8),
                Size = UDim2.new(1, -28, 0, 15),
                BackgroundTransparency = 1,
                Text = "SELECTED STAT",
                TextColor3 = COLORS.Muted,
                Font = Enum.Font.GothamBold,
                TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, selectedCard)
            local selectedValue = create("TextLabel", {
                Position = UDim2.fromOffset(14, 25),
                Size = UDim2.new(1, -28, 0, 22),
                BackgroundTransparency = 1,
                Text = selectedStat.Name .. "  (" .. selectedStat.Short .. ")",
                TextColor3 = COLORS.Pink,
                Font = Enum.Font.GothamBold,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, selectedCard)

            local optionsCard = create("Frame", {
                Size = UDim2.new(1, -4, 0, #stats * 54 + (#stats - 1) * 6 + 16),
                BackgroundColor3 = COLORS.Panel,
                BorderSizePixel = 0,
                LayoutOrder = 3,
            }, pageBody)
            corner(optionsCard, 16)
            stroke(optionsCard, COLORS.Stroke, 0.35)
            local optionsLayout = create("UIListLayout", {
                Padding = UDim.new(0, 6),
                SortOrder = Enum.SortOrder.LayoutOrder,
            }, optionsCard)
            optionsLayout.Padding = UDim.new(0, 6)
            create("UIPadding", {
                PaddingTop = UDim.new(0, 8),
                PaddingBottom = UDim.new(0, 8),
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
            }, optionsCard)

            local function refreshSelection()
                selectedValue.Text = selectedStat.Name .. "  (" .. selectedStat.Short .. ")"
                for _, optionButton in ipairs(optionsCard:GetChildren()) do
                    if optionButton:IsA("TextButton") then
                        local active = optionButton.Name == selectedStat.Short
                        tween(optionButton, {
                            BackgroundColor3 = active and COLORS.PanelAlt or COLORS.Background,
                            TextColor3 = active and COLORS.Pink or COLORS.Text,
                        }, 0.14)
                        local marker = optionButton:FindFirstChild("SelectedMarker")
                        if marker then marker.BackgroundTransparency = active and 0 or 1 end
                    end
                end
            end

            for index, stat in ipairs(stats) do
                local optionButton = create("TextButton", {
                    Name = stat.Short,
                    Size = UDim2.new(1, 0, 0, 54),
                    BackgroundColor3 = index == 1 and COLORS.PanelAlt or COLORS.Background,
                    BorderSizePixel = 0,
                    Text = "",
                    AutoButtonColor = false,
                    LayoutOrder = index,
                }, optionsCard)
                corner(optionButton, 11)
                stroke(optionButton, COLORS.Stroke, 0.55)

                local marker = create("Frame", {
                    Name = "SelectedMarker",
                    Position = UDim2.fromOffset(0, 9),
                    Size = UDim2.new(0, 3, 1, -18),
                    BackgroundColor3 = COLORS.Crimson,
                    BackgroundTransparency = index == 1 and 0 or 1,
                    BorderSizePixel = 0,
                }, optionButton)
                corner(marker, 4)

                create("TextLabel", {
                    Position = UDim2.fromOffset(13, 7),
                    Size = UDim2.new(1, -75, 0, 19),
                    BackgroundTransparency = 1,
                    Text = string.format("%d. %s", index, stat.Name),
                    TextColor3 = index == 1 and COLORS.Pink or COLORS.Text,
                    Font = Enum.Font.GothamSemibold,
                    TextSize = 11,
                    TextXAlignment = Enum.TextXAlignment.Left,
                }, optionButton)

                create("TextLabel", {
                    Position = UDim2.new(1, -55, 0, 7),
                    Size = UDim2.fromOffset(42, 19),
                    BackgroundTransparency = 1,
                    Text = stat.Short,
                    TextColor3 = COLORS.Muted,
                    Font = Enum.Font.GothamBold,
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Right,
                }, optionButton)

                create("TextLabel", {
                    Position = UDim2.fromOffset(13, 28),
                    Size = UDim2.new(1, -26, 0, 16),
                    BackgroundTransparency = 1,
                    Text = stat.Description,
                    TextColor3 = COLORS.Muted,
                    Font = Enum.Font.Gotham,
                    TextSize = 9,
                    TextXAlignment = Enum.TextXAlignment.Left,
                }, optionButton)

                optionButton.MouseButton1Click:Connect(function()
                    selectedStat = stat
                    refreshSelection()
                end)
            end

            sectionCard("FARMING STATUS", "Stat selection is ready. The actual farming controller still needs to be connected.", pageBody)
        end,
    },
    ["Player Stats"] = {
        subtitle = "View your stats and other players' replicated stats live.",
        render = function()
            local statKeys = {
                { Key = "FS", Name = "Fist Strength", Aliases = {"fiststrength", "fist", "strength", "fs"}, GuiKey = "FS" },
                { Key = "BT", Name = "Body Toughness", Aliases = {"bodytoughness", "toughness", "body", "bt"}, GuiKey = "BT" },
                { Key = "PSY", Name = "Psychic Power", Aliases = {"psychicpower", "psychic", "psy", "pp"}, GuiKey = "PP" },
                { Key = "MS", Name = "Movement Speed", Aliases = {"movementspeed", "movespeed", "speed", "ms"}, GuiKey = "MS" },
                { Key = "JF", Name = "Jump Force", Aliases = {"jumpforce", "jump", "jf"}, GuiKey = "JF" },
            }
            local selectedPlayer = player
            local statLabels = {}

            local function parseLiveValue(object)
                if not object then return nil end
                local raw
                if object:IsA("NumberValue") or object:IsA("IntValue") then
                    return tonumber(object.Value)
                elseif object:IsA("StringValue") then
                    raw = object.Value
                elseif object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
                    raw = object.Text
                else
                    return nil
                end
                raw = tostring(raw):gsub("<[^>]+>", ""):gsub(",", ""):gsub("%s+", "")
                local number, suffix = raw:match("([%-]?[%d%.]+)([kKmMbBtTqQ]?)")
                number = tonumber(number)
                if not number then return nil end
                local powers = { k = 1e3, m = 1e6, b = 1e9, t = 1e12, q = 1e15 }
                return number * (powers[string.lower(suffix or "")] or 1)
            end

            local function formatLiveValue(value)
                if value == nil then return "Unavailable" end
                if math.abs(value) >= 1e12 then return string.format("%.2fT", value / 1e12) end
                if math.abs(value) >= 1e9 then return string.format("%.2fB", value / 1e9) end
                if math.abs(value) >= 1e6 then return string.format("%.2fM", value / 1e6) end
                if math.abs(value) >= 1e3 then return string.format("%.2fK", value / 1e3) end
                return tostring(math.floor(value * 100 + 0.5) / 100)
            end

            local function readFromContainers(target, stat)
                local containers = {
                    target:FindFirstChild("leaderstats"),
                    target:FindFirstChild("Stats"),
                    target:FindFirstChild("Data"),
                    target:FindFirstChild("PlayerStats"),
                    target:FindFirstChild("Values"),
                }
                for _, exactPass in ipairs({true, false}) do
                    for _, container in ipairs(containers) do
                        if container then
                            for _, object in ipairs(container:GetDescendants()) do
                                local objectName = string.lower(object.Name)
                                for _, alias in ipairs(stat.Aliases) do
                                    if (exactPass and objectName == alias) or (not exactPass and string.find(objectName, alias, 1, true)) then
                                        local value = parseLiveValue(object)
                                        if value ~= nil then return value end
                                    end
                                end
                            end
                        end
                    end
                end
                for attributeName, attributeValue in pairs(target:GetAttributes()) do
                    local name = string.lower(attributeName)
                    for _, alias in ipairs(stat.Aliases) do
                        if name == alias or string.find(name, alias, 1, true) then
                            if type(attributeValue) == "number" then return attributeValue end
                            if type(attributeValue) == "string" then
                                local value = parseLiveValue({IsA = function() return "StringValue" end, Value = attributeValue})
                                if value ~= nil then return value end
                            end
                        end
                    end
                end
                local humanoid = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
                if humanoid and stat.Key == "MS" then return humanoid.WalkSpeed end
                if humanoid and stat.Key == "JF" then return humanoid.UseJumpPower and humanoid.JumpPower or humanoid.JumpHeight end
                return nil
            end

            local function readOwnGuiStat(stat)
                local pg = player:FindFirstChild("PlayerGui")
                local screen = pg and pg:FindFirstChild("ScreenGui")
                local menu = screen and screen:FindFirstChild("MenuFrame")
                local info = menu and menu:FindFirstChild("InfoFrame")
                local label = info and info:FindFirstChild(stat.GuiKey .. "Txt")
                local value = parseLiveValue(label)
                if value ~= nil then return value end
                if pg then
                    local caption = string.lower(stat.Name)
                    for _, object in ipairs(pg:GetDescendants()) do
                        if object:IsA("TextLabel") and #object.Text < 100 then
                            local text = string.lower(object.Text:gsub("<[^>]+>", ""))
                            if string.find(text, caption, 1, true) and string.find(text, ":", 1, true) then
                                value = parseLiveValue(object)
                                if value ~= nil then return value end
                            end
                        end
                    end
                end
                return nil
            end

            local playerCard = create("Frame", {
                Size = UDim2.new(1, -4, 0, 164),
                BackgroundColor3 = COLORS.Panel,
                BorderSizePixel = 0,
                LayoutOrder = 1,
            }, pageBody)
            corner(playerCard, 16)
            stroke(playerCard, COLORS.Stroke, 0.35)
            create("TextLabel", {
                Position = UDim2.fromOffset(14, 10),
                Size = UDim2.new(1, -28, 0, 18),
                BackgroundTransparency = 1,
                Text = "PLAYERS IN THIS SERVER",
                TextColor3 = COLORS.Pink,
                Font = Enum.Font.GothamBold,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, playerCard)
            local playerList = create("ScrollingFrame", {
                Position = UDim2.fromOffset(10, 34),
                Size = UDim2.new(1, -20, 1, -44),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 3,
                ScrollBarImageColor3 = COLORS.Crimson,
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                CanvasSize = UDim2.new(),
            }, playerCard)
            create("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, playerList)

            local statsCard = create("Frame", {
                Size = UDim2.new(1, -4, 0, 224),
                BackgroundColor3 = COLORS.Panel,
                BorderSizePixel = 0,
                LayoutOrder = 2,
            }, pageBody)
            corner(statsCard, 16)
            stroke(statsCard, COLORS.Stroke, 0.35)
            local selectedLabel = create("TextLabel", {
                Position = UDim2.fromOffset(14, 10),
                Size = UDim2.new(1, -28, 0, 20),
                BackgroundTransparency = 1,
                Text = "LIVE STATS • " .. player.DisplayName .. " (YOU)",
                TextColor3 = COLORS.Pink,
                Font = Enum.Font.GothamBold,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
            }, statsCard)
            create("TextLabel", {
                Position = UDim2.fromOffset(14, 31),
                Size = UDim2.new(1, -28, 0, 16),
                BackgroundTransparency = 1,
                Text = "Values refresh continuously while stats change.",
                TextColor3 = COLORS.Muted,
                Font = Enum.Font.Gotham,
                TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, statsCard)
            for index, stat in ipairs(statKeys) do
                local row = create("Frame", {
                    Position = UDim2.fromOffset(10, 54 + (index - 1) * 32),
                    Size = UDim2.new(1, -20, 0, 27),
                    BackgroundColor3 = COLORS.PanelAlt,
                    BorderSizePixel = 0,
                }, statsCard)
                corner(row, 9)
                create("TextLabel", {
                    Position = UDim2.fromOffset(9, 0),
                    Size = UDim2.new(0.55, -9, 1, 0),
                    BackgroundTransparency = 1,
                    Text = stat.Name .. " (" .. stat.Key .. ")",
                    TextColor3 = COLORS.Text,
                    Font = Enum.Font.GothamSemibold,
                    TextSize = 9,
                    TextXAlignment = Enum.TextXAlignment.Left,
                }, row)
                statLabels[stat.Key] = create("TextLabel", {
                    Position = UDim2.new(0.55, 0, 0, 0),
                    Size = UDim2.new(0.45, -9, 1, 0),
                    BackgroundTransparency = 1,
                    Text = "--",
                    TextColor3 = COLORS.Pink,
                    Font = Enum.Font.GothamBold,
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Right,
                }, row)
            end

            local function updateStats()
                if not selectedPlayer or selectedPlayer.Parent ~= Players then return end
                selectedLabel.Text = "LIVE STATS • " .. selectedPlayer.DisplayName .. (selectedPlayer == player and " (YOU)" or " (@" .. selectedPlayer.Name .. ")")
                for _, stat in ipairs(statKeys) do
                    local value
                    if selectedPlayer == player then
                        value = readOwnGuiStat(stat) or readFromContainers(player, stat)
                    else
                        value = readFromContainers(selectedPlayer, stat)
                    end
                    statLabels[stat.Key].Text = value ~= nil and formatLiveValue(value) or (selectedPlayer == player and "Unavailable" or "Not Replicated")
                end
            end

            local function selectTarget(target)
                selectedPlayer = target
                updateStats()
                for _, button in ipairs(playerList:GetChildren()) do
                    if button:IsA("TextButton") then
                        local active = button:GetAttribute("TargetUserId") == target.UserId
                        tween(button, {BackgroundColor3 = active and COLORS.PanelAlt or COLORS.Background}, 0.12)
                    end
                end
            end

            local function rebuildPlayers()
                for _, child in ipairs(playerList:GetChildren()) do
                    if child:IsA("TextButton") then child:Destroy() end
                end
                local roster = Players:GetPlayers()
                table.sort(roster, function(a, b) return string.lower(a.DisplayName) < string.lower(b.DisplayName) end)
                for index, target in ipairs(roster) do
                    local button = create("TextButton", {
                        Name = "Player_" .. target.UserId,
                        Size = UDim2.new(1, 0, 0, 28),
                        BackgroundColor3 = target == selectedPlayer and COLORS.PanelAlt or COLORS.Background,
                        Text = target.DisplayName .. (target == player and "  (YOU)" or "  (@" .. target.Name .. ")"),
                        TextColor3 = target == selectedPlayer and COLORS.Pink or COLORS.Text,
                        Font = Enum.Font.GothamSemibold,
                        TextSize = 9,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        AutoButtonColor = false,
                        LayoutOrder = index,
                    }, playerList)
                    button:SetAttribute("TargetUserId", target.UserId)
                    corner(button, 9)
                    button.MouseButton1Click:Connect(function() selectTarget(target) end)
                end
            end

            rebuildPlayers()
            updateStats()
            Players.PlayerAdded:Connect(function()
                if page.Parent and pageBody.Parent then rebuildPlayers() end
            end)
            Players.PlayerRemoving:Connect(function(leaving)
                if selectedPlayer == leaving then selectedPlayer = player end
                if page.Parent and pageBody.Parent then rebuildPlayers(); updateStats() end
            end)
            task.spawn(function()
                while gui.Parent and pageBody.Parent and activePage == "Player Stats" do
                    updateStats()
                    task.wait(0.35)
                end
            end)
        end,
    },
    Navigation = {
        subtitle = "Movement and area navigation controls.",
        render = function()
            sectionCard("NAVIGATION", "Navigation controls can be connected here, including saved positions and area selection.")
        end,
    },
    Settings = {
        subtitle = "Customize the VYRE Hub interface.",
        render = function()
            settingRow("UI animations", "Animate buttons and interface transitions.", true)
            settingRow("Accent glow", "Use crimson and violet accent styling.", true)
            settingRow("Compact mode", "A tighter layout can be added here.", false)
            sectionCard("THEME", "VYRE palette: black #09050A, panel #160B14, crimson #F12655, pink #FF4778, violet #A855F7.")
        end,
    },
}

local activePage = nil
local function showPage(name)
    local page = pages[name]
    if not page then return end
    activePage = name
    pageTitle.Text = name
    pageSubtitle.Text = page.subtitle
    clearPage()
    page.render()

    for _, button in ipairs(navList:GetChildren()) do
        if button:IsA("TextButton") then
            local selected = button.Name == name
            tween(button, {
                BackgroundColor3 = selected and COLORS.PanelAlt or COLORS.Panel,
                TextColor3 = selected and COLORS.Pink or COLORS.Muted,
            })
            local indicator = button:FindFirstChild("ActiveIndicator")
            if indicator then indicator.BackgroundTransparency = selected and 0 or 1 end
        end
    end
end

local order = { "Home", "Combat", "Farming", "Player Stats", "Navigation", "Settings" }
for index, name in ipairs(order) do
    local button = create("TextButton", {
        Name = name,
        Size = UDim2.new(1, 0, 0, 37),
        BackgroundColor3 = COLORS.Panel,
        Text = "   " .. name,
        TextColor3 = COLORS.Muted,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        LayoutOrder = index,
    }, navList)
    corner(button, 12)

    local indicator = create("Frame", {
        Name = "ActiveIndicator",
        Position = UDim2.fromOffset(0, 8),
        Size = UDim2.new(0, 3, 1, -16),
        BackgroundColor3 = COLORS.Crimson,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, button)
    corner(indicator, 4)
    button.MouseButton1Click:Connect(function() showPage(name) end)
end

-- Drag from the top bar.
local dragging = false
local dragInput, dragStart, startPosition
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = shell.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        shell.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

showPage("Home")
