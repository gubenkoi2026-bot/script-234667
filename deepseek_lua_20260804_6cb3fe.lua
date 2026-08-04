-- FLICK Script v7.0
-- Добавлен Movement: Speed (WalkSpeed) и Noclip

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Глобальные настройки
local Settings = {
    ESP = true,
    Box = true,
    Name = true,
    Metres = true,
    Tool = true,
    Chams = true,
    HP = true,
    Aimbot = true,
    FOV = 50,
    TeamCheck = false,
    Smoothness = 0.25,
    AimPart = "Head",
    ShowFOV = true,
    Speed = false,
    SpeedValue = 50,
    Noclip = false
}

-- Вспомогательные функции
local function WorldToScreen(pos)
    local vec, onScreen = Camera:WorldToScreenPoint(pos)
    return Vector2.new(vec.X, vec.Y), onScreen
end

local function GetEspColor(plr)
    if plr == LocalPlayer then return Color3.fromRGB(0, 255, 0) end
    if Settings.TeamCheck and plr.Team == LocalPlayer.Team then
        return Color3.fromRGB(0, 255, 0)
    end
    return Color3.fromRGB(255, 50, 50)
end

local function GetHealthColor(health, maxHealth)
    local percent = health / maxHealth
    if percent > 0.6 then
        return Color3.fromRGB(0, 255, 0)
    elseif percent > 0.3 then
        return Color3.fromRGB(255, 255, 0)
    else
        return Color3.fromRGB(255, 0, 0)
    end
end

-- ====== ESP ФУНКЦИИ ======

local function DrawNickname(plr, center, topY, color)
    if not Settings.Name then return end
    local name = Drawing.new("Text")
    name.Text = plr.Name
    name.Color = color
    name.Size = 14
    name.Center = true
    name.Position = Vector2.new(center.X, topY - 18)
    name.Visible = true
    task.wait()
    name:Remove()
end

local function DrawBox(plr, left, top, width, height, color)
    if not Settings.Box then return end
    local box = Drawing.new("Square")
    box.Thickness = 1.5
    box.Color = color
    box.Filled = false
    box.Size = Vector2.new(width, height)
    box.Position = Vector2.new(left, top)
    box.Visible = true
    task.wait()
    box:Remove()
end

local function DrawMetres(plr, center, bottomY)
    if not Settings.Metres then return end
    local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local dist = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and
                 (LocalPlayer.Character.HumanoidRootPart.Position - root.Position).Magnitude) or 0
    local metres = Drawing.new("Text")
    metres.Text = string.format("%.1f m", dist)
    metres.Color = Color3.fromRGB(200, 200, 200)
    metres.Size = 12
    metres.Center = true
    metres.Position = Vector2.new(center.X, bottomY + 28)
    metres.Visible = true
    task.wait()
    metres:Remove()
end

local function DrawTool(plr, center, bottomY)
    if not Settings.Tool then return end
    local tool = plr.Character:FindFirstChildOfClass("Tool")
    if not tool then return end
    local toolLabel = Drawing.new("Text")
    toolLabel.Text = tool.Name
    toolLabel.Color = Color3.fromRGB(255, 200, 50)
    toolLabel.Size = 12
    toolLabel.Center = true
    toolLabel.Position = Vector2.new(center.X, bottomY + 44)
    toolLabel.Visible = true
    task.wait()
    toolLabel:Remove()
end

local function DrawHP(plr, bottomPos)
    if not Settings.HP then return end
    local humanoid = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    
    local health = humanoid.Health
    local maxHealth = humanoid.MaxHealth
    local percent = math.clamp(health / maxHealth, 0, 1)
    
    local barWidth = 50
    local barHeight = 4
    local barX = bottomPos.X - barWidth / 2
    local barY = bottomPos.Y + 6
    
    local bgBar = Drawing.new("Square")
    bgBar.Thickness = 1
    bgBar.Color = Color3.fromRGB(40, 40, 40)
    bgBar.Filled = true
    bgBar.Size = Vector2.new(barWidth, barHeight)
    bgBar.Position = Vector2.new(barX, barY)
    bgBar.Visible = true
    task.wait()
    bgBar:Remove()
    
    local fillBar = Drawing.new("Square")
    fillBar.Thickness = 1
    fillBar.Color = GetHealthColor(health, maxHealth)
    fillBar.Filled = true
    fillBar.Size = Vector2.new(barWidth * percent, barHeight)
    fillBar.Position = Vector2.new(barX, barY)
    fillBar.Visible = true
    task.wait()
    fillBar:Remove()
    
    local hpText = Drawing.new("Text")
    hpText.Text = string.format("%.0f / %.0f", health, maxHealth)
    hpText.Color = Color3.fromRGB(255, 255, 255)
    hpText.Size = 11
    hpText.Center = true
    hpText.Position = Vector2.new(bottomPos.X, barY + barHeight + 2)
    hpText.Visible = true
    task.wait()
    hpText:Remove()
