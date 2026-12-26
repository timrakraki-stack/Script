local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- НАСТРОЙКИ
local Config = {
    ESP = false,
    ESPColor = Color3.fromRGB(0, 255, 100),
    ESPFillTransparency = 0.55,

    AimBot = false,
    AimKey = Enum.KeyCode.E,
    AimPart = "Head",
    AimSmoothness = 0.15,
    FOVRadius = 120,
    FOVVisible = true,
    FOVColor = Color3.fromRGB(0, 170, 255),
    FOVTransparency = 0.75,
    FOVThickness = 1,

    ShowFOVCircle = true,
    ShowFOVFilled = false,
    ShowFOVOutline = true,
    FOVSegments = 64,

    AimOnlyVisible = false,
    AimTeamCheck = true,
    AimUseMouse = false,

    Keybinds = {
        ToggleGUI = Enum.KeyCode.RightControl,
        ToggleESP = Enum.KeyCode.F1,
        ToggleAim = Enum.KeyCode.F2
    }
}

-- ПЕРЕМЕННЫЕ
local ESPConnections = {}
local AimConnection = nil
local FOVDrawing = nil
local GUIOpen = true

-- ОЧИСТКА ESP
local function clearESP()
    for _, c in ipairs(ESPConnections) do
        pcall(function() c:Disconnect() end)
    end
    ESPConnections = {}

    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            local hl = p.Character:FindFirstChild("ESP_HL")
            if hl then hl:Destroy() end
        end
    end
end

-- ДОБАВЛЕНИЕ ESP
local function addESP(plr)
    if plr == LocalPlayer then return end

    local function apply(char)
        if not char then return end
        local old = char:FindFirstChild("ESP_HL")
        if old then old:Destroy() end

        local hl = Instance.new("Highlight")
        hl.Name = "ESP_HL"
        hl.FillColor = Config.ESPColor
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.FillTransparency = Config.ESPFillTransparency
        hl.OutlineTransparency = 0
        hl.Adornee = char
        hl.Parent = char
    end

    if plr.Character then
        apply(plr.Character)
    end

    local c = plr.CharacterAdded:Connect(apply)
    table.insert(ESPConnections, c)
end

-- ВКЛЮЧИТЬ ESP
local function enableESP()
    for _, p in ipairs(Players:GetPlayers()) do
        addESP(p)
    end
    local c = Players.PlayerAdded:Connect(addESP)
    table.insert(ESPConnections, c)
end

-- ПОЛУЧИТЬ ЦЕЛЬ ДЛЯ AIMBOT
local function getTarget()
    local closest = nil
    local shortest = Config.FOVRadius
    local screenCenter = Camera.ViewportSize / 2

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        if Config.AimTeamCheck and plr.Team == LocalPlayer.Team then continue end

        local char = plr.Character
        if not char then continue end

        local part = char:FindFirstChild(Config.AimPart) or char:FindFirstChild("HumanoidRootPart")
        if not part then continue end

        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then continue end

        local dist = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
        if dist > shortest then continue end

        if Config.AimOnlyVisible then
            local ray = Ray.new(Camera.CFrame.Position, part.Position - Camera.CFrame.Position)
            local hit, hitPos = Workspace:FindPartOnRay(ray, LocalPlayer.Character)
            if hit and not hit:IsDescendantOf(char) then
                continue
            end
        end

        shortest = dist
        closest = part
    end

    return closest
end

-- ОБНОВЛЕНИЕ AIMBOT
local function updateAim()
    if not Config.AimBot then return end
    if not UserInputService:IsKeyDown(Config.AimKey) then return end

    local target = getTarget()
    if not target then return end

    local targetPos = target.Position
    local cameraPos = Camera.CFrame.Position
    local newCFrame = CFrame.new(cameraPos, targetPos)

    Camera.CFrame = Camera.CFrame:Lerp(newCFrame, Config.AimSmoothness)
end

-- FOV CIRCLE
local function createFOV()
    if FOVDrawing then
        pcall(function() FOVDrawing:Remove() end)
        FOVDrawing = nil
    end

    if not Config.ShowFOVCircle then return end

    local circle = Drawing.new("Circle")
    circle.Radius = Config.FOVRadius
    circle.Color = Config.FOVColor
    circle.Thickness = Config.FOVThickness
    circle.Transparency = Config.FOVTransparency
    circle.Filled = Config.ShowFOVFilled
    circle.NumSides = Config.FOVSegments
    circle.Visible = true

    FOVDrawing = circle
end

local function updateFOV()
    if not FOVDrawing then return end
    local center = Camera.ViewportSize / 2
    FOVDrawing.Position = center
    FOVDrawing.Radius = Config.FOVRadius
    FOVDrawing.Color = Config.FOVColor
    FOVDrawing.Thickness = Config.FOVThickness
    FOVDrawing.Transparency = Config.FOVTransparency
    FOVDrawing.Filled = Config.ShowFOVFilled
    FOVDrawing.Visible = Config.ShowFOVCircle
