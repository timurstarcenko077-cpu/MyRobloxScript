
-- OBLIVION.PROMPTS | WAITWARE STYLE
-- Mobile GUI demo for Roblox

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "OblivionWaitWare"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local PINK = Color3.fromRGB(242, 135, 195)
local BG = Color3.fromRGB(16, 16, 21)
local PANEL = Color3.fromRGB(34, 34, 42)
local WHITE = Color3.fromRGB(235, 232, 240)
local MUTED = Color3.fromRGB(155, 151, 165)

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function stroke(obj, color)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Transparency = 0.45
    s.Parent = obj
end

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(650, 440)
main.Position = UDim2.new(0.5, -325, 0.5, -220)
main.BackgroundColor3 = BG
main.BackgroundTransparency = 0.04
main.Parent = gui
corner(main, 16)
stroke(main, Color3.fromRGB(100, 95, 115))

local scale = Instance.new("UIScale")
scale.Scale = 1
scale.Parent = main

local function responsive()
    local size = workspace.CurrentCamera.ViewportSize
    scale.Scale = math.min(1, size.X / 690, size.Y / 480)
end
responsive()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(responsive)

-- HEADER
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 55)
header.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
header.Parent = main
corner(header, 16)

local title = Instance.new("TextLabel")
title.Position = UDim2.fromOffset(18, 0)
title.Size = UDim2.new(1, -110, 1, 0)
title.BackgroundTransparency = 1
title.Text = "OBLIVION.PROMPTS  v1.0"
title.TextColor3 = WHITE
title.TextSize = 20
title.Font = Enum.Font.GothamMedium
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(42, 40)
close.Position = UDim2.new(1, -48, 0, 7)
close.BackgroundTransparency = 1
close.Text = "×"
close.TextSize = 27
close.TextColor3 = WHITE
close.Parent = header

-- SIDEBAR
local sidebar = Instance.new("Frame")
sidebar.Position = UDim2.fromOffset(10, 65)
sidebar.Size = UDim2.fromOffset(145, 365)
sidebar.BackgroundTransparency = 1
sidebar.Parent = main

local sideLayout = Instance.new("UIListLayout")
sideLayout.Padding = UDim.new(0, 8)
sideLayout.Parent = sidebar

-- CONTENT
local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(165, 65)
content.Size = UDim2.fromOffset(475, 365)
content.BackgroundTransparency = 1
content.Parent = main

-- TOP TABS
local tabs = Instance.new("Frame")
tabs.Size = UDim2.new(1, 0, 0, 40)
tabs.BackgroundColor3 = PANEL
tabs.Parent = content
corner(tabs, 10)

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
tabLayout.Parent = tabs

local tabNames = {"Aimbot", "Magic Bullet", "Aim Assist"}
local activeTab = "Aimbot"

local left = Instance.new("ScrollingFrame")
left.Position = UDim2.fromOffset(0, 50)
left.Size = UDim2.fromOffset(230, 315)
left.BackgroundColor3 = PANEL
left.BorderSizePixel = 0
left.ScrollBarThickness = 3
left.ScrollBarImageColor3 = PINK
left.CanvasSize = UDim2.fromOffset(0, 0)
left.Parent = content
corner(left, 12)

local right = Instance.new("ScrollingFrame")
right.Position = UDim2.fromOffset(240, 50)
right.Size = UDim2.fromOffset(235, 315)
right.BackgroundColor3 = PANEL
right.BorderSizePixel = 0
right.ScrollBarThickness = 3
right.ScrollBarImageColor3 = PINK
right.CanvasSize = UDim2.fromOffset(0, 0)
right.Parent = content
corner(right, 12)

local function setupList(frame)
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 10)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    pad.Parent = frame

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 7)
    layout.Parent = frame

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        frame.CanvasSize = UDim2.fromOffset(
            0, layout.AbsoluteContentSize.Y + 20
        )
    end)
end

setupList(left)
setupList(right)

local function label(parent, text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 27)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = PINK
    l.TextSize = 14
    l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
end

local function toggle(parent, text, default)
    local state = default or false

    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 40)
    row.BackgroundColor3 = Color3.fromRGB(40, 39, 48)
    row.Parent = parent
    corner(row, 8)

    local name = Instance.new("TextLabel")
    name.Position = UDim2.fromOffset(9, 0)
    name.Size = UDim2.new(1, -60, 1, 0)
    name.BackgroundTransparency = 1
    name.Text = text
    name.TextColor3 = WHITE
    name.TextSize = 12
    name.Font = Enum.Font.Gotham
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(34, 23)
    btn.Position = UDim2.new(1, -43, 0.5, -11)
    btn.BackgroundColor3 = state and PINK or BG
    btn.Text = state and "✓" or ""
    btn.TextColor3 = BG
    btn.Parent = row
    corner(btn, 6)

    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and PINK or BG
        btn.Text = state and "✓" or ""
    end)
