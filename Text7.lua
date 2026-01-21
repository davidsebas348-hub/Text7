-- Esperar a que el juego cargue
if not game:IsLoaded() then
    game.Loaded:Wait()
end

-- Servicios
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

-- Variables generales
local infiniteJumpEnabled = false
local noclipOn = false
local noclipConn
local flyEnabled = false
local flySpeed = 50 -- velocidad inicial del fly
local forceSpeed = 20 -- velocidad fija forzada

-- Crear ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PlayerSettingsGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = PlayerGui

-- Crear Frame movible compacto
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 250, 0, 300)
frame.Position = UDim2.new(0.5, -125, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

local originalSize = frame.Size

-- Título
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.Position = UDim2.new(0, 0, 0, 0)
title.Text = "Player Hub"
title.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Parent = frame

-- Botón minimizar
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 30, 0, 30)
minimizeBtn.Position = UDim2.new(1, -30, 0, 0)
minimizeBtn.Text = "-"
minimizeBtn.BackgroundColor3 = Color3.fromRGB(80, 0, 0)
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.TextScaled = true
minimizeBtn.Parent = frame

-- ScrollFrame para botones y TextBoxes
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, 0, 1, -30)
scrollFrame.Position = UDim2.new(0, 0, 0, 30)
scrollFrame.CanvasSize = UDim2.new(0,0,0,600)
scrollFrame.ScrollBarThickness = 8
scrollFrame.BackgroundTransparency = 1
scrollFrame.Parent = frame

local uiListLayout = Instance.new("UIListLayout")
uiListLayout.Padding = UDim.new(0,5)
uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout.Parent = scrollFrame

-- Minimizar funcionalidad
local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        scrollFrame.Visible = false
        frame.Size = UDim2.new(frame.Size.X.Scale, frame.Size.X.Offset, 0, title.Size.Y.Offset)
    else
        scrollFrame.Visible = true
        frame.Size = originalSize
    end
    minimizeBtn.Text = minimized and "+" or "-"
end)

-- Función para crear TextBox
local function createTextBox(name, placeholder)
    local textBox = Instance.new("TextBox")
    textBox.Name = name
    textBox.Size = UDim2.new(1, -20, 0, 40)
    textBox.PlaceholderText = placeholder
    textBox.ClearTextOnFocus = false
    textBox.Text = ""
    textBox.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    textBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    textBox.TextScaled = true
    textBox.Parent = scrollFrame
    return textBox
end

-- Crear TextBoxes para stats
local speedBox = createTextBox("SpeedBox", "Velocidad")
local jumpBox = createTextBox("JumpBox", "JumpPower")
local gravityBox = createTextBox("GravityBox", "Gravedad")

-- Función para crear botón
local function createButton(name, text, color)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(1, -20, 0, 40)
    button.Text = text
    button.BackgroundColor3 = color
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextScaled = true
    button.Parent = scrollFrame
    return button
end

-- Crear botones
local resetButton = createButton("ResetButton", "Reset Stats", Color3.fromRGB(70,0,0))
local infiniteJumpButton = createButton("InfiniteJumpButton", "Salto Infinito: OFF", Color3.fromRGB(0,70,0))
local noclipButton = createButton("NoclipButton", "Noclip: OFF", Color3.fromRGB(0,0,70))
local flyButton = createButton("FlyButton", "Fly: OFF", Color3.fromRGB(100,50,150))

-- TextBox de Fly (debajo del botón Fly)
local flySpeedBox = createTextBox("FlySpeedBox", "Velocidad Fly")
flySpeedBox.LayoutOrder = flyButton.LayoutOrder + 1

-- Funciones de humanoide y stats
local function setupHumanoid(humanoid)
    humanoid.UseJumpPower = true
end

local humanoid
local hrp
local cam = workspace.CurrentCamera

local function getHumanoid()
    local char = player.Character or player.CharacterAdded:Wait()
    humanoid = char:WaitForChild("Humanoid")
    hrp = humanoid.Parent:WaitForChild("HumanoidRootPart")
    setupHumanoid(humanoid)
end

getHumanoid()

