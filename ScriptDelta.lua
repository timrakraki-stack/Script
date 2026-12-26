--[[
    Delta Executor Script
    ESP + GUI
    Работает через loadstring с GitHub
--]]

-- ========== СЕРВИСЫ ==========
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- ========== НАСТРОЙКИ ==========
local ESP = {
    Enabled = false,
    ShowNames = true,
    ShowDistance = true,
    ShowHealth = true,
    BoxColor = Color3.fromRGB(255, 0, 0),
    TextColor = Color3.fromRGB(255, 255, 255),
    MaxDistance = 2000,
    TeamCheck = false
}

local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "DeltaESP"
ESPFolder.Parent = CoreGui

-- ========== ФУНКЦИИ ESP ==========
local function createBox(player)
    local box = Drawing.new("Square")
    box.Thickness = 1
    box.Filled = false
    box.Color = ESP.BoxColor
    box.Transparency = 1
    box.Visible = false
    return box
end

local function createName(player)
    local text = Drawing.new("Text")
    text.Size = 14
    text.Center = true
    text.Outline = true
    text.Color = ESP.TextColor
    text.Transparency = 1
    text.Visible = false
    return text
end

local function createDistance(player)
    local text = Drawing.new("Text")
    text.Size = 12
    text.Center = true
    text.Outline = true
    text.Color = Color3.fromRGB(0, 255, 0)
    text.Transparency = 1
    text.Visible = false
    return text
end

local function createHealthBar(player)
    local bar = Drawing.new("Square")
    bar.Thickness = 1
    bar.Filled = true
    bar.Color = Color3.fromRGB(0, 255, 0)
    bar.Transparency = 1
    bar.Visible = false
    return bar
end

local ESPData = {}

local function addPlayer(player)
    if player == LocalPlayer then return end
    if ESPData[player] then return end

    ESPData[player] = {
        Box = createBox(player),
        Name = createName(player),
        Distance = createDistance(player),
        HealthBar = createHealthBar(player)
    }
end

local function removePlayer(player)
    if ESPData[player] then
        for _, obj in pairs(ESPData[player]) do
            obj:Remove()
        end
        ESPData[player] = nil
    end
end

local function getCharacterParts(player)
    local char = player.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return nil end
    return char, hrp, hum
end

-- ========== ОБНОВЛЕНИЕ ESP ==========
local function updateESP()
    if not ESP.Enabled then
        for _, data in pairs(ESPData) do
            for _, obj in pairs(data) do
                obj.Visible = false
            end
        end
        return
    end

    local camera = workspace.CurrentCamera
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    for player, data in pairs(ESPData) do
        local char, hrp, hum = getCharacterParts(player)

        if not char or not hrp or hum.Health <= 0 then
            for _, obj in pairs(data) do
                obj.Visible = false
            end
            continue
        end

        -- Team Check
        if ESP.TeamCheck and player.Team == LocalPlayer.Team then
            for _, obj in pairs(data) do
                obj.Visible = false
            end
            continue
        end

        local distance = (myRoot.Position - hrp.Position).Magnitude
        if distance > ESP.MaxDistance then
            for _, obj in pairs(data) do
                obj.Visible = false
            end
            continue
        end

        local screenPos, onScreen = camera:WorldToViewportPoint(hrp.Position)
        if not onScreen then
            for _, obj in pairs(data) do
                obj.Visible = false
            end
            continue
        end

        -- Размер бокса зависит от расстояния
        local scale = 1 / (screenPos.Z * math.tan(math.rad(camera.FieldOfView * 0.5)))
        local height = math.abs(hrp.Size.Y * scale) * 2
        local width = height * 0.6

        local topLeft = Vector2.new(screenPos.X - width / 2, screenPos.Y - height / 2)

        -- Box
        data.Box.Size = Vector2.new(width, height)
        data.Box.Position = topLeft
        data.Box.Color = ESP.BoxColor
        data.Box.Visible = true

        -- Name
        if ESP.ShowNames then
            data.Name.Text = player.Name
            data.Name.Position = Vector2.new(screenPos.X, topLeft.Y - 18)
            data.Name.Visible = true
        else
            data.Name.Visible = false
        end

        -- Distance
        if ESP.ShowDistance then
            data.Distance.Text = string.format("[%d studs]", math.floor(distance))
            data.Distance.Position = Vector2.new(screenPos.X, topLeft.Y + height + 2)
            data.Distance.Visible = true
        else
            data.Distance.Visible = false
        end

        -- Health bar
        if ESP.ShowHealth then
            local hp = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
            data.HealthBar.Size = Vector2.new(3, height * hp)
            data.HealthBar.Position = Vector2.new(topLeft.X - 6, topLeft.Y + height * (1 - hp))
            data.HealthBar.Color = Color3.fromRGB(255 * (1 - hp), 255 * hp, 0)
            data.HealthBar.Visible = true
        else
            data.HealthBar.Visible = false
        end
    end
