local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local ESP = false
local Connections = {}

local function clearESP()
    for _, c in ipairs(Connections) do
        pcall(function() c:Disconnect() end)
    end
    Connections = {}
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
        local hl = Instance.new("Highlight")
        hl.Name = "ESP_HL"
        hl.FillColor = Color3.fromRGB(255, 0, 0)
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.FillTransparency = 0.5
        hl.OutlineTransparency = 0
        hl.Adornee = char
        hl.Parent = char
    end
    if plr.Character then apply(plr.Character) end
    local c = plr.CharacterAdded:Connect(apply)
    table.insert(Connections, c)
end

local function enableESP()
    for _, p in ipairs(Players:GetPlayers()) do addESP(p) end
    local c = Players.PlayerAdded:Connect(addESP)
    table.insert(Connections, c)
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MyGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 200, 0, 120)
Frame.Position = UDim2.new(0, 50, 0, 50)
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Frame.BorderSizePixel = 0
Frame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundTransparency = 1
Title.Text = "Menu"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.Parent = Frame

local Button = Instance.new("TextButton")
Button.Size = UDim2.new(0, 160, 0, 40)
Button.Position = UDim2.new(0.5, -80, 0, 45)
Button.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
Button.Text = "ESP: OFF"
Button.TextColor3 = Color3.fromRGB(255, 255, 255)
Button.Font = Enum.Font.GothamBold
Button.TextSize = 14
Button.Parent = Frame

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(0, 6)
BtnCorner.Parent = Button

Button.MouseButton1Click:Connect(function()
    ESP = not ESP
    if ESP then
        enableESP()
        Button.Text = "ESP: ON"
        Button.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
    else
        clearESP()
        Button.Text = "ESP: OFF"
        Button.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    end
end)
