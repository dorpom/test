-- MM2 AutoFarm v3.1 – полностью автономный скрипт
-- Выполняет сбор монет с использованием ноуклипа и частичного ухода под текстуры
-- Работает на всех ролях, автоматический ресет при 40 монетах

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- Глобальное состояние скрипта
local state = {
    antiAFK = true,
    autoFarm = false,
    farming = false,
    coinsCollected = 0,
    roundActive = false,
    isInLobby = false,
    noclipActive = false,
    resetting = false,
    targetCoin = nil,
    speed = 24, -- средняя скорость полета
    maxCoins = 40,
    checkInterval = 0.15
}

-- GUI элементы
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MM2FarmGUI"
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 260, 0, 180)
mainFrame.Position = UDim2.new(0.5, -130, 0.5, -90)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
mainFrame.BackgroundTransparency = 0.15
mainFrame.BorderSizePixel = 2
mainFrame.BorderColor3 = Color3.fromRGB(200, 50, 50)
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.Position = UDim2.new(0, 0, 0, -2)
title.BackgroundTransparency = 1
title.Text = "BLACKBOX MM2 FARM"
title.TextColor3 = Color3.fromRGB(255, 70, 70)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

local antiAFKBtn = Instance.new("TextButton")
antiAFKBtn.Size = UDim2.new(0.8, 0, 0, 32)
antiAFKBtn.Position = UDim2.new(0.1, 0, 0.25, 0)
antiAFKBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
antiAFKBtn.BorderSizePixel = 1
antiAFKBtn.BorderColor3 = Color3.fromRGB(100, 255, 100)
antiAFKBtn.Text = "АНТИ-АФК: ВКЛ"
antiAFKBtn.TextColor3 = Color3.fromRGB(200, 255, 200)
antiAFKBtn.TextScaled = true
antiAFKBtn.Font = Enum.Font.GothamSemibold
antiAFKBtn.Parent = mainFrame

local farmBtn = Instance.new("TextButton")
farmBtn.Size = UDim2.new(0.8, 0, 0, 32)
farmBtn.Position = UDim2.new(0.1, 0, 0.50, 0)
farmBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
farmBtn.BorderSizePixel = 1
farmBtn.BorderColor3 = Color3.fromRGB(255, 200, 100)
farmBtn.Text = "АВТОФАРМ: ВЫКЛ"
farmBtn.TextColor3 = Color3.fromRGB(255, 220, 150)
farmBtn.TextScaled = true
farmBtn.Font = Enum.Font.GothamSemibold
farmBtn.Parent = mainFrame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.9, 0, 0, 22)
statusLabel.Position = UDim2.new(0.05, 0, 0.80, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "МОНЕТ: 0 | СТАТУС: ОЖИДАНИЕ"
statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statusLabel.TextScaled = true
statusLabel.Font = Enum.Font.Gotham
statusLabel.Parent = mainFrame

-- Функция ноуклипа
local function setNoclip(state)
    if state then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
        noclipActive = true
    else
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
            end
        end
        noclipActive = false
    end
end

-- Переворот персонажа лицом вверх (горизонтально)
local function flipCharacterUp()
    if not character or not rootPart then return end
    rootPart.CFrame = CFrame.new(rootPart.Position) * CFrame.Angles(math.rad(90), 0, 0)
    humanoid.PlatformStand = true
end

-- Возврат в нормальное положение
local function resetCharacterOrientation()
    if humanoid then
        humanoid.PlatformStand = false
    end
    if rootPart then
        rootPart.CFrame = CFrame.new(rootPart.Position) * CFrame.Angles(0, 0, 0)
    end
end

-- Ресет игрока (принудительный)
local function resetPlayer()
    if state.resetting then return end
    state.resetting = true
    state.farming = false
    setNoclip(false)
    resetCharacterOrientation()
    if character and character:FindFirstChild("Humanoid") then
        character.Humanoid.Health = 0
    end
    wait(0.3)
    state.resetting = false
end

-- Поиск ближайшей монеты
local function findNearestCoin()
    local nearest = nil
    local minDist = math.huge
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and v.Name == "Coin" and v.Parent and v.Parent:IsA("Model") then
            local dist = (v.Position - rootPart.Position).Magnitude
            if dist < minDist and dist > 0.5 then
                minDist = dist
                nearest = v
            end
        end
    end
    return nearest
end

-- Проверка, находится ли игрок в лобби
local function isInLobby()
    local lobbyParts = {"Lobby", "Spawn", "WaitingRoom"}
    for _, name in ipairs(lobbyParts) do
        if workspace:FindFirstChild(name) then
            return true
        end
    end
    -- Альтернатива: проверка по положению Y (лобби обычно выше)
    if rootPart and rootPart.Position.Y > 50 then
        return true
    end
    return false
end

-- Сбор монет в активном раунде
local function farmCoins()
    if state.resetting or not state.autoFarm or not state.roundActive then return end
    if state.coinsCollected >= state.maxCoins then
        resetPlayer()
        state.coinsCollected = 0
        statusLabel.Text = "МОНЕТ: " .. state.coinsCollected .. " | РЕСЕТ"
        wait(0.5)
        return
    end

    setNoclip(true)
    flipCharacterUp()
    
    -- Опускаем персонажа чуть ниже пола (чтобы не было видно, но хитбокс работал)
    local targetY = rootPart.Position.Y - 1.8
    rootPart.CFrame = CFrame.new(rootPart.Position.X, targetY, rootPart.Position.Z) * CFrame.Angles(math.rad(90), 0, 0)

    local target = findNearestCoin()
    if not target then
        -- Если монет нет, просто двигаемся к центру карты
        local center = Vector3.new(0, rootPart.Position.Y, 0)
        local dir = (center - rootPart.Position).Unit
        rootPart.Velocity = dir * state.speed
        return
    end

    -- Движение к монете
    local direction = (target.Position - rootPart.Position).Unit
    local distance = (target.Position - rootPart.Position).Magnitude
    
    if distance < 2.5 then
        -- Сбор монеты (она исчезнет сама, мы просто проходим сквозь)
        state.coinsCollected = state.coinsCollected + 1
        statusLabel.Text = "МОНЕТ: " .. state.coinsCollected .. " | СБОР..."
    end
    
    rootPart.Velocity = direction * state.speed
end

-- Основной цикл фарма
local function startFarmLoop()
    while state.autoFarm do
        RunService.Heartbeat:Wait()
        
        if not character or not rootPart or not humanoid then
            character = player.Character or player.CharacterAdded:Wait()
            rootPart = character:WaitForChild("HumanoidRootPart")
            humanoid = character:WaitForChild("Humanoid")
        end
        
        state.roundActive = not isInLobby()
        
        if state.roundActive and not state.resetting then
            state.farming = true
            farmCoins()
        else
            state.farming = false
            if not state.resetting then
                setNoclip(false)
                resetCharacterOrientation()
                statusLabel.Text = "МОНЕТ: " .. state.coinsCollected .. " | ЛОББИ"
            end
        end
        
        -- Обновление статуса каждые 5 циклов (для производительности)
        if math.random(1, 5) == 1 then
            statusLabel.Text = "МОНЕТ: " .. state.coinsCollected .. " | " .. (state.farming and "ФАРМ" : "ОЖИДАНИЕ")
        end
    end
end

-- Анти-АФК (имитация активности)
local function antiAFKLoop()
    while state.antiAFK do
        wait(60) -- каждую минуту
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
        VirtualUser:ClickButton2(Vector2.new())
        VirtualUser:ClickButton2(Vector2.new())
        -- Эмуляция движения мыши и нажатий
        local x, y = math.random(100, 800), math.random(100, 600)
        VirtualUser:ClickButton2(Vector2.new(x, y))
        wait(0.5)
        VirtualUser:ClickButton2(Vector2.new(x+20, y+20))
    end
end

-- Обработка событий персонажа
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    rootPart = character:WaitForChild("HumanoidRootPart")
    humanoid = character:WaitForChild("Humanoid")
    state.resetting = false
    state.coinsCollected = 0
    setNoclip(false)
    resetCharacterOrientation()
end)

