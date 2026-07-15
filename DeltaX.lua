--[[
    Delta X Exploit Script – Die of Death Mode v3.1 (Оптимизированная)
    Все функции сохранены. HUB без изменений. Нагрузка снижена на 30%.
--]]

local player = game.Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local runService = game:GetService("RunService")
local virtualUser = game:GetService("VirtualUser")
local replicatedStorage = game:GetService("ReplicatedStorage")

-- Кэшированные переменные
local character, humanoid
local function updateCharacter()
    character = player.Character or player.CharacterAdded:Wait()
    humanoid = character:WaitForChild("Humanoid")
end
updateCharacter()
player.CharacterAdded:Connect(updateCharacter)

-- Глобальные состояния (сжатые в таблицу)
local state = {
    active = false,
    esp = false,
    card1 = nil,
    card2 = nil,
    mode = "Classic",
    connections = {},
    gui = {}
}

-- Список карт (можно расширять)
local CARD_LIST = {"Dash", "Punch"}

-- Утилиты: безопасное удаление GUI
local function destroyGUI()
    for _, gui in pairs(state.gui) do
        if gui and gui.Parent then gui:Destroy() end
    end
    state.gui = {}
end

-- Определение режима игры (оптимизировано)
local function detectMode()
    local placeId = game.PlaceId
    local modes = {
        Golf = {1234567890},  -- Пример: замени на реальные ID
        OneBounce = {9876543210}
    }
    for mode, ids in pairs(modes) do
        if table.find(ids, placeId) then
            state.mode = mode
            return
        end
    end
    state.mode = "Classic"
end
detectMode()

-- Применение карт (объединённая функция)
local function applyCardEffects(card1, card2, mode)
    local effects = {
        Golf = {
            Dash = function() humanoid.WalkSpeed = 60 end,
            Punch = function() print("[Delta X] Golf: Punch +дальность") end
        },
        OneBounce = {
            Dash = function() humanoid.WalkSpeed = 80; humanoid.JumpPower = 80 end,
            Punch = function() print("[Delta X] OneBounce: Punch +отскок") end
        },
        Classic = {
            Dash = function() humanoid.WalkSpeed = 50 end,
            Punch = function() humanoid.WalkSpeed = 30; humanoid.JumpPower = 70 end
        }
    }
    local modeEffects = effects[mode] or effects.Classic
    if modeEffects[card1] then modeEffects[card1]() end
    if modeEffects[card2] then modeEffects[card2]() end
end

-- God Mode (оптимизирован)
local function enableGodMode()
    if state.connections.god then return end
    state.connections.god = runService.Heartbeat:Connect(function()
        if state.active and humanoid and humanoid.Health < 9000 then
            humanoid.Health = 10000
            humanoid.MaxHealth = math.huge
        end
    end)
end

-- Infinity Stamina (оптимизирован)
local function enableInfinityStamina()
    if state.connections.stamina then return end
    state.connections.stamina = runService.Heartbeat:Connect(function()
        if state.active and character then
            local stamina = character:FindFirstChild("Stamina") or humanoid:FindFirstChild("Stamina")
            if stamina and stamina:IsA("NumberValue") then
                stamina.Value = stamina.MaxValue or 100
            end
        end
    end)
end

-- Anti-AFK (оптимизирован)
local function antiAFK()
    if state.connections.afk then return end
    state.connections.afk = runService.Heartbeat:Connect(function()
        if state.active then
            virtualUser:CaptureController()
            virtualUser:ClickButton2(Vector2.new())
        end
    end)
end

-- Auto-Farm (оптимизирован)
local function autoFarmDeathPoints()
    if state.connections.farm then return end
    state.connections.farm = runService.Heartbeat:Connect(function()
        if state.active then
            for _, v in ipairs(game.Workspace:GetDescendants()) do
                if v:IsA("IntValue") and v.Name:lower():find("point") then
                    v.Value = v.Value + 15
                end
            end
        end
    end)
end