end

local function DrawChams(plr, color)
    if not Settings.Chams then return end
    if not plr.Character then return end
    for _, part in pairs(plr.Character:GetChildren()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
            local original = part.Material
            local origColor = part.Color
            part.Material = Enum.Material.Neon
            part.Color = color
            task.wait()
            part.Material = original
            part.Color = origColor
        end
    end
end

local function DrawFullESP(plr)
    if not Settings.ESP then return end
    if not plr.Character then return end
    local root = plr.Character:FindFirstChild("HumanoidRootPart")
    local head = plr.Character:FindFirstChild("Head")
    if not root or not head then return end

    local bottomPos, bottomOn = WorldToScreen(root.Position - Vector3.new(0, 0.5, 0))
    local topPos, topOn = WorldToScreen(head.Position + Vector3.new(0, 0.5, 0))
    if not bottomOn or not topOn then return end

    local height = bottomPos.Y - topPos.Y
    local width = height * 0.5
    local center = Vector2.new(topPos.X, topPos.Y + height / 2)
    local left = center.X - width / 2
    local top = center.Y - height / 2

    local color = GetEspColor(plr)

    DrawHP(plr, bottomPos)
    DrawMetres(plr, center, bottomPos.Y)
    DrawTool(plr, center, bottomPos.Y)
    DrawBox(plr, left, top, width, height, color)
    DrawNickname(plr, center, top, color)
    DrawChams(plr, color)
end

-- ====== MOVEMENT ФУНКЦИИ ======
local function ApplySpeed()
    if not Settings.Speed then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = Settings.SpeedValue
    end
end

local function ApplyNoclip()
    if not Settings.Noclip then return end
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in pairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
end

-- ====== FOV КРУГ ======
local fovCircle = nil

local function CreateFOVCircle()
    if fovCircle then
        fovCircle:Remove()
        fovCircle = nil
    end
    
    if not Settings.ShowFOV then return end
    if not Settings.Aimbot then return end
    
    fovCircle = Drawing.new("Circle")
    fovCircle.Thickness = 1.5
    fovCircle.Color = Color3.fromRGB(255, 255, 255)
    fovCircle.Filled = false
    fovCircle.NumSides = 64
    fovCircle.Transparency = 0.5
    
    local viewportSize = Camera.ViewportSize
    local fovRad = math.rad(Settings.FOV)
    local radius = (viewportSize.Y / 2) * math.tan(fovRad / 2) / math.tan(math.rad(Camera.FieldOfView / 2))
    fovCircle.Radius = radius
    fovCircle.Position = Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)
    fovCircle.Visible = true
end

local function UpdateFOVCircle()
    if not fovCircle then 
        CreateFOVCircle()
        return 
    end
    
    local viewportSize = Camera.ViewportSize
    local fovRad = math.rad(Settings.FOV)
    local radius = (viewportSize.Y / 2) * math.tan(fovRad / 2) / math.tan(math.rad(Camera.FieldOfView / 2))
    fovCircle.Radius = radius
    fovCircle.Position = Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)
    fovCircle.Visible = Settings.ShowFOV and Settings.Aimbot
end

-- ====== AIMBOT ======
local function GetBestTarget()
    local bestTarget = nil
    local bestScore = math.huge
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local currentPos = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not currentPos then return nil end

    for _, plr in pairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        if not plr.Character then continue end
        if Settings.TeamCheck and plr.Team == LocalPlayer.Team then continue end

        local targetPart = plr.Character:FindFirstChild(Settings.AimPart) or plr.Character:FindFirstChild("Head")
        if not targetPart then continue end

        local targetPos, onScreen = WorldToScreen(targetPart.Position)
        if not onScreen then continue end

        local fovDist = (targetPos - center).Magnitude
        if fovCircle and fovDist > fovCircle.Radius then continue end

        local dist = (currentPos.Position - targetPart.Position).Magnitude
        local score = fovDist * 1.0 + dist * 0.01
        if score < bestScore then
            bestScore = score
            bestTarget = plr
        end
    end

    return bestTarget
end

local function SmoothAim(targetPos)
    if not targetPos then return end
    local currentCFrame = Camera.CFrame
    local targetCFrame = CFrame.new(currentCFrame.Position, targetPos)
    local smoothFactor = Settings.Smoothness
    local newCFrame = currentCFrame:Lerp(targetCFrame, smoothFactor)
    Camera.CFrame = newCFrame