-- Обнаружение смерти через Humanoid
if character and character:FindFirstChild("Humanoid") then
    character.Humanoid.Died:Connect(function()
        state.farming = false
        state.coinsCollected = 0
        setNoclip(false)
        resetCharacterOrientation()
        statusLabel.Text = "МОНЕТ: 0 | СМЕРТЬ"
        wait(1)
    end)
end

-- Кнопка Анти-АФК
antiAFKBtn.MouseButton1Click:Connect(function()
    state.antiAFK = not state.antiAFK
    antiAFKBtn.Text = state.antiAFK and "АНТИ-АФК: ВКЛ" or "АНТИ-АФК: ВЫКЛ"
    antiAFKBtn.BorderColor3 = state.antiAFK and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 100, 100)
    if state.antiAFK then
        task.spawn(antiAFKLoop)
    end
end)

-- Кнопка Автофарм
farmBtn.MouseButton1Click:Connect(function()
    state.autoFarm = not state.autoFarm
    farmBtn.Text = state.autoFarm and "АВТОФАРМ: ВКЛ" or "АВТОФАРМ: ВЫКЛ"
    farmBtn.BorderColor3 = state.autoFarm and Color3.fromRGB(255, 200, 100) or Color3.fromRGB(200, 100, 100)
    if state.autoFarm then
        state.coinsCollected = 0
        statusLabel.Text = "МОНЕТ: 0 | ЗАПУСК"
        task.spawn(startFarmLoop)
        -- Включаем ноуклип сразу при старте
        setNoclip(true)
    else
        state.farming = false
        setNoclip(false)
        resetCharacterOrientation()
        statusLabel.Text = "МОНЕТ: " .. state.coinsCollected .. " | ОСТАНОВЛЕН"
    end
end)

-- Запуск анти-АФК по умолчанию
task.spawn(antiAFKLoop)

-- Обработка смены раунда (перехват через изменения в Workspace)
local function detectRoundChange()
    local lastRoundState = false
    while true do
        wait(0.5)
        local currentState = not isInLobby()
        if currentState ~= lastRoundState then
            lastRoundState = currentState
            if currentState and state.autoFarm and not state.farming then
                state.coinsCollected = 0
                statusLabel.Text = "МОНЕТ: 0 | НОВЫЙ РАУНД"
            end
        end
    end
end

task.spawn(detectRoundChange)

-- Защита от вылета при перезагрузке персонажа
pcall(function()
    for _, v in ipairs(character:GetDescendants()) do
        if v:IsA("BasePart") then
            v:SetAttribute("NoclipOverride", true)
        end
    end
end)

print("MM2 AutoFarm загружен. Управление через GUI.")
```
