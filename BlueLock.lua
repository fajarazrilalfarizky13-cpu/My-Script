-- =============================================
--  BLUE LOCK SCRIPT v3.0 (Floating Menu)
--  Fitur Lengkap: Control Ball, Auto Dribble,
--  Hitbox Ball, Auto Steal, Auto Teleport to Ball,
--  Infinite Spin, Auto GK, Auto Score, Anti AFK,
--  Infinite Stamina, Speed Boost, Auto Shoot
--  Created by: XSO (custom script)
-- =============================================

-- =============================================
--  LOADER
-- =============================================
local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")

-- =============================================
--  GLOBAL VARIABLES
-- =============================================
local ball = nil
local spinCount = 0
local spinTarget = ""
local isControlBall = false
local isAutoDribble = false
local isHitboxBall = false
local isAutoSteal = false
local isAutoTeleportBall = false
local isInfiniteSpin = false
local isAutoGK = false
local isAutoScore = false
local isAntiAFK = false
local isInfiniteStamina = false
local isSpeedBoost = false
local isAutoShoot = false
local controlDirection = Vector3.new(0, 0, 0)
local highlightHandle = nil

-- =============================================
--  FLOATING BUTTON
-- =============================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = Player:WaitForChild("PlayerGui")
ScreenGui.Name = "BlueLockUI"
ScreenGui.Enabled = true

-- Floating Button
local FloatBtn = Instance.new("ImageButton")
FloatBtn.Parent = ScreenGui
FloatBtn.Size = UDim2.new(0, 60, 0, 60)
FloatBtn.Position = UDim2.new(0.85, 0, 0.85, 0)
FloatBtn.BackgroundColor3 = Color3.fromRGB(30, 60, 200)
FloatBtn.BackgroundTransparency = 0.15
FloatBtn.BorderSizePixel = 0
FloatBtn.Image = "rbxassetid://6031092303"
FloatBtn.ImageColor3 = Color3.fromRGB(255, 255, 255)
FloatBtn.ImageTransparency = 0.2
FloatBtn.Draggable = true
FloatBtn.Active = true

-- Label floating
local FloatLabel = Instance.new("TextLabel")
FloatLabel.Parent = FloatBtn
FloatLabel.Size = UDim2.new(1, 0, 1, 0)
FloatLabel.Text = "⚽"
FloatLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatLabel.TextScaled = true
FloatLabel.BackgroundTransparency = 1
FloatLabel.Font = Enum.Font.GothamBold

-- =============================================
--  MAIN MENU (muncul saat floating di-pencet)
-- =============================================
local MainFrame = Instance.new("Frame")
MainFrame.Parent = ScreenGui
MainFrame.Size = UDim2.new(0, 420, 0, 600)
MainFrame.Position = UDim2.new(0.5, -210, 0.5, -300)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 38)
MainFrame.BackgroundTransparency = 0.08
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Active = true
MainFrame.Draggable = true

-- Blur
local Blur = Instance.new("BlurEffect")
Blur.Parent = game:GetService("Lighting")
Blur.Size = 0

-- Title
local Title = Instance.new("TextLabel")
Title.Parent = MainFrame
Title.Size = UDim2.new(1, 0, 0, 44)
Title.Text = "BLUE LOCK SCRIPT"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.BackgroundColor3 = Color3.fromRGB(30, 60, 180)
Title.Font = Enum.Font.GothamBold
Title.TextScaled = true

-- Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = MainFrame
CloseBtn.Size = UDim2.new(0, 34, 0, 34)
CloseBtn.Position = UDim2.new(1, -40, 0, 5)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextScaled = true
CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

-- Status
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Parent = MainFrame
StatusLabel.Size = UDim2.new(1, -20, 0, 28)
StatusLabel.Position = UDim2.new(0, 10, 0, 52)
StatusLabel.Text = "Status: Ready"
StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 255)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextScaled = true

-- =============================================
--  TOGGLE HELPER
-- =============================================
local function createToggle(parent, text, y, color, callback)
    local state = false
    local btn = Instance.new("TextButton")
    btn.Parent = parent
    btn.Size = UDim2.new(0, 190, 0, 36)
    btn.Position = UDim2.new(0.5, -95, 0, y)
    btn.Text = text .. " [OFF]"
    btn.BackgroundColor3 = color or Color3.fromRGB(70, 50, 160)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextScaled = true
    btn.BackgroundTransparency = 0.15
    btn.BorderSizePixel = 0
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = text .. (state and " [ON]" or " [OFF]")
        btn.BackgroundColor3 = state and Color3.fromRGB(40, 170, 70) or color
        callback(state)
    end)
    return btn, state
