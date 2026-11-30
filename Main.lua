-- Oblivion: loader + menu + ESP + aimbot + no recoil. Luau executor script.
-- Not verified in the game.

local function banner(text, color, secs)
    print("[Oblivion] " .. tostring(text))
    pcall(function()
        local parent
        if gethui then
            local ok, h = pcall(gethui)
            if ok and h then parent = h end
        end
        if not parent then
            local ok = pcall(function()
                local t = Instance.new("ScreenGui"); t.Parent = game:GetService("CoreGui"); t:Destroy()
            end)
            parent = ok and game:GetService("CoreGui") or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
        end
        local g = Instance.new("ScreenGui")
        g.Name = "OblivionBanner"
        g.ResetOnSpawn = false
        g.IgnoreGuiInset = true
        g.DisplayOrder = 1000
        g.Parent = parent
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, -20, 0, 0)
        l.AutomaticSize = Enum.AutomaticSize.Y
        l.Position = UDim2.fromOffset(10, 10)
        l.BackgroundColor3 = color
        l.TextColor3 = Color3.new(1, 1, 1)
        l.TextWrapped = true
        l.TextSize = 16
        l.Font = Enum.Font.GothamBold
        l.Text = tostring(text)
        l.Parent = g
        task.delay(secs, function() g:Destroy() end)
    end)
end

banner("Oblivion: loader started", Color3.fromRGB(40, 160, 70), 6)

if not loadstring then
    banner("Oblivion: this executor has no loadstring", Color3.fromRGB(190, 50, 50), 60)
    return
end

