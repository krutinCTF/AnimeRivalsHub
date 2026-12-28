local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local BASE = "https://raw.githubusercontent.com/krutinCTF/AnimeRivalsHub/main/"

local function loadRemote(name)
    local ok, res = pcall(function()
        return loadstring(game:HttpGet(BASE .. name))()
    end)
    if not ok then
        warn("[AnimeRivals] Ошибка " .. name .. ": " .. tostring(res))
    end
    return res
end

local Config = loadRemote("config.lua")
local ESP = loadRemote("esp.lua")
local Aim = loadRemote("aim.lua")
local Silent = loadRemote("silent.lua")
local UI = loadRemote("ui.lua")

if not Config or not ESP or not Aim or not Silent or not UI then
    warn("[AnimeRivals] Не все модули загрузились — проверь консоль")
    return
end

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
