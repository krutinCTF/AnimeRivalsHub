local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local function loadLocal(name)
    local ok, res = pcall(function()
        return loadstring(readfile("rivals/" .. name))()
    end)
    if not ok then
        warn("[AnimeRivals] Ошибка загрузки " .. name .. ": " .. tostring(res))
    end
    return res
end

local Config = loadLocal("config.lua")
local ESP = loadLocal("esp.lua")
local Aim = loadLocal("aim.lua")
local Silent = loadLocal("silent.lua")
local UI = loadLocal("ui.lua")

Aim.init(Config.Theme)

for _, plr in Players:GetPlayers() do
    if plr ~= LP then ESP.create(plr, Config.Theme) end
end
Players.PlayerAdded:Connect(function(plr)
    if plr ~= LP then ESP.create(plr, Config.Theme) end
end)
Players.PlayerRemoving:Connect(function(plr)
    ESP.remove(plr)
end)

pcall(Silent.init, Config)

RunService.RenderStepped:Connect(function()
    ESP.update(Config)
    Aim.update(Config)
end)

UI.create(Config)