local SRC = [==[
local function main()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UIS = game:GetService("UserInputService")
    local CoreGui = game:GetService("CoreGui")
    local Workspace = game:GetService("Workspace")
    local TweenService = game:GetService("TweenService")
    local HttpService = game:GetService("HttpService")

    local lp = Players.LocalPlayer
    local cam = Workspace.CurrentCamera

    local CONFIG = {
        EnemyContainer = nil,            -- UNSET: bots folder from Dex. nil = scan whole Workspace
        MenuKey = Enum.KeyCode.RightShift,
        File = "OblivionConfig.json",
    }

    local S = {
        Platform = nil,                  -- "pc" | "phone", chosen at start
        ESP = true, Boxes = true, HPBar = true, Labels = true, Chams = false,
        ShowBots = true, ShowPlayers = true, EspTeamCheck = false, MaxDist = 500,
        BotColor = Color3.fromRGB(255, 60, 60),
        NoTeamColor = Color3.fromRGB(255, 255, 255),
        Aim = true, ShowFOV = true, AimBots = true, AimPlayers = true,
        AimTeamCheck = true, VisCheck = true, AimPart = "Head",
        FOV = 150, Smooth = 5, AimDist = 400,   -- FOV and Smooth: not calibrated
        NoRecoil = false,
        UIScale = 1,
    }

    local white = Color3.new(1, 1, 1)
    local C = {
        bg = Color3.fromRGB(24, 24, 26), card = Color3.fromRGB(40, 40, 43), line = Color3.fromRGB(60, 60, 64),
        text = Color3.fromRGB(245, 245, 247), sub = Color3.fromRGB(142, 142, 147),
        blue = Color3.fromRGB(10, 132, 255), green = Color3.fromRGB(52, 199, 89), off = Color3.fromRGB(72, 72, 76),
        red = Color3.fromRGB(255, 69, 58), purple = Color3.fromRGB(175, 82, 222), gray = Color3.fromRGB(110, 110, 116),
    }
    local FONT, FONTM, FONTB = Enum.Font.Gotham, Enum.Font.GothamMedium, Enum.Font.GothamBold
    local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right

    local conns, alive = {}, true
    local function bind(sig, fn) local c = sig:Connect(fn); conns[#conns + 1] = c; return c end

    local function mk(class, props)
        local o = Instance.new(class)
        local parent = props.Parent
        props.Parent = nil
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        return o
    end
    local function corner(parent, r) return mk("UICorner", {CornerRadius = UDim.new(0, r), Parent = parent}) end

    -- ============ config save/load ============
    local function saveConfig()
        if not writefile then return false end
        local t = {}
        for k, v in pairs(S) do
            local tv = type(v)
            if k ~= "Platform" and (tv == "boolean" or tv == "number" or tv == "string") then t[k] = v end
        end
        return (pcall(function() writefile(CONFIG.File, HttpService:JSONEncode(t)) end))
    end
    local function loadConfig()
        if not (isfile and readfile) then return end
        pcall(function()
            if not isfile(CONFIG.File) then return end
            local t = HttpService:JSONDecode(readfile(CONFIG.File))
            for k, v in pairs(t) do
                if k ~= "Platform" and S[k] ~= nil and type(S[k]) == type(v) then S[k] = v end
            end
        end)
    end
    loadConfig()

    local function guiParent()
        if gethui then
            local ok, h = pcall(gethui)
            if ok and h then return h end
        end
        local ok = pcall(function()
            local g = Instance.new("ScreenGui"); g.Parent = CoreGui; g:Destroy()
        end)
        return ok and CoreGui or lp:WaitForChild("PlayerGui")
    end

    local root = mk("ScreenGui", {Name = "OblivionUI", ResetOnSpawn = false, IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999, Parent = guiParent()})
    local espLayer = mk("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = root})
    local hlFolder = mk("Folder", {Name = "HL", Parent = root})

    -- ============ input: drag / resize ============
    local function pointer(handle, onStart, onMove, onEnd)
        local active, origin
        bind(handle.InputBegan, function(i)
            if active then return end
            local t = i.UserInputType
            if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
                active, origin = i, i.Position
                onStart()
            end
        end)
        bind(UIS.InputChanged, function(i)
            if active and (i.UserInputType == Enum.UserInputType.MouseMovement or i == active) then
                onMove(i.Position - origin)
            end
        end)
        bind(UIS.InputEnded, function(i)
            if active and (i == active or i.UserInputType == active.UserInputType) then
                active = nil
                onEnd()
            end
        end)
    end

    local function draggable(frame, handle, thr, st)
        st = st or {}
        local startPos
        pointer(handle, function()
            startPos = frame.Position; st.held = true; st.moved = false
        end, function(d)
            if d.Magnitude > thr then st.moved = true end
            if st.moved then
                frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end, function() st.held = false end)
        return st
    end

    -- ============ entities (bots + players) ============
    local entities = {}

    local function removeEntity(model)
        local e = entities[model]
        if not e then return end
        e.box:Destroy(); e.hpbg:Destroy(); e.label:Destroy(); e.hl:Destroy()
        entities[model] = nil
    end

    local function addModel(model)
        if entities[model] or not model:IsA("Model") then return end
        local plr = Players:GetPlayerFromCharacter(model)
        if plr == lp then return end
        local hum = model:FindFirstChildOfClass("Humanoid")
        local hrp = model:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp or hum.Health <= 0 then return end

        local box = mk("Frame", {BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, Parent = espLayer})
        local stroke = mk("UIStroke", {Thickness = 1.5, Parent = box})
        local hpbg = mk("Frame", {BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Visible = false, Parent = espLayer})
        local hpfill = mk("Frame", {AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, Parent = hpbg})
        local label = mk("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromOffset(140, 28), TextSize = 12,
            Font = FONTB, TextStrokeTransparency = 0, Visible = false, Parent = espLayer})
        local hl = mk("Highlight", {Adornee = model, FillTransparency = 0.6, OutlineColor = white,
            DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Enabled = false, Parent = hlFolder})

        entities[model] = {model = model, plr = plr, hum = hum, root = hrp, box = box, stroke = stroke,
            hpbg = hpbg, hpfill = hpfill, label = label, hl = hl,
            name = plr and plr.DisplayName or model.Name}
        hum.Died:Once(function() removeEntity(model) end)
        model.AncestryChanged:Connect(function(_, p) if not p then removeEntity(model) end end)
    end

    local scanRoot = CONFIG.EnemyContainer or Workspace
    for _, d in ipairs(scanRoot:GetDescendants()) do
        if d:IsA("Humanoid") and d.Parent then addModel(d.Parent) end
    end
    bind(scanRoot.DescendantAdded, function(d)
        if d:IsA("Humanoid") then
            task.defer(function() if d.Parent then addModel(d.Parent) end end)
        end
    end)

    local function hookPlayer(plr)
        if plr == lp then return end
        local function onChar(char)
            local hum = char:WaitForChild("Humanoid", 10)
            local hrp = char:WaitForChild("HumanoidRootPart", 10)
            if hum and hrp then addModel(char) end
        end
        if plr.Character then task.spawn(onChar, plr.Character) end
        bind(plr.CharacterAdded, onChar)
    end
    for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
    bind(Players.PlayerAdded, hookPlayer)

    local function isAlly(e)
        return e.plr ~= nil and e.plr.Team ~= nil and e.plr.Team == lp.Team
    end

    local function entityColor(e)
        if e.plr then
            local t = e.plr.Team
            return t and t.TeamColor.Color or S.NoTeamColor
        end
        return S.BotColor
    end

    -- ============ FOV circle ============
    local fovCircle = mk("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1, Parent = espLayer})
    corner(fovCircle, 9999)
    mk("UIStroke", {Color = white, Thickness = 1, Parent = fovCircle})

    -- ============ ESP drawing ============
    bind(RunService.RenderStepped, function()
        cam = Workspace.CurrentCamera
        fovCircle.Size = UDim2.fromOffset(S.FOV * 2, S.FOV * 2)
        fovCircle.Visible = S.Aim and S.ShowFOV

        local myChar = lp.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        for model, e in pairs(entities) do
            local hum, hrp = e.hum, e.root
            if not hrp.Parent or hum.Health <= 0 then
                removeEntity(model)
            else
                local pos = hrp.Position
                local dist = myRoot and (pos - myRoot.Position).Magnitude or math.huge
                local allowed = S.ESP and myRoot ~= nil and dist <= S.MaxDist
                    and ((e.plr and S.ShowPlayers) or (not e.plr and S.ShowBots))
                    and not (S.EspTeamCheck and isAlly(e))
                local top = cam:WorldToViewportPoint(pos + Vector3.new(0, 2.8, 0))
                local bot = cam:WorldToViewportPoint(pos - Vector3.new(0, 3.2, 0))
                local show = allowed and top.Z > 0 and bot.Z > 0
                local col = entityColor(e)

                e.box.Visible = show and S.Boxes
                e.hpbg.Visible = show and S.HPBar
                e.label.Visible = show and S.Labels
                e.hl.Enabled = allowed and S.Chams
                if allowed then e.hl.FillColor = col end

                if show then
                    local h = math.abs(bot.Y - top.Y)
                    local w = h * 0.55
                    e.box.Position = UDim2.fromOffset(top.X - w / 2, top.Y)
                    e.box.Size = UDim2.fromOffset(w, h)
                    e.stroke.Color = col
                    e.hpbg.Position = UDim2.fromOffset(top.X - w / 2 - 6, top.Y)
                    e.hpbg.Size = UDim2.fromOffset(3, h)
                    local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                    e.hpfill.Size = UDim2.fromScale(1, ratio)
                    e.hpfill.BackgroundColor3 = Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(60, 255, 90), ratio)
                    e.label.Position = UDim2.fromOffset(top.X - 70, top.Y - 30)
                    e.label.TextColor3 = col
                    e.label.Text = string.format("%s\n%d HP | %d m", e.name, math.floor(hum.Health), math.floor(dist))
                end
            end
        end
    end)

    -- ============ aimbot ============
    local aimSt = {held = false, moved = false}

    local function aimActive()
        if not S.Aim then return false end
        if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return true end
        return S.Platform == "phone" and aimSt.held and not aimSt.moved
    end

    local function pickTarget()
        local vs = cam.ViewportSize
        local center = Vector2.new(vs.X / 2, vs.Y / 2)
        local myChar = lp.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myRoot then return nil end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {myChar}
        local best, bestD
        for model, e in pairs(entities) do
            local isP = e.plr ~= nil
            if ((isP and S.AimPlayers) or (not isP and S.AimBots))
                and not (S.AimTeamCheck and isAlly(e)) and e.hum.Health > 0 then
                local part = (S.AimPart == "Head" and model:FindFirstChild("Head")) or e.root
                if (part.Position - myRoot.Position).Magnitude <= S.AimDist then
                    local p = cam:WorldToViewportPoint(part.Position)
                    if p.Z > 0 then
                        local d = (Vector2.new(p.X, p.Y) - center).Magnitude
                        if d <= S.FOV and (not bestD or d < bestD) then
                            local ok = true
                            if S.VisCheck then
                                local o = cam.CFrame.Position
                                local r = Workspace:Raycast(o, part.Position - o, params)
                                ok = r == nil or r.Instance:IsDescendantOf(model)
                            end
                            if ok then best, bestD = part, d end
                        end
                    end
                end
            end
        end
        return best
    end

    RunService:BindToRenderStep("OblivionAim", Enum.RenderPriority.Camera.Value + 1, function()
        if not aimActive() then return end
        local part = pickTarget()
        if not part then return end
        local c = cam.CFrame
        cam.CFrame = c:Lerp(CFrame.lookAt(c.Position, part.Position), math.clamp(1 / S.Smooth, 0.02, 1))
    end)

    -- ============ recoil (heuristic: name contains "recoil") ============
    local saved = {}
    local function recoilProcess(inst, found)
        for name, val in pairs(inst:GetAttributes()) do
            if type(val) == "number" and name:lower():find("recoil", 1, true) then
                saved[inst] = saved[inst] or {}
                if saved[inst][name] == nil then saved[inst][name] = val end
                if val ~= 0 then inst:SetAttribute(name, 0) end
                found = found + 1
            end
        end
        if (inst:IsA("NumberValue") or inst:IsA("IntValue")) and inst.Name:lower():find("recoil", 1, true) then
            saved[inst] = saved[inst] or {}
            if saved[inst].__value == nil then saved[inst].__value = inst.Value end
            if inst.Value ~= 0 then inst.Value = 0 end
            found = found + 1
        end
        return found
    end
    local function recoilApply()
        local tool = lp.Character and lp.Character:FindFirstChildOfClass("Tool")
        if not tool then return 0 end
        local found = recoilProcess(tool, 0)
        for _, d in ipairs(tool:GetDescendants()) do found = recoilProcess(d, found) end
        return found
    end
    local function recoilRestore()
        for inst, t in pairs(saved) do
            if inst.Parent then
                for name, orig in pairs(t) do
                    if name == "__value" then inst.Value = orig else inst:SetAttribute(name, orig) end
                end
            end
        end
        saved = {}
    end

    -- ============ window ============
    local win = mk("Frame", {Name = "Window", Size = UDim2.fromOffset(560, 340), Position = UDim2.fromOffset(40, 30),
        BackgroundColor3 = C.bg, BorderSizePixel = 0, Visible = false, Active = true, Parent = root})
    local uiScale = mk("UIScale", {Scale = S.UIScale, Parent = win})
    corner(win, 16)
    mk("UIStroke", {Color = C.line, Thickness = 1, Parent = win})

    local sidebar = mk("Frame", {Size = UDim2.new(0, 150, 1, 0), BackgroundTransparency = 1, Parent = win})
    mk("TextLabel", {Position = UDim2.fromOffset(14, 12), Size = UDim2.fromOffset(130, 26), BackgroundTransparency = 1,
        Text = "Oblivion", TextColor3 = C.text, Font = FONTB, TextSize = 21, TextXAlignment = LEFT, Parent = sidebar})
    mk("TextLabel", {Position = UDim2.fromOffset(14, 38), Size = UDim2.fromOffset(130, 16), BackgroundTransparency = 1,
        Text = "Version 1.0", TextColor3 = C.blue, Font = FONTM, TextSize = 12, TextXAlignment = LEFT, Parent = sidebar})
    local nav = mk("ScrollingFrame", {Position = UDim2.fromOffset(0, 66), Size = UDim2.new(1, 0, 1, -66), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = sidebar})
    mk("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = nav})
    mk("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 20), Parent = nav})

    local header = mk("Frame", {Position = UDim2.fromOffset(150, 0), Size = UDim2.new(1, -150, 0, 56), BackgroundTransparency = 1, Parent = win})
    local saveBtn = mk("TextButton", {Position = UDim2.fromOffset(12, 13), Size = UDim2.fromOffset(64, 30), BackgroundColor3 = C.card,
        Text = "Save", TextColor3 = C.text, Font = FONTM, TextSize = 14, AutoButtonColor = false, Parent = header})
    corner(saveBtn, 15)
    local pageTitle = mk("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(200, 24),
        BackgroundTransparency = 1, Text = "", TextColor3 = C.text, Font = FONTB, TextSize = 17, Parent = header})
    local hideBtn = mk("TextButton", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(60, 30),
        BackgroundTransparency = 1, Text = "Hide", TextColor3 = C.blue, Font = FONTM, TextSize = 15, Parent = header})

    local pages = mk("Frame", {Position = UDim2.fromOffset(150, 56), Size = UDim2.new(1, -150, 1, -56), BackgroundTransparency = 1,
        ClipsDescendants = true, Parent = win})

    local grip = mk("TextLabel", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(26, 26),
        BackgroundTransparency = 1, Text = "//", TextColor3 = C.gray, TextSize = 15, Font = FONTB, ZIndex = 10, Active = true, Parent = win})

    draggable(win, header, 0)
    draggable(win, sidebar, 0)
    do
        local startSize
        pointer(grip, function() startSize = Vector2.new(win.Size.X.Offset, win.Size.Y.Offset) end,
            function(d)
                local k = uiScale.Scale
   
