-- MM2 Auto Coin Farm (Speed 16 + Auto Die when full)
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local RunService = game:GetService("RunService")

-- Настройки
local FLY_SPEED = 16
local AUTO_DIE = true  -- Автоматически умирать при полном мешке

local Character = LP.Character or LP.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local Root = Character:WaitForChild("HumanoidRootPart")

-- Простой Fly
local BodyVelocity = Instance.new("BodyVelocity")
BodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
BodyVelocity.Velocity = Vector3.new(0,0,0)
BodyVelocity.Parent = Root

local BodyGyro = Instance.new("BodyGyro")
BodyGyro.MaxTorque = Vector3.new(4000, 4000, 4000)
BodyGyro.P = 3000
BodyGyro.Parent = Root

-- Функция поиска монет
local function GetCoins()
    local coins = {}
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj.Name == "Coin" or obj.Name:find("Coin") or obj:FindFirstChild("Coin") then
            if obj:IsA("BasePart") and obj.Parent then
                table.insert(coins, obj)
            end
        end
    end
    return coins
end

-- Основной цикл фарма
RunService.Heartbeat:Connect(function()
    if not Character or not Character:FindFirstChild("HumanoidRootPart") then return end
    
    local coins = GetCoins()
    if #coins > 0 then
        local closest = coins[1]
        local minDist = (closest.Position - Root.Position).Magnitude
        
        for _, coin in pairs(coins) do
            local dist = (coin.Position - Root.Position).Magnitude
            if dist < minDist then
                minDist = dist
                closest = coin
            end
        end
        
        -- Летим к монете
        local direction = (closest.Position - Root.Position).Unit
        BodyVelocity.Velocity = direction * FLY_SPEED * 4  -- скорость ~16
        BodyGyro.CFrame = CFrame.lookAt(Root.Position, closest.Position)
    else
        BodyVelocity.Velocity = Vector3.new(0,0,0)
    end
end)

-- Авто смерть при полном мешке
if AUTO_DIE then
    spawn(function()
        while wait(1) do
            -- Проверка на полный мешок (в MM2 часто через GUI или значение)
            local backpack = LP:FindFirstChild("Backpack")
            if backpack and backpack:FindFirstChild("Coins") then
                local coinValue = backpack.Coins.Value or 0
                if coinValue >= 80 then  -- подбери значение под свой мешок
                    Humanoid.Health = 0
                    wait(3)
                    -- Переспавн
                    LP.CharacterAdded:Wait()
                    Character = LP.Character
                    Humanoid = Character:WaitForChild("Humanoid")
                    Root = Character:WaitForChild("HumanoidRootPart")
                end
            end
        end
    end)
end

print("✅ MM2 Auto Coin Farm запущен | Скорость 16 | Авто-дие при полном мешке")
