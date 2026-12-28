local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local BASE = "https://raw.githubusercontent.com/krutinCTF/AnimeRivalsHub/main/"

local function loadRemote(name)
    local ok, res = pcall(function()
        return loadstring(game:HttpGet(BASE .. name))()
    end)
    if not ok then
        warn("[AnimeRivals] Ошибка загрузки " .. name .. ": " .. tostring(res))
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

-- 1. Сначала создаём меню (чтобы оно точно появилось)
local okUI, errUI = pcall(UI.create, Config)
if not okUI then
    warn("[AnimeRivals] Ошибка UI: " .. tostring(errUI))
end

-- 2. Инициализация аима
pcall(Aim.init, Config.Theme)

-- 3. Создаём ESP-объекты
for _, plr in Players:GetPlayers() do
    if plr ~= LP then pcall(ESP.create, plr, Config.Theme) end
end

Players.PlayerAdded:Connect(function(plr)
    if plr ~= LP then pcall(ESP.create, plr, Config.Theme) end
end)

Players.PlayerRemoving:Connect(function(plr)
    pcall(ESP.remove, plr)
end)

-- 4. Silent Aim (хук может падать, если метатаблица не готова — глотаем)
pcall(Silent.init, Config)

-- 5. Рендер-цикл — каждый шаг в pcall, чтобы одна ошибка не роняла всё
RunService.RenderStepped:Connect(function()
    pcall(ESP.update, Config)
    pcall(Aim.update, Config)
end)
