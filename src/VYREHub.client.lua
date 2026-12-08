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
    Visible = false,
}, gui)
corner(shell, 22)
stroke(shell, COLORS.Violet, 0.18)
create("UIGradient", {
    Color = ColorSequence.new(Color3.fromRGB(12, 7, 22), Color3.fromRGB(25, 9, 34)),
    Rotation = 35,
}, shell)

local bubble = create("TextButton", {
    Name = "VYREBubble",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.88, 0, 0.72, 0),
    Size = UDim2.fromOffset(58, 58),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
    Text = "V",
    TextColor3 = COLORS.Text,
    Font = Enum.Font.GothamBlack,
    TextSize = 25,
    AutoButtonColor = false,
    Visible = true,
}, gui)
corner(bubble, 29)
stroke(bubble, COLORS.Violet, 0.05)
create("UIStroke", {Color = COLORS.Pink, Transparency = 0.55, Thickness = 2}, bubble)
local bubbleGradient = create("UIGradient", {
    Color = ColorSequence.new(COLORS.Violet, COLORS.Crimson),
    Rotation = 45,
}, bubble)
bubble.MouseButton1Click:Connect(function()
    bubble.Visible = false
    shell.Visible = true
    fitToScreen()
end)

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
close.Text = "−"
close.MouseButton1Click:Connect(function()
    shell.Visible = false
    bubble.Visible = true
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
    create("UIGradient", {
        Color = ColorSequence.new(Color3.fromRGB(29, 14, 42), COLORS.Panel),
        Rotation = 12,
    }, row)
    create("Frame", {
        Position = UDim2.fromOffset(0, 12),
        Size = UDim2.new(0, 2, 0, 40),
        BackgroundColor3 = COLORS.Violet,
        BorderSizePixel = 0,
    }, row)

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
    stroke(toggle, enabled and COLORS.Pink or COLORS.Stroke, 0.35)
    local toggleGradient = create("UIGradient", {
        Color = ColorSequence.new(enabled and COLORS.Violet or COLORS.Off, enabled and COLORS.Crimson or COLORS.PanelAlt),
        Rotation = 0,
    }, toggle)

    local knob = create("Frame", {
        Position = enabled and UDim2.new(1, -20, 0, 3) or UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(17, 17),
        BackgroundColor3 = COLORS.Text,
        BorderSizePixel = 0,
    }, toggle)
    corner(knob, 20)

    toggle.MouseButton1Click:Connect(function()
        enabled = not enabled
        tween(toggle, { BackgroundColor3 = enabled and COLORS.Violet or COLORS.Off })
        toggleGradient.Color = ColorSequence.new(enabled and COLORS.Violet or COLORS.Off, enabled and COLORS.Crimson or COLORS.PanelAlt)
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
        subtitle = "Main Farm and independent Sub Farm controls.",
        render = function()
            local function parseValue(raw)
                if raw == nil then return nil end
                raw = tostring(raw):gsub("<[^>]+>", ""):gsub(",", ""):gsub("%s+", "")
                local number, suffix = raw:match("([%-]?[%d%.]+)([%a]*)")
                number = tonumber(number)
                if not number then return nil end
                local powers = {
                    k = 1e3, m = 1e6, b = 1e9, t = 1e12,
                    qa = 1e15, qi = 1e18, sx = 1e21, sp = 1e24, oc = 1e27,
                    q = 1e15,
                }
                return number * (powers[string.lower(suffix or "")] or 1)
            end

            local statInfo = {
                FS = { Name = "Fist Strength", Gui = "FS", Aliases = {"fiststrength", "fist", "strength", "fs"} },
                BT = { Name = "Body Toughness", Gui = "BT", Aliases = {"bodytoughness", "toughness", "body", "bt"} },
                PSY = { Name = "Psychic Power", Gui = "PP", Aliases = {"psychicpower", "psychic", "psy", "pp"} },
                MS = { Name = "Movement Speed", Gui = "MS", Aliases = {"movementspeed", "movespeed", "speed", "ms"} },
                JF = { Name = "Jump Force", Gui = "JF", Aliases = {"jumpforce", "jump", "jf"} },
            }

            local function readStat(key)
                local info = statInfo[key]
                local pg = player:FindFirstChildOfClass("PlayerGui")
                local screen = pg and pg:FindFirstChild("ScreenGui")
                local menu = screen and screen:FindFirstChild("MenuFrame")
                local panel = menu and menu:FindFirstChild("InfoFrame")
                local label = panel and panel:FindFirstChild(info.Gui .. "Txt")
                if label and (label:IsA("TextLabel") or label:IsA("TextBox")) then
                    local value = parseValue(label.Text)
                    if value ~= nil then return value end
                end
                local containers = {
                    player:FindFirstChild("leaderstats"), player:FindFirstChild("Stats"),
                    player:FindFirstChild("Data"), player:FindFirstChild("PlayerStats"),
                    player:FindFirstChild("Values"),
                }
                for _, container in ipairs(containers) do
                    if container then
                        for _, object in ipairs(container:GetDescendants()) do
                            local name = string.lower(object.Name)
                            for _, alias in ipairs(info.Aliases) do
                                if name == alias or string.find(name, alias, 1, true) then
                                    local value
                                    if object:IsA("NumberValue") or object:IsA("IntValue") then
                                        value = tonumber(object.Value)
                                    elseif object:IsA("StringValue") then
                                        value = parseValue(object.Value)
                                    elseif object:IsA("TextLabel") or object:IsA("TextBox") then
                                        value = parseValue(object.Text)
                                    end
                                    if value ~= nil then return value end
                                end
                            end
                        end
                    end
                end
                local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                if humanoid and key == "MS" then return humanoid.WalkSpeed end
                if humanoid and key == "JF" then
                    return humanoid.UseJumpPower and humanoid.JumpPower or humanoid.JumpHeight
                end
                return nil
            end

            local function pretty(value)
                if value == nil then return "Unavailable" end
                local units = {{1e24, "Sp"}, {1e21, "Sx"}, {1e18, "Qi"}, {1e15, "Qa"}, {1e12, "T"}, {1e9, "B"}, {1e6, "M"}, {1e3, "K"}}
                for _, unit in ipairs(units) do
                    if math.abs(value) >= unit[1] then return string.format("%.2f%s", value / unit[1], unit[2]) end
                end
                return tostring(math.floor(value * 100 + 0.5) / 100)
            end

            local liveCard = create("Frame", {
                Size = UDim2.new(1, -4, 0, 142), BackgroundColor3 = COLORS.Panel,
                BorderSizePixel = 0, LayoutOrder = 1,
            }, pageBody)
            corner(liveCard, 15)
            stroke(liveCard, COLORS.Stroke, 0.35)
            create("TextLabel", {
                Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -28, 0, 18),
                BackgroundTransparency = 1, Text = "YOUR LIVE STATS",
                TextColor3 = COLORS.Pink, Font = Enum.Font.GothamBold, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, liveCard)
            local liveLabels = {}
            local keys = {"FS", "BT", "PSY", "MS", "JF"}
            for index, key in ipairs(keys) do
                local x = (index - 1) % 2
                local y = math.floor((index - 1) / 2)
                local cell = create("Frame", {
                    Position = UDim2.fromOffset(12 + x * 0.5 * 0 + x * 0, 0),
                    Size = UDim2.new(0.5, -18, 0, 28),
                    BackgroundTransparency = 1,
                }, liveCard)
                cell.Position = UDim2.new(x * 0.5, 8, 0, 34 + y * 31)
                create("TextLabel", {
                    Size = UDim2.new(0.56, 0, 1, 0), BackgroundTransparency = 1,
                    Text = key, TextColor3 = COLORS.Muted, Font = Enum.Font.GothamBold,
                    TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
                }, cell)
                liveLabels[key] = create("TextLabel", {
                    Position = UDim2.new(0.56, 0, 0, 0), Size = UDim2.new(0.44, 0, 1, 0),
                    BackgroundTransparency = 1, Text = "--", TextColor3 = COLORS.Text,
                    Font = Enum.Font.GothamSemibold, TextSize = 9,
                    TextXAlignment = Enum.TextXAlignment.Right,
                }, cell)
            end
            local liveStatus = create("TextLabel", {
                Position = UDim2.new(0, 12, 1, -19), Size = UDim2.new(1, -24, 0, 14),
                BackgroundTransparency = 1, Text = "Reading your own replicated stats.",
                TextColor3 = COLORS.Muted, Font = Enum.Font.Gotham, TextSize = 8,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, liveCard)

            sectionCard("MAIN FARM", "Select a stat and training area, then start or stop the farm. Auto Best Area upgrades within the selected stat.", pageBody)
            local areaOptions = {
                FS = {
                    {"Stone", Vector3.new(408, 272, 984), 0},
                    {"Crystal", Vector3.new(-2276, 1943, 1058), 0},
                    {"1B FS", Vector3.new(1176, 4789, -2292), 1e9},
                    {"100B FS", Vector3.new(1382, 9274, 1646), 1e11},
                    {"10T FS", Vector3.new(-360, 15735, -8), 1e13},
                },
                BT = {
                    {"100 BT", Vector3.new(365, 250, -447), 100},
                    {"10K BT", Vector3.new(357, 264, -490), 1e4},
                    {"100K BT", Vector3.new(1635, 260, 2248), 1e5},
                    {"1M BT", Vector3.new(-2305, 976, 1074), 1e6},
                    {"10M BT", Vector3.new(-2018, 714, -1868), 1e7},
                    {"1B BT", Vector3.new(-244, 287, 981), 1e9},
                    {"100B BT", Vector3.new(-265, 281, 990), 1e11},
                    {"10T BT", Vector3.new(-268, 281, 1007), 1e13},
                },
                PSY = {
                    {"1M PSY", Vector3.new(-2528, 5486, -537), 1e6},
                    {"1B PSY", Vector3.new(-2564, 5501, -438), 1e9},
                    {"1T PSY", Vector3.new(-2582, 5516, -500), 1e12},
                    {"1QA PSY", Vector3.new(-2547, 5410, -484), 1e15},
                    {"100QA PSY", Vector3.new(-2566, 5518, -548), 1e17},
                    {"10QI PSY", Vector3.new(-2599, 5518, -451), 1e19},
                    {"1SX PSY", Vector3.new(-2597, 5554, -554), 1e21},
                    {"250SX PSY", Vector3.new(-2631, 5571, -422), 2.5e23},
                    {"60SP PSY", Vector3.new(-2629, 5550, -503), 6e25},
                    {"150OC PSY", Vector3.new(-2742, 5631, -548), 1.5e29},
                },
                BC = {
                    {"100 BT Chain Area", Vector3.new(365, 250, -447), 25e12},
                    {"10K BT Chain Area", Vector3.new(357, 264, -490), 30e15},
                    {"100K BT Chain Area", Vector3.new(1635, 260, 2248), 75e18},
                    {"1M BT Chain Area", Vector3.new(-2305, 976, 1074), 200e21},
                },
            }
            -- Main Farm is intentionally single-select: exactly one stat at a time.
            local mainOptions = {
                {"Fist Strength", "FS"}, {"Body Toughness", "BT"},
                {"Psychic Power", "PSY"}, {"Body Chains", "BC"},
            }
            local selectedMain, selectedArea = "FS", 1
            local mainEnabled, autoBestArea, flyToArea = false, false, true
            local travelToken = 0
            local function currentAreaList()
                return areaOptions[selectedMain] or areaOptions.FS
            end
            local function updateMainStatus(message)
                local label = mainStatus and mainStatus:FindFirstChildWhichIsA("TextLabel", true)
                if label then label.Text = message end
            end
            local mainStatus = sectionCard("MAIN FARM • OFF", "Selected: Fist Strength (FS) • Stone", pageBody)
            local areaButton = create("TextButton", {
                Size = UDim2.new(1, -4, 0, 36), BackgroundColor3 = COLORS.Background,
                BorderSizePixel = 0, Text = "AREA: Stone  •  tap to cycle",
                TextColor3 = COLORS.Pink, Font = Enum.Font.GothamBold,
                TextSize = 10, AutoButtonColor = false, LayoutOrder = 9,
            }, pageBody)
            corner(areaButton, 10)
            stroke(areaButton, COLORS.Stroke, 0.5)
            local function updateAreaLabel()
                local list = currentAreaList()
                selectedArea = math.clamp(selectedArea, 1, #list)
                areaButton.Text = "AREA: " .. list[selectedArea][1] .. "  •  tap to cycle"
                updateMainStatus((mainEnabled and "MAIN FARM • ON" or "MAIN FARM • OFF") .. " | " .. selectedMain .. " • " .. list[selectedArea][1])
            end
            local function travelToArea()
                local list = currentAreaList()
                local target = list[selectedArea]
                if not target then return end
                travelToken += 1
                local token = travelToken
                local character = player.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if not root then liveStatus.Text = "Main Farm: character/root part unavailable."; return end
                liveStatus.Text = "Main Farm: travelling to " .. target[1] .. "..."
                task.spawn(function()
                    local destination = target[2]
                    if flyToArea then
                        -- Controlled upward clearance, then a smooth direct tween to the selected spot.
                        local lift = root.Position + Vector3.new(0, 350, 0)
                        local liftTween = TweenService:Create(root, TweenInfo.new(1.7, Enum.EasingStyle.Linear), {CFrame = CFrame.new(lift)})
                        liftTween:Play()
                        liftTween.Completed:Wait()
                    end
                    if token ~= travelToken or not mainEnabled then return end
                    character = player.Character
                    root = character and character:FindFirstChild("HumanoidRootPart")
                    if not root then return end
                    local distance = (root.Position - destination).Magnitude
                    local duration = math.clamp(distance / 180, 1, 18)
                    local move = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(destination)})
                    move:Play()
                    move.Completed:Wait()
                    if token ~= travelToken or not mainEnabled then return end
                    root.AssemblyLinearVelocity = Vector3.zero
                    liveStatus.Text = "Main Farm: reached " .. target[1] .. ". Equip the matching in-game training tool if required."
                    updateAreaLabel()
                end)
            end
            areaButton.MouseButton1Click:Connect(function()
                selectedArea = selectedArea % #currentAreaList() + 1
                updateAreaLabel()
                if mainEnabled then travelToArea() end
            end)
            for _, item in ipairs(mainOptions) do
                local button = create("TextButton", {
                    Size = UDim2.new(1, -4, 0, 34), BackgroundColor3 = COLORS.Background,
                    BorderSizePixel = 0, Text = item[1] .. "  (" .. item[2] .. ")",
                    TextColor3 = COLORS.Text, Font = Enum.Font.GothamSemibold,
                    TextSize = 10, AutoButtonColor = false, LayoutOrder = 10,
                }, pageBody)
                corner(button, 10)
                stroke(button, COLORS.Stroke, 0.5)
                button.MouseButton1Click:Connect(function()
                    selectedMain, selectedArea = item[2], 1
                    for _, sibling in ipairs(pageBody:GetChildren()) do
                        if sibling:IsA("TextButton") and sibling ~= areaButton then
                            sibling.BackgroundColor3 = sibling == button and COLORS.PanelAlt or COLORS.Background
                            sibling.TextColor3 = sibling == button and COLORS.Pink or COLORS.Text
                        end
                    end
                    updateAreaLabel()
                    if mainEnabled then travelToArea() end
                end)
            end
            settingRow("Main Farm", "Start/stop travel and farming at the selected stat area.", false, function(enabled)
                mainEnabled = enabled
                if enabled then travelToArea() else
                    travelToken += 1
                    liveStatus.Text = "Main Farm stopped."
                end
                updateAreaLabel()
            end)
            settingRow("Fly to Stat Area", "Use an upward clearance lift before smooth travel to the area.", true, function(enabled)
                flyToArea = enabled
            end)
            settingRow("Auto Best Area", "Move to the highest area whose displayed stat requirement you meet.", false, function(enabled)
                autoBestArea = enabled
            end)
            task.spawn(function()
                while gui.Parent and liveCard.Parent do
                    task.wait(5)
                    if mainEnabled and autoBestArea then
                        local key = selectedMain == "BC" and "BT" or selectedMain
                        local value = readStat(key)
                        local list = currentAreaList()
                        local best = selectedArea
                        for index, option in ipairs(list) do
                            if value and value >= option[3] then best = index end
                        end
                        if best > selectedArea then
                            selectedArea = best
                            updateAreaLabel()
                            travelToArea()
                        end
                    end
                end
            end)
            updateAreaLabel()

            sectionCard("SUB FARM", "Independent options can run alongside the selected Main Farm target.", pageBody)
            settingRow("Movement Speed (MS)", "Sub Farm toggle • does not change the Main Farm area.", false, function(enabled)
                liveStatus.Text = enabled and "MS Sub Farm enabled in UI; training action is not connected." or "MS Sub Farm disabled."
            end)
            settingRow("Jump Force (JF)", "Sub Farm toggle • does not change the Main Farm area.", false, function(enabled)
                liveStatus.Text = enabled and "JF Sub Farm enabled in UI; training action is not connected." or "JF Sub Farm disabled."
            end)
            local fistWeightEnabled = false
            local legWeightEnabled = false
            local lastFistTier, lastLegTier, lastCharacter = nil, nil, nil
            local fistTiers = {2.5e14, 3e16, 3e18, 3e20, 3.5e22, 3.5e24, 4e26}
            local legTiers = {
                {100, 500}, {5000, 10000}, {10000, 20000},
                {50000, 50000}, {250000, 250000}, {1e6, 1e6},
                {5e6, 5e6}, {25e6, 25e6}, {100e6, 100e6},
            }
            local remoteEvent = game:GetService("ReplicatedStorage"):FindFirstChild("RemoteEvent")

            local function highestFistTier(value)
                if not value then return nil end
                local tier
                for index, required in ipairs(fistTiers) do
                    if value >= required then tier = index else break end
                end
                return tier
            end

            local function highestLegTier(ms, jf)
                if not ms or not jf then return nil end
                local tier
                for index, required in ipairs(legTiers) do
                    if ms >= required[1] and jf >= required[2] then
                        tier = index
                    else
                        break
                    end
                end
                return tier
            end

            settingRow("Fist Weight Auto Equip", "Automatically requests the highest unlocked tier allowed by your live FS. Requires the Fist Training2 tool.", false, function(enabled)
                fistWeightEnabled = enabled
                lastFistTier = nil
                liveStatus.Text = enabled and "Fist Weight Auto Equip is monitoring your FS." or "Fist Weight Auto Equip disabled."
            end)
            settingRow("Leg Weight Auto Equip", "Automatically selects the highest tier allowed by both live MS and JF.", false, function(enabled)
                legWeightEnabled = enabled
                lastLegTier = nil
                liveStatus.Text = enabled and "Leg Weight Auto Equip is monitoring MS and JF." or "Leg Weight Auto Equip disabled."
            end)

            task.spawn(function()
                while gui.Parent and liveCard.Parent do
                    local character = player.Character
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    local backpack = player:FindFirstChildOfClass("Backpack")
                    if character ~= lastCharacter then
                        lastCharacter = character
                        lastFistTier, lastLegTier = nil, nil
                    end

                    if fistWeightEnabled then
                        local tier = highestFistTier(readStat("FS"))
                        local tool = (character and character:FindFirstChild("Fist Training2"))
                            or (backpack and backpack:FindFirstChild("Fist Training2"))
                        if tier and tool and humanoid and remoteEvent then
                            if tool.Parent == backpack then humanoid:EquipTool(tool) end
                            if tier ~= lastFistTier then
                                remoteEvent:FireServer({"FistWeight_Request", tier})
                                lastFistTier = tier
                                liveStatus.Text = "Fist Weight: requested tier " .. tier .. "."
                            end
                        elseif not tool then
                            liveStatus.Text = "Fist Weight: required Fist Training2 tool is not available."
                        elseif not tier then
                            liveStatus.Text = "Fist Weight: FS value is unavailable or below Weight I."
                        end
                    end

                    if legWeightEnabled then
                        local tier = highestLegTier(readStat("MS"), readStat("JF"))
                        if tier and remoteEvent then
                            if tier ~= lastLegTier then
                                remoteEvent:FireServer({"EquipWeight_Request", tier})
                                lastLegTier = tier
                                liveStatus.Text = "Leg Weight: requested tier " .. tier .. "."
                            end
                        elseif not tier then
                            liveStatus.Text = "Leg Weight: waiting for both MS and JF requirements."
                        end
                    end
                    task.wait(1)
                end
            end)

            task.spawn(function()
                while gui.Parent and liveCard.Parent do
                    for _, key in ipairs(keys) do
                        liveLabels[key].Text = pretty(readStat(key))
                    end
                    task.wait(0.5)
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

local order = { "Home", "Combat", "Farming", "Navigation", "Settings" }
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