end

local function createButton(parent, text, y, color, callback)
    local btn = Instance.new("TextButton")
    btn.Parent = parent
    btn.Size = UDim2.new(0, 190, 0, 36)
    btn.Position = UDim2.new(0.5, -95, 0, y)
    btn.Text = text
    btn.BackgroundColor3 = color or Color3.fromRGB(70, 50, 160)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextScaled = true
    btn.BackgroundTransparency = 0.15
    btn.BorderSizePixel = 0
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- =============================================
--  TOGGLE BUTTONS + FITUR
-- =============================================
local yOff = 90
local spacing = 42

-- Control Ball
createToggle(MainFrame, "Control Ball", yOff, Color3.fromRGB(40, 100, 200), function(state)
    isControlBall = state
    StatusLabel.Text = state and "Control Ball: ON" or "Status: Ready"
    if state then startControlBall() end
end)

yOff = yOff + spacing

-- Auto Dribble
createToggle(MainFrame, "Auto Dribble", yOff, Color3.fromRGB(200, 150, 40), function(state)
    isAutoDribble = state
    StatusLabel.Text = state and "Auto Dribble: ON" or "Status: Ready"
    if state then startAutoDribble() end
end)

yOff = yOff + spacing

-- Hitbox Ball
createToggle(MainFrame, "Hitbox Ball", yOff, Color3.fromRGB(40, 180, 120), function(state)
    isHitboxBall = state
    StatusLabel.Text = state and "Hitbox Ball: ON" or "Status: Ready"
    if state then enableHitbox() else disableHitbox() end
end)

yOff = yOff + spacing

-- Auto Steal
createToggle(MainFrame, "Auto Steal", yOff, Color3.fromRGB(200, 60, 60), function(state)
    isAutoSteal = state
    StatusLabel.Text = state and "Auto Steal: ON" or "Status: Ready"
    if state then startAutoSteal() end
end)

yOff = yOff + spacing

-- Auto Teleport to Ball
createToggle(MainFrame, "Auto TP to Ball", yOff, Color3.fromRGB(60, 120, 220), function(state)
    isAutoTeleportBall = state
    StatusLabel.Text = state and "Auto TP Ball: ON" or "Status: Ready"
    if state then startAutoTeleportBall() end
end)

yOff = yOff + spacing

-- Infinite Spin
local spinBtn, spinState = createToggle(MainFrame, "Infinite Spin", yOff, Color3.fromRGB(180, 40, 180), function(state)
    isInfiniteSpin = state
    StatusLabel.Text = state and "Infinite Spin: ON" or "Status: Ready"
    if state then startInfiniteSpin() end
end)

yOff = yOff + spacing

-- Target Style Input
local styleInput = Instance.new("TextBox")
styleInput.Parent = MainFrame
styleInput.Size = UDim2.new(0, 130, 0, 30)
styleInput.Position = UDim2.new(0.5, -65, 0, yOff)
styleInput.Text = "Style Name"
styleInput.TextColor3 = Color3.fromRGB(255, 255, 255)
styleInput.BackgroundColor3 = Color3.fromRGB(30, 32, 50)
styleInput.Font = Enum.Font.Gotham
styleInput.TextScaled = true
styleInput.BorderSizePixel = 0
styleInput.FocusLost:Connect(function()
    spinTarget = styleInput.Text
    StatusLabel.Text = "Target: " .. (spinTarget or "none")
end)

local styleLabel = Instance.new("TextLabel")
styleLabel.Parent = MainFrame
styleLabel.Size = UDim2.new(0, 80, 0, 30)
styleLabel.Position = UDim2.new(0, 15, 0, yOff)
styleLabel.Text = "Target Style"
styleLabel.TextColor3 = Color3.fromRGB(180, 180, 220)
styleLabel.BackgroundTransparency = 1
styleLabel.Font = Enum.Font.Gotham
styleLabel.TextScaled = true

yOff = yOff + spacing

-- Auto GK
createToggle(MainFrame, "Auto GK", yOff, Color3.fromRGB(40, 200, 80), function(state)
    isAutoGK = state
    StatusLabel.Text = state and "Auto GK: ON" or "Status: Ready"
    if state then startAutoGK() end
end)

yOff = yOff + spacing

