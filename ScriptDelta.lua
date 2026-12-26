--[[
    FOV Visualizer + Menu
    Визуальный инструмент (круг FOV, кроссхейр, настройки).
    Не содержит боевых функций (aimbot/ESP/teleport).
]]

local Players           = game:GetService("Players")
local UserInputService  = game:GetService("UserInputService")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local CoreGui           = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- ============================================================
-- КОНФИГ
-- ============================================================
local Config = {
    Enabled        = true,
    Radius         = 120,
    Color          = Color3.fromRGB(0, 255, 140),
    Thickness      = 2,
    Transparency   = 0.2,
    Filled         = false,
    ShowCrosshair  = true,
    FollowMouse    = false,
    Pulse          = false,
    CenterX        = 0.5,
    CenterY        = 0.5,
    MenuKey        = Enum.KeyCode.RightShift,
    ToggleKey      = Enum.KeyCode.RightControl,
}

-- ============================================================
-- ПАРЕНТ ДЛЯ GUI
-- ============================================================
local function getParent()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    local ok, cg = pcall(function() return CoreGui end)
    if ok and cg then return cg end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local parent = getParent()

local gui = Instance.new("ScreenGui")
gui.Name = "FOVVisualizerUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent

-- ============================================================
-- УТИЛИТЫ UI
-- ============================================================
local function new(class, props, children)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    for _, c in ipairs(children or {}) do c.Parent = obj end
    return obj
end

local function corner(parent, r)
    return new("UICorner", {CornerRadius = UDim.new(0, r or 8), Parent = parent})
end

local function stroke(parent, color, thickness, transparency)
    return new("UIStroke", {
        Color = color or Color3.fromRGB(60, 60, 70),
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

local function padding(parent, p)
    return new("UIPadding", {
        PaddingTop = UDim.new(0, p),
        PaddingBottom = UDim.new(0, p),
        PaddingLeft = UDim.new(0, p),
        PaddingRight = UDim.new(0, p),
        Parent = parent,
    })
end

-- ============================================================
-- ГЛАВНОЕ ОКНО
-- ============================================================
local Window = new("Frame", {
    Name = "Window",
    Size = UDim2.new(0, 420, 0, 340),
    Position = UDim2.new(0.5, -210, 0.5, -170),
    BackgroundColor3 = Color3.fromRGB(22, 22, 28),
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Parent = gui,
})
corner(Window, 10)
stroke(Window, Color3.fromRGB(45, 45, 55), 1)

-- Заголовок
local TitleBar = new("Frame", {
    Name = "TitleBar",
    Size = UDim2.new(1, 0, 0, 36),
    BackgroundColor3 = Color3.fromRGB(28, 28, 36),
    BorderSizePixel = 0,
    Parent = Window,
})
corner(TitleBar, 10)
-- прямоугольник снизу чтобы скрыть нижние углы
new("Frame", {
    Size = UDim2.new(1, 0, 0, 10),
    Position = UDim2.new(0, 0, 1, -10),
    BackgroundColor3 = Color3.fromRGB(28, 28, 36),
    BorderSizePixel = 0,
    Parent = TitleBar,
})

local Title = new("TextLabel", {
    Size = UDim2.new(1, -80, 1, 0),
    Position = UDim2.new(0, 14, 0, 0),
    BackgroundTransparency = 1,
    Text = "FOV Visualizer",
    TextColor3 = Color3.fromRGB(230, 230, 235),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = TitleBar,
})

-- Кнопка закрытия
local CloseBtn = new("TextButton", {
    Size = UDim2.new(0, 28, 0, 28),
    Position = UDim2.new(1, -34, 0.5, -14),
    BackgroundColor3 = Color3.fromRGB(180, 50, 60),
    Text = "×",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Parent = TitleBar,
})
corner(CloseBtn, 6)

-- Кнопка свернуть
local MinBtn = new("TextButton", {
    Size = UDim2.new(0, 28, 0, 28),
    Position = UDim2.new(1, -68, 0.5, -14),
    BackgroundColor3 = Color3.fromRGB(60, 60, 70),
    Text = "—",
    TextColor3 = Color3.fromRGB(230, 230, 235),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Parent = TitleBar,
})
corner(MinBtn, 6)

-- ============================================================
-- ПЕРЕТАСКИВАНИЕ ОКНА
-- ============================================================
local dragging, dragStart, startPos
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
       or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Window.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                      or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Window.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

-- ============================================================
-- ВКЛАДКИ
-- ============================================================
local TabsContainer = new("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    Position = UDim2.new(0, 0, 0, 36),
    BackgroundColor3 = Color3.fromRGB(26, 26, 34),
    BorderSizePixel = 0,
    Parent = Window,
})
local TabsLayout = new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6),
    VerticalAlignment = Enum.VerticalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = TabsContainer,
})
padding(TabsContainer, 8)

