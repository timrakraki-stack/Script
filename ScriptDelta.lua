
--[[
    Delta Hub — современное GUI-меню для Roblox (Delta Executor)
    Полноценный LocalScript с настройками, вкладками, анимациями
    Тёмная тема с неоновыми акцентами (фиолетовый/синий градиент)
--]]

-- ============================================================
-- СЕРВИСЫ
-- ============================================================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- ============================================================
-- КОНФИГУРАЦИЯ И СОСТОЯНИЕ
-- ============================================================
local Config = {
    Animations = true,
    ClickSound = true,
    AutoSave = true,
    DarkTheme = true,
    BackgroundTransparency = 15, -- 0-100 (0 = полностью прозрачный)
    UIScale = 100, -- 75-125
}

-- Внутреннее состояние
local State = {
    WindowOpen = true,
    SettingsOpen = false,
    ActiveTab = "Main",
    Toggles = {},
    Sliders = {},
    Buttons = {},
    Minimized = false,
}

-- Палитра (тёмная тема с неоновыми акцентами)
local Theme = {
    Background = Color3.fromRGB(18, 18, 26),
    BackgroundSecondary = Color3.fromRGB(26, 26, 38),
    BackgroundTertiary = Color3.fromRGB(34, 34, 50),
    Accent = Color3.fromRGB(138, 43, 226),      -- фиолетовый
    AccentSecondary = Color3.fromRGB(64, 156, 255), -- синий
    Text = Color3.fromRGB(240, 240, 255),
    TextDim = Color3.fromRGB(160, 160, 190),
    Border = Color3.fromRGB(60, 60, 90),
    Success = Color3.fromRGB(80, 220, 140),
    Danger = Color3.fromRGB(255, 80, 100),
}

-- ============================================================
-- ЗВУК КЛИКА (встроенный)
-- ============================================================
local ClickSound = Instance.new("Sound")
ClickSound.SoundId = "rbxassetid://6895079853" -- стандартный клик
ClickSound.Volume = 0.5
ClickSound.Parent = SoundService

local function PlayClick()
    if Config.ClickSound and Config.Animations then
        ClickSound:Play()
    elseif Config.ClickSound then
        ClickSound:Play()
    end
end

-- ============================================================
-- ХЕЛПЕРЫ ДЛЯ СОЗДАНИЯ ЭЛЕМЕНТОВ
-- ============================================================

-- Создание базового фрейма с закруглёнными углами
local function CreateFrame(parent, props)
    local frame = Instance.new("Frame")
    frame.BackgroundColor3 = props.BackgroundColor3 or Theme.BackgroundSecondary
    frame.BackgroundTransparency = props.BackgroundTransparency or 0
    frame.BorderSizePixel = 0
    frame.Size = props.Size or UDim2.new(0, 100, 0, 100)
    frame.Position = props.Position or UDim2.new(0, 0, 0, 0)
    frame.AnchorPoint = props.AnchorPoint or Vector2.new(0, 0)
    frame.ZIndex = props.ZIndex or 1
    frame.Parent = parent

    if props.CornerRadius then
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, props.CornerRadius)
        corner.Parent = frame
    end

    if props.Stroke then
        local stroke = Instance.new("UIStroke")
        stroke.Color = props.StrokeColor or Theme.Border
        stroke.Thickness = props.StrokeThickness or 1
        stroke.Transparency = props.StrokeTransparency or 0.5
        stroke.Parent = frame
    end

    return frame
end

-- Создание текстовой метки
local function CreateLabel(parent, props)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Text = props.Text or ""
    label.TextColor3 = props.TextColor3 or Theme.Text
    label.TextSize = props.TextSize or 14
    label.Font = props.Font or Enum.Font.GothamMedium
    label.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    label.TextYAlignment = props.TextYAlignment or Enum.TextYAlignment.Center
    label.Size = props.Size or UDim2.new(1, 0, 1, 0)
    label.Position = props.Position or UDim2.new(0, 0, 0, 0)
    label.AnchorPoint = props.AnchorPoint or Vector2.new(0, 0)
    label.ZIndex = props.ZIndex or 2
    label.Parent = parent
    return label
end

