local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Config = {
    ESP = false,
    ESPColor = Color3.fromRGB(0, 255, 100),
    ESPOutlineColor = Color3.fromRGB(255, 255, 255),
    ESPFillTransparency = 0.55,
    ESPOutlineTransparency = 0,
    AimBot = false,
    AimKey = Enum.KeyCode.E,
    AimPart = "Head",
    AimSmoothness = 0.15,
    AimTeamCheck = true,
    AimOnlyVisible = false,
    SilentAim = false,
    SilentAimKey = Enum.KeyCode.Q,
    SilentAimPart = "Head",
    SilentAimTeamCheck = true,
    FOVRadius = 120,
    FOVVisible = true,
    FOVColor = Color3.fromRGB(0, 170, 255),
    FOVTransparency = 0.75,
    FOVThickness = 1,
    ShowFOVCircle = true,
    ShowFOVFilled = false,
    ShowFOVOutline = true,
    FOVSegments = 64
}

local ESPConnections = {}
local AimConnection = nil
local SilentConnection = nil
local FOVDrawing = nil
local GUIOpen = true

local function clearESP()
    for _, c in ipairs(ESPConnections) do pcall(function() c:Disconnect() end) end
    ESPConnections = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            local hl = p.Character:FindFirstChild("ESP_HL")
            if hl then hl:Destroy() end
        end
    end
end

local function addESP(plr)
    if plr == LocalPlayer then return end
    local function apply(char)
        if not char then return end
        local old = char:FindFirstChild("ESP_HL")
        if old then old:Destroy() end
        local hl = Instance.new("Highlight")
        hl.Name = "ESP_HL"
        hl.FillColor = Config.ESPColor
        hl.OutlineColor = Config.ESPOutlineColor
        hl.FillTransparency = Config.ESPFillTransparency
        hl.OutlineTransparency = Config.ESPOutlineTransparency
        hl.Adornee = char
        hl.Parent = char
    end
    if plr.Character then apply(plr.Character) end
    table.insert(ESPConnections, plr.CharacterAdded:Connect(apply))
end

local function enableESP()
    for _, p in ipairs(Players:GetPlayers()) do addESP(p) end
    table.insert(ESPConnections, Players.PlayerAdded:Connect(addESP))
end

local function updateESPProperties()
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            local hl = p.Character:FindFirstChild("ESP_HL")
            if hl then
                hl.FillColor = Config.ESPColor
                hl.OutlineColor = Config.ESPOutlineColor
                hl.FillTransparency = Config.ESPFillTransparency
                hl.OutlineTransparency = Config.ESPOutlineTransparency
            end
        end
    end
end

local function getTarget(partName, teamCheck, onlyVisible)
    local closest, shortest = nil, Config.FOVRadius
    local center = Camera.ViewportSize / 2
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        if teamCheck and plr.Team == LocalPlayer.Team then continue end
        local char = plr.Character
        if not char then continue end
        local part = char:FindFirstChild(partName) or char:FindFirstChild("HumanoidRootPart")
        if not part then continue end
        local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then continue end
        local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
        if dist > shortest then continue end
        if onlyVisible then
            local ray = Ray.new(Camera.CFrame.Position, part.Position - Camera.CFrame.Position)
            local hit = Workspace:FindPartOnRay(ray, LocalPlayer.Character)
            if hit and not hit:IsDescendantOf(char) then continue end
        end
        shortest, closest = dist, part
    end
    return closest
end

local function updateAim()
    if not Config.AimBot or not UserInputService:IsKeyDown(Config.AimKey) then return end
    local target = getTarget(Config.AimPart, Config.AimTeamCheck, Config.AimOnlyVisible)
    if not target then return end
    local newCFrame = CFrame.new(Camera.CFrame.Position, target.Position)
    Camera.CFrame = Camera.CFrame:Lerp(newCFrame, Config.AimSmoothness)
end

local function startAim()
    if AimConnection then AimConnection:Disconnect(); AimConnection = nil end
    AimConnection = RunService.RenderStepped:Connect(updateAim)
end