local Content = new("Frame", {
    Name = "Content",
    Size = UDim2.new(1, 0, 1, -70),
    Position = UDim2.new(0, 0, 0, 70),
    BackgroundTransparency = 1,
    Parent = Window,
})

local pages = {}

local function createTab(name, order)
    local btn = new("TextButton", {
        Size = UDim2.new(0, 90, 0, 24),
        BackgroundColor3 = Color3.fromRGB(40, 40, 50),
        Text = name,
        TextColor3 = Color3.fromRGB(210, 210, 215),
        Font = Enum.Font.Gotham,
        TextSize = 12,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        LayoutOrder = order,
        Parent = TabsContainer,
    })
    corner(btn, 6)

    local page = new("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Color3.fromRGB(80, 80, 95),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        Parent = Content,
    })
    padding(page, 12)
    new("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = page,
    })

    pages[name] = page
    return btn, page
end

local function selectTab(name)
    for n, p in pairs(pages) do p.Visible = (n == name) end
    for _, c in ipairs(TabsContainer:GetChildren()) do
        if c:IsA("TextButton") then
            if c.Text == name then
                c.BackgroundColor3 = Config.Color
                c.TextColor3 = Color3.fromRGB(15, 15, 20)
            else
                c.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
                c.TextColor3 = Color3.fromRGB(210, 210, 215)
            end
        end
    end
end

-- ============================================================
-- КОМПОНЕНТЫ
-- ============================================================
local function makeToggle(page, text, key, order)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundTransparency = 1,
        LayoutOrder = order,
        Parent = page,
    })
    local label = new("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.fromRGB(220, 220, 225),
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })

    local bg = new("Frame", {
        Size = UDim2.new(0, 44, 0, 22),
        Position = UDim2.new(1, -44, 0.5, -11),
        BackgroundColor3 = Config[key] and Config.Color or Color3.fromRGB(50, 50, 60),
        BorderSizePixel = 0,
        Parent = row,
    })
    corner(bg, 11)

    local knob = new("Frame", {
        Size = UDim2.new(0, 16, 0, 16),
        Position = Config[key] and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        Parent = bg,
    })
    corner(knob, 8)

    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        Parent = row,
    })

    local function refresh()
        local on = Config[key]
        TweenService:Create(bg, TweenInfo.new(0.15), {
            BackgroundColor3 = on and Config.Color or Color3.fromRGB(50, 50, 60)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = on and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        }):Play()
    end

    btn.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        refresh()
    end)
end

