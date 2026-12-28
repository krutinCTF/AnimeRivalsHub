local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Silent = {}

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
        return char:FindFirstChild("HitboxBody") or char:FindFirstChild("HumanoidRootPart")
    else
        return char:FindFirstChild("HitboxHead") or char:FindFirstChild("Head")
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

local function getTarget(Config)
    if math.random(1, 100) > Config.Silent_HitChance then return nil end
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local best, bestDist = nil, Config.Aim_FOV
    for _, plr in Players:GetPlayers() do
        if plr ~= LP and plr.Character then
            if Config.Aim_TeamCheck and isTeammate(plr) then continue end
            local part = getHitbox(plr, Config.Aim_Part)
            if part then
                local screen, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local mag = (Vector2.new(screen.X, screen.Y) - center).Magnitude
                    if mag < bestDist then
                        if Config.Silent_WallCheck and not hasLOS(part) then
                            continue
                        end
                        bestDist = mag
                        best = part
                    end
                end
            end
        end
    end
    return best
end

function Silent.init(Config)
    local mt = getrawmetatable(game)
    if not mt then return end
    local old = mt.__namecall
    setreadonly(mt, false)
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if Config.Silent and method == "FireServer" and self:IsA("RemoteEvent") then
            local args = {...}
            local part = getTarget(Config)
            if part then
                for i = 1, #args do
                    local v = args[i]
                    if typeof(v) == "CFrame" then
                        args[i] = CFrame.new(Camera.CFrame.Position, part.Position)
                        return old(self, unpack(args))
                    elseif typeof(v) == "Vector3" then
                        args[i] = part.Position
                        return old(self, unpack(args))
                    end
                end
            end
        end
        return old(self, ...)
    end)
    setreadonly(mt, true)
end

return Silent