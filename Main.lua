-- OBLIVION.PROMTS | Main.lua

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local GUI = Instance.new("ScreenGui")
GUI.Name = "OBLIVION_PROMTS"
GUI.ResetOnSpawn = false
GUI.Parent = Player:WaitForChild("PlayerGui")

local Main = Instance.new("Frame", GUI)
Main.Size = UDim2.fromOffset(340, 390)
Main.Position = UDim2.new(0.5, -170, 0.5, -195)
Main.BackgroundColor3 = Color3.fromRGB(9, 9, 12)
Main.BorderSizePixel = 0

local Stroke = Instance.new("UIStroke", Main)
Stroke.Color = Color3.fromRGB(255, 25, 45)
Stroke.Thickness = 2

local Corner = Instance.new("UICorner", Main)
Corner.CornerRadius = UDim.new(0, 12)

local Header = Instance.new("TextLabel", Main)
Header.Size = UDim2.new(1, 0, 0, 50)
Header.BackgroundColor3 = Color3.fromRGB(35, 8, 13)
Header.Text = "OBLIVION.PROMTS"
Header.TextColor3 = Color3.fromRGB(255, 40, 55)
Header.Font = Enum.Font.GothamBold
Header.TextSize = 19

local Tabs = {"AIM", "ESP", "BOX", "HP", "COMMANDS", "SETTINGS"}

local Content = Instance.new("Frame", Main)
Content.Position = UDim2.fromOffset(110, 65)
Content.Size = UDim2.new(1, -120, 1, -75)
Content.BackgroundColor3 = Color3.fromRGB(17, 17, 20)

local function clear()
    Content:ClearAllChildren()
end

local function showTab(tab)
    clear()

    local title = Instance.new("TextLabel", Content)
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundTransparency = 1
    title.Text = tab
    title.TextColor3 = Color3.fromRGB(255, 40, 55)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 20

    local options = {
        AIM = {"Aim Interface", "Aim Radius"},
        ESP = {"Player Markers", "Player Names"},
        BOX = {"Player Boxes", "Box Outlines"},
        HP = {"Health Bars", "Health Numbers"},
        COMMANDS = {"/help", "/menu", "/status"},
        SETTINGS = {"Animations", "Compact Mode"}
    }

    for i, name in ipairs(options[tab] or {}) do
        local enabled = false

        local button = Instance.new("TextButton", Content)
        button.Size = UDim2.new(1, -12, 0, 40)
        button.Position = UDim2.fromOffset(6, 45 + (i - 1) * 48)
        button.BackgroundColor3 = Color3.fromRGB(40, 15, 20)
        button.TextColor3 = Color3.new(1, 1, 1)
        button.Font = Enum.Font.GothamBold
        button.TextSize = 12
        button.Text = name .. " [OFF]"

        Instance.new("UICorner", button).CornerRadius =
            UDim.new(0, 7)

        button.Activated:Connect(function()
            enabled = not enabled
            button.Text = name ..
                (enabled and " [ON]" or " [OFF]")
            button.BackgroundColor3 = enabled
                and Color3.fromRGB(130, 20, 35)
                or Color3.fromRGB(40, 15, 20)
        end)
    end
end

for i, tab in ipairs(Tabs) do
    local button = Instance.new("TextButton", Main)
    button.Size = UDim2.fromOffset(95, 42)
    button.Position = UDim2.fromOffset(8, 60 + (i - 1) * 48)
    button.BackgroundColor3 = Color3.fromRGB(35, 15, 20)
    button.Text = tab
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 11

    button.Activated:Connect(function()
        showTab(tab)
    end)

    Instance.new("UICorner", button).CornerRadius =
        UDim.new(0, 7)
end

showTab("AIM")

print("OBLIVION.PROMTS LOADED")
