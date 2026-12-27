-- Delta Hub — полноценное GUI меню для Delta Executor
-- Тёмная тема с неоновыми акцентами, анимации, вкладки, настройки

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

-- ================= НАСТРОЙКИ =================
local Settings = {
    Animations = true,
    ClickSound = true,
    AutoSave = true,
    DarkTheme = true,
    BgTransparency = 15,   -- 0-100
    UIScale = 100,         -- 75-125%
}

-- ================= СОСТОЯНИЕ =================
local MainGui = nil
local MainFrame = nil
local SettingsPanel = nil
local IconButton = nil
local TabButtons = {}
local TabPages = {}
local CurrentTab = "Main"
local IsOpen = true
local IsSettingsOpen = false
local UIScaleObj = nil

-- ================= ЗВУК КЛИКА =================
local ClickSound = Instance.new("Sound")
ClickSound.SoundId = "rbxassetid://6895079853"
ClickSound.Volume = 0.5
ClickSound.Parent = script

local function PlayClick()
    if Settings.ClickSound then
        pcall(function()
            ClickSound:Play()
        end)
    end
end

-- ================= ХЕЛПЕРЫ =================
local function ApplyTransparency(obj, base)
    local t = base + (Settings.BgTransparency / 100) * 0.6
    obj.BackgroundTransparency = math.clamp(t, 0, 1)
end

local function Tween(obj, time, props)
    if not Settings.Animations then
        for k, v in pairs(props) do
            obj[k] = v
        end
        return nil
    end
    local info = TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local tw = TweenService:Create(obj, info, props)
    tw:Play()
    return tw
end

local function CreateCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function CreateStroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(120, 80, 255)
    s.Thickness = thickness or 1
    s.Transparency = 0.2
    s.Parent = parent
    return s
end

local function CreateGradient(parent)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 80, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 170, 255)),
    })
    g.Rotation = 45
    g.Parent = parent
    return g
end

-- ================= СОЗДАНИЕ ЭЛЕМЕНТОВ =================
local function CreateToggle(parent, text, default, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -20, 0, 36)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -60, 1, 0)
    label.Position = UDim2.new(0, 4, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(230, 230, 240)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 44, 0, 22)
    btn.Position = UDim2.new(1, -48, 0.5, -11)
    btn.BackgroundColor3 = default and Color3.fromRGB(120, 80, 255) or Color3.fromRGB(55, 55, 70)
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = row
    CreateCorner(btn, 11)
    CreateStroke(btn, Color3.fromRGB(150, 120, 255), 1)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = default and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Parent = btn
    CreateCorner(knob, 8)

    local state = default
    btn.MouseButton1Click:Connect(function()
        PlayClick()
        state = not state
        btn.BackgroundColor3 = state and Color3.fromRGB(120, 80, 255) or Color3.fromRGB(55, 55, 70)
        Tween(knob, 0.15, {Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)})
        callback(state)
    end)

    return row
end

local function CreateSlider(parent, text, min, max, default, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -20, 0, 52)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 18)
    label.BackgroundTransparency = 1
    label.Text = text .. ": " .. tostring(default)
    label.TextColor3 = Color3.fromRGB(230, 230, 240)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -8, 0, 6)
    track.Position = UDim2.new(0, 4, 0, 28)
    track.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    track.BorderSizePixel = 0
    track.Parent = row
    CreateCorner(track, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(120, 80, 255)
    fill.BorderSizePixel = 0
    fill.Parent = track
    CreateCorner(fill, 3)

    local dragging = false
    local function update(input)
        local pos = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local val = min + (max - min) * pos
        fill.Size = UDim2.new(pos, 0, 1, 0)
        label.Text = text .. ": " .. string.format("%.0f", val)
        callback(val)
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            PlayClick()
            update(input)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update(input)
        end
    end)

    return row
end