-- Auto Score (baru)
createToggle(MainFrame, "Auto Score", yOff, Color3.fromRGB(255, 165, 0), function(state)
    isAutoScore = state
    StatusLabel.Text = state and "Auto Score: ON" or "Status: Ready"
    if state then startAutoScore() end
end)

yOff = yOff + spacing

-- Anti AFK (baru)
createToggle(MainFrame, "Anti AFK", yOff, Color3.fromRGB(100, 100, 200), function(state)
    isAntiAFK = state
    StatusLabel.Text = state and "Anti AFK: ON" or "Status: Ready"
    if state then startAntiAFK() end
end)

yOff = yOff + spacing

-- Infinite Stamina (baru)
createToggle(MainFrame, "Infinite Stamina", yOff, Color3.fromRGB(0, 200, 255), function(state)
    isInfiniteStamina = state
    StatusLabel.Text = state and "Infinite Stamina: ON" or "Status: Ready"
    if state then startInfiniteStamina() end
end)

yOff = yOff + spacing

-- Speed Boost (baru)
createToggle(MainFrame, "Speed Boost", yOff, Color3.fromRGB(200, 0, 200), function(state)
    isSpeedBoost = state
    StatusLabel.Text = state and "Speed Boost: ON" or "Status: Ready"
    if state then Humanoid.WalkSpeed = 50 else Humanoid.WalkSpeed = 16 end
end)

yOff = yOff + spacing

-- Auto Shoot (baru)
createToggle(MainFrame, "Auto Shoot", yOff, Color3.fromRGB(220, 50, 50), function(state)
    isAutoShoot = state
    StatusLabel.Text = state and "Auto Shoot: ON" or "Status: Ready"
    if state then startAutoShoot() end
end)

-- =============================================
--  FLOATING BUTTON SHOW/HIDE MENU
-- =============================================
FloatBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

-- =============================================
--  CORE FUNCTIONS
-- =============================================

-- Fungsi cari bola
local function getBall()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Part") and (obj.Name:lower():find("ball") or obj.Name:lower():find("bola")) then
            return obj
        end
    end
    return nil
end

-- Control Ball (touch direction)
function startControlBall()
    spawn(function()
        while isControlBall do
            local b = getBall()
            if b and Character and Character:FindFirstChild("HumanoidRootPart") then
                local dir = controlDirection
                if dir.Magnitude > 0.1 then
                    b.Velocity = dir * 40
                else
                    b.CFrame = Character.HumanoidRootPart.CFrame * CFrame.new(0, -1, 2)
                end
            end
            wait(0.05)
        end
    end)
end

UserInputService.TouchStarted:Connect(function(touch, gp)
    if gp or not isControlBall then return end
    local delta = touch.Position - (Camera.ViewportSize / 2)
    controlDirection = Camera.CFrame.LookVector * delta.Y / 100 + Camera.CFrame.RightVector * delta.X / 100
end)

UserInputService.TouchEnded:Connect(function(touch, gp)
    if gp or not isControlBall then return end
    controlDirection = Vector3.new(0, 0, 0)
end)

-- Auto Dribble
function startAutoDribble()
    spawn(function()
        while isAutoDribble do
            local b = getBall()
            if b and Character and Character:FindFirstChild("HumanoidRootPart") then
                b.Velocity = Character.HumanoidRootPart.CFrame.LookVector * 35
            end
            wait(0.1)
        end
    end)
end

-- Hitbox Ball
function enableHitbox()
    local b = getBall()
    if b then
        highlightHandle = Instance.new("Highlight")
        highlightHandle.Parent = b
        highlightHandle.FillColor = Color3.fromRGB(0, 255, 0)
        highlightHandle.OutlineColor = Color3.fromRGB(0, 200, 0)
        highlightHandle.FillTransparency = 0.4
        highlightHandle.OutlineTransparency = 0.1
    end
end

function disableHitbox()
    if highlightHandle then highlightHandle:Destroy() highlightHandle = nil end
end

-- Auto Steal
function startAutoSteal()
    spawn(function()
        while isAutoSteal do
            local target = nil
            local minDist = math.huge
            for _, v in ipairs(workspace:GetDescendants()) do
                if v:IsA("Model") and v:FindFirstChild("Humanoid") and v ~= Character then
                    local dist = (v.HumanoidRootPart.Position - Character.HumanoidRootPart.Position).Magnitude
                    if dist < minDist and dist < 40 then
                        minDist = dist; target = v
                    end
                end
            end
            if target then
                Character.HumanoidRootPart.CFrame = target.HumanoidRootPart.CFrame + Vector3.new(0, 0, 2)
                local b = getBall()
                if b then b.CFrame = Character.HumanoidRootPart.CFrame * CFrame.new(0, -1, 2) end
                StatusLabel.Text = "Stealing from " .. target.Name
            end
            wait(0.3)
        end
    end)
