--[[
    VYRE Hub — Roblox UI foundation
    Place this LocalScript in StarterPlayerScripts or execute it in a client context.
    Feature modules can be connected to the tab callbacks as they are implemented.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local COLORS = {
    Background = Color3.fromRGB(9, 5, 10),
    Panel = Color3.fromRGB(22, 11, 20),
    PanelAlt = Color3.fromRGB(33, 16, 31),
    Crimson = Color3.fromRGB(241, 38, 85),
    Pink = Color3.fromRGB(255, 71, 120),
    Violet = Color3.fromRGB(168, 85, 247),
    Lavender = Color3.fromRGB(224, 183, 255),
    Text = Color3.fromRGB(255, 244, 246),
    Muted = Color3.fromRGB(192, 170, 178),
    Stroke = Color3.fromRGB(100, 32, 61),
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
local bubbleDragging = false
local bubbleMoved = false
local bubbleDragInput, bubbleDragStart, bubbleStartPosition
bubble.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        bubbleDragging = true
        bubbleMoved = false
        bubbleDragStart = input.Position
        bubbleStartPosition = UDim2.fromOffset(bubble.AbsolutePosition.X + bubble.AbsoluteSize.X / 2, bubble.AbsolutePosition.Y + bubble.AbsoluteSize.Y / 2)
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                bubbleDragging = false
            end
        end)
    end
end)
bubble.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        bubbleDragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if bubbleDragging and (input == bubbleDragInput or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - bubbleDragStart
        if math.abs(delta.X) + math.abs(delta.Y) > 6 then bubbleMoved = true end
        if bubbleMoved then
            local camera = workspace.CurrentCamera
            local viewport = camera and camera.ViewportSize or Vector2.new(800, 600)
            local x = math.clamp(bubbleStartPosition.X.Offset + delta.X, 30, viewport.X - 30)
            local y = math.clamp(bubbleStartPosition.Y.Offset + delta.Y, 30, viewport.Y - 30)
            bubble.Position = UDim2.fromOffset(x, y)
        end
    end
end)
bubble.Activated:Connect(function()
    if bubbleMoved then
        bubbleMoved = false
        return
    end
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
        Size = UDim2.new(1, -4, 0, 70),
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
        Size = UDim2.new(1, -112, 0, 20),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = COLORS.Text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    create("TextLabel", {
        Position = UDim2.fromOffset(14, 34),
        Size = UDim2.new(1, -112, 0, 24),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = COLORS.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local enabled = initial == true
    local toggle = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(48, 26),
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
        Position = enabled and UDim2.new(1, -23, 0, 3) or UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(20, 20),
        BackgroundColor3 = COLORS.Text,
        BorderSizePixel = 0,
    }, toggle)
    corner(knob, 20)

    toggle.MouseButton1Click:Connect(function()
        enabled = not enabled
        tween(toggle, { BackgroundColor3 = enabled and COLORS.Violet or COLORS.Off })
        toggleGradient.Color = ColorSequence.new(enabled and COLORS.Violet or COLORS.Off, enabled and COLORS.Crimson or COLORS.PanelAlt)
        tween(knob, { Position = enabled and UDim2.new(1, -23, 0, 3) or UDim2.fromOffset(3, 3) })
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

            local farmStatus = create("TextLabel", {
                Size = UDim2.new(1, -4, 0, 30),
                BackgroundColor3 = COLORS.PanelAlt,
                BorderSizePixel = 0,
                Text = "READY  •  Select a farm option to begin.",
                TextColor3 = COLORS.Lavender,
                Font = Enum.Font.GothamMedium,
                TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = 99,
            }, pageBody)
            corner(farmStatus, 10)
            stroke(farmStatus, COLORS.Stroke, 0.35)

            sectionCard("MAIN FARM", "Choose the stat you want to train. VYRE automatically finds the highest area you currently qualify for and navigates there.", pageBody)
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
            local mainEnabled = false
            local travelToken = 0
            local function currentAreaList()
                if selectedMain == "BC" then return areaOptions.BT end
                return areaOptions[selectedMain] or areaOptions.FS
            end
            local function updateMainStatus(message)
                local label = mainStatus and mainStatus:FindFirstChildWhichIsA("TextLabel", true)
                if label then label.Text = message end
            end
            local mainStatus = sectionCard("MAIN FARM • OFF", "Choose a stat from the selector. Main Farm only runs while its switch is ON.", pageBody)

            -- Searchable stat selector. The popup is parented to the main shell,
            -- so it renders above later rows and is not clipped by the scrolling page.
            local function selectorRow(title, initialText, options, onSelect)
                local row = create("Frame", {
                    Size = UDim2.new(1, -4, 0, 58),
                    BackgroundColor3 = COLORS.Panel,
                    BorderSizePixel = 0,
                    ZIndex = 10,
                }, pageBody)
                corner(row, 12)
                stroke(row, COLORS.Stroke, 0.4)
                create("TextLabel", {
                    Position = UDim2.fromOffset(14, 0),
                    Size = UDim2.new(0.40, -10, 1, 0),
                    BackgroundTransparency = 1,
                    Text = title,
                    TextColor3 = COLORS.Text,
                    Font = Enum.Font.GothamBold,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 11,
                }, row)

                local selectedText = initialText
                local pick = create("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -10, 0.5, 0),
                    Size = UDim2.new(0.58, 0, 0, 38),
                    BackgroundColor3 = COLORS.Background,
                    BorderSizePixel = 0,
                    Text = selectedText .. "  ▾",
                    TextColor3 = COLORS.Lavender,
                    Font = Enum.Font.GothamBold,
                    TextSize = 12,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    AutoButtonColor = false,
                    ZIndex = 11,
                }, row)
                corner(pick, 9)
                stroke(pick, COLORS.Violet, 0.25)

                local menu = create("Frame", {
                    Name = "StatChoiceMenu",
                    Visible = false,
                    Size = UDim2.fromOffset(190, 150),
                    BackgroundColor3 = COLORS.PanelAlt,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    ZIndex = 200,
                }, gui)
                corner(menu, 10)
                stroke(menu, COLORS.Violet, 0.15)

                local search = create("TextBox", {
                    Position = UDim2.fromOffset(6, 6),
                    Size = UDim2.new(1, -12, 0, 25),
                    BackgroundColor3 = COLORS.Background,
                    BorderSizePixel = 0,
                    ClearTextOnFocus = false,
                    PlaceholderText = "Search stat...",
                    Text = "",
                    TextColor3 = COLORS.Text,
                    PlaceholderColor3 = COLORS.Muted,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 81,
                }, menu)
                corner(search, 7)

                local list = create("ScrollingFrame", {
                    Position = UDim2.fromOffset(6, 36),
                    Size = UDim2.new(1, -12, 1, -42),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ScrollBarThickness = 3,
                    ScrollBarImageColor3 = COLORS.Crimson,
                    CanvasSize = UDim2.new(),
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ZIndex = 81,
                }, menu)
                create("UIListLayout", {
                    Padding = UDim.new(0, 3),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }, list)

                local selectedKey
                for _, option in ipairs(options) do
                    if option[1] == selectedText or option[2] == selectedText
                        or (option[1] .. " (" .. option[2] .. ")") == selectedText then
                        selectedKey = option[2]
                    end
                end
                local entries = {}
                local function filterOptions()
                    local query = string.lower(search.Text)
                    for _, entry in ipairs(entries) do
                        entry.Button.Visible = query == ""
                            or string.find(string.lower(entry.Label), query, 1, true) ~= nil
                    end
                end

                for index, option in ipairs(options) do
                    local label, key = option[1], option[2]
                    local chosen = key == selectedKey
                    local button = create("TextButton", {
                        Size = UDim2.new(1, -2, 0, 26),
                        BackgroundColor3 = chosen and COLORS.Violet or COLORS.Background,
                        BorderSizePixel = 0,
                        Text = "  " .. label .. (chosen and "  ✓" or ""),
                        TextColor3 = COLORS.Text,
                        Font = chosen and Enum.Font.GothamBold or Enum.Font.GothamMedium,
                        TextSize = 12,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        AutoButtonColor = false,
                        LayoutOrder = index,
                        ZIndex = 82,
                    }, list)
                    corner(button, 7)
                    local entry = {Button = button, Label = label, Key = key}
                    table.insert(entries, entry)
                    button.Activated:Connect(function()
                        selectedText = label
                        selectedKey = key
                        pick.Text = selectedText .. "  ▾"
                        for _, other in ipairs(entries) do
                            local active = other == entry
                            other.Button.BackgroundColor3 = active and COLORS.Violet or COLORS.Background
                            other.Button.Font = active and Enum.Font.GothamBold or Enum.Font.GothamMedium
                            other.Button.Text = "  " .. other.Label .. (active and "  ✓" or "")
                        end
                        menu.Visible = false
                        search.Text = ""
                        filterOptions()
                        onSelect(key)
                    end)
                end

                local function placeMenu()
                    -- Position in ScreenGui pixel coordinates, not shell-local
                    -- coordinates (the shell has UIScale, which offset math ignored).
                    local camera = workspace.CurrentCamera
                    local viewport = camera and camera.ViewportSize or Vector2.new(800, 600)
                    local pickPosition = pick.AbsolutePosition
                    local pickSize = pick.AbsoluteSize
                    local menuWidth = math.clamp(pickSize.X, 160, math.max(160, viewport.X - 16))
                    local menuHeight = math.min(150, math.max(110, viewport.Y - 90))
                    local x = math.clamp(pickPosition.X, 8, viewport.X - menuWidth - 8)
                    local below = pickPosition.Y + pickSize.Y + 4
                    local y = below + menuHeight <= viewport.Y - 8
                        and below or math.max(8, pickPosition.Y - menuHeight - 4)
                    menu.Position = UDim2.fromOffset(x, y)
                    menu.Size = UDim2.fromOffset(menuWidth, menuHeight)
                end

                -- The popup lives in the ScreenGui, so keep it synchronized with
                -- its selector whenever the scrolling page moves.
                pageBody:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
                    if menu.Visible then placeMenu() end
                end)
                pick:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
                    if menu.Visible then placeMenu() end
                end)

                pick.Activated:Connect(function()
                    if menu.Visible then
                        menu.Visible = false
                    else
                        placeMenu()
                        menu.ZIndex = 200
                        menu.Visible = true
                        search.Text = ""
                        filterOptions()
                    end
                end)
                search:GetPropertyChangedSignal("Text"):Connect(filterOptions)
                return row
            end
            -- Body Chain requirements are area-specific, not just chain unlock levels.
            -- Values are from the current SPTS wiki table (BT required to gain with a chain).
            local chainAreaRequirements = {
                {25e12, 60e15, 150e18, 399.9e21},       -- Ice Bath
                {66.25e12, 159e15, 397.5e18, 1.059e24}, -- Fire Bath
                {175.5e12, 421.3e15, 1.053e21, 2.808e24}, -- Iceberg
                {465.2e12, 1.116e18, 2.791e21, 7.443e24}, -- Tornado
                {1.232e15, 2.958e18, 7.397e21, 19.72e24}, -- Volcano
                {3.267e15, 7.841e18, 19.60e21, 52.27e24}, -- Hell Fire Pit
                {8.657e15, 20.77e18, 51.94e21, 138.5e24}, -- Green Acid Pool
                {22.94e15, 55.06e18, 137.6e21, 367e24}, -- Red Acid Pool
            }
            local chainRoman = {"I", "II", "III", "IV"}
            local selectedChainTier, selectedChainTool
            local function chainTierFromTool(tool)
                if not tool or not tool:IsA("Tool") then return nil end
                local name = string.lower(tool.Name)
                local isBodyLock = string.find(name, "body lock", 1, true) ~= nil
                local hasChainName = string.find(name, "chain", 1, true) ~= nil
                if not hasChainName and not isBodyLock then return nil end
                -- Check longer Roman numerals first so Chain IV cannot be mistaken for I.
                if string.find(name, "iv", 1, true) or string.match(name, "chain%s*4") then return 4 end
                if string.find(name, "iii", 1, true) or string.match(name, "chain%s*3") then return 3 end
                if isBodyLock or string.find(name, "ii", 1, true)
                    or string.match(name, "chain%s*2") then return 2 end
                -- The first chain may be named without a tier suffix (for example,
                -- "Body Toughness Chain"), so any remaining chain item is Chain I.
                return 1
            end
            local function availableChainTools()
                local found = {}
                local character = player.Character
                local backpack = player:FindFirstChildOfClass("Backpack")
                for _, container in ipairs({character, backpack}) do
                    if container then
                        for _, item in ipairs(container:GetChildren()) do
                            local tier = chainTierFromTool(item)
                            if tier and not found[tier] then found[tier] = item end
                        end
                    end
                end
                return found
            end
            local function bestEligibleAreaIndex()
                local list = currentAreaList()
                local statKey = selectedMain == "BC" and "BT" or selectedMain
                local value = readStat(statKey)
                if selectedMain == "BC" then
                    selectedChainTier, selectedChainTool = nil, nil
                    if value == nil then return 1 end
                    local ownedChains = availableChainTools()
                    -- Prefer the strongest chain that can actually train in at least one area.
                    for tier = 4, 1, -1 do
                        local tool = ownedChains[tier]
                        if tool then
                            local bestArea = nil
                            for areaIndex, requirements in ipairs(chainAreaRequirements) do
                                if value >= requirements[tier] then bestArea = areaIndex end
                            end
                            if bestArea then
                                selectedChainTier, selectedChainTool = tier, tool
                                return bestArea
                            end
                        end
                    end
                    return 1
                end
                local bestIndex, bestRequirement = 1, -math.huge
                if value ~= nil then
                    for index, option in ipairs(list) do
                        local requirement = option[3] or 0
                        if value >= requirement and requirement > bestRequirement then
                            bestIndex, bestRequirement = index, requirement
                        end
                    end
                end
                return bestIndex
            end
            local function updateAreaLabel()
                local list = currentAreaList()
                selectedArea = bestEligibleAreaIndex()
                local areaLabel = list[selectedArea][1]
                if selectedMain == "BC" then
                    areaLabel = selectedChainTier
                        and ("Chain " .. chainRoman[selectedChainTier] .. " • " .. areaLabel)
                        or "No owned chain meets an area requirement"
                end
                updateMainStatus((mainEnabled and "MAIN FARM • ON" or "MAIN FARM • OFF") .. " | " .. selectedMain .. " • AUTO: " .. areaLabel)
            end
            local activeTravelTween
            -- Ground navigation is kept separate from game flight. This is the
            -- supplied StandaloneNavigation pathfinding implementation, used only
            -- for route points explicitly marked mode = "walk".
            local PathfindingService = game:GetService("PathfindingService")
            local Workspace = game:GetService("Workspace")
            local GroundNavigation = {}
            GroundNavigation.__index = GroundNavigation
            local GROUND_DEFAULTS = {
                AgentRadius = 3,
                AgentHeight = 6,
                AgentCanJump = true,
                AgentCanClimb = true,
                WaypointSpacing = 4,
                ArrivalDistance = 4,
                MoveTimeout = 8,
                MaxReplans = 5,
                ReplanDelay = 0.15,
                ObstacleCheckDistance = 10,
                SpherecastRadius = 2.5,
            }
            local function mergeGroundOptions(options)
                local result = {}
                for key, value in pairs(GROUND_DEFAULTS) do result[key] = value end
                for key, value in pairs(options or {}) do result[key] = value end
                return result
            end
            local function getGroundCharacterParts(character)
                if not character then return nil, nil end
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                local root = character:FindFirstChild("HumanoidRootPart")
                if not humanoid or not root or humanoid.Health <= 0 then return nil, nil end
                return humanoid, root
            end
            function GroundNavigation.new()
                return setmetatable({
                    _stopped = false,
                    _activePath = nil,
                    _blockedConnection = nil,
                }, GroundNavigation)
            end
            function GroundNavigation:Stop()
                self._stopped = true
                if self._blockedConnection then
                    self._blockedConnection:Disconnect()
                    self._blockedConnection = nil
                end
                if self._activePath then
                    self._activePath:Destroy()
                    self._activePath = nil
                end
            end
            function GroundNavigation:_makeRaycastParams(character)
                local params = RaycastParams.new()
                params.FilterType = Enum.RaycastFilterType.Exclude
                params.FilterDescendantsInstances = {character}
                params.IgnoreWater = true
                params.RespectCanCollide = true
                return params
            end
            function GroundNavigation:IsSegmentClear(character, fromPosition, toPosition, radius)
                local offset = toPosition - fromPosition
                local distance = offset.Magnitude
                if distance <= 0.05 then return true, nil end
                local params = self:_makeRaycastParams(character)
                local castRadius = radius or GROUND_DEFAULTS.SpherecastRadius
                local ok, result = pcall(function()
                    return Workspace:Spherecast(fromPosition, castRadius, offset, params)
                end)
                if not ok then result = Workspace:Raycast(fromPosition, offset, params) end
                return result == nil, result
            end
            function GroundNavigation:FindClearDirection(character, origin, desiredDirection, distance, radius)
                if desiredDirection.Magnitude <= 0.001 then return nil, false, nil end
                local desired = desiredDirection.Unit
                local params = self:_makeRaycastParams(character)
                local castRadius = radius or GROUND_DEFAULTS.SpherecastRadius
                local scanDistance = distance or GROUND_DEFAULTS.ObstacleCheckDistance
                local angles = {0, 25, -25, 45, -45, 70, -70, 100, -100, 135, -135, 180}
                local up = Vector3.new(0, 1, 0)
                local base = Vector3.new(desired.X, 0, desired.Z)
                if base.Magnitude <= 0.001 then
                    base = Vector3.new(0, 0, -1)
                else
                    base = base.Unit
                end
                for _, angle in ipairs(angles) do
                    local candidate = CFrame.fromAxisAngle(up, math.rad(angle)):VectorToWorldSpace(base)
                    local ok, result = pcall(function()
                        return Workspace:Spherecast(origin, castRadius, candidate * scanDistance, params)
                    end)
                    local hit = result
                    local clear = ok and result == nil
                    if not ok then
                        hit = Workspace:Raycast(origin, candidate * scanDistance, params)
                        clear = hit == nil
                    end
                    if clear then return candidate.Unit, true, nil end
                end
                return nil, false, nil
            end
            function GroundNavigation:_computePath(startPosition, destination, options)
                local path = PathfindingService:CreatePath({
                    AgentRadius = options.AgentRadius,
                    AgentHeight = options.AgentHeight,
                    AgentCanJump = options.AgentCanJump,
                    AgentCanClimb = options.AgentCanClimb,
                    WaypointSpacing = options.WaypointSpacing,
                })
                local ok, err = pcall(function() path:ComputeAsync(startPosition, destination) end)
                if not ok or path.Status ~= Enum.PathStatus.Success then
                    local status = path.Status
                    path:Destroy()
                    return nil, err or ("Path status: " .. tostring(status))
                end
                return path, nil
            end
            function GroundNavigation:Navigate(character, destination, suppliedOptions)
                self:Stop()
                self._stopped = false
                local options = mergeGroundOptions(suppliedOptions)
                local humanoid, root = getGroundCharacterParts(character)
                if not humanoid then
                    return false, "Character is missing a living Humanoid or HumanoidRootPart"
                end
                if typeof(destination) ~= "Vector3" then
                    return false, "Destination must be a Vector3"
                end
                local replans = 0
                while not self._stopped and humanoid.Health > 0 do
                    if (root.Position - destination).Magnitude <= options.ArrivalDistance then
                        humanoid:MoveTo(root.Position)
                        return true, "Arrived"
                    end
                    local path, pathError = self:_computePath(root.Position, destination, options)
                    if not path then
                        replans += 1
                        if replans > options.MaxReplans then
                            return false, "Unable to compute a clear path: " .. tostring(pathError)
                        end
                        task.wait(options.ReplanDelay)
                        continue
                    end
                    self._activePath = path
                    local waypoints = path:GetWaypoints()
                    local blocked = false
                    local blockedConnection = path.Blocked:Connect(function(blockedIndex)
                        if blockedIndex >= 1 then blocked = true end
                    end)
                    self._blockedConnection = blockedConnection
                    local pathSucceeded = true
                    for index, waypoint in ipairs(waypoints) do
                        if self._stopped or humanoid.Health <= 0 or blocked then
                            pathSucceeded = false
                            break
                        end
                        if waypoint.Action == Enum.PathWaypointAction.Jump then humanoid.Jump = true end
                        local clear = self:IsSegmentClear(
                            character, root.Position, waypoint.Position, options.SpherecastRadius
                        )
                        if not clear and index > 1 then
                            pathSucceeded = false
                            break
                        end
                        humanoid:MoveTo(waypoint.Position)
                        local reached = false
                        local finishedConnection = humanoid.MoveToFinished:Connect(function(success)
                            reached = success
                        end)
                        local deadline = os.clock() + options.MoveTimeout
                        while not self._stopped and humanoid.Health > 0 and not blocked
                            and not reached and os.clock() < deadline do
                            if (root.Position - waypoint.Position).Magnitude <= options.ArrivalDistance then
                                reached = true
                                break
                            end
                            task.wait(0.05)
                        end
                        finishedConnection:Disconnect()
                        if not reached or blocked then
                            humanoid:MoveTo(root.Position)
                            pathSucceeded = false
                            break
                        end
                    end
                    blockedConnection:Disconnect()
                    self._blockedConnection = nil
                    path:Destroy()
                    self._activePath = nil
                    if self._stopped then return false, "Stopped" end
                    if pathSucceeded and (root.Position - destination).Magnitude <= options.ArrivalDistance then
                        humanoid:MoveTo(root.Position)
                        return true, "Arrived"
                    end
                    replans += 1
                    if replans > options.MaxReplans then
                        return false, "Maximum path recalculations reached"
                    end
                    task.wait(options.ReplanDelay)
                end
                humanoid:MoveTo(root.Position)
                return false, self._stopped and "Stopped" or "Character died"
            end
            local groundNavigator = GroundNavigation.new()
            local flightHeld, stickPoint, flightForward, useFlightStick = false, nil, false, false
            local flightCameraBind = "VYREHubFlightCamera"
            local flightForwardBind = "VYREHubFlightForward"
            local oldFlightCameraType, oldFlightCameraSubject

            local function sendFlightKey(key, down)
                return pcall(function()
                    game:GetService("VirtualInputManager"):SendKeyEvent(down, key, false, game)
                end)
            end

            local function sendFlightTouch(state, x, y)
                return pcall(function()
                    game:GetService("VirtualInputManager"):SendTouchEvent(7, state, x, y)
                end)
            end

            local function touchControl(...)
                local touchGui = playerGui:FindFirstChild("TouchGui")
                if not touchGui or not touchGui.Enabled then return nil end
                for _, name in ipairs({...}) do
                    local object = touchGui:FindFirstChild(name, true)
                    if object and object.Visible then return object, touchGui end
                end
                return nil
            end

            local function touchPoint(object, gui, xScale, yScale)
                local point = object.AbsolutePosition + Vector2.new(object.AbsoluteSize.X * xScale, object.AbsoluteSize.Y * yScale)
                if not gui.IgnoreGuiInset then
                    point += GuiService:GetGuiInset()
                end
                return point
            end

            local function jumpOnce()
                if UserInputService.TouchEnabled then
                    local button, gui = touchControl("JumpButton")
                    if button then
                        local point = touchPoint(button, gui, 0.5, 0.5)
                        if sendFlightTouch(0, point.X, point.Y) then
                            task.wait(0.06)
                            sendFlightTouch(2, point.X, point.Y)
                            return true
                        end
                    end
                end
                if UserInputService.KeyboardEnabled then
                    sendFlightKey(Enum.KeyCode.Space, true)
                    task.wait(0.06)
                    sendFlightKey(Enum.KeyCode.Space, false)
                    return true
                end
                return false
            end

            local function doubleJump()
                if not jumpOnce() then return false end
                task.wait(0.12)
                return jumpOnce()
            end

            -- Keep the same input strategy as Heavenly Demon: W / Humanoid:Move
            -- first, then hold the real mobile thumbstick only if touch movement stalls.
            local function setFlightStick(enabled)
                if enabled and not stickPoint then
                    local frame, gui = touchControl("DynamicThumbstickFrame", "ThumbstickFrame")
                    if not frame then return end
                    local dynamic = frame.Name == "DynamicThumbstickFrame"
                    local point = touchPoint(frame, gui, dynamic and 0.35 or 0.5, dynamic and 0.7 or 0.5)
                    if not sendFlightTouch(0, point.X, point.Y) then return end
                    stickPoint = point - Vector2.new(0, 90)
                    sendFlightTouch(1, point.X, point.Y - 45)
                    sendFlightTouch(1, stickPoint.X, stickPoint.Y)
                elseif not enabled and stickPoint then
                    sendFlightTouch(2, stickPoint.X, stickPoint.Y)
                    stickPoint = nil
                end
            end

            local function setFlightForward(enabled)
                enabled = enabled == true
                if UserInputService.KeyboardEnabled then
                    sendFlightKey(Enum.KeyCode.W, enabled)
                    flightHeld = enabled
                end
                if useFlightStick then setFlightStick(enabled) end
                if enabled == flightForward then return end
                flightForward = enabled
                if enabled then
                    RunService:BindToRenderStep(flightForwardBind, Enum.RenderPriority.Input.Value + 1, function()
                        if flightForward and mainEnabled and not useFlightStick then
                            player:Move(Vector3.new(0, 0, -1), true)
                        end
                    end)
                else
                    RunService:UnbindFromRenderStep(flightForwardBind)
                    if not useFlightStick then player:Move(Vector3.zero, true) end
                end
            end

            local function releaseFlightInput()
                setFlightForward(false)
                if flightHeld then
                    sendFlightKey(Enum.KeyCode.W, false)
                    flightHeld = false
                end
                setFlightStick(false)
                useFlightStick = false
                RunService:UnbindFromRenderStep(flightForwardBind)
                RunService:UnbindFromRenderStep(flightCameraBind)
                local cam = workspace.CurrentCamera
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                if cam then
                    cam.CameraType = oldFlightCameraType or Enum.CameraType.Custom
                    cam.CameraSubject = oldFlightCameraSubject or humanoid
                end
                oldFlightCameraType, oldFlightCameraSubject = nil, nil
            end

            local function gameFlightTo(root, humanoid, destination, token, routePoints)
                local function alive()
                    return token == travelToken and mainEnabled and player.Character == root.Parent
                        and humanoid.Health > 0 and root.Parent ~= nil
                end
                local cam = workspace.CurrentCamera
                if not cam or not alive() then return false, "cancelled" end
                oldFlightCameraType, oldFlightCameraSubject = cam.CameraType, cam.CameraSubject

                local function restore()
                    releaseFlightInput()
                end

                local function isFlying()
                    if humanoid.FloorMaterial ~= Enum.Material.Air then return false end
                    local before, at = root.AssemblyLinearVelocity.Y, os.clock()
                    task.wait(0.3)
                    local gravityDrop = before - root.AssemblyLinearVelocity.Y
                    return alive() and humanoid.FloorMaterial == Enum.Material.Air
                        and gravityDrop < workspace.Gravity * (os.clock() - at) * 0.4
                end

                local flying = isFlying()
                if not flying then
                    for attempt = 1, 3 do
                        if not alive() then return false, "cancelled" end
                        doubleJump()
                        local deadline = os.clock() + 1.7
                        while alive() and os.clock() < deadline do
                            if isFlying() then flying = true; break end
                            task.wait(0.05)
                        end
                        if flying then break end
                        if attempt < 3 then task.wait(0.7) end
                    end
                end
                if not flying then
                    restore()
                    return false, "Game flight did not activate. Make sure the in-game flight ability is unlocked."
                end

                cam = workspace.CurrentCamera or cam
                cam.CameraType = Enum.CameraType.Scriptable
                cam.CameraSubject = nil
                setFlightForward(true)
                local points = {}
                for _, point in ipairs(routePoints or {}) do
                    table.insert(points, point)
                end
                table.insert(points, destination)

                -- Route entries can be raw Vector3s or waypoint records.
                -- Resolve each to a real Vector3 before steering the game flight.
                local function resolvePoint(point)
                    if typeof(point) == "Vector3" then return point end
                    if type(point) == "table" and typeof(point.position) == "Vector3" then
                        return point.position
                    end
                    return nil
                end

                -- These locals must be declared before findFlightDirection so the
                -- steering closure reads the live flight aim vectors, not globals.
                local targetAim, aim

                -- Flight uses 3D spherecast steering rather than ground navmesh
                -- pathfinding. It scans around blocked headings and smoothly turns
                -- the existing in-game flight camera/input toward a clear direction.
                local flightRayParams = RaycastParams.new()
                flightRayParams.FilterType = Enum.RaycastFilterType.Exclude
                flightRayParams.FilterDescendantsInstances = {root.Parent}
                flightRayParams.IgnoreWater = true
                flightRayParams.RespectCanCollide = true
                local function findFlightDirection(destinationPosition)
                    local offset = destinationPosition - root.Position
                    if offset.Magnitude <= 0.1 then return targetAim end
                    local desired = offset.Unit
                    local scanDistance = math.clamp(offset.Magnitude, 12, 20)
                    local castRadius = 2.5
                    local directOk, directHit = pcall(function()
                        return workspace:Spherecast(
                            root.Position, castRadius, desired * scanDistance, flightRayParams
                        )
                    end)
                    if directOk and not directHit then return desired, scanDistance, true end

                    local referenceUp = math.abs(desired:Dot(Vector3.yAxis)) > 0.92
                        and Vector3.new(0, 0, 1) or Vector3.yAxis
                    local right = desired:Cross(referenceUp).Unit
                    local up = right:Cross(desired).Unit
                    local scanAngles = {
                        {0, 0}, {-30, 0}, {30, 0}, {-55, 0}, {55, 0},
                        {-80, 0}, {80, 0}, {0, -25}, {0, 25}, {0, -45}, {0, 45},
                        {-35, -25}, {-35, 25}, {35, -25}, {35, 25},
                    }
                    local bestDirection, bestScore, bestClearance = desired, -math.huge, 0
                    for _, angles in ipairs(scanAngles) do
                        local yawOffset = math.tan(math.rad(angles[1]))
                        local pitchOffset = math.tan(math.rad(angles[2]))
                        local candidate = (desired + right * yawOffset + up * pitchOffset).Unit
                        local hit
                        local ok, result = pcall(function()
                            return workspace:Spherecast(
                                root.Position, castRadius, candidate * scanDistance, flightRayParams
                            )
                        end)
                        if ok then
                            hit = result
                        else
                            local rayOk, rayResult = pcall(function()
                                return workspace:Raycast(
                                    root.Position, candidate * scanDistance, flightRayParams
                                )
                            end)
                            if rayOk then hit = rayResult end
                        end
                        local clearance = hit and hit.Distance or scanDistance
                        local alignment = candidate:Dot(desired)
                        local continuity = candidate:Dot(aim)
                        local score = alignment * 10 + clearance * 0.12 + continuity * 0.35
                        if not hit then score += 100 end
                        if score > bestScore then
                            bestScore = score
                            bestDirection = candidate
                            bestClearance = clearance
                        end
                    end
                    return bestDirection, bestClearance, bestClearance >= 8
                end

                local currentTarget = resolvePoint(points[1])
                if not currentTarget then
                    restore()
                    return false, "Invalid navigation waypoint; flight cancelled safely."
                end

                local initial = currentTarget - root.Position
                targetAim = initial.Magnitude > 0.1 and initial.Unit or cam.CFrame.LookVector
                aim = Vector3.new(0, 1, 0)
                local liftUntil = os.clock() + 1.7
                local bestDistance, progressAt = math.huge, os.clock()
                RunService:UnbindFromRenderStep(flightCameraBind)
                -- Bind after Roblox's camera step and reacquire CurrentCamera each
                -- frame. Never let a stale camera reference strand the POV behind.
                RunService:BindToRenderStep(flightCameraBind, Enum.RenderPriority.Last.Value, function(dt)
                    if not root or not root.Parent then return end
                    local liveCamera = workspace.CurrentCamera
                    if liveCamera then
                        if liveCamera ~= cam then
                            cam = liveCamera
                            cam.CameraType = Enum.CameraType.Scriptable
                            cam.CameraSubject = nil
                        end
                        if os.clock() >= liftUntil and alive() then
                            -- targetAim is updated by the 3D flight obstacle scanner
                            -- while travelling; camera easing keeps steering smooth.
                            aim = aim:Lerp(targetAim, math.min(1, dt * 5))
                        end
                        if aim.Magnitude > 0.01 then aim = aim.Unit end
                        local cameraPosition = root.Position - aim * 16 + Vector3.new(0, 3, 0)
                        liveCamera.CameraType = Enum.CameraType.Scriptable
                        liveCamera.CameraSubject = nil
                        liveCamera.CFrame = CFrame.lookAt(cameraPosition, cameraPosition + aim)
                    end
                end)
                -- Actual in-game flight: climb for 1.7s, then visit every configured
                -- entrance/intermediate point in order before reaching the farm position.
                while alive() and os.clock() < liftUntil do
                    RunService.Heartbeat:Wait()
                end

                for pointIndex, point in ipairs(points) do
                    local pointPosition = resolvePoint(point)
                    if not pointPosition then
                        restore()
                        return false, "Invalid navigation point " .. pointIndex .. "; flight cancelled safely."
                    end
                    currentTarget = pointPosition
                    if type(point) == "table" and point.mode == "walk" then
                        -- 100 BT: land at the entrance, walk through to the inner
                        -- staging point, then let the short final tween reach the pad.
                        setFlightForward(false)
                        if humanoid.FloorMaterial == Enum.Material.Air then
                            jumpOnce()
                            local landBy = os.clock() + 6
                            while alive() and os.clock() < landBy
                                and humanoid.FloorMaterial == Enum.Material.Air do
                                task.wait(0.1)
                            end
                        end
                        if not alive() then restore(); return false, "cancelled" end
                        if humanoid.FloorMaterial == Enum.Material.Air then
                            restore()
                            return false, "Could not land at the BT entrance before walking inside."
                        end
                        local walked, walkReason = groundNavigator:Navigate(root.Parent, pointPosition)
                        if not alive() then restore(); return false, "cancelled" end
                        if not walked then
                            restore()
                            return false, "Ground navigation failed: " .. tostring(walkReason)
                        end
                        if pointIndex < #points then
                            setFlightForward(true)
                        end
                    else
                        bestDistance, progressAt = math.huge, os.clock()
                        local lastMotionPosition, lastMotionAt = root.Position, os.clock()
                        local nextSteeringUpdate = 0
                        local blockedSince = nil
                        while alive() do
                            if os.clock() >= nextSteeringUpdate then
                                local safeDirection, clearance, corridorClear = findFlightDirection(pointPosition)
                                if clearance and clearance > 3 then targetAim = safeDirection end
                                if corridorClear then
                                    blockedSince = nil
                                    if not flightForward then setFlightForward(true) end
                                else
                                    if not blockedSince then blockedSince = os.clock() end
                                    -- Release forward input while all scanned headings are obstructed.
                                    -- Keep scanning so the camera can steer toward a newly clear
                                    -- up/down/left/right corridor without pushing into the obstacle.
                                    setFlightForward(false)
                                end
                                nextSteeringUpdate = os.clock() + 0.18
                            end
                            if blockedSince and os.clock() - blockedSince > 5 then
                                restore()
                                return false, "No safe flight corridor found around the obstacle; stopped without forcing through."
                            end
                            local distance = (pointPosition - root.Position).Magnitude
                            local arrivalRadius = pointIndex == #points and 35 or 4
                            if distance <= arrivalRadius then
                                setFlightForward(false)
                                break
                            end

                            -- Keep the game's real flight input continuously held only when
                            -- the obstacle scanner has found a clear corridor. No tap-tap pulses.
                            

                            if distance < bestDistance - 3 then
                                bestDistance, progressAt = distance, os.clock()
                            elseif os.clock() - progressAt > 9 then
                                restore()
                                return false, "Flight stalled before navigation waypoint " .. pointIndex .. "."
                            end
                            if (root.Position - lastMotionPosition).Magnitude >= 2.5 then
                                lastMotionPosition, lastMotionAt = root.Position, os.clock()
                            elseif UserInputService.TouchEnabled and not useFlightStick
                                and os.clock() - lastMotionAt >= 1.2 then
                                useFlightStick = true
                                setFlightStick(true)
                                lastMotionAt = os.clock()
                            end
                            RunService.Heartbeat:Wait()
                        end
                        if not alive() then restore(); return false, "cancelled" end
                    end
                    -- Required entrance/portal waypoints are reached precisely before
                    -- the next leg starts; do not merely pass within a broad radius.
                    if type(point) == "table" and point.mode == "stop" then
                        local offset = (pointPosition - root.Position).Magnitude
                        if offset > 0.5 and offset <= 35 then
                            local waypointTween = TweenService:Create(root,
                                TweenInfo.new(math.clamp(offset / 7, 0.5, 3), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                                {CFrame = CFrame.new(pointPosition) * root.CFrame.Rotation})
                            activeTravelTween = waypointTween
                            waypointTween:Play()
                            if waypointTween.Completed:Wait() ~= Enum.PlaybackState.Completed or not alive() then
                                restore()
                                return false, "cancelled at required entrance waypoint."
                            end
                        elseif offset > 0.5 then
                            restore()
                            return false, "Could not reach required entrance waypoint exactly."
                        end
                        RunService.Heartbeat:Wait()
                    end
                end

                local remaining = (destination - root.Position).Magnitude
                if remaining > 4 and remaining <= 35 then
                    local finalTween = TweenService:Create(root,
                        TweenInfo.new(math.clamp(remaining / 14, 0.5, 1.5), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                        {CFrame = CFrame.new(destination) * root.CFrame.Rotation})
                    activeTravelTween = finalTween
                    finalTween:Play()
                    if finalTween.Completed:Wait() ~= Enum.PlaybackState.Completed or not alive() then
                        restore()
                        return false, "cancelled"
                    end
                end

                -- Stop forward flight at the exact target, but keep POV tracking until grounded.
                setFlightForward(false)
                if flightHeld then
                    sendFlightKey(Enum.KeyCode.W, false)
                    flightHeld = false
                end
                if alive() and humanoid.FloorMaterial == Enum.Material.Air then
                    jumpOnce()
                    local landBy = os.clock() + 6
                    while alive() and os.clock() < landBy and humanoid.FloorMaterial == Enum.Material.Air do
                        task.wait(0.1)
                    end
                end
                local landed = alive() and humanoid.FloorMaterial ~= Enum.Material.Air
                restore()
                return landed, alive() and nil or "cancelled"
            end
            local function stopMainFarm()
                mainEnabled = false
                travelToken += 1
                groundNavigator:Stop()
                if activeTravelTween then
                    pcall(function() activeTravelTween:Cancel() end)
                    activeTravelTween = nil
                end
                releaseFlightInput()
                farmStatus.Text = "Main Farm stopped."
                updateAreaLabel()
            end
            local function findMainTrainingTool(statKey, character)
                local backpack = player:FindFirstChildOfClass("Backpack")
                local containers = {character, backpack}
                local candidates = {}
                for _, container in ipairs(containers) do
                    if container then
                        for _, item in ipairs(container:GetChildren()) do
                            if item:IsA("Tool") then
                                local name = string.lower(item.Name)
                                local matches = false
                                if statKey == "FS" then
                                    matches = string.find(name, "fist", 1, true) ~= nil
                                        and not string.find(name, "weight", 1, true)
                                        and name ~= "fist training2"
                                elseif statKey == "PSY" then
                                    matches = string.find(name, "psychic", 1, true) ~= nil
                                        and not string.find(name, "weight", 1, true)
                                end
                                if matches then
                                    local score = 0
                                    if name == "fist training" or name == "psychic training" then score = 3 end
                                    if string.find(name, "training", 1, true) then score += 1 end
                                    table.insert(candidates, {Tool = item, Score = score})
                                end
                            end
                        end
                    end
                end
                table.sort(candidates, function(a, b) return a.Score > b.Score end)
                return candidates[1] and candidates[1].Tool or nil
            end

            local function equipMainTrainingTool(statKey, character, humanoid)
                if statKey ~= "FS" and statKey ~= "PSY" then return true, nil end
                local tool = findMainTrainingTool(statKey, character)
                if not tool then
                    local label = statKey == "FS" and "Fist" or "Psychic"
                    return false, label .. " training Tool was not found in Character or Backpack."
                end
                if tool.Parent ~= character then
                    local ok, err = pcall(function() humanoid:EquipTool(tool) end)
                    if not ok then return false, "Could not equip " .. tool.Name .. ": " .. tostring(err) end
                end
                return true, tool.Name
            end

            local lastTravelChainTier = nil
            local function travelToArea()
                if not mainEnabled then return end
                local list = currentAreaList()
                local target = list[selectedArea]
                if not target then return end
                travelToken += 1
                local token = travelToken
                groundNavigator:Stop()
                if activeTravelTween then pcall(function() activeTravelTween:Cancel() end) end
                local character = player.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if not root then farmStatus.Text = "Main Farm: character/root part unavailable."; return end
                farmStatus.Text = "Main Farm: travelling to " .. target[1] .. "..."
                task.spawn(function()
                    local destination = target[2]
                    local routePoints = {}
                    if selectedMain == "PSY" then
                        -- PSY portal/entry approach must be visited before its training pad.
                        routePoints = {{position = Vector3.new(-2302, 5561, -424), mode = "stop"}}
                    elseif selectedMain == "BT" or selectedMain == "BC" then
                        if target[1] == "100 BT" then
                            -- User-defined 100 BT entrance, then the inside staging point.
                            routePoints = {
                                Vector3.new(409, 249, -430),
                                {position = Vector3.new(367, 249, -434), mode = "walk"},
                            }
                        elseif target[1] == "100K BT" then
                            -- Approach the 100K BT entrance before entering the training pad.
                            routePoints = {Vector3.new(1560, 254, 2226)}
                        elseif target[1] == "1B BT" then
                            -- Fly to the outside entrance, land, then walk through
                            -- the gray door to the inside staging coordinate.
                            routePoints = {
                                {position = Vector3.new(-238, 291, 927), mode = "stop"},
                                {position = Vector3.new(-246, 291, 962), mode = "walk"},
                            }
                        elseif target[1] == "100B BT" or target[1] == "10T BT" then
                            -- These tiers use their own outside entrance, then the
                            -- same inside staging point beyond the gray door.
                            routePoints = {
                                {position = Vector3.new(-264, 287, 980), mode = "stop"},
                                {position = Vector3.new(-246, 291, 962), mode = "walk"},
                            }
                        end
                    end
                    local characterNow = player.Character
                    local rootNow = characterNow and characterNow:FindFirstChild("HumanoidRootPart")
                    local humanoid = characterNow and characterNow:FindFirstChildOfClass("Humanoid")
                    if not rootNow or not humanoid then farmStatus.Text = "Main Farm: character unavailable."; return end

                    if selectedMain ~= "BC" then
                        local hasEquippedChain = false
                        for _, item in ipairs(characterNow:GetChildren()) do
                            if chainTierFromTool(item) then hasEquippedChain = true; break end
                        end
                        if hasEquippedChain then humanoid:UnequipTools() end
                    end

                    if selectedMain == "BC" then
                        if not selectedChainTier or not selectedChainTool or not selectedChainTool.Parent then
                            bestEligibleAreaIndex()
                        end
                        if not selectedChainTier or not selectedChainTool or not selectedChainTool.Parent then
                            farmStatus.Text = "Main Farm: no owned Body Chain can train at your current BT. Check chain and area requirements."
                            return
                        end
                        local backpack = player:FindFirstChildOfClass("Backpack")
                        if selectedChainTool.Parent ~= characterNow then
                            if selectedChainTool.Parent ~= backpack then
                                farmStatus.Text = "Main Farm: found Chain " .. chainRoman[selectedChainTier]
                                    .. " but it is not in the Backpack or Character (parent: "
                                    .. tostring(selectedChainTool.Parent) .. ")."
                                return
                            end
                            local ok, err = pcall(function() humanoid:EquipTool(selectedChainTool) end)
                            if not ok then
                                farmStatus.Text = "Main Farm: could not equip Chain " .. chainRoman[selectedChainTier] .. ": " .. tostring(err)
                                return
                            end
                        end
                        task.wait(0.5)
                        if token ~= travelToken or not mainEnabled then return end
                        if selectedChainTool.Parent ~= characterNow then
                            farmStatus.Text = "Main Farm: EquipTool did not equip Chain "
                                .. chainRoman[selectedChainTier] .. " (" .. selectedChainTool.Name
                                .. "). Check whether this chain is an equippable Tool."
                            return
                        end
                        lastTravelChainTier = selectedChainTier
                    end

                    farmStatus.Text = "Main Farm: activating Heavenly Demon game flight with obstacle avoidance..."
                    local arrived, reason = gameFlightTo(rootNow, humanoid, destination, token, routePoints)
                    activeTravelTween = nil
                    if token ~= travelToken or not mainEnabled then releaseFlightInput(); return end
                    if not arrived then farmStatus.Text = "Main Farm: " .. (reason or "travel stopped."); return end

                    local equipped, toolNameOrReason = equipMainTrainingTool(selectedMain, characterNow, humanoid)
                    if not equipped then
                        farmStatus.Text = "Main Farm: reached " .. target[1] .. ", but " .. toolNameOrReason
                        updateAreaLabel()
                        return
                    end
                    if toolNameOrReason then
                        farmStatus.Text = "Main Farm: reached " .. target[1] .. " • equipped " .. toolNameOrReason .. "."
                    elseif selectedMain == "BC" then
                        farmStatus.Text = "Main Farm: reached " .. target[1] .. " • Chain " .. chainRoman[selectedChainTier] .. " equipped."
                    else
                        farmStatus.Text = "Main Farm: reached " .. target[1] .. "."
                    end
                    updateAreaLabel()
                end)
            end
            selectorRow("Farm Main", "Fist Strength (FS)", mainOptions, function(stat)
                selectedMain = stat
                selectedArea = bestEligibleAreaIndex()
                updateAreaLabel()
                if mainEnabled then travelToArea() end
            end)
            settingRow("Main Farm", "Start/stop automatic area selection and travel for the selected stat.", false, function(enabled)
                if enabled then
                    mainEnabled = true
                    updateAreaLabel()
                    travelToArea()
                else
                    stopMainFarm()
                end
            end)
            task.spawn(function()
                while gui.Parent do
                    task.wait(5)
                    if mainEnabled then
                        local best = bestEligibleAreaIndex()
                        if best ~= selectedArea or (selectedMain == "BC" and selectedChainTier ~= lastTravelChainTier) then
                            selectedArea = best
                            updateAreaLabel()
                            travelToArea()
                        end
                    end
                end
            end)
            updateAreaLabel()

            sectionCard("SUB FARM", "Choose one sub stat. It remains idle until the Sub Farm switch is ON.", pageBody)
            local selectedSubStat = "MS"
            local subFarmEnabled = false
            local fistWeightEnabled = false
            local lastFistTier = nil
            selectorRow("Farm Sub", "Movement Speed (MS)", {
                {"Movement Speed (MS)", "MS"},
                {"Jump Force (JF)", "JF"},
                {"Fist Strength Weight (FS Weight)", "FSW"},
            }, function(stat)
                selectedSubStat = stat
                fistWeightEnabled = subFarmEnabled and stat == "FSW"
                lastFistTier = nil
                farmStatus.Text = "Sub stat selected: " .. stat .. ". Sub Farm is " .. (subFarmEnabled and "ON." or "OFF.")
            end)
            settingRow("Sub Farm", "Runs the selected sub-stat only while this switch is ON.", false, function(enabled)
                subFarmEnabled = enabled
                if selectedSubStat == "FSW" then
                    fistWeightEnabled = enabled
                    lastFistTier = nil
                end
                farmStatus.Text = enabled and ("Sub Farm ON • " .. selectedSubStat) or "Sub Farm OFF • selected stat is idle."
            end)
            local legWeightEnabled = false
            local lastLegTier, lastCharacter = nil, nil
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

            settingRow("Leg Weight Auto Equip", "Automatically selects the highest tier allowed by both live MS and JF.", false, function(enabled)
                legWeightEnabled = enabled
                lastLegTier = nil
                farmStatus.Text = enabled and "Leg Weight Auto Equip is monitoring MS and JF." or "Leg Weight Auto Equip disabled."
            end)

            task.spawn(function()
                while gui.Parent and pageBody.Parent do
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
                                farmStatus.Text = "Fist Weight: requested tier " .. tier .. "."
                            end
                        elseif not tool then
                            farmStatus.Text = "Fist Weight: required Fist Training2 tool is not available."
                        elseif not tier then
                            farmStatus.Text = "Fist Weight: FS value is unavailable or below Weight I."
                        end
                    end

                    if legWeightEnabled then
                        local tier = highestLegTier(readStat("MS"), readStat("JF"))
                        if tier and remoteEvent then
                            if tier ~= lastLegTier then
                                remoteEvent:FireServer({"EquipWeight_Request", tier})
                                lastLegTier = tier
                                farmStatus.Text = "Leg Weight: requested tier " .. tier .. "."
                            end
                        elseif not tier then
                            farmStatus.Text = "Leg Weight: waiting for both MS and JF requirements."
                        end
                    end
                    task.wait(1)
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