local function startSilent()
    if SilentConnection then SilentConnection:Disconnect(); SilentConnection = nil end
    SilentConnection = RunService.RenderStepped:Connect(function()
        if not Config.SilentAim or not UserInputService:IsKeyDown(Config.SilentAimKey) then return end
        local target = getTarget(Config.SilentAimPart, Config.SilentAimTeamCheck, false)
        if not target then return end
        local old = Camera.CFrame
        Camera.CFrame = CFrame.new(old.Position, target.Position)
        RunService.RenderStepped:Wait()
        Camera.CFrame = old
    end)
end

local function createFOV()
    if FOVDrawing then pcall(function() FOVDrawing:Remove() end); FOVDrawing = nil end
    if not Config.ShowFOVCircle then return end
    local c = Drawing.new("Circle")
    c.Radius = Config.FOVRadius
    c.Color = Config.FOVColor
    c.Thickness = Config.FOVThickness
    c.Transparency = Config.FOVTransparency
    c.Filled = Config.ShowFOVFilled
    c.NumSides = Config.FOVSegments
    c.Visible = true
    FOVDrawing = c
end

local function updateFOV()
    if not FOVDrawing then return end
    FOVDrawing.Position = Camera.ViewportSize / 2
    FOVDrawing.Radius = Config.FOVRadius
    FOVDrawing.Color = Config.FOVColor
    FOVDrawing.Thickness = Config.FOVThickness
    FOVDrawing.Transparency = Config.FOVTransparency
    FOVDrawing.Filled = Config.ShowFOVFilled
    FOVDrawing.Visible = Config.ShowFOVCircle
end

createFOV()

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DeltaAimGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 580, 0, 480)
MainFrame.Position = UDim2.new(0.5, -290, 0.5, -240)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)
local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Color3.fromRGB(0, 170, 255)
MainStroke.Thickness = 1.5

local TitleBar = Instance.new("Frame", MainFrame)
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
TitleBar.BorderSizePixel = 0
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel", TitleBar)
Title.Size = UDim2.new(1, -80, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "Delta Combat / Visual"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.TextXAlignment = Enum.TextXAlignment.Left

local CloseButton = Instance.new("TextButton", TitleBar)
CloseButton.Size = UDim2.new(0, 40, 0, 40)
CloseButton.Position = UDim2.new(1, -40, 0, 0)
CloseButton.BackgroundTransparency = 1
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextSize = 18
CloseButton.MouseButton1Click:Connect(function()
    ScreenGui.Enabled = false
    GUIOpen = false
end)

local FloatingButton = Instance.new("TextButton", ScreenGui)
FloatingButton.Size = UDim2.new(0, 52, 0, 52)
FloatingButton.Position = UDim2.new(0, 20, 0.5, -26)
FloatingButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
FloatingButton.Text = "AB"
FloatingButton.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatingButton.Font = Enum.Font.GothamBold
FloatingButton.TextSize = 18
Instance.new("UICorner", FloatingButton).CornerRadius = UDim.new(1, 0)
FloatingButton.MouseButton1Click:Connect(function()
    GUIOpen = not GUIOpen
    ScreenGui.Enabled = GUIOpen
end)

local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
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
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local TabsContainer = Instance.new("Frame", MainFrame)
TabsContainer.Size = UDim2.new(1, -30, 0, 35)
TabsContainer.Position = UDim2.new(0, 15, 0, 50)
TabsContainer.BackgroundTransparency = 1
local TabList = Instance.new("UIListLayout", TabsContainer)
TabList.FillDirection = Enum.FillDirection.Horizontal
TabList.Padding = UDim.new(0, 5)

local ContentFrame = Instance.new("Frame", MainFrame)
ContentFrame.Size = UDim2.new(1, -30, 1, -105)
ContentFrame.Position = UDim2.new(0, 15, 0, 90)
ContentFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
ContentFrame.BorderSizePixel = 0
Instance.new("UICorner", ContentFrame).CornerRadius = UDim.new(0, 8)

local ContentScroll = Instance.new("ScrollingFrame", ContentFrame)
ContentScroll.Size = UDim2.new(1, 0, 1, 0)
ContentScroll.BackgroundTransparency = 1
ContentScroll.ScrollBarThickness = 4
ContentScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 170, 255)
local ScrollLayout = Instance.new("UIListLayout", ContentScroll)
ScrollLayout.Padding = UDim.new(0, 8)

