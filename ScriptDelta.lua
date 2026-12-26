-- VexZaysScripts v3.0 | Delta Executor
-- Полностью переписано под Delta

print("[VexZays] Loading...")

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
        BoxColor = Color3.fromRGB(255, 60, 60),
        TracerColor = Color3.fromRGB(255, 255, 255),
    },
    Aimbot = {
        Enabled = false,
        Silent = false,
        TeamCheck = true,
        FOV = 150,
        Smoothness = 0.2,
        Key = Enum.KeyCode.E,
        WallCheck = false,
    },
    Misc = {
        Fullbright = false,
        NoFog = false,
        FOV = 70,
        AntiAFK = false,
        Speed = 16,
        JumpPower = 50,
    }
}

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

local function SafeCall(fn, ...)
    local args = {...}
    local ok, err = pcall(function()
        return fn(unpack(args))
    end)
    return ok, err
end

-- Cleanup
local function Cleanup()
    pcall(function()
        if CoreGui:FindFirstChild("VexZaysScripts") then
            CoreGui.VexZaysScripts:Destroy()
        end
    end)
    pcall(function()
        if LocalPlayer.PlayerGui:FindFirstChild("VexZaysScripts") then
            LocalPlayer.PlayerGui.VexZaysScripts:Destroy()
        end
    end)
    pcall(function()
        for _, v in pairs(Workspace:GetDescendants()) do
            if v.Name == "VexESP" or v.Name == "VexTracer" then
                v:Destroy()
            end
        end
    end)
end

Cleanup()

-- ==================== GUI PARENT SELECTION ====================
local parentGui = nil

local coreGuiWorks = pcall(function()
    local test = Instance.new("ScreenGui")
    test.Parent = CoreGui
    test:Destroy()
end)

if coreGuiWorks then
    parentGui = CoreGui
else
    parentGui = LocalPlayer:WaitForChild("PlayerGui")
end

print("[VexZays] GUI parent:", parentGui)

-- ==================== MAIN GUI ====================
local ScreenGui = Create("ScreenGui", {
    Name = "VexZaysScripts",
    Parent = parentGui,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
})

local MainFrame = Create("Frame", {
    Name = "MainFrame",
    Parent = ScreenGui,
    Size = UDim2.new(0, 560, 0, 440),
    Position = UDim2.new(0.5, -280, 0.5, -220),
    BackgroundColor3 = Color3.fromRGB(18, 18, 22),
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Active = true,
})

Create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = MainFrame })
Create("UIStroke", { Color = Color3.fromRGB(90, 60, 200), Thickness = 1.5, Parent = MainFrame })

local TopBar = Create("Frame", {
    Name = "TopBar",
    Parent = MainFrame,
    Size = UDim2.new(1, 0, 0, 40),
    BackgroundColor3 = Color3.fromRGB(24, 24, 30),
    BorderSizePixel = 0,
})

