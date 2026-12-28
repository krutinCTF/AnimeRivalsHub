local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Aim = {}
local FovCircle = nil
local lastTrigger = 0

local function hasDrawing()
    return typeof(Drawing) == "table" or typeof(Drawing) == "userdata"
end

local function isTeammate(plr)
    if plr == LP then return true end
    if plr.Team and LP.Team and plr.Team == LP.Team then return true end
    local a = plr:GetAttribute("PDTeam") or plr:GetAttribute("Team")
    local b = LP:GetAttribute("PDTeam") or LP:GetAttribute("Team")
    return a ~= nil and b ~= nil and a == b
end

local function getHitbox(plr, partType)
    if not plr or not plr.Character then return nil end
    local char = plr.Character
    if partType == "Body" then
        return char:FindFirstChild("HitboxBody")
            or char:FindFirstChild("HitboxBodySmall")
            or char:FindFirstChild("HumanoidRootPart")
            or char:FindFirstChild("Torso")
    else
        return char:FindFirstChild("HitboxHead")
            or char:FindFirstChild("HitboxHeadSmall")
            or char:FindFirstChild("Head")
    end
end

local function hasLOS(part)
    if not part then return false end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LP.Character, Camera }
    local origin = Camera.CFrame.Position
    local ray = workspace:Raycast(origin, part.Position - origin, params)
    if not ray then return true end
    return ray.Instance:IsDescendantOf(part.Parent)
end

function Aim.init(theme)
    if hasDrawing() then
        FovCircle = Drawing.new("Circle")
        FovCircle.Thickness = 1.5
        FovCircle.NumSides = 60
        FovCircle.Color = theme.Pink
        FovCircle.Filled = false
        FovCircle.Visible = false
    end
end

function Aim.getBest(fovRadius, partType, teamCheck, wallCheck)
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local bestPart, bestDist = nil, fovRadius
    for _, plr in Players:GetPlayers() do
        if plr ~= LP and plr.Character then
            if teamCheck and isTeammate(plr) then continue end
            local part = getHitbox(plr, partType)
            if part then
                local screen, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local mag = (Vector2.new(screen.X, screen.Y) - center).Magnitude
                    if mag < bestDist then
                        if wallCheck and not hasLOS(part) then
                            continue
                        end
                        bestDist = mag
                        bestPart = part
                    end
                end
            end
        end
    end
    return bestPart
end

local function triggerShoot()
    local now = tick()
    if now - lastTrigger < 0.08 then return end
    lastTrigger = now
    local vim = game:GetService("VirtualInputManager")
    if vim then
        pcall(function()
            vim:SendMouseButtonEvent(0, 0, 0, true, game, 0)
            vim:SendMouseButtonEvent(0, 0, 0, false, game, 0)
        end)
    end
end

function Aim.update(Config)
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    if FovCircle then
        if Config.Aimbot or Config.Silent then
            FovCircle.Position = center
            FovCircle.Radius = Config.Aim_FOV
            FovCircle.Color = Config.Aimbot and Config.Theme.Pink or Config.Theme.Cyan
            FovCircle.Visible = true
        else
            FovCircle.Visible = false
        end
    end

    if Config.Aimbot then
        local target = Aim.getBest(Config.Aim_FOV, Config.Aim_Part, Config.Aim_TeamCheck, Config.Aim_WallCheck)
        if target then
            local cf = CFrame.new(Camera.CFrame.Position, target.Position)
            Camera.CFrame = Camera.CFrame:Lerp(cf, Config.Aim_Smooth)
        end
    end

    if Config.Triggerbot then
        local trg = Aim.getBest(Config.Trigger_Range, Config.Aim_Part, Config.Aim_TeamCheck, Config.Aim_WallCheck)
        if trg then
            triggerShoot()
        end
    end
end

return Aim