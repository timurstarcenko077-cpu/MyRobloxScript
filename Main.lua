-- ESP: Highlight + имя/HP/дистанция
-- Исполнять в экзекьюторе. Не проверено в самой игре.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local CONFIG = {
    EnemyContainer = nil,      -- UNSET: путь к папке врагов из Dex, например workspace.Enemies. nil = весь Workspace
    MaxDistance = 500,         -- студы
    FillColor = Color3.fromRGB(255, 60, 60),
    OutlineColor = Color3.fromRGB(255, 255, 255),
    FillTransparency = 0.6,
    ShowLabel = true,
}

local localPlayer = Players.LocalPlayer
local tracked = {} -- [Model] = {highlight, gui, hum}

local function parentGui()
    local ok = pcall(function() return CoreGui.Name end)
    return ok and CoreGui or localPlayer:WaitForChild("PlayerGui")
end
local holder = Instance.new("Folder")
holder.Name = "ESPHolder"
holder.Parent = parentGui()

local function isEnemy(model)
    if not model:IsA("Model") then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    return model:FindFirstChild("HumanoidRootPart") ~= nil
end

local function untrack(model)
    local t = tracked[model]
    if not t then return end
    t.highlight:Destroy()
    t.gui:Destroy()
    tracked[model] = nil
end

local function track(model)
    if tracked[model] or not isEnemy(model) then return end
    local hum = model:FindFirstChildOfClass("Humanoid")
    local root = model:FindFirstChild("HumanoidRootPart")

    local hl = Instance.new("Highlight")
    hl.Adornee = model
    hl.FillColor = CONFIG.FillColor
    hl.OutlineColor = CONFIG.OutlineColor
    hl.FillTransparency = CONFIG.FillTransparency
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = holder

    local gui = Instance.new("BillboardGui")
    gui.Adornee = root
    gui.Size = UDim2.fromOffset(160, 36)
    gui.StudsOffset = Vector3.new(0, 3.5, 0)
    gui.AlwaysOnTop = true
    gui.Enabled = CONFIG.ShowLabel
    gui.Parent = holder

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextStrokeTransparency = 0
    label.TextSize = 13
    label.Font = Enum.Font.GothamBold
    label.Parent = gui

    tracked[model] = {highlight = hl, gui = gui, hum = hum, root = root, label = label}

    hum.Died:Once(function() untrack(model) end)
    model.AncestryChanged:Connect(function(_, parent)
        if not parent then untrack(model) end
    end)
end

local root = CONFIG.EnemyContainer or workspace
for _, d in ipairs(root:GetDescendants()) do
    if d:IsA("Humanoid") and d.Parent then track(d.Parent) end
end
root.DescendantAdded:Connect(function(d)
    if d:IsA("Humanoid") then
        task.defer(function()
            if d.Parent then track(d.Parent) end
        end)
    end
end)

RunService.RenderStepped:Connect(function()
    local char = localPlayer.Character
    local myRoot = char and char:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    for model, t in pairs(tracked) do
        if not t.root.Parent then
            untrack(model)
        else
            local dist = (t.root.Position - myRoot.Position).Magnitude
            local visible = dist <= CONFIG.MaxDistance
            t.highlight.Enabled = visible
            t.gui.Enabled = visible and CONFIG.ShowLabel
            if visible then
                t.label.Text = string.format("%s\n%d HP | %d m", model.Name,
                    math.floor(t.hum.Health), math.floor(dist))
            end
        end
    end
end)
