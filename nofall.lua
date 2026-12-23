-- NoFall: нет урона при падении (Matcha LuaVM).
-- Запуск:
--   local f = loadstring(httpget("https://raw.githubusercontent.com/squiziii/testss/main/nofall.lua?v=" .. os.time()))
--   if type(f) == "function" then f() end
-- Скорость падения вниз режется до NOFALL_MAX, поэтому удар о землю слабее порога урона.
-- Остановка: _G.__SPERMA_NOFALL_CLEANUP()

local NOFALL_MAX = 35

local function startNoFall()
    if type(_G.__SPERMA_NOFALL_CLEANUP) == "function" then pcall(_G.__SPERMA_NOFALL_CLEANUP) end
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local lp = Players and Players.LocalPlayer
    if not lp or not RunService then return false end
    local function step()
        local ch = lp.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end
        local okH, hp = pcall(function() return hum.Health end)
        if okH and type(hp) == "number" and hp <= 0 then return end
        local vel = nil
        local okV, v1 = pcall(function() return hrp.AssemblyLinearVelocity end)
        if okV and v1 ~= nil then vel = v1 end
        if vel == nil then
            local okV2, v2 = pcall(function() return hrp.Velocity end)
            if okV2 then vel = v2 end
        end
        if vel == nil or type(vel.Y) ~= "number" then return end
        if vel.Y < -NOFALL_MAX then
            local nv = Vector3.new(vel.X, -NOFALL_MAX, vel.Z)
            pcall(function() hrp.AssemblyLinearVelocity = nv end)
            pcall(function() hrp.Velocity = nv end)
        end
    end
    local conn = RunService.Heartbeat:Connect(function() pcall(step) end)
    _G.__SPERMA_NOFALL_CLEANUP = function()
        if conn then pcall(function() conn:Disconnect() end) end
        conn = nil
    end
    return true
end

_G.__SPERMA_NOFALL_START = startNoFall
local ok, err = pcall(startNoFall)
if not ok then
    pcall(function() print("[NoFall] " .. tostring(err)) end)
    if type(notify) == "function" then pcall(notify, "NoFall: " .. tostring(err), "testss", 6) end
end
