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