-- Создание кнопки
local function CreateButton(parent, props, callback)
    local button = Instance.new("TextButton")
    button.BackgroundColor3 = props.BackgroundColor3 or Theme.BackgroundTertiary
    button.BackgroundTransparency = props.BackgroundTransparency or 0
    button.BorderSizePixel = 0
    button.Text = props.Text or ""
    button.TextColor3 = props.TextColor3 or Theme.Text
    button.TextSize = props.TextSize or 14
    button.Font = props.Font or Enum.Font.GothamBold
    button.AutoButtonColor = false
    button.Size = props.Size or UDim2.new(0, 100, 0, 32)
    button.Position = props.Position or UDim2.new(0, 0, 0, 0)
    button.AnchorPoint = props.AnchorPoint or Vector2.new(0, 0)
    button.ZIndex = props.ZIndex or 3
    button.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, props.CornerRadius or 8)
    corner.Parent = button

    -- Анимация наведения
    button.MouseEnter:Connect(function()
        if Config.Animations then
            TweenService:Create(button, TweenInfo.new(0.15), {
                BackgroundColor3 = Theme.Accent
            }):Play()
        end
    end)
    button.MouseLeave:Connect(function()
        if Config.Animations then
            TweenService:Create(button, TweenInfo.new(0.15), {
                BackgroundColor3 = props.BackgroundColor3 or Theme.BackgroundTertiary
            }):Play()
        end
    end)

    button.MouseButton1Click:Connect(function()
        PlayClick()
        if callback then
            callback()
        end
    end)

    return button
end

-- ============================================================
-- СОЗДАНИЕ TOGGLE
-- ============================================================
local function CreateToggle(parent, props, callback)
    local container = CreateFrame(parent, {
        BackgroundColor3 = Theme.BackgroundTertiary,
        Size = UDim2.new(1, -20, 0, 40),
        Position = props.Position or UDim2.new(0, 10, 0, 0),
        CornerRadius = 8,
        ZIndex = 2,
    })

    local label = CreateLabel(container, {
        Text = props.Text or "Toggle",
        Size = UDim2.new(1, -70, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        TextSize = 14,
        ZIndex = 3,
    })

    -- Переключатель
    local switchBg = CreateFrame(container, {
        BackgroundColor3 = Theme.Border,
        Size = UDim2.new(0, 44, 0, 22),
        Position = UDim2.new(1, -56, 0.5, -11),
        CornerRadius = 11,
        ZIndex = 3,
    })

    local knob = CreateFrame(switchBg, {
        BackgroundColor3 = Theme.Text,
        Size = UDim2.new(0, 18, 0, 18),
        Position = UDim2.new(0, 2, 0.5, -9),
        CornerRadius = 9,
        ZIndex = 4,
    })

    local isOn = props.Default or false

    local function updateVisual(animate)
        local targetPos = isOn and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
        local targetColor = isOn and Theme.Accent or Theme.Border
        if animate and Config.Animations then
            TweenService:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {Position = targetPos}):Play()
            TweenService:Create(switchBg, TweenInfo.new(0.2), {BackgroundColor3 = targetColor}):Play()
        else
            knob.Position = targetPos
            switchBg.BackgroundColor3 = targetColor
        end
    end

    updateVisual(false)

    local clickArea = Instance.new("TextButton")
    clickArea.BackgroundTransparency = 1
    clickArea.Text = ""
    clickArea.Size = UDim2.new(1, 0, 1, 0)
    clickArea.ZIndex = 5
    clickArea.Parent = container

    clickArea.MouseButton1Click:Connect(function()
        PlayClick()
        isOn = not isOn
        updateVisual(true)
        if callback then
            callback(isOn)
        end
    end)

    State.Toggles[props.Text] = {
        Get = function() return isOn end,
        Set = function(v)
            isOn = v
            updateVisual(true)
            if callback then callback(isOn) end
        end,
    }

    return container
end

