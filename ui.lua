local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LP = Players.LocalPlayer

local UI = {}

local HU_TAO_ID = "6942501530" -- Ху Тао (Genshin Impact)

local function getHuTaoImage()
    local ok, asset = pcall(function()
        return getcustomasset("rivals/hutao.jpg")
    end)
    if ok and asset and asset ~= "" then
        return asset
    end
    return "rbxassetid://" .. HU_TAO_ID
end

function UI.create(Config)
    local parentGui = LP:WaitForChild("PlayerGui")
    local old = parentGui:FindFirstChild("AnimeRivalsHub")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "AnimeRivalsHub"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = parentGui

    -- Плавающая кнопка открытия ✦
    local floatBtn = Instance.new("TextButton")
    floatBtn.Size = UDim2.new(0, 44, 0, 44)
    floatBtn.Position = UDim2.new(0, 12, 0.5, -22)
    floatBtn.BackgroundColor3 = Config.Theme.Dark
    floatBtn.BackgroundTransparency = 0.15
    floatBtn.Text = "✦"
    floatBtn.Font = Enum.Font.GothamBold
    floatBtn.TextSize = 22
    floatBtn.TextColor3 = Config.Theme.Pink
    floatBtn.Parent = gui

    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = floatBtn
    local fs = Instance.new("UIStroke"); fs.Color = Config.Theme.Pink; fs.Thickness = 1.5; fs.Parent = floatBtn

    -- Главная панель
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 286, 0, 430)
    main.Position = UDim2.new(0.5, -143, 0.5, -215)
    main.BackgroundColor3 = Config.Theme.Dark
    main.BackgroundTransparency = 0.08
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    main.Active = true
    main.Parent = gui

    local mc = Instance.new("UICorner"); mc.CornerRadius = UDim.new(0, 16); mc.Parent = main

    -- Фон: Ху Тао
    local bg = Instance.new("ImageLabel")
    bg.Name = "HuTaoBg"
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundTransparency = 1
    bg.Image = getHuTaoImage()
    bg.ScaleType = Enum.ScaleType.Crop
    bg.ImageTransparency = 0.18
    bg.ZIndex = 1
    bg.Parent = main
    local bgc = Instance.new("UICorner"); bgc.CornerRadius = UDim.new(0, 16); bgc.Parent = bg

    -- Затемнение поверх картинки (0.42)
    local overlay = Instance.new("Frame")
    overlay.Size = UDim2.new(1, 0, 1, 0)
    overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    overlay.BackgroundTransparency = 0.42
    overlay.BorderSizePixel = 0
    overlay.ZIndex = 2
    overlay.Parent = main
    local oc = Instance.new("UICorner"); oc.CornerRadius = UDim.new(0, 16); oc.Parent = overlay

    -- Неоновая обводка
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1.8
    stroke.Transparency = 0.15
    stroke.Parent = main
    local sg = Instance.new("UIGradient")
    sg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Config.Theme.Pink),
        ColorSequenceKeypoint.new(0.5, Config.Theme.Purple),
        ColorSequenceKeypoint.new(1, Config.Theme.Cyan)
    })
    sg.Rotation = 45
    sg.Parent = stroke

    -- Шапка
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 46)
    header.BackgroundColor3 = Color3.fromRGB(10, 8, 16)
    header.BackgroundTransparency = 0.35
    header.BorderSizePixel = 0
    header.ZIndex = 3
    header.Parent = main

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -50, 1, 0)
    title.Position = UDim2.new(0, 14, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "✦ ANIME RIVALS ✦"
    title.Font = Enum.Font.GothamBold
    title.TextSize = 16
    title.TextColor3 = Config.Theme.Text
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 4
    title.Parent = header

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 38, 0, 38)
    closeBtn.Position = UDim2.new(1, -40, 0, 4)
    closeBtn.BackgroundTransparency = 1
    closeBtn.Text = "×"
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 24
    closeBtn.TextColor3 = Config.Theme.Pink
    closeBtn.ZIndex = 4
    closeBtn.Parent = header

    -- Скролл
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -20, 1, -60)
    scroll.Position = UDim2.new(0, 10, 0, 52)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = Config.Theme.Pink
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.ZIndex = 3
    scroll.Parent = main

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 8)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = scroll

    local function section(text)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 0, 24)
        lbl.BackgroundTransparency = 1
        lbl.Text = "✿ " .. text
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 13
        lbl.TextColor3 = Config.Theme.Cyan
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 4
        lbl.Parent = scroll
    end

    local function toggle(text, key)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 36)
        btn.BackgroundColor3 = Color3.fromRGB(28, 22, 42)
        btn.BackgroundTransparency = 0.25
        btn.AutoButtonColor = false
        btn.Text = ""
        btn.ZIndex = 4
        btn.Parent = scroll

        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = btn
        local s = Instance.new("UIStroke"); s.Color = Config.Theme.Purple; s.Thickness = 1; s.Transparency = 0.55; s.Parent = btn

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -50, 1, 0)
        label.Position = UDim2.new(0, 12, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.Font = Enum.Font.GothamMedium
        label.TextSize = 13
        label.TextColor3 = Config.Theme.Text
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.ZIndex = 5
        label.Parent = btn

        local dot = Instance.new("TextLabel")
        dot.Size = UDim2.new(0, 30, 0, 30)
        dot.Position = UDim2.new(1, -34, 0, 3)
        dot.BackgroundTransparency = 1
        dot.Text = Config[key] and "●" or "○"
        dot.Font = Enum.Font.GothamBold
        dot.TextSize = 18
        dot.TextColor3 = Config[key] and Config.Theme.Pink or Color3.fromRGB(110, 100, 130)
        dot.ZIndex = 5
        dot.Parent = btn

        btn.MouseButton1Click:Connect(function()
            Config[key] = not Config[key]
            dot.Text = Config[key] and "●" or "○"
            TweenService:Create(dot, TweenInfo.new(0.15), {
                TextColor3 = Config[key] and Config.Theme.Pink or Color3.fromRGB(110, 100, 130)
            }):Play()
        end)
    end

    local function slider(text, key, min, max, decimals)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 46)
        frame.BackgroundColor3 = Color3.fromRGB(28, 22, 42)
        frame.BackgroundTransparency = 0.25
        frame.ZIndex = 4
        frame.Parent = scroll

        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = frame

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -70, 0, 20)
        title.Position = UDim2.new(0, 10, 0, 3)
        title.BackgroundTransparency = 1
        title.Text = text
        title.Font = Enum.Font.GothamMedium
        title.TextSize = 12
        title.TextColor3 = Config.Theme.Text
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.ZIndex = 5
        title.Parent = frame

        local val = Instance.new("TextLabel")
        val.Size = UDim2.new(0, 56, 0, 20)
        val.Position = UDim2.new(1, -62, 0, 3)
        val.BackgroundTransparency = 1
        val.Text = tostring(Config[key])
        val.Font = Enum.Font.GothamBold
        val.TextSize = 12
        val.TextColor3 = Config.Theme.Pink
        val.TextXAlignment = Enum.TextXAlignment.Right
        val.ZIndex = 5
        val.Parent = frame

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1, -20, 0, 6)
        bar.Position = UDim2.new(0, 10, 0, 28)
        bar.BackgroundColor3 = Color3.fromRGB(45, 35, 65)
        bar.BorderSizePixel = 0
        bar.ZIndex = 5
        bar.Parent = frame
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = bar

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new((Config[key] - min) / (max - min), 0, 1, 0)
        fill.BackgroundColor3 = Config.Theme.Pink
        fill.BorderSizePixel = 0
        fill.ZIndex = 6
        fill.Parent = bar
        local fco = Instance.new("UICorner"); fco.CornerRadius = UDim.new(1, 0); fco.Parent = fill

        local dragging = false
        local function upd(x)
            local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
            local raw = min + (max - min) * rel
            local mult = 10 ^ decimals
            local rounded = math.floor(raw * mult + 0.5) / mult
            Config[key] = rounded
            val.Text = tostring(rounded)
            fill.Size = UDim2.new(rel, 0, 1, 0)
        end

        bar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                upd(input.Position.X)
            end
        end)

        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                upd(input.Position.X)
            end
        end)

        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
    end

    section("ВИЗУАЛ")
    toggle("ESP Включить", "ESP")
    toggle("Боксы", "ESP_Box")
    toggle("Трейсеры", "ESP_Tracer")
    toggle("Здоровье", "ESP_Health")
    toggle("Дистанция", "ESP_Distance")
    toggle("Проверка команды (ESP)", "ESP_TeamCheck")
    slider("Дистанция ESP", "ESP_MaxDist", 100, 2000, 0)

    section("АИМ")
    toggle("Aimbot", "Aimbot")
    slider("FOV", "Aim_FOV", 30, 360, 0)
    slider("Плавность", "Aim_Smooth", 0.02, 0.5, 2)
    toggle("WallCheck", "Aim_WallCheck")
    toggle("Проверка команды (Аим)", "Aim_TeamCheck")
    toggle("Triggerbot", "Triggerbot")

    section("САЙЛЕНТ")
    toggle("Silent Aim", "Silent")
    slider("Hit Chance %", "Silent_HitChance", 0, 100, 0)
    toggle("WallCheck (Silent)", "Silent_WallCheck")

    -- Драг окна
    local drag, start, pos
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            drag = true
            start = input.Position
            pos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then drag = false end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - start
            main.Position = UDim2.new(pos.X.Scale, pos.X.Offset + delta.X, pos.Y.Scale, pos.Y.Offset + delta.Y)
        end
    end)

    local function minimize(v)
        main.Visible = not v
        floatBtn.Visible = v
    end

    closeBtn.MouseButton1Click:Connect(function() minimize(true) end)
    floatBtn.MouseButton1Click:Connect(function() minimize(false) end)
    minimize(false)
end

return UI