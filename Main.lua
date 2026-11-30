
-- OBLIVION.PROMTS | Premium UI
-- LocalScript for your own Roblox game

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "OblivionPromts"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local purple = Color3.fromRGB(157, 91, 255)
local bg = Color3.fromRGB(15, 15, 23)
local panel = Color3.fromRGB(24, 23, 35)
local white = Color3.fromRGB(240, 238, 255)
local muted = Color3.fromRGB(145, 140, 165)

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local main = create("Frame", {
    Size = UDim2.fromOffset(620, 420),
    Position = UDim2.new(0.5, -310, 0.5, -210),
    BackgroundColor3 = bg,
    BorderSizePixel = 0
}, gui)

create("UICorner", {CornerRadius = UDim.new(0, 14)}, main)
create("UIStroke", {Color = purple, Transparency = 0.35, Thickness = 1.4}, main)

local top = create("Frame", {
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = panel,
    BorderSizePixel = 0
}, main)
create("UICorner", {CornerRadius = UDim.new(0, 14)}, top)

create("TextLabel", {
    Position = UDim2.fromOffset(18, 8),
    Size = UDim2.fromOffset(250, 25),
    BackgroundTransparency = 1,
    Text = "OBLIVION.PROMTS",
    TextColor3 = white,
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    TextXAlignment = Enum.TextXAlignment.Left
}, top)

create("TextLabel", {
    Position = UDim2.fromOffset(19, 32),
    Size = UDim2.fromOffset(250, 16),
    BackgroundTransparency = 1,
    Text = "PREMIUM CONTROL CENTER",
    TextColor3 = purple,
    Font = Enum.Font.GothamMedium,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left
}, top)

local close = create("TextButton", {
    Size = UDim2.fromOffset(34, 30),
    Position = UDim2.new(1, -45, 0, 14),
    BackgroundColor3 = Color3.fromRGB(65, 35, 75),
    Text = "×",
    TextColor3 = white,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    BorderSizePixel = 0
}, top)
create("UICorner", {CornerRadius = UDim.new(0, 8)}, close)

local sidebar = create("Frame", {
    Position = UDim2.fromOffset(12, 72),
    Size = UDim2.new(0, 145, 1, -84),
    BackgroundColor3 = panel,
    BorderSizePixel = 0
}, main)
create("UICorner", {CornerRadius = UDim.new(0, 10)}, sidebar)

local content = create("Frame", {
    Position = UDim2.fromOffset(170, 72),
    Size = UDim2.new(1, -182, 1, -84),
    BackgroundTransparency = 1
}, main)

local search = create("TextBox", {
    Size = UDim2.new(1, -4, 0, 34),
    BackgroundColor3 = panel,
    PlaceholderText = "  Search settings...",
    Text = "",
    TextColor3 = white,
    PlaceholderColor3 = muted,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    BorderSizePixel = 0
}, content)
create("UICorner", {CornerRadius = UDim.new(0, 8)}, search)

local pages = {}
local currentPage

local function switchPage(name)
    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end
    currentPage = name
end

local function makePage(name)
    local page = create("ScrollingFrame", {
        Position = UDim2.fromOffset(0, 44),
        Size = UDim2.new(1, 0, 1, -44),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = purple,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false
    }, content)

    local layout = create("UIListLayout", {
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 10)
    end)

    pages[name] = page
    return page
end