end

-- ЗАПУСК AIMBOT
local function startAim()
    if AimConnection then
        AimConnection:Disconnect()
        AimConnection = nil
    end
    if not Config.AimBot then return end

    AimConnection = RunService.RenderStepped:Connect(function()
        updateAim()
        updateFOV()
    end)
end

-- ИНИЦИАЛИЗАЦИЯ
createFOV()
startAim()

-- GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DeltaAimGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 560, 0, 460)
MainFrame.Position = UDim2.new(0.5, -280, 0.5, -230)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(0, 170, 255)
MainStroke.Thickness = 1.5
MainStroke.Parent = MainFrame

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 12)
TitleCorner.Parent = TitleBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -80, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "Delta Aimbot / ESP"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 40, 0, 40)
CloseButton.Position = UDim2.new(1, -40, 0, 0)
CloseButton.BackgroundTransparency = 1
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextSize = 18
CloseButton.Parent = TitleBar
CloseButton.MouseButton1Click:Connect(function()
    ScreenGui.Enabled = false
    GUIOpen = false
end)

local FloatingButton = Instance.new("TextButton")
FloatingButton.Size = UDim2.new(0, 52, 0, 52)
FloatingButton.Position = UDim2.new(0, 20, 0.5, -26)
FloatingButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
FloatingButton.Text = "AB"
FloatingButton.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatingButton.Font = Enum.Font.GothamBold
FloatingButton.TextSize = 18
FloatingButton.Parent = ScreenGui

local FloatCorner = Instance.new("UICorner")
FloatCorner.CornerRadius = UDim.new(1, 0)
FloatCorner.Parent = FloatingButton

FloatingButton.MouseButton1Click:Connect(function()
    GUIOpen = not GUIOpen
    ScreenGui.Enabled = GUIOpen
end)

-- DRAG GUI
local dragging = false
local dragInput = nil
local dragStart = nil
local startPos = nil

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

TitleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

-- ВКЛАДКИ
local TabsContainer = Instance.new("Frame")
TabsContainer.Size = UDim2.new(1, -30, 0, 35)
TabsContainer.Position = UDim2.new(0, 15, 0, 50)
TabsContainer.BackgroundTransparency = 1
TabsContainer.Parent = MainFrame

local TabList = Instance.new("UIListLayout")
TabList.FillDirection = Enum.FillDirection.Horizontal
TabList.Padding = UDim.new(0, 5)
TabList.Parent = TabsContainer

local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, -30, 1, -105)
ContentFrame.Position = UDim2.new(0, 15, 0, 90)
ContentFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
ContentFrame.BorderSizePixel = 0
ContentFrame.Parent = MainFrame

local ContentCorner = Instance.new("UICorner")
ContentCorner.CornerRadius = UDim.new(0, 8)
ContentCorner.Parent = ContentFrame

local ContentScroll = Instance.new("ScrollingFrame")
ContentScroll.Size = UDim2.new(1, 0, 1, 0)
ContentScroll.BackgroundTransparency = 1
ContentScroll.ScrollBarThickness = 4
ContentScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 170, 255)
ContentScroll.Parent = ContentFrame

local ScrollLayout = Instance.new("UIListLayout")
ScrollLayout.Padding = UDim.new(0, 8)
ScrollLayout.Parent = ContentScroll

-- ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ UI
local function makeTab(name)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 110, 0, 32)
    b.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    b.Text = name
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.Gotham
    b.TextSize = 13
    b.Parent = TabsContainer

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b

    return b
end

local function makeToggle(text, callback, defaultValue)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -10, 0, 34)
    row.BackgroundTransparency = 1
    row.Parent = ContentScroll

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 300, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(230, 230, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 50, 0, 24)
    btn.Position = UDim2.new(1, -50, 0.5, -12)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    btn.Text = defaultValue and "ON" or "OFF"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = row

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn

    local state = defaultValue

    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = state and "ON" or "OFF"
        btn.BackgroundColor3 = state and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(60, 60, 70)
        callback(state)
    end)
end

local function makeSlider(text, min, max, default, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -10, 0, 54)
    row.BackgroundTransparency = 1
    row.Parent = ContentScroll

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 20)
    label.BackgroundTransparency = 1
    label.Text = text .. ": " .. tostring(default)
    label.TextColor3 = Color3.fromRGB(230, 230, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -10, 0, 8)
    track.Position = UDim2.new(0, 0, 0, 28)
    track.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    track.BorderSizePixel = 0
    track.Parent = row

    local tCorner = Instance.new("UICorner")
    tCorner.CornerRadius = UDim.new(1, 0)
    tCorner.Parent = track

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    fill.BorderSizePixel = 0
    fill.Parent = track

    local fCorner = Instance.new("UICorner")
    fCorner.CornerRadius = UDim.new(1, 0)
    fCorner.Parent = fill

    local draggingSlider = false

    local function updateSlider(input)
        local pos = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local val = min + (max - min) * pos
        fill.Size = UDim2.new(pos, 0, 1, 0)
        label.Text = text .. ": " .. string.format("%.2f", val)
        callback(val)
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = true
            updateSlider(input)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateSlider(input)
        end
    end)
