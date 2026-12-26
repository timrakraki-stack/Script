--[[
    FOV Circle Visualizer
    Назначение: визуальный круг FOV (для своей игры / демонстрации / скриншотов)
    Не является читом — только отрисовка.
    
    Управление:
      RightShift — показать/скрыть меню
      Перетаскивание мышью — двигать круг
      Колёсико мыши (с зажатым Alt) — менять радиус
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- ========== НАСТРОЙКИ ==========
local Config = {
    Enabled      = true,
    Radius       = 120,          -- радиус круга в пикселях
    Color        = Color3.fromRGB(0, 255, 140),
    Thickness    = 2,
    Transparency = 0.2,
    Filled       = false,        -- заливка (полупрозрачная)
    CenterX      = 0.5,          -- 0..1 (относительно экрана)
    CenterY      = 0.5,
    ShowCrosshair = true,
    FollowMouse  = false,        -- круг следует за мышью
    Pulse        = false,        -- пульсация
}
-- ================================

-- Пытаемся использовать Drawing (быстрее и не создаёт GUI)
local hasDrawing = pcall(function()
    return Drawing and Drawing.new
end)

local circle, crossH, crossV

if hasDrawing then
    circle = Drawing.new("Circle")
    circle.Thickness = Config.Thickness
    circle.NumSides = 64
    circle.Radius = Config.Radius
    circle.Color = Config.Color
    circle.Transparency = Config.Transparency
    circle.Filled = Config.Filled
    circle.Visible = Config.Enabled

    crossH = Drawing.new("Line")
    crossH.Thickness = 1
    crossH.Color = Config.Color
    crossH.Transparency = 0.5

    crossV = Drawing.new("Line")
    crossV.Thickness = 1
    crossV.Color = Config.Color
    crossV.Transparency = 0.5
else
    -- Fallback: ScreenGui
    local gui = Instance.new("ScreenGui")
    gui.Name = "FOVCircleGui"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = (gethui and gethui()) or CoreGui

    circle = Instance.new("Frame")
    circle.Name = "Circle"
    circle.BackgroundColor3 = Config.Color
    circle.BackgroundTransparency = Config.Filled and 0.7 or 1
    circle.BorderSizePixel = 0
    circle.AnchorPoint = Vector2.new(0.5, 0.5)
    circle.Size = UDim2.new(0, Config.Radius * 2, 0, Config.Radius * 2)
    circle.Position = UDim2.new(Config.CenterX, 0, Config.CenterY, 0)
    circle.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = circle

    local stroke = Instance.new("UIStroke")
    stroke.Color = Config.Color
    stroke.Thickness = Config.Thickness
    stroke.Transparency = Config.Transparency
    stroke.Parent = circle
    circle:SetAttribute("Stroke", stroke)
end

-- ========== ОТРИСОВКА ==========
local function update()
    if not Config.Enabled then
        if hasDrawing then
            circle.Visible = false
            if crossH then crossH.Visible = false end
            if crossV then crossV.Visible = false end
        else
            circle.Visible = false
        end
        return
    end

    local viewport = workspace.CurrentCamera.ViewportSize
    local center

    if Config.FollowMouse then
        center = UserInputService:GetMouseLocation()
    else
        center = Vector2.new(viewport.X * Config.CenterX, viewport.Y * Config.CenterY)
    end

    local radius = Config.Radius
    if Config.Pulse then
        radius = radius + math.sin(tick() * 4) * 6
    end

    if hasDrawing then
        circle.Visible = true
        circle.Position = center
        circle.Radius = radius
        circle.Color = Config.Color
        circle.Transparency = Config.Transparency
        circle.Thickness = Config.Thickness
        circle.Filled = Config.Filled

        if Config.ShowCrosshair then
            crossH.Visible = true
            crossV.Visible = true
            crossH.From = center - Vector2.new(radius, 0)
            crossH.To   = center + Vector2.new(radius, 0)
            crossV.From = center - Vector2.new(0, radius)
            crossV.To   = center + Vector2.new(0, radius)
        else
            crossH.Visible = false
            crossV.Visible = false
        end
    else
        circle.Visible = true
        circle.Position = UDim2.new(0, center.X, 0, center.Y)
        circle.Size = UDim2.new(0, radius * 2, 0, radius * 2)
        circle.BackgroundColor3 = Config.Color
        circle.BackgroundTransparency = Config.Filled and 0.7 or 1
        local stroke = circle:GetAttribute("Stroke")
        if stroke then
            stroke.Color = Config.Color
            stroke.Thickness = Config.Thickness
            stroke.Transparency = Config.Transparency
        end
    end
end

RunService.RenderStepped:Connect(update)

-- ========== УПРАВЛЕНИЕ ==========
-- Переключение видимости
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        Config.Enabled = not Config.Enabled
    end
    if input.KeyCode == Enum.KeyCode.C then
        Config.FollowMouse = not Config.FollowMouse
    end
end)

-- Alt + колёсико = изменение радиуса
UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseWheel then
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt)
           or UserInputService:IsKeyDown(Enum.KeyCode.RightAlt) then
            Config.Radius = math.clamp(Config.Radius + input.Position.Z * 10, 20, 800)
        end
    end
end)

-- Перетаскивание круга (если не FollowMouse)
local dragging, dragStart, startCenter
UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
       and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
       and not Config.FollowMouse then
        dragging = true
        dragStart = UserInputService:GetMouseLocation()
        startCenter = Vector2.new(
            workspace.CurrentCamera.ViewportSize.X * Config.CenterX,
            workspace.CurrentCamera.ViewportSize.Y * Config.CenterY
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local current = UserInputService:GetMouseLocation()
        local delta = current - dragStart
        local vp = workspace.CurrentCamera.ViewportSize
        local newCenter = startCenter + delta
        Config.CenterX = math.clamp(newCenter.X / vp.X, 0, 1)
        Config.CenterY = math.clamp(newCenter.Y / vp.Y, 0, 1)
    end
end)

-- ========== ПУБЛИЧНОЕ API (для интеграции в вашу игру) ==========
_G.FOVCircle = {
    SetRadius = function(r) Config.Radius = r end,
    SetColor  = function(c) Config.Color = c end,
    SetCenter = function(x, y) Config.CenterX, Config.CenterY = x, y end,
    Toggle    = function() Config.Enabled = not Config.Enabled end,
    Config    = Config,
}