-- Guardar stats originales del juego
local originalWalkSpeed = humanoid.WalkSpeed
local originalJumpPower = humanoid.JumpPower
local originalGravity = workspace.Gravity

-- Aplicar valores desde TextBoxes + Force Speed
local function applyValues()
    local speed = tonumber(speedBox.Text) or forceSpeed
    local jump = tonumber(jumpBox.Text)
    local gravity = tonumber(gravityBox.Text)
    local flyVal = tonumber(flySpeedBox.Text)

    if jump then humanoid.JumpPower = jump end
    if gravity then workspace.Gravity = gravity end
    if flyVal then flySpeed = flyVal end

    humanoid.WalkSpeed = speed
end

-- Mantener fuerza de velocidad constante
RunService.Heartbeat:Connect(function()
    if humanoid and humanoid.Parent then
        local speed = tonumber(speedBox.Text) or forceSpeed
        if humanoid.WalkSpeed ~= speed then
            humanoid.WalkSpeed = speed
        end
    end
end)

speedBox:GetPropertyChangedSignal("Text"):Connect(applyValues)
jumpBox:GetPropertyChangedSignal("Text"):Connect(applyValues)
gravityBox:GetPropertyChangedSignal("Text"):Connect(applyValues)
flySpeedBox:GetPropertyChangedSignal("Text"):Connect(applyValues)

-- Reset Stats (ahora vuelve a los valores originales del juego)
resetButton.MouseButton1Click:Connect(function()
    speedBox.Text = ""
    jumpBox.Text = ""
    gravityBox.Text = ""
    
    if humanoid then
        humanoid.WalkSpeed = originalWalkSpeed
        humanoid.JumpPower = originalJumpPower
    end
    workspace.Gravity = originalGravity
end)

-- Infinite Jump
infiniteJumpButton.MouseButton1Click:Connect(function()
    infiniteJumpEnabled = not infiniteJumpEnabled
    infiniteJumpButton.Text = infiniteJumpEnabled and "Salto Infinito: ON" or "Salto Infinito: OFF"
end)

UserInputService.JumpRequest:Connect(function()
    if infiniteJumpEnabled then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- Noclip seguro
local function toggleNoclip()
    noclipOn = not noclipOn
    if noclipOn then
        noclipConn = RunService.Stepped:Connect(function()
            local char = player.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        if noclipConn then pcall(function() noclipConn:Disconnect() end) noclipConn = nil end
    end
end

noclipButton.MouseButton1Click:Connect(function()
    toggleNoclip()
    noclipButton.Text = noclipOn and "Noclip: ON" or "Noclip: OFF"
end)

-- Fly móvil
local flyConn
local function startFly()
    if flyEnabled then return end
    flyEnabled = true
    local bg = Instance.new("BodyGyro", hrp)
    bg.MaxTorque = Vector3.new(9e9,9e9,9e9)
    bg.P = 9e4
    local bv = Instance.new("BodyVelocity", hrp)
    bv.MaxForce = Vector3.new(9e9,9e9,9e9)
    humanoid.PlatformStand = true
    flyConn = RunService.RenderStepped:Connect(function()
        if not flyEnabled then return end
        bg.CFrame = cam.CFrame
        local move = humanoid.MoveDirection
        local vertical = cam.CFrame.LookVector.Y
        bv.Velocity = Vector3.new(move.X*flySpeed, vertical*flySpeed, move.Z*flySpeed)
    end)
end

local function stopFly()
    flyEnabled = false
    humanoid.PlatformStand = false
    if flyConn then pcall(function() flyConn:Disconnect() end) end
    for _, v in pairs(hrp:GetChildren()) do
        if v:IsA("BodyGyro") or v:IsA("BodyVelocity") then v:Destroy() end
    end
end

flyButton.MouseButton1Click:Connect(function()
    if flyEnabled then stopFly() else startFly() end
    flyButton.Text = flyEnabled and "Fly: ON" or "Fly: OFF"
end)

-- Aplicar valores automáticamente cuando reaparece
player.CharacterAdded:Connect(function(char)
    humanoid = char:WaitForChild("Humanoid")
    hrp = humanoid.Parent:WaitForChild("HumanoidRootPart")
    setupHumanoid(humanoid)
    applyValues()
end)