local function CreateButton(parent, text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(230, 230, 240)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.AutoButtonColor = false
    btn.Parent = parent
    CreateCorner(btn, 6)
    CreateStroke(btn, Color3.fromRGB(120, 80, 255), 1)

    btn.MouseEnter:Connect(function()
        Tween(btn, 0.15, {BackgroundColor3 = Color3.fromRGB(60, 50, 90)})
    end)
    btn.MouseLeave:Connect(function()
        Tween(btn, 0.15, {BackgroundColor3 = Color3.fromRGB(40, 40, 55)})
    end)
    btn.MouseButton1Click:Connect(function()
        PlayClick()
        callback()
    end)

    return btn
end

local function CreateSection(parent, title)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -20, 0, 30)
    frame.BackgroundTransparency = 1
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = title
    label.TextColor3 = Color3.fromRGB(150, 120, 255)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    return frame
end

-- ================= СОЗДАНИЕ ОСНОВНОГО GUI =================
local function CreateMainGui()
    MainGui = Instance.new("ScreenGui")
    MainGui.Name = "DeltaHub"
    MainGui.ResetOnSpawn = false
    MainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    MainGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    -- UIScale для размера интерфейса
    UIScaleObj = Instance.new("UIScale")
    UIScaleObj.Scale = Settings.UIScale / 100
    UIScaleObj.Parent = MainGui

    -- Главное окно
    MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 500, 0, 350)
    MainFrame.Position = UDim2.new(0.5, -250, 0.5, -175)
    MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
    ApplyTransparency(MainFrame, 0.05)
    MainFrame.BorderSizePixel = 0
    MainFrame.Parent = MainGui
    CreateCorner(MainFrame, 12)
    CreateStroke(MainFrame, Color3.fromRGB(120, 80, 255), 1.5)

    -- Заголовок
    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 36)
    titleBar.BackgroundColor3 = Color3.fromRGB(25, 25, 38)
    ApplyTransparency(titleBar, 0.1)
    titleBar.BorderSizePixel = 0
    titleBar.Parent = MainFrame
    CreateCorner(titleBar, 12)
    CreateGradient(titleBar)

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -80, 1, 0)
    titleLabel.Position = UDim2.new(0, 12, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "Delta Hub"
    titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 15
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = titleBar

    -- Шестерёнка
    local gearBtn = Instance.new("TextButton")
    gearBtn.Size = UDim2.new(0, 28, 0, 28)
    gearBtn.Position = UDim2.new(1, -64, 0.5, -14)
    gearBtn.BackgroundTransparency = 1
    gearBtn.Text = "⚙"
    gearBtn.TextColor3 = Color3.fromRGB(200, 200, 220)
    gearBtn.TextSize = 18
    gearBtn.Font = Enum.Font.GothamBold
    gearBtn.Parent = titleBar
    gearBtn.MouseButton1Click:Connect(function()
        PlayClick()
        ToggleSettings()
    end)

    -- Крестик
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 28, 0, 28)
    closeBtn.Position = UDim2.new(1, -30, 0.5, -14)
    closeBtn.BackgroundTransparency = 1
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
    closeBtn.TextSize = 16
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Parent = titleBar
    closeBtn.MouseButton1Click:Connect(function()
        PlayClick()
        CloseMenu()
    end)

    -- Перетаскивание
    local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    titleBar.InputChanged:Connect(function(input)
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

    -- Боковая панель
    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, 110, 1, -36)
    sidebar.Position = UDim2.new(0, 0, 0, 36)
    sidebar.BackgroundColor3 = Color3.fromRGB(15, 15, 22)
    ApplyTransparency(sidebar, 0.1)
    sidebar.BorderSizePixel = 0
    sidebar.Parent = MainFrame
    CreateCorner(sidebar, 0)
    CreateStroke(sidebar, Color3.fromRGB(120, 80, 255), 1)

    local sidebarLayout = Instance.new("UIListLayout")
    sidebarLayout.Padding = UDim.new(0, 6)
    sidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
    sidebarLayout.Parent = sidebar

    local sidebarPadding = Instance.new("UIPadding")
    sidebarPadding.PaddingTop = UDim.new(0, 10)
    sidebarPadding.Parent = sidebar

    -- Контентная область
    local contentArea = Instance.new("Frame")
    contentArea.Size = UDim2.new(1, -110, 1, -36)
    contentArea.Position = UDim2.new(0, 110, 0, 36)
    contentArea.BackgroundColor3 = Color3.fromRGB(22, 22, 32)
    ApplyTransparency(contentArea, 0.08)
    contentArea.BorderSizePixel = 0
    contentArea.Parent = MainFrame
    CreateCorner(contentArea, 0)

    local contentScroll = Instance.new("ScrollingFrame")
    contentScroll.Size = UDim2.new(1, 0, 1, 0)
    contentScroll.BackgroundTransparency = 1
    contentScroll.ScrollBarThickness = 4
    contentScroll.ScrollBarImageColor3 = Color3.fromRGB(120, 80, 255)
    contentScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    contentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    contentScroll.Parent = contentArea

    local contentLayout = Instance.new("UIListLayout")
    contentLayout.Padding = UDim.new(0, 8)
    contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
    contentLayout.Parent = contentScroll

    local contentPad = Instance.new("UIPadding")
    contentPad.PaddingLeft = UDim.new(0, 10)
    contentPad.PaddingTop = UDim.new(0, 10)
    contentPad.PaddingRight = UDim.new(0, 10)
    contentPad.Parent = contentScroll

    -- Функция создания вкладки
    local function CreateTab(name, icon, page)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -16, 0, 34)
        btn.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
        btn.Text = icon .. " " .. name
        btn.TextColor3 = Color3.fromRGB(200, 200, 220)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 12
        btn.AutoButtonColor = false
        btn.Parent = sidebar
        CreateCorner(btn, 6)
        CreateStroke(btn, Color3.fromRGB(80, 60, 150), 1)

        btn.MouseButton1Click:Connect(function()
            PlayClick()
            CurrentTab = name
            for _, b in pairs(TabButtons) do
                b.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
                b.TextColor3 = Color3.fromRGB(200, 200, 220)
            end
            btn.BackgroundColor3 = Color3.fromRGB(120, 80, 255)
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            for n, p in pairs(TabPages) do
                p.Visible = (n == name)
            end
        end)

        TabButtons[name] = btn
        TabPages[name] = page
        return btn
    end

    -- Создание страниц
    local function CreatePage(name)
        local page = Instance.new("Frame")
        page.Size = UDim2.new(1, 0, 0, 0)
        page.AutomaticSize = Enum.AutomaticSize.Y
        page.BackgroundTransparency = 1
        page.Visible = false
        page.Parent = contentScroll

        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 6)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = page

        TabPages[name] = page
        return page
    end

    -- Страницы
    local MainPage = CreatePage("Main")
    local VisualPage = CreatePage("Visuals")
    local MiscPage = CreatePage("Misc")

    CreateTab("Main", "🏠", MainPage)
    CreateTab("Visuals", "👁", VisualPage)
    CreateTab("Misc", "⚙", MiscPage)

    -- Заполнение Main
    CreateSection(MainPage, "Основное")
    CreateToggle(MainPage, "Авто-аим", false, function(v) print("AutoAim:", v) end)
    CreateToggle(MainPage, "Бессмертие", false, function(v) print("GodMode:", v) end)
    CreateButton(MainPage, "Телепорт на спавн", function() print("TP Spawn") end)

    -- Заполнение Visuals
    CreateSection(VisualPage, "Визуал")
    CreateToggle(VisualPage, "ESP", false, function(v) print("ESP:", v) end)
    CreateToggle(VisualPage, "Трассеры", false, function(v) print("Tracers:", v) end)
    CreateSlider(VisualPage, "Дальность ESP", 50, 1000, 300, function(v) print("ESP Range:", v) end)

    -- Заполнение Misc
    CreateSection(MiscPage, "Разное")
    CreateToggle(MiscPage, "Скорость", false, function(v) print("Speed:", v) end)
    CreateSlider(MiscPage, "Множитель скорости", 1, 10, 2, function(v) print("Speed Mult:", v) end)
    CreateButton(MiscPage, "Сброс", function() print("Reset") end)

    -- ================= ПАНЕЛЬ НАСТРОЕК =================
    SettingsPanel = Instance.new("Frame")
    SettingsPanel.Size = UDim2.new(0, 300, 0, 360)
    SettingsPanel.Position = UDim2.new(1, 10, 0, 0)
    SettingsPanel.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    ApplyTransparency(SettingsPanel, 0.05)
    SettingsPanel.BorderSizePixel = 0
    SettingsPanel.Visible = false
    SettingsPanel.Parent = MainGui
    CreateCorner(SettingsPanel, 12)
    CreateStroke(SettingsPanel, Color3.fromRGB(120, 80, 255), 1.5)

    local settingsTitle = Instance.new("TextLabel")
    settingsTitle.Size = UDim2.new(1, -20, 0, 32)
    settingsTitle.Position = UDim2.new(0, 10, 0, 6)
    settingsTitle.BackgroundTransparency = 1
    settingsTitle.Text = "Настройки"
    settingsTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    settingsTitle.Font = Enum.Font.GothamBold
    settingsTitle.TextSize = 15
    settingsTitle.TextXAlignment = Enum.TextXAlignment.Left
    settingsTitle.Parent = SettingsPanel

    local settingsScroll = Instance.new("ScrollingFrame")
    settingsScroll.Size = UDim2.new(1, 0, 1, -50)
    settingsScroll.Position = UDim2.new(0, 0, 0, 40)
    settingsScroll.BackgroundTransparency = 1
    settingsScroll.ScrollBarThickness = 4
    settingsScroll.ScrollBarImageColor3 = Color3.fromRGB(120, 80, 255)
    settingsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    settingsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    settingsScroll.Parent = SettingsPanel

    local settingsLayout = Instance.new("UIListLayout")
    settingsLayout.Padding = UDim.new(0, 8)
    settingsLayout.Parent = settingsScroll

    local settingsPad = Instance.new("UIPadding")
    settingsPad.PaddingLeft = UDim.new(0, 10)
    settingsPad.PaddingTop = UDim.new(0, 10)
    settingsPad.PaddingRight = UDim.new(0, 10)
    settingsPad.Parent = settingsScroll

    -- Переключатели настроек
    CreateToggle(settingsScroll, "Анимации", Settings.Animations, function(v)
        Settings.Animations = v
    end)
    CreateToggle(settingsScroll, "Звук клика", Settings.ClickSound, function(v)
        Settings.ClickSound = v
    end)
    CreateToggle(settingsScroll, "Автосохранение", Settings.AutoSave, function(v)
        Settings.AutoSave = v
    end)
    CreateToggle(settingsScroll, "Тёмная тема", Settings.DarkTheme, function(v)
        Settings.DarkTheme = v
    end)
    CreateSlider(settingsScroll, "Прозрачность фона", 0, 100, Settings.BgTransparency, function(v)
        Settings.BgTransparency = v
        for _, frame in pairs({MainFrame, settingsTitle, titleBar, sidebar, contentArea, SettingsPanel}) do
            if frame and frame:IsA("GuiObject") then
                ApplyTransparency(frame, frame == MainFrame and 0.05 or 0.1)
            end
        end
    end)
    CreateSlider(settingsScroll, "Размер интерфейса (%)", 75, 125, Settings.UIScale, function(v)
        Settings.UIScale = v
        if UIScaleObj then
            UIScaleObj.Scale = v / 100
        end
    end)
    CreateButton(settingsScroll, "Сбросить настройки", function()
        Settings.Animations = true
        Settings.ClickSound = true
        Settings.AutoSave = true
        Settings.DarkTheme = true
        Settings.BgTransparency = 15
        Settings.UIScale = 100
        if UIScaleObj then UIScaleObj.Scale = 1 end
        print("Settings reset")
    end)

    -- ================= ИКОНКА ПОВТОРНОГО ОТКРЫТИЯ =================
    IconButton = Instance.new("TextButton")
    IconButton.Size = UDim2.new(0, 48, 0, 48)
    IconButton.Position = UDim2.new(0, 20, 0.5, -24)
    IconButton.BackgroundColor3 = Color3.fromRGB(120, 80, 255)
    IconButton.Text = "D"
    IconButton.TextColo
