local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local AimBot = false
local AimKey = Enum.KeyCode.E
local FOV = 150
local Smooth = 0.15
local TeamCheck = true
local AimPart = "Head"

local gui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
gui.Name = "AimGui"

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 180, 0, 90)
frame.Position = UDim2.new(0, 20, 0.5, -45)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
frame.BorderSizePixel = 0
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

local btn = Instance.new("TextButton", frame)
btn.Size = UDim2.new(1, -20, 0, 30)
btn.Position = UDim2.new(0, 10, 0, 10)
btn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
btn.Text = "AimBot: OFF"
btn.TextColor3 = Color3.new(1,1,1)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 14
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

btn.MouseButton1Click:Connect(function()
    AimBot = not AimBot
    btn.Text = "AimBot: " .. (AimBot and "ON" or "OFF")
    btn.BackgroundColor3 = AimBot and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(50, 50, 60)
end)

local function getTarget()
    local closest, shortest = nil, FOV
    local center = Camera.ViewportSize / 2
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        if TeamCheck and plr.Team == LocalPlayer.Team then continue end
        local char = plr.Character
        if not char then continue end
        local part = char:FindFirstChild(AimPart) or char:FindFirstChild("HumanoidRootPart")
        if not part then continue end
        local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then continue end
        local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
        if dist < shortest then
            shortest, closest = dist, part
        end
    end
    return closest
end

RunService.RenderStepped:Connect(function()
    if not AimBot then return end
    if not UIS:IsKeyDown(AimKey) then return end
    local target = getTarget()
    if not target then return end
    local newCFrame = CFrame.new(Camera.CFrame.Position, target.Position)
    Camera.CFrame = Camera.CFrame:Lerp(newCFrame, Smooth)
end)
