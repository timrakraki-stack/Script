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
endlocal function getTarget(partName, teamCheck, onlyVisible)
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