end

-- ========== ПОДКЛЮЧЕНИЕ ИГРОКОВ ==========
for _, player in ipairs(Players:GetPlayers()) do
    addPlayer(player)
end

Players.PlayerAdded:Connect(addPlayer)
Players.PlayerRemoving:Connect(removePlayer)

-- ========== GUI ==========
local function buildGUI()
    -- Удаляем старый GUI если есть
    local old = CoreGui:FindFirstChild("DeltaESP_GUI")
    if old then old:Destroy() end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "DeltaESP_GUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = CoreGui

    -- Плавающая кнопка
    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Name = "ToggleBtn"
    ToggleBtn.Size = UDim2.new(0, 60, 0, 60)
    ToggleBtn.Position = UDim2.new(0, 20, 0.5, -30)
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    ToggleBtn.BackgroundTransparency = 0.1
    ToggleBtn.BorderSizePixel = 0
    ToggleBtn.Text = "ESP"
    ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ToggleBtn.TextSize = 16
    ToggleBtn.Font = Enum.Font.GothamBold
    ToggleBtn.AutoButtonColor = false
    ToggleBtn.Parent = ScreenGui
    Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

    -- Основная панель
    local Panel = Instance.new("Frame")
    Panel.Name = "Panel"
    Panel.Size = UDim2.new(0, 260, 0, 340)
    Panel.Position = UDim2.new(0.5, -130, 0.5, -170)
    Panel.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    Panel.BackgroundTransparency = 0.05
    Panel.BorderSizePixel = 0
    Panel.Visible = false
    Panel.Parent = ScreenGui
    Instance.new("UICorner", Panel).CornerRadius = UDim.new(0, 10)

    -- Заголовок
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 40)
    Title.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    Title.BorderSizePixel = 0
    Title.Text = "🎯 Delta ESP"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextSize = 18
    Title.Font = Enum.Font.GothamBold
    Title.Parent = Panel
    Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 10)

    -- Кнопка закрытия
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 30, 0, 30)
    CloseBtn.Position = UDim2.new(1, -35, 0, 5)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    CloseBtn.BorderSizePixel = 0
    CloseBtn.Text = "✕"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseBtn.TextSize = 14
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.Parent = Title
    Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(1, 0)

    -- Функция создания переключателя
    local function createToggle(text, yPos, callback, initialState)
        local Frame = Instance.new("Frame")
        Frame.Size = UDim2.new(1, -20, 0, 35)
        Frame.Position = UDim2.new(0, 10, 0, yPos)
        Frame.BackgroundTransparency = 1
        Frame.Parent = Panel

        local Label = Instance.new("TextLabel")
        Label.Size = UDim2.new(0.7, 0, 1, 0)
        Label.BackgroundTransparency = 1
        Label.Text = text
        Label.TextColor3 = Color3.fromRGB(220, 220, 220)
        Label.TextSize = 14
        Label.Font = Enum.Font.Gotham
        Label.TextXAlignment = Enum.TextXAlignment.Left
        Label.Parent = Frame

        local Toggle = Instance.new("TextButton")
        Toggle.Size = UDim2.new(0, 50, 0, 24)
        Toggle.Position = UDim2.new(1, -50, 0.5, -12)
        Toggle.BackgroundColor3 = initialState and Color3.fromRGB(0, 180, 80) or Color3.fromRGB(60, 60, 80)
        Toggle.BorderSizePixel = 0
        Toggle.Text = initialState and "ON" or "OFF"
        Toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
        Toggle.TextSize = 12
        Toggle.Font = Enum.Font.GothamBold
        Toggle.Parent = Frame
        Instance.new("UICorner", Toggle).CornerRadius = UDim.new(1, 0)

        local state = initialState
        Toggle.MouseButton1Click:Connect(function()
            state = not state
            Toggle.BackgroundColor3 = state and Color3.fromRGB(0, 180, 80) or Color3.fromRGB(60, 60, 80)
            Toggle.Text = state and "ON" or "OFF"
            callback(state)
        end)
    end

    createToggle("ESP Включен", 50, function(v) ESP.Enabled = v end, ESP.Enabled)
    createToggle("Показывать имена", 90, function(v) ESP.ShowNames = v end, ESP.ShowNames)
    createToggle("Показывать дистанцию", 130, function(v) ESP.ShowDistance = v end, ESP.ShowDistance)
    createToggle("Показывать здоровье", 170, function(v) ESP.ShowHealth = v end, ESP.ShowHealth)
    createToggle("Team Check", 210, function(v) ESP.TeamCheck = v end, ESP.TeamCheck)

    -- Ползунок дистанции
    local DistLabel = Instance.new("TextLabel")
    DistLabel.Size = UDim2.new(1, -20, 0, 25)
    DistLabel.Position = UDim2.new(0, 10, 0, 250)
    DistLabel.BackgroundTransparency = 1
    DistLabel.Text = "Макс. дистанция: " .. ESP.MaxDistance
    DistLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    DistLabel.TextSize = 14
    DistLabel.Font = Enum.Font.Gotham
    DistLabel.TextXAlignment = Enum.TextXAlignment.Left
    DistLabel.Parent = Panel

    local SliderBtn = Instance.new("TextButton")
    SliderBtn.Size = UDim2.new(1, -20, 0, 30)
    SliderBtn.Position = UDim2.new(0, 10, 0, 280)
    SliderBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    SliderBtn.BorderSizePixel = 0
    SliderBtn.Text = "Изменить (+200)"
    SliderBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    SliderBtn.TextSize = 14
    SliderBtn.Font = Enum.Font.GothamBold
    SliderBtn.Parent = Panel
    Instance.new("UICorner", SliderBtn).CornerRadius = UDim.new(0, 6)

    SliderBtn.MouseButton1Click:Connect(function()
        ESP.MaxDistance = ESP.MaxDistance + 200
        if ESP.MaxDistance > 5000 then ESP.MaxDistance = 500 end
        DistLabel.Text = "Макс. дистанция: " .. ESP.MaxDistance
    end)

    -- Логика кнопки
    local panelOpen = false
    ToggleBtn.MouseButton1Click:Connect(function()
        panelOpen = not panelOpen
        Panel.Visible = panelOpen
        ToggleBtn.BackgroundColor3 = panelOpen and Color3.fromRGB(0, 150, 200) or Color3.fromRGB(30, 30, 40)
    end)

    CloseBtn.MouseButton1Click:Connect(function()
        panelOpen = false
        Panel.Visible = false
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    end)

    -- Перетаскивание GUI
    local dragging, dragInput, dragStart, startPos

    local function makeDraggable(frame)
        frame.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = frame.Position

                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)

        frame.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                dragInput = input
            end
        end)

        game:GetService("UserInputService").InputChanged:Connect(function(input)
            if input == dragInput and dragging then
                local delta = input.Position - dragStart
                frame.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end)
    end

    makeDraggable(Panel)
end

buildGUI()

-- ========== ГЛАВНЫЙ ЦИКЛ ==========
RunService.RenderStepped:Connect(updateESP)

-- ========== ОЧИСТКА ==========
LocalPlayer.OnTeleport:Connect(function()
    for _, data in pairs(ESPData) do
        for _, obj in pairs(data) do
            obj:Remove()
        end
    end
end)

print("[Delta ESP] Загружено успешно ✅")
