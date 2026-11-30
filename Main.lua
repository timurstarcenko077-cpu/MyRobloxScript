-- ESP: боты + игроки, Highlight + имя/HP/дистанция
-- Исполнять в экзекьюторе. Не проверено в самой игре.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local CONFIG = {
    EnemyContainer = nil,      -- UNSET: путь к папке ботов из Dex, например workspace.Enemies. nil = весь Workspace
    MaxDistance = 500,         -- студы
    FillColor = Color3.fromRGB(255, 60, 60),          -- цвет ботов
    PlayerFillColor = Color3.fromRGB(60, 160, 255),   -- цвет игроков
    OutlineColor = Color3.fromRGB(255, 255, 255),
    FillTransparency = 0.6,
    ShowLabel = true,
    IncludePlayers = true,
    TeamCheck = false,         -- true = не подсвечивать игроков своей команды
}

local localPlayer = Players.LocalPlayer
local tracked = {} -- [Model] = {highlight, gui, hum, root, label, name}

local function parentGui()
    local ok = pcall(function() return CoreGui.Name end)
    return ok and CoreGui or localPlayer:WaitForChild("PlayerGui")
end
local holder = Instance.new("Folder")
holder.Name = "ESPHolder"
holder.Parent = parentGui()

local function isEnemy(model)
    if not model:IsA("Model") then return false end
    local plr = Players:GetPlayerFromCharacter(model)
    if plr then
        if plr == localPlayer or not CONFIG.IncludePlayers then return false end
        if CONFIG.TeamCheck and plr.Team == localPlayer.Team then return false end
    end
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
    local plr = Players:GetPlayerFromCharacter(model)
    local displayName = plr and plr.DisplayName or model.Name

    local hl = Instance.new("Highlight")
    hl.Adornee = model
    hl.FillColor = plr and CONFIG.PlayerFillColor or CONFIG.FillColor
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

    tracked[model] = {
        highlight = hl, gui = gui, hum = hum,
        root = root, label = label, name = displayName,
    }

    hum.Died:Once(function() untrack(model) end)
    model.AncestryChanged:Connect(function(_, parent)
        if not parent then untrack(model) end
    end)
end

-- Скан ботов (и игроков, если они попали в область скана)
local scanRoot = CONFIG.EnemyContainer or workspace
for _, d in ipairs(scanRoot:GetDescendants()) do
    if d:IsA("Humanoid") and d.Parent then track(d.Parent) end
end
scanRoot.DescendantAdded:Connect(function(d)
    if d:IsA("Humanoid") then
        task.defer(function()
            if d.Parent then track(d.Parent) end
        end)
    end
end)

-- Отдельный хук на игроков: работает даже если задан EnemyContainer и после респавна
local function hookPlayer(plr)
    if plr == localPlayer then return end
    local function onChar(char)
        local hum = char:WaitForChild("Humanoid", 10)
        local hrp = char:WaitForChild("HumanoidRootPart", 10)
        if hum and hrp then track(char) end
    end
    if plr.Character then task.spawn(onChar, plr.Character) end
    plr.CharacterAdded:Connect(onChar)
end
for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
Players.PlayerAdded:Connect(hookPlayer)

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
                t.label.Text = string.format("%s\n%d HP | %d m", t.name,
                    math.floor(t.hum.Health), math.floor(dist))
            end
        end
    end
end)
