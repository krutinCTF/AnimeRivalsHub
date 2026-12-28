local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local ESP = { Objects = {} }

local function hasDrawing()
    return typeof(Drawing) == "table" or typeof(Drawing) == "userdata"
end

local function newDrawing(class, props)
    if not hasDrawing() then return nil end
    local ok, obj = pcall(function() return Drawing.new(class) end)
    if not ok or not obj then return nil end
    for k, v in pairs(props or {}) do
        pcall(function() obj[k] = v end)
    end
    return obj
end

local function isTeammate(plr)
    if plr == LP then return true end
    if plr.Team and LP.Team and plr.Team == LP.Team then return true end
    local a = plr:GetAttribute("PDTeam") or plr:GetAttribute("Team")
    local b = LP:GetAttribute("PDTeam") or LP:GetAttribute("Team")
    return a ~= nil and b ~= nil and a == b
end

local function getHRP(plr)
    if not plr.Character then return nil end
    return plr.Character:FindFirstChild("HumanoidRootPart")
        or plr.Character:FindFirstChild("Humanoid")
end

function ESP.create(plr, theme)
    if plr == LP then return nil end
    local t = {}
    t.Box = newDrawing("Square", { Thickness = 1.5, Color = theme.Pink, Filled = false, Visible = false })
    t.Tracer = newDrawing("Line", { Thickness = 1, Color = theme.Purple, Visible = false })
    t.Name = newDrawing("Text", { Size = 13, Center = true, Outline = true, Color = theme.Text, Visible = false })
    t.Dist = newDrawing("Text", { Size = 12, Center = true, Outline = true, Color = theme.Cyan, Visible = false })
    t.HpBg = newDrawing("Square", { Thickness = 1, Color = Color3.fromRGB(30, 30, 40), Filled = true, Visible = false })
    t.HpFg = newDrawing("Square", { Thickness = 0, Color = Color3.fromRGB(90, 255, 140), Filled = true, Visible = false })
    ESP.Objects[plr] = t
    return t
end

function ESP.remove(plr)
    local t = ESP.Objects[plr]
    if not t then return end
    for _, obj in pairs(t) do
        if obj then pcall(function() obj:Remove() end) end
    end
    ESP.Objects[plr] = nil
end

local function hideAll(t)
    for _, obj in pairs(t) do
        if obj then obj.Visible = false end
    end
end

function ESP.update(Config)
    for plr, t in pairs(ESP.Objects) do
        if not plr.Parent or not Config.ESP or (Config.ESP_TeamCheck and isTeammate(plr)) then
            hideAll(t)
            continue
        end

        local part = getHRP(plr)
        if not part then
            hideAll(t)
            continue
        end

        local dist = (part.Position - Camera.CFrame.Position).Magnitude
        if dist > Config.ESP_MaxDist then
            hideAll(t)
            continue
        end

        local screen, onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then
            hideAll(t)
            continue
        end

        local size = math.clamp(1400 / dist, 18, 120)
        local boxX = screen.X - size / 2
        local boxY = screen.Y - size * 0.65
        local boxH = size * 1.35

        if t.Box then
            t.Box.Size = Vector2.new(size, boxH)
            t.Box.Position = Vector2.new(boxX, boxY)
            t.Box.Visible = Config.ESP_Box
        end

        if t.Tracer then
            t.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
            t.Tracer.To = Vector2.new(screen.X, screen.Y + boxH / 2)
            t.Tracer.Visible = Config.ESP_Tracer
        end

        if t.Name then
            t.Name.Text = plr.Name
            t.Name.Position = Vector2.new(screen.X, boxY - 14)
            t.Name.Visible = true
        end

        if t.Dist then
            t.Dist.Text = string.format("[%d studs]", math.floor(dist))
            t.Dist.Position = Vector2.new(screen.X, boxY + boxH + 10)
            t.Dist.Visible = Config.ESP_Distance
        end

        local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
        if hum and Config.ESP_Health then
            local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
            local barW = 4
            local barX = boxX - 8
            if t.HpBg then
                t.HpBg.Size = Vector2.new(barW, boxH)
                t.HpBg.Position = Vector2.new(barX, boxY)
                t.HpBg.Visible = true
            end
            if t.HpFg then
                t.HpFg.Size = Vector2.new(barW, boxH * ratio)
                t.HpFg.Position = Vector2.new(barX, boxY + boxH * (1 - ratio))
                t.HpFg.Color = Color3.fromRGB(255 * (1 - ratio) + 90, 255 * ratio, 120)
                t.HpFg.Visible = true
            end
        else
            if t.HpBg then t.HpBg.Visible = false end
            if t.HpFg then t.HpFg.Visible = false end
        end
    end
end

return ESP