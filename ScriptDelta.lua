--[[
    ╔══════════════════════════════════════════════════════════╗
    ║              VexZaysScripts v1.0                         ║
    ║              Made for Delta Executor                     ║
    ║              ESP / GUI / Utility Script                  ║
    ╚══════════════════════════════════════════════════════════╝
]]

-- Services
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ==================== CONFIG ====================
local Config = {
    ESP = {
        Enabled = true,
        Boxes = true,
        Names = true,
        Health = true,
        Distance = true,
        Tracers = true,
        TeamCheck = false,
        MaxDistance = 2000,
    },
    Aimbot = {
        Enabled = false,
        TeamCheck = true,
        FOV = 120,
        Smoothness = 0.15,
    },
    Misc = {
        Fullbright = false,
        NoFog = false,
    }
}

-- ==================== UTILS ====================
local function Create(class, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    return obj
end

local function Round(n)
    return math.floor(n + 0.5)
end

local function GetDistance(a, b)
    return (a - b).Magnitude
end

-- ==================== CLEANUP ====================
local function Cleanup()
    if CoreGui:FindFirstChild("VexZaysScripts") then
        CoreGui.VexZaysScripts:Destroy()
    end
    if game.Players.LocalPlayer.PlayerGui:FindFirstChild("VexZaysScripts") then
        game.Players.LocalPlayer.PlayerGui.VexZaysScripts:Destroy()
    end
    for _, v in pairs(Workspace:GetDescendants()) do
        if v.Name == "VexESP" then
            v:Destroy()
        end
    end
end

pcall(Cleanup)

-- ==================== GUI ====================
local ScreenGui = Create("ScreenGui", {
    Name = "VexZaysScripts",
    Parent = CoreGui,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

-- Main Frame
local MainFrame = Create("Frame", {
    Name = "MainFrame",
    Parent = ScreenGui,
    Size = UDim2.new(0, 520, 0, 400),
    Position = UDim2.new(0.5, -260, 0.5, -200),
    BackgroundColor3 = Color3.fromRGB(18, 18, 22),
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
MainFrame.AnchorPoint = Vector2.new(0, 0)

local MainCorner = Create("UICorner", {
    CornerRadius = UDim.new(0, 10),
    Parent = MainFrame,
})

local MainStroke = Create("UIStroke", {
    Color = Color3.fromRGB(90, 60, 200),
    Thickness = 1.5,
    Parent = MainFrame,
})

-- Top bar
local TopBar = Create("Frame", {
    Name = "TopBar",
    Parent = MainFrame,
    Size = UDim2.new(1, 0, 0, 40),
    BackgroundColor3 = Color3.fromRGB(24, 24, 30),
    BorderSizePixel = 0,
})

local Title = Create("TextLabel", {
    Parent = TopBar,
    Size = UDim2.new(1, -80, 1, 0),
    Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1,
    Text = "VexZaysScripts",
    TextColor3 = Color3.fromRGB(220, 220, 240),
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
})

local MinimizeBtn = Create("TextButton", {
    Parent = TopBar,
    Size = UDim2.new(0, 30, 0, 30),
    Position = UDim2.new(1, -70, 0, 5),
    BackgroundColor3 = Color3.fromRGB(40, 40, 50),
    Text = "_",
    TextColor3 = Color3.fromRGB(200, 200, 220),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = false,
})
Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = MinimizeBtn })

local CloseBtn = Create("TextButton", {
    Parent = TopBar,
    Size = UDim2.new(0, 30, 0, 30),
    Position = UDim2.new(1, -35, 0, 5),
    BackgroundColor3 = Color3.fromRGB(200, 60, 60),
    Text = "X",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = false,
})
Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = CloseBtn })

-- Sidebar (tabs)
local Sidebar = Create("Frame", {
    Name = "Sidebar",
    Parent = MainFrame,
    Size = UDim2.new(0, 130, 1, -40),
    Position = UDim2.new(0, 0, 0, 40),
    BackgroundColor3 = Color3.fromRGB(22, 22, 28),
    BorderSizePixel = 0,
})

local TabList = Create("UIListLayout", {
    Parent = Sidebar,
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
})

local SidebarPadding = Create("UIPadding", {
    Parent = Sidebar,
    PaddingTop = UDim.new(0, 10),
})

-- Content area
local ContentArea = Create("Frame", {
    Name = "ContentArea",
    Parent = MainFrame,
    Size = UDim2.new(1, -130, 1, -40),
    Position = UDim2.new(0, 130, 0, 40),
    BackgroundColor3 = Color3.fromRGB(20, 20, 26),
    BorderSizePixel = 0,
    ClipsDescendants = true,
})

-- ==================== TAB SYSTEM ====================
local Tabs = {}
local CurrentTab = nil
local TabButtons = {}

local function CreateTab(name, icon)
    local button = Create("TextButton", {
        Parent = Sidebar,
        Size = UDim2.new(1, -20, 0, 34),
        BackgroundColor3 = Color3.fromRGB(30, 30, 38),
        Text = "  " .. name,
        TextColor3 = Color3.fromRGB(180, 180, 200),
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = button })

    local frame = Create("ScrollingFrame", {
        Parent = ContentArea,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Color3.fromRGB(90, 60, 200),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false,
    })

    Create("UIListLayout", {
        Parent = frame,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    Create("UIPadding", {
        Parent = frame,
        PaddingTop = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 8),
    })

    local tab = { Name = name, Button = button, Frame = frame }
    Tabs[name] = tab
    table.insert(TabButtons, button)

    button.MouseButton1Click:Connect(function()
        for _, t in pairs(Tabs) do
            t.Frame.Visible = false
            t.Button.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
            t.Button.TextColor3 = Color3.fromRGB(180, 180, 200)
        end
        frame.Visible = true
        button.BackgroundColor3 = Color3.fromRGB(90, 60, 200)
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
        CurrentTab = name
    end)

    return tab
end

-- ==================== COMPONENTS ====================
local function AddToggle(parent, text, default, callback)
    local state = default or false
    local container = Create("Frame", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = Color3.fromRGB(28, 28, 36),
        BorderSizePixel = 0,
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = container })

    local label = Create("TextLabel", {
        Parent = container,
        Size = UDim2.new(1, -60, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.fromRGB(220, 220, 235),
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    })

    local switch = Create("TextButton", {
        Parent = container,
        Size = UDim2.new(0, 40, 0, 20),
        Position = UDim2.new(1, -52, 0.5, -10),
        BackgroundColor3 = state and Color3.fromRGB(90, 60, 200) or Color3.fromRGB(50, 50, 60),
        Text = "",
        AutoButtonColor = false,
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = switch })

    local knob = Create("Frame", {
        Parent = switch,
        Size = UDim2.new(0, 16, 0, 16),
        Position = state and UDim2.new(1, -18, 0, 2) or UDim2.new(0, 2, 0, 2),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = knob })

    local function set(v)
        state = v
        TweenService:Create(switch, TweenInfo.new(0.15), {
            BackgroundColor3 = state and Color3.fromRGB(90, 60, 200) or Color3.fromRGB(50, 50, 60),
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = state and UDim2.new(1, -18, 0, 2) or UDim2.new(0, 2, 0, 2),
        }):Play()
        if callback then callback(state) end
    end

    switch.MouseButton1Click:Connect(function() set(not state) end)
    if callback then callback(state) end
    return { Container = container, Set = set }
end

local function AddSlider(parent, text, min, max, default, callback)
    local value = default or min
    local container = Create("Frame", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = Color3.fromRGB(28, 28, 36),
        BorderSizePixel = 0,
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = container })

    local label = Create("TextLabel", {
        Parent = container,
        Size = UDim2.new(1, -80, 0, 20),
        Position = UDim2.new(0, 12, 0, 4),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.fromRGB(220, 220, 235),
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    })

    local valueLabel = Create("TextLabel", {
        Parent = container,
        Size = UDim2.new(0, 60, 0, 20),
        Position = UDim2.new(1, -72, 0, 4),
        BackgroundTransparency = 1,
        Text = tostring(value),
        TextColor3 = Color3.fromRGB(90, 60, 200),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Right,
    })

    local barBg = Create("Frame", {
        Parent = container,
        Size = UDim2.new(1, -24, 0, 8),
        Position = UDim2.new(0, 12, 0, 32),
        BackgroundColor3 = Color3.fromRGB(50, 50, 60),
        BorderSizePixel = 0,
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = barBg })

    local barFill = Create("Frame", {
        Parent = barBg,
        Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(90, 60, 200),
        BorderSizePixel = 0,
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = barFill })

    local dragging = false

    local function updateFromMouse(x)
        local rel = math.clamp((x - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X, 0, 1)
        value = Round(min + (max - min) * rel)
        barFill.Size = UDim2.new(rel, 0, 1, 0)
        valueLabel.Text = tostring(value)
        if callback then callback(value) end
    end

    barBg.InputBegan:Connect(function(input)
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

    if callback then callback(value) end
    return { Container = container, Set = function(v) value = v end }
end

local function AddButton(parent, text, callback)
    local button = Create("TextButton", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = Color3.fromRGB(40, 40, 52),
        Text = text,
        TextColor3 = Color3.fromRGB(220, 220, 235),
        Font = Enum.Font.Gotham,
        TextSize = 13,
        AutoButtonColor = false,
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = button })

    local originalColor = button.BackgroundColor3
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.fromRGB(90, 60, 200),
        }):Play()
    end)
    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.15), {
            BackgroundColor3 = originalColor,
        }):Play()
    end)
    button.MouseButton1Click:Connect(function()
        if callback then callback() end
    end)
    return button