Create("TextLabel", {
    Parent = TopBar,
    Size = UDim2.new(1, -80, 1, 0),
    Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1,
    Text = "VexZaysScripts v3.0",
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

local Sidebar = Create("Frame", {
    Name = "Sidebar",
    Parent = MainFrame,
    Size = UDim2.new(0, 130, 1, -40),
    Position = UDim2.new(0, 0, 0, 40),
    BackgroundColor3 = Color3.fromRGB(22, 22, 28),
    BorderSizePixel = 0,
})

Create("UIListLayout", {
    Parent = Sidebar,
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
})

Create("UIPadding", {
    Parent = Sidebar,
    PaddingTop = UDim.new(0, 10),
})

local ContentArea = Create("Frame", {
    Name = "ContentArea",
    Parent = MainFrame,
    Size = UDim2.new(1, -130, 1, -40),
    Position = UDim2.new(0, 130, 0, 40),
    BackgroundColor3 = Color3.fromRGB(20, 20, 26),
    BorderSizePixel = 0,
    ClipsDescendants = true,
})

local Tabs = {}

local function CreateTab(name)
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
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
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

    button.MouseButton1Click:Connect(function()
        for _, t in pairs(Tabs) do
            t.Frame.Visible = false
            t.Button.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
            t.Button.TextColor3 = Color3.fromRGB(180, 180, 200)
        end
        frame.Visible = true
        button.BackgroundColor3 = Color3.fromRGB(90, 60, 200)
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
    end)

    return tab
end

local function AddToggle(parent, text, default, callback)
    local state = default or false
    local container = Create("Frame", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = Color3.fromRGB(28, 28, 36),
        BorderSizePixel = 0,
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = container })

    Create("TextLabel", {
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
    return container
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

    Create("TextLabel", {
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
    return container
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
    return Create("TextLabel", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.fromRGB(160, 160, 180),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
end

local function AddKeybind(parent, text, default, callback)
    local currentKey = default
    local container = Create("Frame", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = Color3.fromRGB(28, 28, 36),
        BorderSizePixel = 0,
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = container })

    Create("TextLabel", {
        Parent = container,
        Size = UDim2.new(1, -100, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.fromRGB(220, 220, 235),
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    })

    local keyBtn = Create("TextButton", {
        Parent = container,
        Size = UDim2.new(0, 80, 0, 22),
        Position = UDim2.new(1, -92, 0.5, -11),
        BackgroundColor3 = Color3.fromRGB(50, 50, 60),
        Text = currentKey.Name,
        TextColor3 = Color3.fromRGB(220, 220, 235),
        Font = Enum.Font.Gotham,
        TextSize = 12,
        AutoButtonColor = false,
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 4), Parent = keyBtn })

    local listening = false
    keyBtn.MouseButton1Click:Connect(function()
        listening = true
        keyBtn.Text = "..."
    end)

    UserInputService.InputBegan:Connect(function(input, processed)
        if listening and input.UserInputType == Enum.UserInputType.Keyboard then
            listening = false
            currentKey = input.KeyCode
            keyBtn.Text = currentKey.Name
            if callback then callback(currentKey) end
        end
    end)

    return { Container = container, Key = currentKey }
end

-- ==================== TABS ====================
local EspTab = CreateTab("ESP")
local AimTab = CreateTab("Aimbot")
local MiscTab = CreateTab("Misc")
local PlayerTab = CreateTab("Player")
local SettingsTab = CreateTab("Settings")

-- ESP TAB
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
    pcall(function()
        for _, v in pairs(Workspace:GetDescendants()) do
            if v.Name == "VexESP" or v.Name == "VexTracer" then
                v:Destroy()
            end
        end
    end)
end)

-- AIMBOT TAB
AddLabel(AimTab.Frame, "Aimbot Settings")

AddToggle(AimTab.Frame, "Enable Aimbot", false, function(v)
    Config.Aimbot.Enabled = v
end)

AddToggle(AimTab.Frame, "Silent Aim", false, function(v)
    Config.Aimbot.Silent = v
end)

AddToggle(AimTab.Frame, "Team Check", true, function(v)
    Config.Aimbot.TeamCheck = v
end)

AddToggle(AimTab.Frame, "Wall Check", false, function(v)
    Config.Aimbot.WallCheck = v
end)

AddSlider(AimTab.Frame, "FOV", 20, 500, 150, function(v)
    Config.Aimbot.FOV = v
end)

AddSlider(AimTab.Frame, "Smoothness", 1, 100, 20, function(v)
    Config.Aimbot.Smoothness = v / 100
end)

AddKeybind(AimTab.Frame, "Aim Key", Enum.KeyCode.E, function(key)
    Config.Aimbot.Key = key
end)

AddLabel(AimTab.Frame, "Hold aim key to activate")

-- MISC TAB
AddLabel(MiscTab.Frame, "World")

AddToggle(MiscTab.Frame, "Fullbright", false, function(v)
    Config.Misc.Fullbright = v
    if v then
        Lighting.Brightness = 2
        Lighting.ClockTime = 12
        Lighting.FogEnd = 100000
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
    else
        Lighting.Brightness = 1
        Lighting.FogEnd = 10000
        Lighting.Ambient = Color3.fromRGB(70, 70, 70)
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

AddSlider(MiscTab.Frame, "Camera FOV", 50, 120, 70, function(v)
    Config.Misc.FOV = v
    Camera.FieldOfView = v
end)

AddLabel(MiscTab.Frame, "Character")

AddButton(MiscTab.Frame, "Invisible Character", function()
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

AddButton(MiscTab.Frame, "Visible Character", function()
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

AddButton(MiscTab.Frame, "Reset Camera FOV", function()
    Camera.FieldOfView = 70
end)

-- PLAYER TAB
AddLabel(PlayerTab.Frame, "Character Stats")

AddSlider(PlayerTab.Frame, "WalkSpeed", 8, 200, 16, function(v)
    Config.Misc.Speed = v
    pcall(function()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            LocalPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = v
        end
    end)
end)

AddSlider(PlayerTab.Frame, "JumpPower", 50, 500, 50, function(v)
    Config.Misc.JumpPower = v
    pcall(function()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            LocalPlayer.Character:FindFirstChildOfClass("Humanoid").JumpPower = v
        end
    end)
end)

AddButton(PlayerTab.Frame, "Reset Character", function()
    pcall(function()
        if LocalPlayer.Character then
            LocalPlayer.Character:BreakJoints()
        end
    end)
end)

AddButton(PlayerTab.Frame, "Teleport to Random Player", function()
    pcall(function()
        local others = {}
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalP
