-- Delta Executor: Телепортер игроков + Анти-AFK
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LP:WaitForChild("PlayerGui")

-- Кнопка сверху
local MainBtn = Instance.new("TextButton")
MainBtn.Size = UDim2.new(0, 140, 0, 40)
MainBtn.Position = UDim2.new(0.5, -70, 0, 10)
MainBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
MainBtn.Text = "📋 Игроки"
MainBtn.TextColor3 = Color3.fromRGB(0, 200, 255)
MainBtn.TextScaled = true
MainBtn.Font = Enum.Font.GothamBold
MainBtn.Parent = ScreenGui
Instance.new("UICorner", MainBtn).CornerRadius = UDim.new(0, 12)

-- Окно
local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 280, 0, 380)
Frame.Position = UDim2.new(0.5, -140, 0.5, -190)
Frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
Frame.Visible = false
Frame.Parent = ScreenGui
Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1,0,0,40)
Title.BackgroundTransparency = 1
Title.Text = "Список игроков"
Title.TextColor3 = Color3.new(1,1,1)
Title.TextScaled = true
Title.Parent = Frame

local Scrolling = Instance.new("ScrollingFrame")
Scrolling.Size = UDim2.new(1,-20,1,-70)
Scrolling.Position = UDim2.new(0,10,0,50)
Scrolling.BackgroundTransparency = 1
Scrolling.ScrollBarThickness = 5
Scrolling.Parent = Frame

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0,5)
Layout.Parent = Scrolling

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0,30,0,30)
CloseBtn.Position = UDim2.new(1,-35,0,5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(170,0,0)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.new(1,1,1)
CloseBtn.TextScaled = true
CloseBtn.Parent = Frame
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0,8)

-- Анти-AFK
local AntiAFK = true
RunService.Heartbeat:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

-- Телепорт
local function TeleportPlayer(plr)
    local target = plr.Character
    local me = LP.Character
    if target and me then
        local tHRP = target:FindFirstChild("HumanoidRootPart")
        local mHRP = me:FindFirstChild("HumanoidRootPart")
        if tHRP and mHRP then
            tHRP.CFrame = mHRP.CFrame * CFrame.new(4, 0, 0)
            pcall(function() target:PivotTo(mHRP.CFrame * CFrame.new(4, 0, 0)) end)
        end
    end
end

-- Обновление списка
local function UpdateList()
    for _, v in pairs(Scrolling:GetChildren()) do
        if v:IsA("TextButton") then v:Destroy() end
    end
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LP then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1,-10,0,42)
            btn.BackgroundColor3 = Color3.fromRGB(35,35,45)
            btn.Text = plr.Name
            btn.TextColor3 = Color3.new(1,1,1)
            btn.TextScaled = true
            btn.Parent = Scrolling
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)
            
            btn.MouseButton1Click:Connect(function()
                TeleportPlayer(plr)
            end)
        end
    end
    Scrolling.CanvasSize = UDim2.new(0,0,0,Layout.AbsoluteContentSize.Y)
end

-- Логика GUI
MainBtn.MouseButton1Click:Connect(function()
    Frame.Visible = not Frame.Visible
    if Frame.Visible then UpdateList() end
end)

CloseBtn.MouseButton1Click:Connect(function()
    Frame.Visible = false
end)

Players.PlayerAdded:Connect(UpdateList)
Players.PlayerRemoving:Connect(UpdateList)

print("✅ Телепортер + Анти-AFK загружен!")