local function makeTab(name)
    local b = Instance.new("TextButton", TabsContainer)
    b.Size = UDim2.new(0, 110, 0, 32)
    b.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    b.Text = name
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.Gotham
    b.TextSize = 13
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local function makeToggle(text, callback, defaultValue)
    local row = Instance.new("Frame", ContentScroll)
    row.Size = UDim2.new(1, -10, 0, 34)
    row.BackgroundTransparency = 1
    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(0, 350, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(230, 230, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    local btn = Instance.new("TextButton", row)
    btn.Size = UDim2.new(0, 50, 0, 24)
    btn.Position = UDim2.new(1, -50, 0.5, -12)
    btn.BackgroundColor3 = defaultValue and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(60, 60, 70)
    btn.Text = defaultValue and "ON" or "OFF"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local state = defaultValue
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = state and "ON" or "OFF"
        btn.BackgroundColor3 = state and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(60, 60, 70)
        callback(state)
    end)
end

local function makeSlider(text, min, max, default, callback)
    local row = Instance.new("Frame", ContentScroll)
    row.Size = UDim2.new(1, -10, 0, 54)
    row.BackgroundTransparency = 1
    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(1, 0, 0, 20)
    label.BackgroundTransparency = 1
    label.Text = text .. ": " .. tostring(default)
    label.TextColor3 = Color3.fromRGB(230, 230, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    local track = Instance.new("Frame", row)
    track.Size = UDim2.new(1, -10, 0, 8)
    track.Position = UDim2.new(0, 0, 0, 28)
    track.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    track.BorderSizePixel = 0
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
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
    local row = Instance.new("Frame", ContentScroll)
    row.Size = UDim2.new(1, -10, 0, 34)
    row.BackgroundTransparency = 1
    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(0, 200, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(230, 230, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    local btn = Instance.new("TextButton", row)
    btn.Size = UDim2.new(0, 140, 0, 26)
    btn.Position = UDim2.new(1, -140, 0.5, -13)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    btn.Text = default
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local idx = 1
    for i, opt in ipairs(options) do if opt == default then idx = i break end end
    btn.MouseButton1Click:Connect(function()
        idx = idx % #options + 1
        btn.Text = options[idx]
        callback(options[idx])
    end)
end

local Tabs = {
    Combat = Instance.new("Frame"),
    Visual = Instance.new("Frame"),
    Setting = Instance.new("Frame")
}
for _, frame in pairs(Tabs) do
    frame.Size = UDim2.new(1, -10, 1, -10)
    frame.Position = UDim2.new(0, 5, 0, 5)
    frame.BackgroundTransparency = 1
    frame.Parent = ContentScroll
end

local function switchTab(tab)
    for name, frame in pairs(Tabs) do frame.Visible = (name == tab) end
end

local CombatTabBtn = makeTab("Combat")
local VisualTabBtn = makeTab("Visual")
local SettingTabBtn = makeTab("Setting")

CombatTabBtn.MouseButton1Click:Connect(function() switchTab("Combat") end)
VisualTabBtn.MouseButton1Click:Connect(function() switchTab("Visual") end)
SettingTabBtn.MouseButton1Click:Connect(function() switchTab("Setting") end)

local function createGearButton(parent, onClick)
    local g = Instance.new("TextButton", parent)
    g.Size = UDim2.new(0, 24, 0, 24)
    g.Position = UDim2.new(1, -24, 0.5, -12)
    g.BackgroundTransparency = 1
    g.Text = "⚙"
    g.TextColor3 = Color3.fromRGB(180, 180, 180)
    g.TextSize = 16
    g.MouseButton1Click:Connect(onClick)
    return g
end

local function createConfigPanel(titleText, parent)
    local panel = Instance.new("Frame", parent)
    panel.Size = UDim2.new(0, 300, 0, 0)
    panel.Position = UDim2.new(1, 10, 0, 0)
    panel.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    panel.BorderSizePixel = 0
    panel.ClipsDescendants = true
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 8)

    local header = Instance.new("TextLabel", panel)
    header.Size = UDim2.new(1, -10, 0, 30)
    header.Position = UDim2.new(0, 10, 0, 5)
    header.BackgroundTransparency = 1
    header.Text = titleText
    header.TextColor3 = Color3.fromRGB(0, 170, 255)
    header.Font = Enum.Font.GothamBold
    header.TextSize = 14
    header.TextXAlignment = Enum.TextXAlignment.Left

    local list = Instance.new("Frame", panel)
    list.Size = UDim2.new(1, -20, 0, 0)
    list.Position = UDim2.new(0, 10, 0, 40)
    list.BackgroundTransparency = 1
    local layout = Instance.new("UIListLayout", list)
    layout.Padding = UDim.new(0, 8)

    panel.Visible = false

    local open = false
    local function toggle()
        open = not open
        panel.Visible = true
        local targetHeight = open and 240 or 0
        panel:TweenSize(UDim2.new(0, 300, 0, targetHeight), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.25, true)
        if not open then
            task.delay(0.25, function() panel.Visible = false end)
        end
    end

    return panel, list, toggle
end

-- COMBAT
local combatFrame = Tabs.Combat
local combatRowAim = Instance.new("Frame", combatFrame)
combatRowAim.Size = UDim2.new(1, -10, 0, 44)
combatRowAim.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
combatRowAim.BorderSizePixel = 0
Instance.new("UICorner", combatRowAim).CornerRadius = UDim.new(0, 6)

local aimLabel = Instance.new("TextLabel", combatRowAim)
aimLabel.Size = UDim2.new(0.5, 0, 1, 0)
aimLabel.Position = UDim2.new(0, 10, 0, 0)
aimLabel.BackgroundTransparency = 1
aimLabel.Text = "AimBot"
aimLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
aimLabel.Font = Enum.Font.GothamBold
aimLabel.TextSize = 13
aimLabel.TextXAlignment = Enum.TextXAlignment.Left

local aimToggle = Instance.new("TextButton", combatRowAim)
aimToggle.Size = UDim2.new(0, 50, 0, 24)
aimToggle.Position = UDim2.new(1, -130, 0.5, -12)
aimToggle.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
aimToggle.Text = "OFF"
aimToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
aimToggle.Font = Enum.Font.GothamBold
aimToggle.TextSize = 12
Instance.new("UICorner", aimToggle).CornerRadius = UDim.new(0, 6)

local aimPanel, aimList, aimGearToggle = createConfigPanel("AimBot Settings", MainFrame)
local aimGear = createGearButton(combatRowAim, aimGearToggle)

local aimState = false
aimToggle.MouseButton1Click:Connect(function()
    aimState = not aimState
    aimToggle.Text = aimState and "ON" or "OFF"
    aimToggle.BackgroundColor3 = aimState and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(60, 60, 70)
    Config.AimBot = aimState
    if aimState then startAim() else if AimConnection then AimConnection:Disconnect(); AimConnection = nil end end
end)

local function addPanelSlider(parentList, text, min, max, default, callback)
    local row = Instance.new("Frame", parentList)
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundTransparency = 1

    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(1, 0, 0, 18)
    label.BackgroundTransparency = 1
    label.Text = text .. ": " .. string.format("%.0f", default)
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left

    local track = Instance.new("Frame", row)
    track.Size = UDim2.new(1, 0, 0, 6)
    track.Position = UDim2.new(0, 0, 0, 24)
    track.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    track.BorderSizePi    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local dragging = false
    local function upd(input)
        local p = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local v = min + (max - min) * p
        fill.Size = UDim2.new(p, 0, 1, 0)
        label.Text = text .. ": " .. string.format("%.0f", v)
        callback(v)
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            upd(input)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            upd(input)
        end
    end)
end

addPanelSlider(aimList, "FOV Radius", 15, 360, Config.FOVRadius, function(v)
    Config.FOVRadius = v
    if FOVDrawing then FOVDrawing.Radius = v end
end)

local smoothRow = Instance.new("Frame", aimList)
smoothRow.Size = UDim2.new(1, 0, 0, 44)
smoothRow.BackgroundTransparency = 1
local smoothLabel = Instance.new("TextLabel", smoothRow)
smoothLabel.Size = UDim2.new(1, 0, 0, 18)
smoothLabel.BackgroundTransparency = 1
smoothLabel.Text = "Smoothness: " .. tostring(Config.AimSmoothness)
smoothLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
smoothLabel.Font = Enum.Font.Gotham
smoothLabel.TextSize = 12
smoothLabel.TextXAlignment = Enum.TextXAlignment.Left
local smoothTrack = Instance.new("Frame", smoothRow)
smoothTrack.Size = UDim2.new(1, 0, 0, 6)
smoothTrack.Position = UDim2.new(0, 0, 0, 24)
smoothTrack.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
smoothTrack.BorderSizePixel = 0
Instance.new("UICorner", smoothTrack).CornerRadius = UDim.new(1, 0)
local smoothFill = Instance.new("Frame", smoothTrack)
smoothFill.Size = UDim2.new(Config.AimSmoothness, 0, 1, 0)
smoothFill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
smoothFill.BorderSizePixel = 0
Instance.new("UICorner", smoothFill).CornerRadius = UDim.new(1, 0)
local dragSmooth = false
smoothTrack.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragSmooth = true
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragSmooth = false end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragSmooth and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local p = math.clamp((input.Position.X - smoothTrack.AbsolutePosition.X) / smoothTrack.AbsoluteSize.X, 0.01, 1)
        Config.AimSmoothness = p
        smoothFill.Size = UDim2.new(p, 0, 1, 0)
        smoothLabel.Text = "Smoothness: " .. string.format("%.2f", p)
    end
end)

-- SILENT AIM
local combatRowSilent = Instance.new("Frame", combatFrame)
combatRowSilent.Size = UDim2.new(1, -10, 0, 44)
combatRowSilent.Position = UDim2.new(0, 0, 0, 52)
combatRowSilent.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
combatRowSilent.BorderSizePixel = 0
Instance.new("UICorner", combatRowSilent).CornerRadius = UDim.new(0, 6)

local silentLabel = Instance.new("TextLabel", combatRowSilent)
silentLabel.Size = UDim2.new(0.5, 0, 1, 0)
silentLabel.Position = UDim2.new(0, 10, 0, 0)
silentLabel.BackgroundTransparency = 1
silentLabel.Text = "SilentAim"
silentLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
silentLabel.Font = Enum.Font.GothamBold
silentLabel.TextSize = 13
silentLabel.TextXAlignment = Enum.TextXAlignment.Left

local silentToggle = Instance.new("TextButton", combatRowSilent)
silentToggle.Size = UDim2.new(0, 50, 0, 24)
silentToggle.Position = UDim2.new(1, -130, 0.5, -12)
silentToggle.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
silentToggle.Text = "OFF"
silentToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
silentToggle.Font = Enum.Font.GothamBold
silentToggle.TextSize = 12
Instance.new("UICorner", silentToggle).CornerRadius = UDim.new(0, 6)

local silentPanel, silentList, silentGearToggle = createConfigPanel("SilentAim Settings", MainFrame)
local silentGear = createGearButton(combatRowSilent, silentGearToggle)

local silentState = false
silentToggle.MouseButton1Click:Connect(function()
    silentState = not silentState
    silentToggle.Text = silentState and "ON" or "OFF"
    silentToggle.BackgroundColor3 = silentState and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(60, 60, 70)
    Config.SilentAim = silentState
    if silentState then startSilent() else if SilentConnection then SilentConnection:Disconnect(); SilentConnection = nil end end
end)

addPanelSlider(silentList, "Silent FOV", 15, 360, Config.FOVRadius, function(v)
    Config.FOVRadius = v
    if FOVDrawing then FOVDrawing.Radius = v end
end)

-- VISUAL
local visualFrame = Tabs.Visual
local espRow = Instance.new("Frame", visualFrame)
espRow.Size = UDim2.new(1, -10, 0, 44)
espRow.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
espRow.BorderSizePixel = 0
Instance.new("UICorner", espRow).CornerRadius = UDim.new(0, 6)

local espLabel = Instance.new("TextLabel", espRow)
espLabel.Size = UDim2.new(0.5, 0, 1, 0)
espLabel.Position = UDim2.new(0, 10, 0, 0)
espLabel.BackgroundTransparency = 1
espLabel.Text = "ESP"
espLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
espLabel.Font = Enum.Font.GothamBold
espLabel.TextSize = 13
espLabel.TextXAlignment = Enum.TextXAlignment.Left

local espToggle = Instance.new("TextButton", espRow)
espToggle.Size = UDim2.new(0, 50, 0, 24)
espToggle.Position = UDim2.new(1, -130, 0.5, -12)
espToggle.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
espToggle.Text = "OFF"
espToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
espToggle.Font = Enum.Font.GothamBold
espToggle.TextSize = 12
Instance.new("UICorner", espToggle).CornerRadius = UDim.new(0, 6)

local espPanel, espList, espGearToggle = createConfigPanel("ESP Settings", MainFrame)
local espGear = createGearButton(espRow, espGearToggle)

local espState = false
espToggle.MouseButton1Click:Connect(function()
    espState = not espState
    espToggle.Text = espState and "ON" or "OFF"
    espToggle.BackgroundColor3 = espState and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(60, 60, 70)
    Config.ESP = espState
    if espState then enableESP() else clearESP() end
end)

local function addPanelToggle(parentList, text, default, callback)
    local row = Instance.new("Frame", parentList)
    row.Size = UDim2.new(1, 0, 0, 30)
    row.BackgroundTransparency = 1
    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(0.6, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    local btn = Instance.new("TextButton", row)
    btn.Size = UDim2.new(0, 44, 0, 22)
    btn.Position = UDim2.new(1, -44, 0.5, -11)
    btn.BackgroundColor3 = default and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(60, 60, 70)
    btn.Text = default and "ON" or "OFF"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    local st = default
    btn.MouseButton1Click:Connect(function()
        st = not st
        btn.Text = st and "ON" or "OFF"
        btn.BackgroundColor3 = st and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(60, 60, 70)
        callback(st)
    end)
end

addPanelToggle(espList, "ESP Enabled", Config.ESP, function(v) Config.ESP = v end)
addPanelSlider(espList, "Fill Transparency", 0, 1, Config.ESPFillTransparency, function(v)
    Config.ESPFillTransparency = v
    updateESPProperties()
end)
addPanelSlider(espList, "Outline Transparency", 0, 1, Config.ESPOutlineTransparency, function(v)
    Config.ESPOutlineTransparency = v
    updateESPProperties()
end)
addPanelToggle(espList, "Team Check", Config.AimTeamCheck, function(v) Config.AimTeamCheck = v end)

-- SETTING
local settingFrame = Tabs.Setting
makeToggle("Show FOV Circle", function(state)
    Config.ShowFOVCircle = state
    if state then createFOV() else if FOVDrawing then FOVDrawing.Visible = false end end
end, Config.ShowFOVCircle)

makeSlider("FOV Radius (15-360)", 15, 360, Config.FOVRadius, function(v)
    Config.FOVRadius = v
    if FOVDrawing then FOVDrawing.Radius = v end
end)

makeSlider("FOV Thickness", 1, 10, Config.FOVThickness, function(v)
    Config.FOVThickness = v
end)

makeSlider("FOV Transparency", 0, 1, Config.FOVTransparency, function(v)
    Config.FOVTransparency = v
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.F1 then
        Config.ESP = not Config.ESP
        if Config.ESP then enableESP() else clearESP() end
    end
    if input.KeyCode == Enum.KeyCode.F2 then
        Config.AimBot = not Config.AimBot
        if Config.AimBot then startAim() else if AimConnection then AimConnection:Disconnect(); AimConnection = nil end end
    end
end)

RunService.RenderStepped:Connect(function()
    updateFOV()
end)

switchTab("Combat")