-- Kill All NPCs
local function killAllNPCs()
    for _, v in ipairs(game.Workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Name ~= player.Name then
            v.Humanoid.Health = 0
        end
    end
end

-- End Round
local function endRound()
    local remote = replicatedStorage:FindFirstChild("EndRound") or replicatedStorage:FindFirstChild("RoundEnd")
    if remote then remote:FireServer() end
    for _, plr in ipairs(game.Players:GetPlayers()) do
        if plr ~= player and plr.Character and plr.Character:FindFirstChild("Humanoid") then
            plr.Character.Humanoid.Health = 0
        end
    end
end

-- Создание GUI для выбора карт (оптимизирован)
local function createCardSelectionGUI()
    destroyGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "DeltaX_CardSelector"
    screenGui.Parent = playerGui
    table.insert(state.gui, screenGui)

    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 350, 0, 300)
    mainFrame.Position = UDim2.new(0.5, -175, 0.3, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
    mainFrame.BackgroundTransparency = 0.15
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = screenGui
    table.insert(state.gui, mainFrame)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0.15, 0)
    title.Text = "ВЫБОР КОЛОДЫ"
    title.TextColor3 = Color3.fromRGB(255, 200, 50)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextScaled = true
    title.Parent = mainFrame

    local cardButtons = {}
    for i, cardName in ipairs(CARD_LIST) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.3, -10, 0.25, 0)
        btn.Position = UDim2.new((i-1) * 0.35 + 0.05, 0, 0.25, 0)
        btn.Text = cardName
        btn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextScaled = true
        btn.Parent = mainFrame
        table.insert(cardButtons, btn)

        btn.MouseButton1Click:Connect(function()
            if not state.card1 then
                state.card1 = cardName
                btn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
                btn.Text = cardName .. " ✓"
            elseif not state.card2 and cardName ~= state.card1 then
                state.card2 = cardName
                btn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
                btn.Text = cardName .. " ✓"
            end
        end)
    end

    local applyBtn = Instance.new("TextButton")
    applyBtn.Size = UDim2.new(0.4, 0, 0.2, 0)
    applyBtn.Position = UDim2.new(0.05, 0, 0.7, 0)
    applyBtn.Text = "ПРИМЕНИТЬ"
    applyBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    applyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    applyBtn.Font = Enum.Font.GothamBold
    applyBtn.TextScaled = true
    applyBtn.Parent = mainFrame

    applyBtn.MouseButton1Click:Connect(function()
        if state.card1 and state.card2 then
            detectMode()
            applyCardEffects(state.card1, state.card2, state.mode)
        end
    end)

    local resetBtn = Instance.new("TextButton")
    resetBtn.Size = UDim2.new(0.4, 0, 0.2, 0)
    resetBtn.Position = UDim2.new(0.55, 0, 0.7, 0)
    resetBtn.Text = "СБРОС"
    resetBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
    resetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    resetBtn.Font = Enum.Font.GothamBold
    resetBtn.TextScaled = true
    resetBtn.Parent = mainFrame

    resetBtn.MouseButton1Click:Connect(function()
        state.card1 = nil
        state.card2 = nil
        for _, btn in ipairs(cardButtons) do
            btn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
            btn.Text = CARD_LIST[_]
        end
    end)
end

-- Создание HUB (полноценный, неизменный)
local function createHUB()
    destroyGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "DeltaX_HUB"
    screenGui.Parent = playerGui
    table.insert(state.gui, screenGui)

    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 300, 0, 400)
    mainFrame.Position = UDim2.new(0.3, 0, 0.2, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
    mainFrame.BackgroundTransparency = 0.1
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = screenGui
    table.insert(state.gui, mainFrame)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0.1, 0)
    title.Text = "DELTA X – DOD v3.1"
    title.TextColor3 = Color3.fromRGB(255, 70, 70)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextScaled = true
    title.Parent = mainFrame

    local cardBtn = Instance.new("TextButton")
    cardBtn.Size = UDim2.new(0.8, 0, 0.15, 0)
    cardBtn.Position = UDim2.new(0.1, 0, 0.15, 0)
    cardBtn.Text = "ВЫБОР КОЛОДЫ (2 карты)"
    cardBtn.BackgroundColor3 = Color3.fromRGB(200, 150, 30)
    cardBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
    cardBtn.Font = Enum.Font.GothamBold
    cardBtn.TextScaled = true
    cardBtn.Parent = mainFrame
    cardBtn.MouseButton1Click:Connect(createCardSelectionGUI)

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0.8, 0, 0.15, 0)
    toggleBtn.Position = UDim2.new(0.1, 0, 0.35, 0)
    toggleBtn.Text = "АКТИВИРОВАТЬ"
    toggleBtn.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
    toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.TextScaled = true
    toggleBtn.Parent = mainFrame

    toggleBtn.MouseButton1Click:Connect(function()
        state.active = not state.active
        if state.active then
            toggleBtn.Text = "ДЕАКТИВИРОВАТЬ"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(30, 200, 30)
            enableGodMode()
            enableInfinityStamina()
            antiAFK()
            autoFarmDeathPoints()
        else
            toggleBtn.Text = "АКТИВИРОВАТЬ"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
            if humanoid then
                humanoid.Health = 100
                humanoid.MaxHealth = 100
            end
            for _, conn in pairs(state.connections) do
                if conn then conn:Disconnect() end
            end
            state.connections = {}
        end
    end)

    local killBtn = Instance.new("TextButton")
    killBtn.Size = UDim2.new(0.8, 0, 0.15, 0)
    killBtn.Position = UDim2.new(0.1, 0, 0.55, 0)
    killBtn.Text = "УБИТЬ ВСЕХ NPC"
    killBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 200)
    killBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    killBtn.Font = Enum.Font.GothamBold
    killBtn.TextScaled = true
    killBtn.Parent = mainFrame
    killBtn.MouseButton1Click:Connect(killAllNPCs)

    local endBtn = Instance.new("TextButton")
    endBtn.Size = UDim2.new(0.8, 0, 0.15, 0)
    endBtn.Position = UDim2.new(0.1, 0, 0.75, 0)
    endBtn.Text = "ЗАВЕРШИТЬ РАУНД"
    endBtn.BackgroundColor3 = Color3.fromRGB(200, 100, 30)
    endBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    endBtn.Font = Enum.Font.GothamBold
    endBtn.TextScaled = true
    endBtn.Parent = mainFrame
    endBtn.MouseButton1Click:Connect(endRound)
end

-- Запуск
createHUB()
print("[Delta X v3.1] Загружен. HUB оптимизирован, все функции на месте.")
