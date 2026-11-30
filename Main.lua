
-- OBLIVION.PROMPTS V2
-- Mobile GUI | Delta-compatible UI demo
-- UI only: no gameplay cheats

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "OblivionPrompts"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local pink = Color3.fromRGB(255, 65, 190)
local dark = Color3.fromRGB(18, 15, 25)
local panel = Color3.fromRGB(29, 23, 38)
local white = Color3.fromRGB(245, 240, 250)

local window = Instance.new("Frame")
window.Size = UDim2.fromOffset(340, 390)
window.Position = UDim2.new(0.5, -170, 0.5, -195)
window.BackgroundColor3 = dark
window.BorderSizePixel = 0
window.Parent = gui

Instance.new("UICorner", window).CornerRadius =
    UDim.new(0, 14)

local outline = Instance.new("UIStroke", window)
outline.Color = pink
outline.Thickness = 1.5

local header = Instance.new("TextButton")
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundColor3 = panel
header.Text = "OBLIVION.PROMPTS  V2"
header.TextColor3 = pink
header.TextSize = 17
header.Font = Enum.Font.GothamBold
header.Parent = window

Instance.new("UICorner", header).CornerRadius =
    UDim.new(0, 12)

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(35, 35)
close.Position = UDim2.new(1, -40, 0, 6)
close.BackgroundColor3 = Color3.fromRGB(70, 25, 55)
close.Text = "×"
close.TextColor3 = white
close.TextSize = 24
close.Parent = header

local sidebar = Instance.new("Frame")
sidebar.Position = UDim2.fromOffset(10, 60)
sidebar.Size = UDim2.fromOffset(105, 318)
sidebar.BackgroundColor3 = panel
sidebar.Parent = window
Instance.new("UICorner", sidebar).CornerRadius =
    UDim.new(0, 10)

local content = Instance.new("ScrollingFrame")
content.Position = UDim2.fromOffset(125, 60)
content.Size = UDim2.fromOffset(205, 318)
content.BackgroundColor3 = panel
content.BorderSizePixel = 0
content.ScrollBarThickness = 3
content.ScrollBarImageColor3 = pink
content.CanvasSize = UDim2.fromOffset(0, 0)
content.Parent = window
Instance.new("UICorner", content).CornerRadius =
    UDim.new(0, 10)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.Parent = content

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 9)
padding.PaddingLeft = UDim.new(0, 8)
padding.PaddingRight = UDim.new(0, 8)
padding.Parent = content

local function clearContent()
    for _, v in ipairs(content:GetChildren()) do
        if v:IsA("GuiObject") and v ~= layout
            and v ~= padding then
            v:Destroy()
        end
    end
end

local function addTitle(text)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 28)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = pink
    label.TextSize = 15
    label.Font = Enum.Font.GothamBold
    label.Parent = content
end

local function addToggle(name)
    local state = false

    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 38)
    button.BackgroundColor3 = dark
    button.Text = name .. "     OFF"
    button.TextColor3 = white
    button.TextSize = 12
    button.Font = Enum.Font.Gotham
    button.Parent = content
    Instance.new("UICorner", button).CornerRadius =
        UDim.new(0, 8)

    button.MouseButton1Click:Connect(function()
        state = not state
        button.Text = name .. (state and "     ON" or "     OFF")
        button.TextColor3 = state and pink or white
        TweenService:Create(button,
            TweenInfo.new(0.15), {
                BackgroundColor3 = state
                    and Color3.fromRGB(65, 25, 55)
                    or dark
            }):Play()
    end)
end

local function addSlider(name, min, max)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 55)
    holder.BackgroundColor3 = dark
    holder.Parent = content
    Instance.new("UICorner", holder).CornerRadius =
        UDim.new(0, 8)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -10, 0, 25)
    label.Position = UDim2.fromOffset(5, 0)
    label.BackgroundTransparency = 1
    label.Text = name .. ": " .. min
    label.TextColor3 = white
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.Parent = holder

    local slider = Instance.new("TextButton")
    slider.Size = UDim2.new(1, -20, 0, 8)
    slider.Position = UDim2.fromOffset(10, 35)
    slider.BackgroundColor3 = pink
    slider.Text = ""
    slider.Parent = holder
    Instance.new("UICorner", slider).CornerRadius =
        UDim.new(1, 0)

    local value = min
    slider.MouseButton1Click:Connect(function()
        value = value + 10
        if value > max then value = min end
        label.Text = name .. ": " .. value
    end)
end

local pages = {
    Main = function()
        addTitle("WELCOME")
        addToggle("Menu Effects")
        addToggle("Show Status")
    end,

    Aimbot = function()
        addTitle("AIM SETTINGS")
        addToggle("Aimbot UI")
        addToggle("FOV Circle")
        addSlider("FOV", 50, 300)
        addSlider("Smooth", 1, 20)
    end,

    Visuals = function()
        addTitle("VISUAL SETTINGS")
        addToggle("Box ESP UI")
        addToggle("Name ESP UI")
        addToggle("Distance UI")
        addToggle("Health UI")
        addToggle("Skeleton UI")
    end,

    Misc = function()
        addTitle("MISC SETTINGS")
        addToggle("No Recoil UI")
        addToggle("Extra Options")
    end,

    Settings = function()
        addTitle("MENU SETTINGS")
        addToggle("Animations")
        addToggle("Compact Mode")
    end
}

local function openPage(name)
    clearContent()
    pages[name]()
    task.defer(function()
        content.CanvasSize = UDim2.fromOffset(
            0, layout.AbsoluteContentSize.Y + 20)
    end)
end

local names = {"Main", "Aimbot", "Visuals", "Misc", "Settings"}

for i, name in ipairs(names) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -10, 0, 42)
    button.Position = UDim2.fromOffset(5, 8 + (i-1)*48)
    button.BackgroundColor3 = dark
    button.Text = name
    button.TextColor3 = white
    button.TextSize = 12
    button.Font = Enum.Font.GothamBold
    button.Parent = sidebar

    Instance.new("UICorner", button).CornerRadius =
        UDim.new(0, 8)

    button.MouseButton1Click:Connect(function()
        openPage(name)
    end)
end

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

-- Minimize
local minimized = false
local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(32, 30)
minimize.Position = UDim2.new(1, -78, 0, 8)
minimize.BackgroundColor3 = dark
minimize.Text = "—"
minimize.TextColor3 = pink
minimize.Parent = header

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    sidebar.Visible = not minimized
    content.Visible = not minimized
    window.Size = minimized
        and UDim2.fromOffset(340, 48)
        or UDim2.fromOffset(340, 390)
end)

-- Drag window
local dragging = false
local dragStart, startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = window.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
    ) then
        local delta = input.Position - dragStart
        window.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

openPage("Main")