end

local function makeDropdown(text, options, default, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -10, 0, 34)
    row.BackgroundTransparency = 1
    row.Parent = ContentScroll

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 200, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(230, 230, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 140, 0, 26)
    btn.Position = UDim2.new(1, -140, 0.5, -13)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    btn.Text = default
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.Parent = row

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn

    local idx = 1
    for i, opt in ipairs(options) do
        if opt == default then idx = i break end
    end

    btn.MouseButton1Click:Connect(function()
        idx = idx % #options + 1
        btn.Text = options[idx]
        callback(options[idx])
    end)
end

-- ВКЛАДКИ
local Tabs = {
    ESP = Instance.new("Frame"),
    Aimbot = Instance.new("Frame"),
    FOV = Instance.new("Frame")
}

for name, frame in pairs(Tabs) do
    frame.Size = UDim2.new(1, -10, 1, -10)
    frame.Position = UDim2.new(0, 5, 0, 5)
    frame.BackgroundTransparency = 1
    frame.Parent = ContentScroll
end

local function switchTab(tab)
    for name, frame in pairs(Tabs) do
        frame.Visible = (name == tab)
    end
end

local ESPTabBtn = makeTab("ESP")
local AimTabBtn = makeTab("Aimbot")
local FOVTabBtn = makeTab("FOV")

ESPTabBtn.MouseButton1Click:Connect(function() switchTab("ESP") end)
AimTabBtn.MouseButton1Click:Connect(function() switchTab("Aimbot") end)
FOVTabBtn.MouseButton1Click:Connect(function() switchTab("FOV") end)

-- ESP TAB
makeToggle("ESP Вкл/Выкл", function(state)
    Config.ESP = state
    if state then enableESP() else clearESP() end
end, Config.ESP)

makeSlider("Прозрачность ESP", 0, 1, Config.ESPFillTransparency, function(val)
    Config.ESPFillTransparency = val
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            local hl = p.Character:FindFirstChild("ESP_HL")
            if hl then hl.FillTransparency = val end
        end
    end
end)

makeToggle("Team Check", function(state)
    Config.AimTeamCheck = state
end, Config.AimTeamCheck)

makeToggle("Aim Only Visible", function(state)
    Config.AimOnlyVisible = state
end, Config.AimOnlyVisible)

makeToggle("Show FOV", function(state)
    Config.ShowFOVCircle = state
    if state then
        if not FOVDrawing then createFOV() end
    else
        if FOVDrawing then FOVDrawing.Visible = false end
    end
end, Config.ShowFOVCircle)

makeDropdown("Aim Part", {"Head", "HumanoidRootPart", "UpperTorso"}, Config.AimPart, function(val)
    Config.AimPart = val
end)

makeSlider("FOV Radius", 20, 500, Config.FOVRadius, function(val)
    Config.FOVRadius = val
    if FOVDrawing then FOVDrawing.Radius = val end
end)

-- AIMBOT TAB
makeToggle("Aimbot", function(state)
    Config.AimBot = state
    if state then startAim() else if AimConnection then AimConnection:Disconnect(); AimConnection = nil end end
end, Config.AimBot)

makeSlider("Smoothness", 0.01, 1, Config.AimSmoothness, function(val)
    Config.AimSmoothness = val
end)

-- FOV TAB
makeToggle("FOV Circle", function(state)
    Config.ShowFOVCircle = state
    if state then
        if not FOVDrawing then createFOV() end
    else
        if FOVDrawing then FOVDrawing.Visible = false end
    end
end, Config.ShowFOVCircle)

makeToggle("FOV Filled", function(state)
    Config.ShowFOVFilled = state
    if FOVDrawing then FOVDrawing.Filled = state end
end, Config.ShowFOVFilled)

makeSlider("FOV Thickness", 1, 10, Config.FOVThickness, function(val)
    Config.FOVThickness = val
end)

makeSlider("FOV Transparency", 0, 1, Config.FOVTransparency, function(val)
    Config.FOVTransparency = val
end)

-- ПЕРЕКЛЮЧАТЕЛИ С КЛАВИАТУРЫ
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Config.Keybinds.ToggleESP then
        Config.ESP = not Config.ESP
        if Config.ESP then enableESP() else clearESP() end
    end

    if input.KeyCode == Config.Keybinds.ToggleAim then
        Config.AimBot = not Config.AimBot
        if Config.AimBot then startAim() else
            if AimConnection then AimConnection:Disconnect(); AimConnection = nil end
        end
    end
end)

-- FOV на экране
RunService.RenderStepped:Connect(function()
    updateFOV()
end)

switchTab("ESP")