-- ============================================================
-- СОЗДАНИЕ SLIDER
-- ============================================================
local function CreateSlider(parent, props, callback)
    local container = CreateFrame(parent, {
        BackgroundColor3 = Theme.BackgroundTertiary,
        Size = UDim2.new(1, -20, 0, 56),
        Position = props.Position or UDim2.new(0, 10, 0, 0),
        CornerRadius = 8,
        ZIndex = 2,
    })

    local label = CreateLabel(container, {
        Text = props.Text or "Slider",
        Size = UDim2.new(1, -70, 0, 20),
        Position = UDim2.new(0, 12, 0, 4),
        TextSize = 13,
        ZIndex = 3,
    })

    local valueLabel = CreateLabel(container, {
        Text = tostring(props.Default or 0),
        Size = UDim2.new(0, 50, 0, 20),
        Position = UDim2.new(1, -60, 0, 4),
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextColor3 = Theme.Accent,
        ZIndex = 3,
    })

    -- Дорожка слайдера
    local track = CreateFrame(container, {
        BackgroundColor3 = Theme.Border,
        Size = UDim2.new(1, -24, 0, 6),
        Position = UDim2.new(0, 12, 0, 32),
        CornerRadius = 3,
        ZIndex = 3,
    })

    -- Заполнение
    local fill = CreateFrame(track, {
        BackgroundColor3 = Theme.Accent,
        Size = UDim2.new(0, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        CornerRadius = 3,
        ZIndex = 4,
    })

    -- Ползунок
    local thumb = CreateFrame(track, {
        BackgroundColor3 = Theme.Text,
        Size = UDim2.new(0, 16, 0, 16),
        Position = UDim2.new(0, 0, 0.5, -8),
        CornerRadius = 8,
        ZIndex = 5,
    })

    local min = props.Min or 0
    local max = props.Max or 100
    local value = props.Default or min

    local function updateVisual()
        local alpha = (value - min) / (max - min)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        thumb.Position = UDim2.new(alpha, -8, 0.5, -8)
        valueLabel.Text = tostring(math.floor(value + 0.5))
    end

    updateVisual()

    local dragging = false

    local function updateFromMouse(mouseX)
        local trackPos = track.AbsolutePosition.X
        local trackWidth = track.AbsoluteSize.X
        local alpha = math.clamp((mouseX - trackPos) / trackWidth, 0, 1)
        value = min + alpha * (max - min)
        updateVisual()
        if callback then
            callback(math.floor(value + 0.5))
        end
    end

    local dragArea = Instance.new("TextButton")
    dragArea.BackgroundTransparency = 1
    dragArea.Text = ""
    dragArea.Size = UDim2.new(1, 0, 0, 30)
    dragArea.Position = UDim2.new(0, 0, 0, 22)
    dragArea.ZIndex = 6
    dragArea.Parent = container

    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateFromMouse(input.Position.X)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromMouse(input.Position.X)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    State.Sliders[props.Text] = {
        Get = function() return value end,
        Set = function(v)
            value = math.clamp(v, min, max)
            updateVisual()
            if callback then callback(math.floor(value + 0.5)) end
        end,
    }

    return container
end

-- ============================================================
-- ГЛАВНОЕ ОКНО
-- ============================================================
local function CreateMainWindow()
    -- Контейнер для масштабирования
    local scaleContainer = Instance.new("Frame")
    scaleContainer.BackgroundTransparency = 1
    scaleContainer.Size = UDim2.new(1, 0, 1, 0)
    scaleContainer.Parent = PlayerGui

    local uiScale = Instance.new("UIScale")
    uiScale.Scale = Config.UIScale / 100
    uiScale.Parent = scaleContainer

    -- Основное окно
    local window = CreateFrame(scaleContainer, {
        BackgroundColor3 = Theme.Background,
        BackgroundTransparency = Config.BackgroundTransparency / 100,
        Size = UDim2.new(0, 500, 0, 350),
        Position = UDim2.new(0.5, -250, 0.5, -175),
        CornerRadius = 14,
        Stroke = true,
        StrokeColor = Theme.Accent,
        StrokeThickness = 1.5,
        StrokeTransparency = 0.3,
        ZIndex = 10,
    })

    -- Тень
    local shadow = Instance.new("ImageLabel")
    shadow.BackgroundTransparency = 1
    shadow.Image = "rbxassetid://6014261993"
    shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
    shadow.ImageTransparency = 0.5
    shadow.ScaleType = Enum.ScaleType.Slice
    shadow.SliceCenter = Rect.new(49, 49, 450, 450)
    shadow.Size = UDim2.new(1, 40, 1, 40)
    shadow.Position = UDim2.new(0, -20, 0, -20)
    shadow.ZIndex = 9
    shadow.Parent = window

    -- Градиентная полоса сверху
    local gradientBar = CreateFrame(window, {
        BackgroundColor3 = Theme.Accent,
        Size = UDim2.new(1, 0, 0, 4),
        Position = UDim2.new(0, 0, 0, 0),
        CornerRadius = 0,
        ZIndex = 11,
    })
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Accent),
        ColorSequenceKeypoint.new(1, Theme.AccentSecondary),
    })
    gradient.Parent = gradientBar

    -- Заголовок
    local titleBar = CreateFrame(window, {
        BackgroundColor3 = Theme.BackgroundSecondary,
        Size = UDim2.new(1, 0, 0, 40),
        Position = UDim2.new(0, 0, 0, 4),
        CornerRadius = 0,
        ZIndex = 11,
    })

    local titleLabel = CreateLabel(titleBar, {
        Text = "⚡ Delta Hub",
        Size = UDim2.new(1, -100, 1, 0),
        Position = UDim2.new(0, 16, 0, 0),
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        ZIndex = 12,
    })

    -- Кнопка настроек (шестерёнка)
    local settingsBtn = CreateButton(titleBar, {
        Text = "⚙",
        BackgroundColor3 = Theme.BackgroundTertiary,
        Size = UDim2.new(0, 28, 0, 28),
        Position = UDim2.new(1, -68, 0.5, -14),
        TextSize = 18,
        CornerRadius = 8,
        ZIndex = 12,
    }, function()
        State.SettingsOpen = not State.SettingsOpen
        -- Переключение панели настроек (реализуется ниже)
        if _G.DeltaHub_ToggleSettings then
            _G.DeltaHub_ToggleSettings(State.SettingsOpen)
        end
    end)

    -- Кнопка закрытия
    local closeBtn = CreateButton(titleBar, {
        Text = "✕",
        BackgroundColor3 = Theme.BackgroundTertiary,
        Size = UDim2.new(0, 28, 0, 28),
        Position = UDim2.new(1, -34, 0.5, -14),
        TextSize = 16,
        CornerRadius = 8,
        ZIndex = 12,
    }, function()
        -- Скрыть окно, показать иконку
        State.WindowOpen = false
        if Config.Animations then
            TweenService:Create(window, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                Size = UDim2.new(0, 0, 0, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                BackgroundTransparency = 1,
            }):Play()
            task.wait(0.2)
            window.Visible = false
        else
            window.Visible = false
        end
        if _G.DeltaHub_ShowIcon then
            _G.DeltaHub_ShowIcon()
        end
    end)

    -- Перетаскивание окна за заголовок
    local dragging = false
    local dragStart = nil
    local startPos = nil

    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = window.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            window.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    -- Боковая панель вкладок
    local sidebar = CreateFrame(window, {
        BackgroundColor3 = Theme.BackgroundSecondary,
        Size = UDim2.new(0, 110, 1, -44),
        Position = UDim2.new(0, 0, 0, 44),
        CornerRadius = 0,
        ZIndex = 11,
    })

    -- Контентная область
    local contentArea = CreateFrame(window, {
        BackgroundColor3 = Theme.Background,
        Size = UDim2.new(1, -110, 1, -44),
        Position = UDim2.new(0, 110, 0, 44),
        CornerRadius = 0,
        ZIndex = 11,
    })

    -- Контейнеры вкладок
    local tabContainers = {}

    local function CreateTabContent(tabName)
        local container = Instance.new("ScrollingFrame")
        container.BackgroundTransparency = 1
        container.Size = UDim2.new(1, 0, 1, 0)
        container.Position = UDim2.new(0, 0, 0, 0)
        container.CanvasSize = UDim2.new(0, 0, 0, 0)
        container.ScrollBarThickness = 4
        container.ScrollBarImageColor3 = Theme.Accent
        container.BorderSizePixel = 0
        container.Visible = false
        container.ZIndex = 12
        container.Parent = contentArea

        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 8)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = container

        tabContainers[tabName] = container
        return container
    end

    -- Вкладка Main
    local mainTab = CreateTabContent("Main")
    CreateToggle(mainTab, {
        Text = "Auto Farm",
        Default = false,
        Position = UDim2.new(0, 10, 0, 10),
    }, function(value)
        print("[Delta Hub] Auto Farm:", value)
    end)

    CreateToggle(mainTab, {
        Text = "Auto Click",
        Default = false,
        Position = UDim2.new(0, 10, 0, 58),
    }, function(value)
        print("[Delta Hub] Auto Click:", value)
    end)

    CreateSlider(mainTab, {
        Text = "Speed Multiplier",
        Default = 16,
        Min = 1,
        Max = 100,
        Position = UDim2.new(0, 10, 0, 106),
    }, function(value)
        print("[Delta Hub] Speed:", value)
    end)

    -- Вкладка Visuals
    local visualsTab = CreateTabContent("Visuals")
    CreateToggle(visualsTab, {
        Text = "ESP Players",
        Default = false,
        Position = UDim2.new(0, 10, 0, 10),
    }, function(value)
        print("[Delta Hub] ESP:", value)
    end)

    CreateToggle(visualsTab, {
        Text = "Fullbright",
        Default = false,
        Position = UDim2.new(0, 10, 0, 58),
    }, function(value)
        print("[Delta Hub] Fullbright:", value)
    end)

    CreateSlider(visualsTab, {
        Text = "FOV",
        Default = 70,
        Min = 30,
        Max = 120,
        Position = UDim2.new(0, 10, 0, 106),
    }, function(value)
        print("[Delta Hub] FOV:", value)
    end)

    -- Вкладка Misc
    local miscTab = CreateTabContent("Misc")
    CreateButton(miscTab, {
        Text = "Teleport to Spawn",
        Size = UDim2.new(1, -20, 0, 36),
        Position = UDim2.new(0, 10, 0, 10),
     