local function addToggle(page, title, description, default)
    local row = create("Frame", {
        Size = UDim2.new(1, -5, 0, 62),
        BackgroundColor3 = panel,
        BorderSizePixel = 0
    }, page)
    create("UICorner", {CornerRadius = UDim.new(0, 9)}, row)

    create("TextLabel", {
        Position = UDim2.fromOffset(13, 9),
        Size = UDim2.new(1, -100, 0, 20),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = white,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)

    create("TextLabel", {
        Position = UDim2.fromOffset(13, 32),
        Size = UDim2.new(1, -100, 0, 17),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = muted,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)

    local enabled = default or false
    local button = create("TextButton", {
        Size = UDim2.fromOffset(43, 23),
        Position = UDim2.new(1, -57, 0.5, -11),
        BackgroundColor3 = enabled and purple or Color3.fromRGB(65, 62, 78),
        Text = "",
        BorderSizePixel = 0
    }, row)
    create("UICorner", {CornerRadius = UDim.new(1, 0)}, button)

    local dot = create("Frame", {
        Size = UDim2.fromOffset(17, 17),
        Position = enabled and UDim2.new(1, -20, 0, 3) or UDim2.fromOffset(3, 3),
        BackgroundColor3 = white,
        BorderSizePixel = 0
    }, button)
    create("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)

    button.MouseButton1Click:Connect(function()
        enabled = not enabled
        TweenService:Create(button, TweenInfo.new(0.18), {
            BackgroundColor3 = enabled and purple or Color3.fromRGB(65, 62, 78)
        }):Play()
        TweenService:Create(dot, TweenInfo.new(0.18), {
            Position = enabled and UDim2.new(1, -20, 0, 3)
                or UDim2.fromOffset(3, 3)
        }):Play()
    end)

    row:SetAttribute("SearchName", string.lower(title))
end

local function addHeader(page, title)
    create("TextLabel", {
        Size = UDim2.new(1, -5, 0, 30),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = purple,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left
    }, page)
end

local visuals = makePage("Visuals")
addHeader(visuals, "VISUAL SETTINGS")
addToggle(visuals, "Player labels", "Display labels in your own game", false)
addToggle(visuals, "Health display", "Show character health information", true)
addToggle(visuals, "Distance display", "Show distance information", false)
addToggle(visuals, "Interface effects", "Enable visual interface effects", true)

local aim = makePage("Aim")
addHeader(aim, "AIM SETTINGS")
addToggle(aim, "Crosshair", "Show your custom game crosshair", true)
addToggle(aim, "Aim sensitivity", "Enable custom sensitivity settings", false)
addToggle(aim, "Camera smoothing", "Smooth camera movement in your game", true)

local model = makePage("Model")
addHeader(model, "MODEL SETTINGS")
addToggle(model, "Character display", "Show character information", true)
addToggle(model, "Name display", "Display character names", true)

local settings = makePage("Settings")
addHeader(settings, "INTERFACE SETTINGS")
addToggle(settings, "Animations", "Enable menu animations", true)
addToggle(settings, "Mobile layout", "Use a compact mobile layout", false)

local tabs = {"Visuals", "Aim", "Model", "Settings"}

for i, name in ipairs(tabs) do
    local tab = create("TextButton", {
        Size = UDim2.new(1, -14, 0, 38),
        Position = UDim2.fromOffset(7, 12 + (i - 1) * 46),
        BackgroundColor3 = name == "Visuals" and purple or panel,
        Text = name,
        TextColor3 = white,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        BorderSizePixel = 0
    }, sidebar)
    create("UICorner", {CornerRadius = UDim.new(0, 8)}, tab)

    tab.MouseButton1Click:Connect(function()
        switchPage(name)
        for _, child in ipairs(sidebar:GetChildren()) do
            if child:IsA("TextButton") then
                TweenService:Create(child, TweenInfo.new(0.15), {
                    BackgroundColor3 = child == tab and purple or panel
                }):Play()
            end
        end
    end)
end

switchPage("Visuals")

search:GetPropertyChangedSignal("Text"):Connect(function()
    local query = string.lower(search.Text)
    for _, page in pairs(pages) do
        for _, item in ipairs(page:GetChildren()) do
            if item:IsA("Frame") and item:GetAttribute("SearchName") then
                item.Visible = string.find(item:GetAttribute("SearchName"), query, 1, true) ~= nil
            end
        end
    end
end)

-- Drag window
local dragging, dragStart, startPos
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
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

-- Minimize / restore
local minimized = false
local mini = create("TextButton", {
    Size = UDim2.fromOffset(54, 54),
    Position = UDim2.new(0, 18, 0.5, -27),
    BackgroundColor3 = purple,
    Text = "O",
    TextColor3 = white,
    Font = Enum.Font.GothamBold,
    TextSize = 23,
    Visible = false,
    BorderSizePixel = 0
}, gui)
create("UICorner", {CornerRadius = UDim.new(1, 0)}, mini)

close.MouseButton1Click:Connect(function()
    minimized = true
    main.Visible = false
    mini.Visible = true
end)

mini.MouseButton1Click:Connect(function()
    minimized = false
    mini.Visible = false
    main.Visible = true
end)

-- Entrance animation
main.Size = UDim2.fromOffset(0, 0)
TweenService:Create(main, TweenInfo.new(0.35, Enum.EasingStyle.Back), {
    Size = UDim2.fromOffset(620, 420)
}):Play()
