-- =============================================
--  BLUE LOCK CATCH v3.0 (Catch Anywhere)
--  Fokus: Tangkap Bola Terbang DI MANA SAJA
--  Fitur: Auto Catch Anywhere, Speed Boost, Auto Steal
--  UI Bisa Digeser
-- =============================================

local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local UserInputService = game:GetService("UserInputService")

-- =============================================
--  VARIABLES
-- =============================================
local isAutoCatch = false
local isSpeedBoost = false
local isAutoSteal = false

-- =============================================
--  FUNGSI CARI BOLA
-- =============================================
local function findBall()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and (obj.Name:lower():find("ball") or obj.Name:lower():find("bola")) then
            return obj
        end
    end
    return nil
end

-- =============================================
--  UI FLOATING BUTTON
-- =============================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = Player:WaitForChild("PlayerGui")
ScreenGui.Name = "BlueLockUI"
ScreenGui.Enabled = true

-- Floating Button (bisa digeser)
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

local FloatLabel = Instance.new("TextLabel")
FloatLabel.Parent = FloatBtn
FloatLabel.Size = UDim2.new(1, 0, 1, 0)
FloatLabel.Text = "⚽"
FloatLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatLabel.TextScaled = true
FloatLabel.BackgroundTransparency = 1
FloatLabel.Font = Enum.Font.GothamBold

-- =============================================
--  MENU UTAMA (Bisa Digeser)
-- =============================================
local MainFrame = Instance.new("Frame")
MainFrame.Parent = ScreenGui
MainFrame.Size = UDim2.new(0, 400, 0, 280)
MainFrame.Position = UDim2.new(0.5, -200, 0.5, -140)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 38)
MainFrame.BackgroundTransparency = 0.08
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Active = true
MainFrame.Draggable = true

-- Title
local Title = Instance.new("TextLabel")
Title.Parent = MainFrame
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Text = "⚽ AUTO CATCH"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.BackgroundColor3 = Color3.fromRGB(30, 60, 180)
Title.Font = Enum.Font.GothamBold
Title.TextScaled = true

-- Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = MainFrame
CloseBtn.Size = UDim2.new(0, 34, 0, 34)
CloseBtn.Position = UDim2.new(1, -40, 0, 3)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextScaled = true
CloseBtn.MouseButton1Click:Connect(function() MainFrame.Visible = false end)

-- Status
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Parent = MainFrame
StatusLabel.Size = UDim2.new(1, -20, 0, 28)
StatusLabel.Position = UDim2.new(0, 10, 0, 48)
StatusLabel.Text = "Status: Ready"
StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 255)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextScaled = true

-- =============================================
--  TOGGLE BUTTONS (Grid 2 Kolom)
-- =============================================
local GridLayout = Instance.new("Frame")
GridLayout.Parent = MainFrame
GridLayout.Size = UDim2.new(1, -20, 1, -90)
GridLayout.Position = UDim2.new(0, 10, 0, 80)
GridLayout.BackgroundTransparency = 1

-- Helper
local function createToggle(text, y, color, callback)
    local btn = Instance.new("TextButton")
    btn.Parent = GridLayout
    btn.Size = UDim2.new(0, 180, 0, 36)
    btn.Position = UDim2.new(0.5, -90, 0, y)
    btn.Text = text .. " [OFF]"
    btn.BackgroundColor3 = color or Color3.fromRGB(70, 50, 160)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextScaled = true
    btn.BackgroundTransparency = 0.15
    btn.BorderSizePixel = 0

    local state = false
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = text .. (state and " [ON]" or " [OFF]")
        btn.BackgroundColor3 = state and Color3.fromRGB(40, 170, 70) or color
        callback(state)
    end)
    return btn
end

-- ---- FITUR 1: AUTO CATCH (Tangkap di mana saja) ----
createToggle("Auto Catch Anywhere", 0, Color3.fromRGB(40, 200, 80), function(state)
    isAutoCatch = state
    StatusLabel.Text = state and "Auto Catch: ON (anywhere)" or "Status: Ready"
    if state then startAutoCatch() end
end)

-- ---- FITUR 2: SPEED BOOST ----
createToggle("Speed Boost", 50, Color3.fromRGB(200, 0, 200), function(state)
    isSpeedBoost = state
    StatusLabel.Text = state and "Speed Boost: ON" or "Status: Ready"
    if state then Humanoid.WalkSpeed = 50 else Humanoid.WalkSpeed = 16 end
end)

-- ---- FITUR 3: AUTO STEAL ----
createToggle("Auto Steal", 100, Color3.fromRGB(200, 60, 60), function(state)
    isAutoSteal = state
    StatusLabel.Text = state and "Auto Steal: ON" or "Status: Ready"
    if state then startAutoSteal() end
end)

-- =============================================
--  FLOATING BUTTON SHOW/HIDE MENU
-- =============================================
FloatBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

-- =============================================
--  CORE FUNGSI AUTO CATCH (DI MANA SAJA)
-- =============================================
function startAutoCatch()
    spawn(function()
        while isAutoCatch do
            local ball = findBall()
            if ball and Character and Character:FindFirstChild("HumanoidRootPart") then
                -- Cek apakah bola terbang (velocity > 5)
                local speed = ball.Velocity.Magnitude
                if speed > 5 then
                    -- Teleport ke posisi bola (seperti melompat menangkap)
                    Character.HumanoidRootPart.CFrame = ball.CFrame + Vector3.new(0, 3, 0)
                    StatusLabel.Text = "🚀 Catching ball! (" .. math.floor(speed) .. " speed)"
                    task.wait(0.1)
                    -- Ambil bola
                    if ball and Character then
                        ball.CFrame = Character.HumanoidRootPart.CFrame * CFrame.new(0, -1, 2)
                        ball.Velocity = Vector3.new(0, 0, 0) -- Stop bola
                        StatusLabel.Text = "✅ Ball caught!"
                    end
                else
                    StatusLabel.Text = "⏳ Waiting for ball to fly..."
                end
            end
            task.wait(0.15)
        end
    end)
end

-- =============================================
--  CORE FUNGSI AUTO STEAL
-- =============================================
function startAutoSteal()
    spawn(function()
        while isAutoSteal do
            local target = nil
            local minDist = math.huge
            for _, v in ipairs(workspace:GetDescendants()) do
                if v:IsA("Model") and v:FindFirstChild("Humanoid") and v ~= Character then
                    local dist = (v.HumanoidRootPart.Position - Character.HumanoidRootPart.Position).Magnitude
                    if dist < minDist and dist < 30 then
                        minDist = dist
                        target = v
                    end
                end
            end
            if target then
                Character.HumanoidRootPart.CFrame = target.HumanoidRootPart.CFrame + Vector3.new(0, 0, 2)
                local b = findBall()
                if b then
                    b.CFrame = Character.HumanoidRootPart.CFrame * CFrame.new(0, -1, 2)
                end
                StatusLabel.Text = "Stealing from " .. target.Name
            end
            task.wait(0.3)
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
StatusLabel.Text = "Auto Catch Anywhere loaded."
print("Blue Lock Catch v3.0 loaded.")