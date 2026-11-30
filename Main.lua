-- Меню + ESP (боксы, HP, команды) + аимбот + отдача. Luau, экзекьютор (Delta).
-- Не проверено в самой игре.

local function main()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UIS = game:GetService("UserInputService")
    local CoreGui = game:GetService("CoreGui")
    local Workspace = game:GetService("Workspace")

    local lp = Players.LocalPlayer
    local cam = Workspace.CurrentCamera

    local CONFIG = {
        EnemyContainer = nil,            -- UNSET: папка ботов из Dex. nil = скан всего Workspace
        MenuKey = Enum.KeyCode.RightShift,
    }

    local S = {
        Platform = nil,                  -- "pc" | "phone", выбирается при запуске
        ESP = true, Boxes = true, HPBar = true, Labels = true, Chams = false,
        ShowBots = true, ShowPlayers = true, EspTeamCheck = false, MaxDist = 500,
        BotColor = Color3.fromRGB(255, 60, 60),
        NoTeamColor = Color3.fromRGB(255, 255, 255),
        Aim = true, ShowFOV = true, AimBots = true, AimPlayers = true,
        AimTeamCheck = true, VisCheck = true, AimPart = "Head",
        FOV = 150, Smooth = 5, AimDist = 400,   -- Smooth и FOV: не калибровано
        NoRecoil = false,
        UIScale = 1,
    }

    local white = Color3.new(1, 1, 1)
    local BG, PANEL, ACC, OFF = Color3.fromRGB(24, 24, 30), Color3.fromRGB(38, 38, 48), Color3.fromRGB(70, 120, 255), Color3.fromRGB(52, 52, 64)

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

    -- ============ ввод: перетаскивание / ресайз ============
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

    -- ============ сущности (боты + игроки) ============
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
            Font = Enum.Font.GothamBold, TextStrokeTransparency = 0, Visible = false, Parent = espLayer})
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

    -- ============ FOV-круг ============
    local fovCircle = mk("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1, Parent = espLayer})
    mk("UICorner", {CornerRadius = UDim.new(1, 0), Parent = fovCircle})
    mk("UIStroke", {Color = white, Thickness = 1, Parent = fovCircle})

    -- ============ отрисовка ESP ============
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

    -- ============ аимбот ============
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

    -- ============ отдача (эвристика по слову "recoil") ============
    local saved = {}
    local function recoilProcess(inst, found)
        for name, val in pairs(inst:GetAttributes()) do
            if type(val) == "number" and name:lower():find("recoil", 1, true) then
                saved[inst] = saved[inst] or {}
                if saved[inst][name] == nil then saved[inst][name] = val end
                if val ~= 0 then inst:SetAttribute(name, 0) end
                found += 1
            end
        end
        if (inst:IsA("NumberValue") or inst:IsA("IntValue")) and inst.Name:lower():find("recoil", 1, true) then
            saved[inst] = saved[inst] or {}
            if saved[inst].__value == nil then saved[inst].__value = inst.Value end
            if inst.Value ~= 0 then inst.Value = 0 end
            found += 1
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

    -- ============ меню ============
    local win = mk("Frame", {Name = "Window", Size = UDim2.fromOffset(320, 400), Position = UDim2.fromOffset(40, 50),
        BackgroundColor3 = BG, BorderSizePixel = 0, Visible = false, Parent = root})
    local uiScale = mk("UIScale", {Parent = win})
    mk("UICorner", {CornerRadius = UDim.new(0, 8), Parent = win})

    local title = mk("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = PANEL, BorderSizePixel = 0, Parent = win})
    mk("UICorner", {CornerRadius = UDim.new(0, 8), Parent = title})
    mk("TextLabel", {Size = UDim2.new(1, -40, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
        Text = "Oblivion  |  тащи за заголовок", TextColor3 = white, Font = Enum.Font.GothamBold, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = title})
    local closeBtn = mk("TextButton", {Size = UDim2.fromOffset(32, 32), Position = UDim2.new(1, -32, 0, 0),
        BackgroundTransparency = 1, Text = "-", TextColor3 = white, Font = Enum.Font.GothamBold, TextSize = 22, Parent = title})

    local content = mk("ScrollingFrame", {Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = win})
    mk("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = content})
    mk("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 30), Parent = content})

    local grip = mk("TextLabel", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(28, 28),
        BackgroundTransparency = 1, Text = "//", TextColor3 = ACC, TextSize = 18, Font = Enum.Font.GothamBold,
        ZIndex = 10, Active = true, Parent = win})

    draggable(win, title, 0)

    do -- ресайз
        local startSize
        pointer(grip, function() startSize = Vector2.new(win.Size.X.Offset, win.Size.Y.Offset) end,
            function(d)
                local k = uiScale.Scale
                win.Size = UDim2.fromOffset(math.clamp(startSize.X + d.X / k, 240, 760), math.clamp(startSize.Y + d.Y / k, 220, 760))
            end, function() end)
    end

    local order = 0
    local function R(class, props)
        order += 1
        props.LayoutOrder = order
        props.Parent = content
        return mk(class, props)
    end
    local refreshers = {}

    local function addSection(text)
        R("TextLabel", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Text = text, TextColor3 = ACC,
            Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left})
    end

    local function addToggle(text, key)
        local b = R("TextButton", {Size = UDim2.new(1, 0, 0, 32), TextColor3 = white, Font = Enum.Font.GothamMedium,
            TextSize = 14, AutoButtonColor = false})
        mk("UICorner", {CornerRadius = UDim.new(0, 6), Parent = b})
        local function r() b.Text = text .. ": " .. (S[key] and "ВКЛ" or "ВЫКЛ"); b.BackgroundColor3 = S[key] and ACC or OFF end
        bind(b.Activated, function() S[key] = not S[key]; r() end)
        refreshers[#refreshers + 1] = r
        r()
    end

    local function addCycle(text, key, options)
        local b = R("TextButton", {Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = OFF, TextColor3 = white,
            Font = Enum.Font.GothamMedium, TextSize = 14, AutoButtonColor = false})
        mk("UICorner", {CornerRadius = UDim.new(0, 6), Parent = b})
        local function r() b.Text = text .. ": " .. S[key] end
        bind(b.Activated, function()
            local idx = table.find(options, S[key]) or 0
            S[key] = options[idx % #options + 1]; r()
        end)
        refreshers[#refreshers + 1] = r
        r()
    end

    local function addSlider(text, key, min, max, step, onChange)
        local row = R("Frame", {Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, Active = true})
        local lbl = mk("TextLabel", {Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, TextColor3 = white,
            Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = row})
        local track = mk("Frame", {Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 8),
            BackgroundColor3 = OFF, BorderSizePixel = 0, Parent = row})
        mk("UICorner", {CornerRadius = UDim.new(1, 0), Parent = track})
        local fill = mk("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = ACC, BorderSizePixel = 0, Parent = track})
        mk("UICorner", {CornerRadius = UDim.new(1, 0), Parent = fill})
        local function r()
            fill.Size = UDim2.fromScale(math.clamp((S[key] - min) / (max - min), 0, 1), 1)
            lbl.Text = text .. ": " .. tostring(S[key])
        end
        local function setX(x)
            local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            local v = math.floor((min + a * (max - min)) / step + 0.5) * step
            S[key] = tonumber(string.format("%.2f", math.clamp(v, min, max)))
            if onChange then onChange(S[key]) end
            r()
        end
        pointer(row, function() content.ScrollingEnabled = false end, function() end, function() content.ScrollingEnabled = true end)
        bind(row.InputBegan, function(i)
            local t = i.UserInputType
            if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then setX(i.Position.X) end
        end)
        bind(UIS.InputChanged, function(i)
            if not content.ScrollingEnabled and (i.UserInputType == Enum.UserInputType.MouseMovement
                or i.UserInputType == Enum.UserInputType.Touch) then setX(i.Position.X) end
        end)
        refreshers[#refreshers + 1] = r
        r()
    end

    addSection("ESP")
    addToggle("ESP", "ESP")
    addToggle("Боксы", "Boxes")
    addToggle("Полоска HP", "HPBar")
    addToggle("Имя / HP / дистанция", "Labels")
    addToggle("Подсветка 