end

local function AddLabel(parent, text)
    local label = Create("TextLabel", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.fromRGB(160, 160, 180),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    return label
end

-- ==================== CREATE TABS ====================
local EspTab = CreateTab("ESP", "")
local AimTab = CreateTab("Aimbot", "")
local MiscTab = CreateTab("Misc", "")
local SettingsTab = CreateTab("Settings", "")

-- ==================== ESP TAB ====================
AddLabel(EspTab.Frame, "ESP Settings")

AddToggle(EspTab.Frame, "Enable ESP", true, function(v)
    Config.ESP.Enabled = v
end)

AddToggle(EspTab.Frame, "Boxes", true, function(v)
    Config.ESP.Boxes = v
end)

AddToggle(EspTab.Frame, "Names", true, function(v)
    Config.ESP.Names = v
end)

AddToggle(EspTab.Frame, "Health Bar", true, function(v)
    Config.ESP.Health = v
end)

AddToggle(EspTab.Frame, "Distance", true, function(v)
    Config.ESP.Distance = v
end)

AddToggle(EspTab.Frame, "Tracers", true, function(v)
    Config.ESP.Tracers = v
end)

AddToggle(EspTab.Frame, "Team Check", false, function(v)
    Config.ESP.TeamCheck = v
end)

AddSlider(EspTab.Frame, "Max Distance", 100, 5000, 2000, function(v)
    Config.ESP.MaxDistance = v
end)

AddButton(EspTab.Frame, "Reset ESP", function()
    for _, v in pairs(Workspace:GetDescendants()) do
        if v.Name == "VexESP" then
            v:Destroy()
        end
    end
end)

-- ==================== AIMBOT TAB ====================
AddLabel(AimTab.Frame, "Aimbot Settings")

AddToggle(AimTab.Frame, "Enable Aimbot", false, function(v)
    Config.Aimbot.Enabled = v
end)

AddToggle(AimTab.Frame, "Team Check", true, function(v)
    Config.Aimbot.TeamCheck = v
end)

AddSlider(AimTab.Frame, "FOV", 20, 400, 120, function(v)
    Config.Aimbot.FOV = v
end)

AddSlider(AimTab.Frame, "Smoothness", 1, 100, 15, function(v)
    Config.Aimbot.Smoothness = v / 100
end)

-- ==================== MISC TAB ====================
AddLabel(MiscTab.Frame, "World")

AddToggle(MiscTab.Frame, "Fullbright", false, function(v)
    Config.Misc.Fullbright = v
    if v then
        Lighting.Brightness = 2
        Lighting.ClockTime = 12
        Lighting.FogEnd = 100000
    else
        Lighting.Brightness = 1
        Lighting.FogEnd = 10000
    end
end)

AddToggle(MiscTab.Frame, "No Fog", false, function(v)
    Config.Misc.NoFog = v
    if v then
        Lighting.FogEnd = 1000000
    else
        Lighting.FogEnd = 10000
    end
end)

AddLabel(MiscTab.Frame, "Player")

AddButton(MiscTab.Frame, "Invisible (Character)", function()
    if LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.Transparency = 1
            elseif part:IsA("Decal") then
                part.Transparency = 1
            end
        end
    end
end)

AddButton(MiscTab.Frame, "Visible (Character)", function()
    if LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.Transparency = 0
            elseif part:IsA("Decal") then
                part.Transparency = 0
            end
        end
    end
end)

-- ==================== SETTINGS TAB ====================
AddLabel(SettingsTab.Frame, "Script")

AddButton(SettingsTab.Frame, "Reload Script", function()
    Cleanup()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/yourname/VexZaysScripts/main/main.lua"))()
end)

AddButton(SettingsTab.Frame, "Destroy GUI", function()
    ScreenGui:Destroy()
end)

AddLabel(SettingsTab.Frame, "Info")
AddLabel(SettingsTab.Frame, "VexZaysScripts v1.0")
AddLabel(SettingsTab.Frame, "Made for Delta Executor")
AddLabel(SettingsTab.Frame, "Not for cheating/exploiting")

-- ==================== DRAG FUNCTION ====================
local dragging, dragInput, dragStart, startPos

TopBar.InputBegan:Connect(function(input)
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

TopBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- ==================== MINIMIZE / CLOSE ====================
local minimized = false
MinimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    ContentArea.Visible = not minimized
    Sidebar.Visible = not minimized
    TweenService:Create(MainFrame, TweenInfo.new(0.2), {
        Size = minimized and UDim2.new(0, 520, 0, 40) or UDim2.new(0, 520, 0, 400),
    }):Play()
end)

CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- ==================== ESP LOGIC ====================
local ESPFolder = Create("Folder", {
    Name = "VexESP",
    Parent = Workspace,
})

local function CreateESPForPlayer(player)
    if player == LocalPlayer then return end

    local box = Create("Frame", {
        Name = "VexESP_" .. player.Name,
        Parent = ESPFolder,
        BackgroundTransparency = 1,
        BorderSizePixel = 1,
        BorderColor3 = Color3.fromRGB(255, 60, 60),
        Size = UDim2.new(0, 0, 0, 0),
        Visible = true,
    })

    local nameLabel = Create("TextLabel", {
        Name = "Name",
        Parent = box,
        Size = UDim2.new(0, 200, 0, 16),
        Position = UDim2.new(0.5, -100, 0, -20),
        BackgroundTransparency = 1,
        Text = player.Name,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
        TextStrokeTransparency = 0,
        TextXAlignment = Enum.TextXAlignment.Center,
    })

    local distLabel = Create("TextLabel", {
        Name = "Distance",
        Parent = box,
        Size = UDim2.new(0, 100, 0, 14),
        Position = UDim2.new(0.5, -50, 1, 4),
        BackgroundTransparency = 1,
        Text = "0m",
        TextColor3 = Color3.fromRGB(200, 2
