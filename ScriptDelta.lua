local P = game:GetService("Players")
local R = game:GetService("RunService")
local U = game:GetService("UserInputService")
local LP = P.LocalPlayer
local C = workspace.CurrentCamera

local Aim = false
local ESP = false
local FOV = 140
local Smooth = 0.15
local Key = Enum.KeyCode.E

local g = Instance.new("ScreenGui", LP:WaitForChild("PlayerGui"))
g.Name = "MiniMenu"
g.ResetOnSpawn = false

local f = Instance.new("Frame", g)
f.Size = UDim2.new(0, 160, 0, 80)
f.Position = UDim2.new(0, 20, 0.5, -40)
f.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
f.BorderSizePixel = 0
Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)

local b1 = Instance.new("TextButton", f)
b1.Size = UDim2.new(1, -16, 0, 28)
b1.Position = UDim2.new(0, 8, 0, 8)
b1.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
b1.Text = "Aim: OFF"
b1.TextColor3 = Color3.new(1, 1, 1)
b1.Font = Enum.Font.GothamBold
b1.TextSize = 13
Instance.new("UICorner", b1).CornerRadius = UDim.new(0, 6)

local b2 = Instance.new("TextButton", f)
b2.Size = UDim2.new(1, -16, 0, 28)
b2.Position = UDim2.new(0, 8, 0, 44)
b2.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
b2.Text = "ESP: OFF"
b2.TextColor3 = Color3.new(1, 1, 1)
b2.Font = Enum.Font.GothamBold
b2.TextSize = 13
Instance.new("UICorner", b2).CornerRadius = UDim.new(0, 6)

b1.MouseButton1Click:Connect(function()
    Aim = not Aim
    b1.Text = "Aim: " .. (Aim and "ON" or "OFF")
    b1.BackgroundColor3 = Aim and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(50, 50, 60)
end)

b2.MouseButton1Click:Connect(function()
    ESP = not ESP
    b2.Text = "ESP: " .. (ESP and "ON" or "OFF")
    b2.BackgroundColor3 = ESP and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(50, 50, 60)
    for _, pl in ipairs(P:GetPlayers()) do
        if pl ~= LP and pl.Character then
            local h = pl.Character:FindFirstChild("ESP_HL")
            if ESP and not h then
                local hl = Instance.new("Highlight")
                hl.Name = "ESP_HL"
                hl.FillColor = Color3.fromRGB(0, 255, 100)
                hl.OutlineColor = Color3.new(1, 1, 1)
                hl.Adornee = pl.Character
                hl.Parent = pl.Character
            elseif not ESP and h then
                h:Destroy()
            end
        end
    end
end)

local function target()
    local best, dist = nil, FOV
    local ctr = C.ViewportSize / 2
    for _, pl in ipairs(P:GetPlayers()) do
        if pl == LP or (pl.Team and pl.Team == LP.Team) then continue end
        local ch = pl.Character
        if not ch then continue end
        local part = ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart")
        if not part then continue end
        local pos, vis = C:WorldToViewportPoint(part.Position)
        if not vis then continue end
        local d = (Vector2.new(pos.X, pos.Y) - ctr).Magnitude
        if d < dist then dist, best = d, part end
    end
    return best
end

local conn = R.RenderStepped:Connect(function()
    if not Aim or not U:IsKeyDown(Key) then return end
    local t = target()
    if not t then return end
    C.CFrame = C.CFrame:Lerp(CFrame.new(C.CFrame.Position, t.Position), Smooth)
end)