local function makeSlider(page, text, key, min, max, order, isInt)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundTransparency = 1,
        LayoutOrder = order,
        Parent = page,
    })
    local label = new("TextLabel", {
        Size = UDim2.new(1, -60, 0, 18),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.fromRGB(220, 220, 225),
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })
    local valLabel = new("TextLabel", {
        Size = UDim2.new(0, 60, 0, 18),
        Position = UDim2.new(1, -60, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(Config[key]),
        TextColor3 = Config.Color,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = row,
    })

    local bar = new("Frame", {
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0, 26),
        BackgroundColor3 = Color3.fromRGB(45, 45, 55),
        BorderSizePixel = 0,
        Parent = row,
    })
    corner(bar, 3)

    local fill = new("Frame", {
        Size = UDim2.new((Config[key] - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = Config.Color,
        BorderSizePixel = 0,
        Parent = bar,
    })
    corner(fill, 3)

    local knob = new("Frame", {
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new((Config[key] - min) / (max - min), -6, 0.5, -6),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = bar,
    })
    corner(knob, 6)

    local dragging = false
    local function setFromX(x)
        local absPos = bar.AbsolutePosition.X
        local absSize = bar.AbsoluteSize.X
        local pct = math.clamp((x - absPos) / absSize, 0, 1)
        local value = min + (max - min) * pct
        if isInt then value = math.floor(value + 0.5) end
        Config[key] = value
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -6, 0.5, -6)
        valLabel.Text = tostring(value)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
           or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                          or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
           or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local function makeColorPicker(page, text, key, order)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundTransparency = 1,
        LayoutOrder = order,
        Parent = page,
    })
    new("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.fromRGB(220, 220, 225),
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })
    local swatch = new("Frame", {
        Size = UDim2.new(0, 40, 0, 20),
        Position = UDim2.new(1, -40, 0.5, -10),
        BackgroundColor3 = Config[key],
        BorderSizePixel = 0,
        Parent = row,
    })
    corner(swatch, 5)
    stroke(swatch, Color3.fromRGB(80, 80, 90), 1)

    local hue = 0
    local sat = 0.8
    local val = 1
    local dragging, mode

    local function apply()
        Config[key] = Color3.fromHSV(hue, sat, val)
        swatch.BackgroundColor3 = Config[key]
    end

    local popup = new("Frame", {
        Size = UDim2.new(0, 200, 0, 150),
        Position = UDim2.new(1, -200, 1, 6),
        BackgroundColor3 = Color3.fromRGB(30, 30, 38),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 10,
        Parent = row,
    })
    corner(popup, 8)
    stroke(popup, Color3.fromRGB(60, 60, 70), 1)

    local hueBar = new("Frame", {
        Size = UDim2.new(1, -20, 0, 18),
        Position = UDim2.new(0, 10, 0, 10),
        BackgroundColor3 = Color3.fromRGB(255, 0, 0),
        BorderSizePixel = 0,
        ZIndex = 11,
        Parent = popup,
    })
    corner(hueBar, 4)
    local hueGrad = new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
            ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
        }),
        Parent = hueBar,
    })
    local hueMark = new("Frame", {
        Size = UDim2.new(0, 6, 1, 4),
        Position = UDim2.new(0, -3, 0, -2),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 12,
        Parent = hueBar,
    })
    corner(hueMark, 2)

    local satBar = new("Frame", {
        Size = UDim2.new(1, -20, 0, 18),
        Position = UDim2.new(0, 10, 0, 38),
        BackgroundColor3 = Color3.fromRGB(255, 0, 0),
        BorderSizePixel = 0,
        ZIndex = 11,
        Parent = popup,
    })
    corner(satBar, 4)
    local satGrad = new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
        }),
        Parent = satBar,
    })
    local satMark = new("Frame", {
        Size = UDim2.new(0, 6, 1, 4),
        Position = UDim2.new(0, -3, 0, -2),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 12,
        Parent = satBar,
    })
    corner(satMark, 2)

    local valBar = new("Frame", {
        Size = UDim2.new(1, -20, 0, 18),
        Position = UDim2.new(0, 10, 0, 66),
        BackgroundColor3 = Color3.fromRGB(255, 0, 0),
        BorderSizePixel = 0,
        ZIndex = 11,
        Parent = popup,
    })
    corner(valBar, 4)
    local valGrad = new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
        }),
        Parent = valBar,
    })
    local valMark = new("Frame", {
        Size = UDim2.new(0, 6, 1, 4),
        Position = UDim2.new(0, -3, 0, -2),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 12,
        Parent = valBar,
    })
    corner(valMark, 2)

    local preview = new("Frame", {
        Size = UDim2.new(1, -20, 0, 30),
        Position = UDim2.new(0, 10, 0, 100),
        BackgroundColor3 = Config[key],
        BorderSizePixel = 0,
        ZIndex = 11,
        Parent = popup,
    })
    corner(preview, 4)

    local function refreshBars()
        satBar.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
        satGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHSV(hue, 0, val)),
            ColorSequenceKeypoint.new(1, Color3.fromHSV(hue, 1, val)),
        })
        valBar.BackgroundColor3 = Color3.fromHSV(hue, sat, 1)
        valGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
            ColorSequenceKeypoint.new(1, Color3.fromHSV(hue, sat, 1)),
        })
        hueMark.Position = UDim2.new(hue, -3, 0, -2)
        satMark.Position = UDim2.new(sat, -3, 0, -2)
        valMark.Position = UDim2.new(val, -3, 0, -2)
        preview.BackgroundColor3 = Color3.fromHSV(hue, sat, val)
    end

    local function bindBar(bar_, setter)
        bar_.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                mode = setter
                setter(input.Position.X)
            end
        end)
    end
    bindBar(hueBar, function(x)
        local pct = math.clamp((x - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
        hue = pct; refreshBars(); apply()
    end)
    bindBar(satBar, function(x)
        local pct = math.clamp((x - satBar.AbsolutePosition.X) / satBar.AbsoluteSize.X, 0, 1)
        sat = pct; refreshBars(); apply()
    end)
    bindBar(valBar, function(x)
        local pct = math.clamp((x - valBar.AbsolutePosition.X) / valBar.AbsoluteSize.X, 0, 1)
        val = pct; refreshBars(); apply()
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement and mode then
            mode(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false; mode = nil
        end
    end)

    swatch.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            popup.Visible = not popup.Visible
        end
    end)
end

-- ============================================================
-- ВКЛАДКИ И ЭЛЕМЕНТЫ
-- ============================================================
local tab