end

local function RunAimbot()
    if not Settings.Aimbot then return end
    if not LocalPlayer.Character then return end
    
    local target = GetBestTarget()
    if target and target.Character then
        local targetPart = target.Character:FindFirstChild(Settings.AimPart) or target.Character:FindFirstChild("Head")
        if targetPart then
            SmoothAim(targetPart.Position)
            
            local screenPos, onScreen = WorldToScreen(targetPart.Position)
            if onScreen and Settings.ESP then
                local indicator = Drawing.new("Circle")
                indicator.Thickness = 2
                indicator.Color = Color3.fromRGB(255, 0, 0)
                indicator.Filled = false
                indicator.NumSides = 32
                indicator.Radius = 15
                indicator.Position = screenPos
                indicator.Visible = true
                task.wait()
                indicator:Remove()
            end
        end
    end
end

-- ====== GUI ======
local function CreateGUI()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Parent = game.CoreGui
    ScreenGui.Name = "FLICK"

    local MainFrame = Instance.new("Frame")
    MainFrame.Parent = ScreenGui
    MainFrame.Size = UDim2.new(0, 280, 0, 560)
    MainFrame.Position = UDim2.new(0, 10, 0, 10)
    MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    MainFrame.BackgroundTransparency = 0.15
    MainFrame.BorderSizePixel = 0
    MainFrame.Visible = true

    local UICorner = Instance.new("UICorner")
    UICorner.Parent = MainFrame
    UICorner.CornerRadius = UDim.new(0, 10)

    local Title = Instance.new("TextLabel")
    Title.Parent = MainFrame
    Title.Size = UDim2.new(1, 0, 0, 35)
    Title.Position = UDim2.new(0, 0, 0, 0)
    Title.Text = "FLICK"
    Title.TextColor3 = Color3.fromRGB(255, 50, 50)
    Title.TextSize = 24
    Title.Font = Enum.Font.GothamBold
    Title.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    Title.BackgroundTransparency = 0.3
    Title.BorderSizePixel = 0

    local function MakeToggle(parent, text, default, ypos, callback)
        local frame = Instance.new("Frame")
        frame.Parent = parent
        frame.Size = UDim2.new(1, -20, 0, 28)
        frame.Position = UDim2.new(0, 10, 0, ypos)
        frame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
        frame.BackgroundTransparency = 0.2
        frame.BorderSizePixel = 0

        local label = Instance.new("TextLabel")
        label.Parent = frame
        label.Size = UDim2.new(0, 150, 1, 0)
        label.Position = UDim2.new(0, 5, 0, 0)
        label.Text = text
        label.TextColor3 = Color3.fromRGB(220, 220, 220)
        label.TextSize = 14
        label.Font = Enum.Font.Gotham
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.BackgroundTransparency = 1

        local toggle = Instance.new("TextButton")
        toggle.Parent = frame
        toggle.Size = UDim2.new(0, 40, 1, -4)
        toggle.Position = UDim2.new(1, -45, 0, 2)
        toggle.BackgroundColor3 = default and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(80, 80, 80)
        toggle.Text = default and "ON" or "OFF"
        toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
        toggle.TextSize = 12
        toggle.Font = Enum.Font.GothamBold
        toggle.BorderSizePixel = 0

        local state = default
        toggle.MouseButton1Click:Connect(function()
            state = not state
            toggle.BackgroundColor3 = state and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(80, 80, 80)
            toggle.Text = state and "ON" or "OFF"
            callback(state)
            if text == "Aimbot" or text == "Show FOV" then
                UpdateFOVCircle()
            end
        end)

        return frame
    end

    local function MakeSlider(parent, text, min, max, default, ypos, callback)
        local frame = Instance.new("Frame")
        frame.Parent = parent
        frame.Size = UDim2.new(1, -20, 0, 40)
        frame.Position = UDim2.new(0, 10, 0, ypos)
        frame.BackgroundTransparency = 1

        local label = Instance.new("TextLabel")
        label.Parent = frame
        label.Size = UDim2.new(0, 160, 0, 18)
        label.Position = UDim2.new(0, 5, 0, 0)
        label.Text = text .. ": " .. tostring(default)
        label.TextColor3 = Color3.fromRGB(220, 220, 220)
        label.TextSize = 13
        label.Font = Enum.Font.Gotham
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.BackgroundTransparency = 1

        local slider = Instance.new("Frame")
        slider.Parent = frame
        slider.Size = UDim2.new(1, -60, 0, 6)
        slider.Position = UDim2.new(0, 5, 0, 24)
        slider.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
        slider.BorderSizePixel = 0

        local fill = Instance.new("Frame")
        fill.Parent = slider
        fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
        fill.BorderSizePixel = 0

        local value = default
        local dragging = false

        slider.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
            end
        end)
        slider.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)
        slider.InputChanged:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                local pos = math.clamp((input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
                value = math.round(min + pos * (max - min))
                fill.Size = UDim2.new(pos, 0, 1, 0)
                label.Text = text .. ": " .. tostring(value)
                callback(value)
                if text == "FOV" then
                    UpdateFOVCircle()
                end
            end
        end)

        return frame
    end

    -- ESP блок
    MakeToggle(MainFrame, "ESP", true, 40, function(val) Settings.ESP = val end)
    MakeToggle(MainFrame, "Box", true, 72, function(val) Settings.Box = val end)
    MakeToggle(MainFrame, "Name", true, 104, function(val) Settings.Name = val end)
    MakeToggle(MainFrame, "Metres", true, 136, function(val) Settings.Metres = val end)
    MakeToggle(MainFrame, "Tool", true, 168, function(val) Settings.Tool = val end)
    MakeToggle(MainFrame, "Chams", true, 200, function(val) Settings.Chams = val end)
    MakeToggle(MainFrame, "HP", true, 232, function(val) Settings.HP = val end)

    -- Aimbot блок
    MakeToggle(MainFrame, "Aimbot", true, 272, function(val) 
        Settings.Aimbot = val
        if not val then
            if fovCircle then
                fovCircle.Visible = false
            end
        else
            UpdateFOVCircle()
        end
    end)
    MakeToggle(MainFrame, "Show FOV", true, 304, function(val) 
        Settings.ShowFOV = val
        UpdateFOVCircle()
    end)
    MakeToggle(MainFrame, "Team Check", false, 336, function(val) Settings.TeamCheck = val end)

    MakeSlider(MainFrame, "FOV", 1, 200, 50, 368, function(val) 
        Settings.FOV = val
    end)
    MakeSlider(MainFrame, "Smoothness", 1, 50, 25, 412, function(val) 
        Settings.Smoothness = val / 100 
    end)

    local aimPartBtn = Instance.new("TextButton")
    aimPartBtn.Parent = MainFrame
    aimPartBtn.Size = UDim2.new(0, 120, 0, 28)
    aimPartBtn.Position = UDim2.new(0, 10, 0, 456)
    aimPartBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    aimPartBtn.Text = "Target: Head"
    aimPartBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    aimPartBtn.TextSize = 13
    aimPartBtn.Font = Enum.Font.GothamBold
    aimPartBtn.BorderSizePixel = 0

    aimPartBtn.MouseButton1Click:Connect(function()
        if Settings.AimPart == "Head" then
            Settings.AimPart = "HumanoidRootPart"
            aimPartBtn.Text = "Target: Body"
        else
            Settings.AimPart = "Head"
            aimPartBtn.Text = "Target: Head"
        end
    end)

    -- Movement блок
    MakeToggle(MainFrame, "Speed", false, 496, function(val) 
        Settings.Speed = val
        if val then ApplySpeed() end
    end)
    MakeSlider(MainFrame, "Speed Value", 16, 200, 50, 526, function(val) 
        Settings.SpeedValue = val
        if Settings.Speed then ApplySpeed() end
    end)

    MakeToggle(MainFrame, "Noclip", false, 560, function(val) 
        Settings.Noclip = val
        if val then ApplyNoclip() end
    end)

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.Insert then
            MainFrame.Visible = not MainFrame.Visible
        end
    end)

    return MainFrame
end

-- ====== ОСНОВНОЙ ЦИКЛ ======
CreateGUI()

task.wait(0.5)
CreateFOVCircle()

Camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
    UpdateFOVCircle()
end)

-- Основные циклы
RunService.Stepped:Connect(function()
    -- ESP
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            DrawFullESP(plr)
        end
    end
    
    -- Noclip (постоянное применение)
    if Settings.Noclip then
        ApplyNoclip()
    end
    
    -- Speed (если не активно, сбрасываем до дефолта)
    if not Settings.Speed then
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.WalkSpeed ~= 16 then
                hum.WalkSpeed = 16
            end
        end
    end
end)

RunService.RenderStepped:Connect(function()
    RunAimbot()
    if fovCircle and fovCircle.Visible then
        local viewportSize = Camera.ViewportSize
        fovCircle.Position = Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)
    end
end)

print("[+] FLICK v7.0 loaded (Speed + Noclip added). Press Insert to toggle GUI.")