end

local function slider(parent, text, min, max, initial)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 58)
    row.BackgroundColor3 = Color3.fromRGB(40, 39, 48)
    row.Parent = parent
    corner(row, 8)

    local name = Instance.new("TextLabel")
    name.Position = UDim2.fromOffset(8, 2)
    name.Size = UDim2.new(1, -16, 0, 23)
    name.BackgroundTransparency = 1
    name.Text = text .. "   " .. initial
    name.TextColor3 = WHITE
    name.TextSize = 12
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.Parent = row

    local bar = Instance.new("Frame")
    bar.Position = UDim2.fromOffset(10, 39)
    bar.Size = UDim2.new(1, -20, 0, 4)
    bar.BackgroundColor3 = Color3.fromRGB(75, 70, 82)
    bar.Parent = row
    corner(bar, 5)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((initial-min)/(max-min), 0, 1, 0)
    fill.BackgroundColor3 = PINK
    fill.Parent = bar
    corner(fill, 5)

    local knob = Instance.new("TextButton")
    knob.Size = UDim2.fromOffset(14, 14)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new((initial-min)/(max-min), 0, 0.5, 0)
    knob.BackgroundColor3 = PINK
    knob.Text = ""
    knob.Parent = bar
    corner(knob, 10)

    local dragging = false

    local function update(x)
        local a = math.clamp(
            (x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X,
            0, 1
        )
        local value = math.floor(min + (max-min)*a)
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
        name.Text = text .. "   " .. value
    end

    knob.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            update(input.Position.X)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local function dropdown(parent, text, choices)
    local selected = choices[1]

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 39)
    btn.BackgroundColor3 = Color3.fromRGB(40, 39, 48)
    btn.TextColor3 = WHITE
    btn.TextSize = 12
    btn.Font = Enum.Font.Gotham
    btn.Parent = parent
    corner(btn, 8)

    local function refresh()
        btn.Text = text .. ":  " .. selected .. "  ▾"
    end
    refresh()

    btn.MouseButton1Click:Connect(function()
        local index = table.find(choices, selected) or 1
        index = index % #choices + 1
        selected = choices[index]
        refresh()
    end)
end

local function buildPage()
    for _, obj in ipairs(left:GetChildren()) do
        if obj:IsA("GuiObject") and not obj:IsA("UIListLayout")
            and not obj:IsA("UIPadding") then obj:Destroy() end
    end
    for _, obj in ipairs(right:GetChildren()) do
        if obj:IsA("GuiObject") and not obj:IsA("UIListLayout")
            and not obj:IsA("UIPadding") then obj:Destroy() end
    end

    if activeTab == "Aimbot" then
        label(left, "Aimbot")
        toggle(left, "Enable aim")
        dropdown(left, "Aim mode", {"Custom", "Smooth", "Default"})
        toggle(left, "Instant snap")
        toggle(left, "Only while aiming")
        toggle(left, "Only after a shot")
        toggle(left, "Real bones only")
        toggle(left, "Head lock")
        toggle(left, "Keep chosen target")

        label(right, "Target selection")
        dropdown(right, "Bone", {"Head", "Torso"})
        dropdown(right, "Priority", {"Closest to crosshair", "Closest distance"})
        slider(right, "Response", 0, 500, 450)
        slider(right, "Range (m)", 0, 300, 100)
        slider(right, "Radius (px)", 0, 300, 130)
        slider(right, "Coverage", 0, 360, 360)
        toggle(right, "Show the radius")

    elseif activeTab == "Magic Bullet" then
        label(left, "Training options")
        toggle(left, "Show training indicator")
        toggle(left, "Show target marker")
        label(right, "Display")
        slider(right, "Marker size", 1, 100, 30)
        slider(right, "Marker opacity", 0, 100, 80)

    else
        label(left, "Aim assist display")
        toggle(left, "Show FOV circle")
        toggle(left, "Show center marker")
        label(right, "Appearance")
        slider(right, "Circle radius", 10, 300, 130)
        slider(right, "Circle opacity", 0, 100, 75)
    end
end

for _, name in ipairs(tabNames) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(145, 38)
    btn.BackgroundTransparency = 1
    btn.Text = name
    btn.TextColor3 = WHITE
    btn.TextSize = 12
    btn.Parent = tabs

    btn.MouseButton1Click:Connect(function()
        activeTab = name
        buildPage()
    end)
end

local sideNames = {"Visuals", "Aim", "Model", "Settings"}
for _, name in ipairs(sideNames) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 43)
    btn.BackgroundColor3 = PANEL
    btn.Text = "   " .. name
    btn.TextColor3 = WHITE
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = sidebar
    corner(btn, 8)

    btn.MouseButton1Click:Connect(function()
        activeTab = name == "Aim" and "Aimbot" or "Aim Assist"
        buildPage()
    end)
end

-- Drag window
local dragging = false
local dragStart, startPos

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

buildPage()