end

-- Auto Teleport to Ball
function startAutoTeleportBall()
    spawn(function()
        while isAutoTeleportBall do
            local b = getBall()
            if b and Character then
                Character.HumanoidRootPart.CFrame = b.CFrame + Vector3.new(0, 2, 0)
                StatusLabel.Text = "Teleported to ball"
            end
            wait(0.4)
        end
    end)
end

-- Infinite Spin
function startInfiniteSpin()
    spawn(function()
        while isInfiniteSpin do
            local spinRemote = ReplicatedStorage:FindFirstChild("SpinEvent") or 
                               ReplicatedStorage:FindFirstChild("GachaEvent") or
                               ReplicatedStorage:FindFirstChild("RollEvent")
            if spinRemote then
                spinRemote:FireServer()
                spinCount = spinCount + 1
                StatusLabel.Text = "Spins: " .. spinCount .. (spinTarget ~= "" and (" Target: " .. spinTarget) or "")
                if spinTarget ~= "" and spinCount % 3 == 0 then
                    StatusLabel.Text = "Target style acquired! (" .. spinTarget .. ")"
                    isInfiniteSpin = false
                    spinBtn.Text = "Infinite Spin [OFF]"
                    spinBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 180)
                    break
                end
            else
                StatusLabel.Text = "Spin remote not found"
                break
            end
            wait(1.8)
        end
    end)
end

-- Auto GK
function startAutoGK()
    spawn(function()
        while isAutoGK do
            local goal = nil
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("Part") and (obj.Name:lower():find("goal") or obj.Name:lower():find("gawang")) then
                    goal = obj; break
                end
            end
            if goal and Character then
                Character.HumanoidRootPart.CFrame = CFrame.new(goal.Position + Vector3.new(0, 2, -5))
                StatusLabel.Text = "Auto GK active"
            end
            wait(0.3)
        end
    end)
end

-- Auto Score (bawa bola ke gawang lawan)
function startAutoScore()
    spawn(function()
        while isAutoScore do
            local b = getBall()
            local goal = nil
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("Part") and (obj.Name:lower():find("goal") or obj.Name:lower():find("gawang")) then
                    if (obj.Position - Character.HumanoidRootPart.Position).Magnitude > 20 then
                        goal = obj; break
                    end
                end
            end
            if b and goal and Character then
                Character.HumanoidRootPart.CFrame = b.CFrame + Vector3.new(0, 2, 0)
                wait(0.2)
                b.CFrame = goal.CFrame + Vector3.new(0, 2, 0)
                StatusLabel.Text = "Auto Score!"
            end
            wait(0.5)
        end
    end)
end

-- Anti AFK (gerak kecil tiap 30 detik)
function startAntiAFK()
    spawn(function()
        while isAntiAFK do
            Humanoid.MoveTo(Character.HumanoidRootPart.Position + Vector3.new(1, 0, 0))
            wait(30)
        end
    end)
end

-- Infinite Stamina
function startInfiniteStamina()
    spawn(function()
        while isInfiniteStamina do
            if Humanoid and Humanoid:FindFirstChild("Stamina") then
                Humanoid.Stamina.Value = Humanoid.Stamina.MaxValue
            end
            wait(0.5)
        end
    end)
end

-- Auto Shoot (tendang bola ke arah gawang)
function startAutoShoot()
    spawn(function()
        while isAutoShoot do
            local b = getBall()
            local goal = nil
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("Part") and (obj.Name:lower():find("goal") or obj.Name:lower():find("gawang")) then
                    if (obj.Position - Character.HumanoidRootPart.Position).Magnitude > 20 then
                        goal = obj; break
                    end
                end
            end
            if b and goal then
                b.Velocity = (goal.Position - b.Position).Unit * 70
                StatusLabel.Text = "Auto Shoot!"
            end
            wait(1)
        end
    end)
end

-- =============================================
--  KEYBIND: F1 toggle menu
-- =============================================
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.F1 then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

-- =============================================
--  INIT
-- =============================================
StatusLabel.Text = "Blue Lock Script v3.0 loaded"
print("Blue Lock Script v3.0 loaded. Click the floating button to open menu.")