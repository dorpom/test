-- Farm Core
spawn(function()
    while true do
        if farming then
            -- Wait for round
            if not inGame then
                if not waitForRound() then
                    wait(1)
                    goto continue
                end
            end
            
            char = plr.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then
                wait(0.5)
                char = plr.Character
                if not char then
                    inGame = false
                    goto continue
                end
            end
            
            local hrp = char.HumanoidRootPart
            local hum = char:FindFirstChild("Humanoid")
            
            if hum then
                hum.PlatformStand = true
                hum.WalkSpeed = 28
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
                -- Fly under floor, lying on back
                local flyPos = target + Vector3.new(0, -5.5, 0)
                hrp.CFrame = CFrame.new(flyPos, target) * CFrame.Angles(math.rad(90), 0, 0)
                
                -- Collect
                if minDist < 18 then
                    local collect = game:GetService("ReplicatedStorage"):FindFirstChild("CollectCoin")
                    if collect then
                        collect:FireServer(nearest.Handle, "Handle", 100)
                        coins = coins + 1
                        coinLabel.Text = "Coins: " .. coins .. " | Rounds: " .. rounds
                        wait(0.07)
                    end
                end
            else
                -- No coins, move randomly
                hrp.CFrame = hrp.CFrame + Vector3.new(math.random(-40,40), 0, math.random(-40,40))
            end
            
            -- Reset if full bag (40 coins)
            if coins >= maxCoins then
                resetPlayer()
                rounds = rounds + 1
                coinLabel.Text = "Coins: 0 | Rounds: " .. rounds
            end
            
            -- Check if killed (in lobby)
            if not checkInGame() and inGame then
                inGame = false
                coins = 0
                status.Text = "Status: Killed, waiting..."
                wait(2)
            end
            
            ::continue::
        end
        wait(0.05)
    end
end)
