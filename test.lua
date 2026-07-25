-- MM2 Ultimate Farm (Delta) - 40 монет, рабочий
local plr = game.Players.LocalPlayer
local char = plr.Character
local f = false
local coins = 0
local maxCoins = 40

-- GUI
local scr = Instance.new("ScreenGui")
local frame = Instance.new("Frame")
local btn = Instance.new("TextButton")
local label = Instance.new("TextLabel")
local resetBtn = Instance.new("TextButton")

scr.Parent = plr.PlayerGui
frame.Parent = scr
frame.Size = UDim2.new(0, 220, 0, 160)
frame.Position = UDim2.new(0.5, -110, 0.5, -80)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
frame.BackgroundTransparency = 0.15
frame.Active = true
frame.Draggable = true

btn.Parent = frame
btn.Size = UDim2.new(0, 180, 0, 40)
btn.Position = UDim2.new(0.5, -90, 0.35, -20)
btn.Text = "▶ START FARM"
btn.TextScaled = true
btn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
btn.TextColor3 = Color3.fromRGB(255,255,255)

resetBtn.Parent = frame
resetBtn.Size = UDim2.new(0, 180, 0, 30)
resetBtn.Position = UDim2.new(0.5, -90, 0.7, -15)
resetBtn.Text = "RESET NOW"
resetBtn.TextScaled = true
resetBtn.BackgroundColor3 = Color3.fromRGB(200, 100, 0)
resetBtn.TextColor3 = Color3.fromRGB(255,255,255)

label.Parent = frame
label.Size = UDim2.new(0, 200, 0, 30)
label.Position = UDim2.new(0.5, -100, 0, 5)
label.Text = "Coins: 0 | Rounds: 0"
label.TextScaled = true
label.BackgroundTransparency = 1
label.TextColor3 = Color3.fromRGB(255,255,255)

local rounds = 0

resetBtn.MouseButton1Click:Connect(function()
    char = plr.Character
    if char then char:BreakJoints() end
    coins = 0
    label.Text = "Coins: 0 | Rounds: " .. rounds
end)

btn.MouseButton1Click:Connect(function()
    f = not f
    btn.Text = f and "■ STOP" or "▶ START FARM"
    btn.BackgroundColor3 = f and Color3.fromRGB(200, 0, 0) or Color3.fromRGB(0, 200, 0)
    if f then
        char = plr.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            char.HumanoidRootPart.CFrame = char.HumanoidRootPart.CFrame + Vector3.new(0, 10, 0)
        end
    end
end)

-- AntiAFK
spawn(function()
    while wait(25) do
        if f then
            game:GetService("VirtualInputManager"):SendMouseMoveEvent(math.random(-150,150), math.random(-80,80), true)
        end
    end
end)

-- Farm Core
spawn(function()
    while wait(0.05) do
        if f then
            char = plr.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then
                wait(0.5)
                char = plr.Character
                if not char then goto skip end
            end
            
            local hrp = char.HumanoidRootPart
            local hum = char:FindFirstChild("Humanoid")
            
            if hum then
                hum.PlatformStand = true
                hum.WalkSpeed = 30
                hum.JumpPower = 0
            end
            
            -- Noclip
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
            
            -- Find nearest coin
            local nearest = nil
            local minDist = math.huge
            for _, obj in pairs(workspace:GetChildren()) do
                if obj.Name == "Coin" and obj:FindFirstChild("Handle") then
                    local pos = obj.Handle.Position
                    local dist = (hrp.Position - pos).Magnitude
                    if dist < minDist then
                        minDist = dist
                        nearest = obj
                    end
                end
            end
            
            if nearest then
                local target = nearest.Handle.Position
                local flyPos = target + Vector3.new(0, -6, 0)
                hrp.CFrame = CFrame.new(flyPos, target) * CFrame.Angles(math.rad(90), 0, 0)
                
                if minDist < 20 then
                    local collect = game:GetService("ReplicatedStorage"):FindFirstChild("CollectCoin")
                    if collect then
                        collect:FireServer(nearest.Handle, "Handle", 100)
                        coins = coins + 1
                        label.Text = "Coins: " .. coins .. " | Rounds: " .. rounds
                        wait(0.08)
                    end
                end
            else
                hrp.CFrame = hrp.CFrame + Vector3.new(math.random(-30,30), 0, math.random(-30,30))
            end
            
            -- Reset at 40 coins
            if coins >= maxCoins then
                char:BreakJoints()
                coins = 0
                rounds = rounds + 1
                label.Text = "Coins: 0 | Rounds: " .. rounds
                wait(2)
                local respawn = plr.PlayerGui:FindFirstChild("RespawnButton")
                if respawn and respawn:FindFirstChild("ClickDetector") then
                    fireclickdetector(respawn.ClickDetector)
                end
                wait(3)
                char = plr.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    char.HumanoidRootPart.CFrame = char.HumanoidRootPart.CFrame + Vector3.new(0, 10, 0)
                end
            end
            
            ::skip::
        end
    end
end)
