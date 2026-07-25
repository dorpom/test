-- MM2 Упрощённый Auto Farm (для Delta)
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local RunService = game:GetService("RunService")

local Character = LP.Character or LP.CharacterAdded:Wait()
local Root = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")

Humanoid.WalkSpeed = 16

local function GetClosestCoin()
    local closest, dist = nil, math.huge
    for _, v in pairs(workspace:GetDescendants()) do
        if v.Name:find("Coin") and v:IsA("BasePart") then
            local d = (v.Position - Root.Position).Magnitude
            if d < dist then
                dist = d
                closest = v
            end
        end
    end
    return closest
end

RunService.Heartbeat:Connect(function()
    local coin = GetClosestCoin()
    if coin then
        Root.CFrame = CFrame.new(Root.Position, coin.Position) * CFrame.new(0, 0, -4)
        Humanoid:MoveTo(coin.Position)
    end
end)

-- Авто смерть при полном мешке
spawn(function()
    while wait(2) do
        pcall(function()
            if LP.Backpack:FindFirstChild("Coins") and LP.Backpack.Coins.Value >= 70 then
                Humanoid.Health = 0
            end
        end)
    end
end)

print("✅ Упрощённый MM2 фарм запущен")
