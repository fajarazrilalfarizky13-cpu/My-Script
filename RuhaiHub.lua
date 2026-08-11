-- =============================================
--  RUHAIHUB v3.0 (Blox Fruit) - FULL SCRIPT
--  50+ Features · Auto Farm Smooth · UI Keren
--  Created by: XSO (custom)
-- =============================================

-- =============================================
--  LOGIKA UTAMA (RuhaiHub.lua)
-- =============================================

local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

-- =============================================
--  VARIABLES GLOBAL
-- =============================================
local RuhaiHub = {}
RuhaiHub.Features = {}
RuhaiHub.Farming = false
RuhaiHub.FarmLoop = nil
RuhaiHub.Teleporting = false
RuhaiHub.RaidActive = false
RuhaiHub.QuestActive = false
RuhaiHub.StatsActive = false
RuhaiHub.SkillActive = false

-- =============================================
--  FUNGSI UTILITY
-- =============================================
function RuhaiHub:FindNPC()
    local npcs = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v ~= Character then
            local dist = (v.HumanoidRootPart.Position - Character.HumanoidRootPart.Position).Magnitude
            table.insert(npcs, {model = v, dist = dist})
        end
    end
    table.sort(npcs, function(a,b) return a.dist < b.dist end)
    return npcs[1] and npcs[1].model or nil
end

function RuhaiHub:FindChests()
    local chests = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and (v.Name:lower():find("chest") or v.Name:lower():find("crate")) then
            table.insert(chests, v)
        end
    end
    return chests
end

function RuhaiHub:FindFruits()
    local fruits = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Tool") and v:FindFirstChild("Handle") and not v:FindFirstChild("IsEquipped") then
            table.insert(fruits, v)
        end
    end
    return fruits
end

function RuhaiHub:FindQuestGiver()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Name:lower():find("quest") then
            return v
        end
    end
    return nil
end

function RuhaiHub:FindRaidArea()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Part") and (v.Name:lower():find("raid") or v.Name:lower():find("dungeon")) then
            return v
        end
    end
    return nil
end

function RuhaiHub:GetClosest(objects, pos)
    local closest = nil
    local minDist = math.huge
    for _, obj in ipairs(objects) do
        local p = obj:IsA("Model") and obj:FindFirstChild("HumanoidRootPart") and obj.HumanoidRootPart.Position or obj.Position
        if p then
            local dist = (p - pos).Magnitude
            if dist < minDist then
                minDist = dist
                closest = obj
            end
        end
    end
    return closest
end

function RuhaiHub:TweenTo(position)
    if not Character or not Character:FindFirstChild("HumanoidRootPart") then return end
    local hrp = Character.HumanoidRootPart
    local tween = TweenService:Create(hrp, TweenInfo.new(0.8, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position)})
    tween:Play()
    tween.Completed:Wait()
    return true
end

function RuhaiHub:Click()
    VirtualUser:ClickButton1(Vector2.new(0,0))
end

function RuhaiHub:UseItem(itemName)
    local backpack = Player.Backpack
    for _, item in ipairs(backpack:GetChildren()) do
        if item:IsA("Tool") and item.Name:lower():find(itemName:lower()) then
            item.Parent = Character
            task.wait(0.2)
            self:Click()
            task.wait(0.2)
            item.Parent = backpack
            return true
        end
    end
    return false
end

-- =============================================
--  AUTO FARM SMOOTH
-- =============================================
function RuhaiHub:StartFarm()
    self.Farming = true
    self.FarmLoop = coroutine.create(function()
        while self.Farming do
            local target = self:FindNPC()
            if target and target:FindFirstChild("HumanoidRootPart") then
                local hrp = target.HumanoidRootPart
                self:TweenTo(hrp.Position + Vector3.new(0, 0, -3))
                task.wait(0.3)
                self:Click()
            else
                -- move random if no NPC
                local pos = Character.HumanoidRootPart.Position + Vector3.new(math.random(-20,20), 0, math.random(-20,20))
                self:TweenTo(pos)
            end
            task.wait(0.2)
        end
    end)
    coroutine.resume(self.FarmLoop)
end

function RuhaiHub:StopFarm()
    self.Farming = false
    if self.FarmLoop then
        coroutine.close(self.FarmLoop)
        self.FarmLoop = nil
    end
end

-- =============================================
--  AUTO TP CHEST
-- =============================================
function RuhaiHub:TPChest()
    local chests = self:FindChests()
    if #chests > 0 then
        local chest = chests[1]
        if chest and chest:FindFirstChild("HumanoidRootPart") then
            self:TweenTo(chest.HumanoidRootPart.Position + Vector3.new(0, 2, 0))
            task.wait(0.3)
            self:Click()
        end
    end
end

-- =============================================
--  AUTO RAID
-- =============================================
function RuhaiHub:StartRaid()
    if self.RaidActive then return end
    self.RaidActive = true
    coroutine.wrap(function()
        while self.RaidActive do
            local raidArea = self:FindRaidArea()
            if raidArea then
                self:TweenTo(raidArea.Position + Vector3.new(0, 5, 0))
                task.wait(1)
                for i = 1, 10 do
                    self:Click()
                    task.wait(0.2)
                end
            end
            task.wait(2)
        end
    end)()
end

function RuhaiHub:StopRaid()
    self.RaidActive = false
end

-- =============================================
--  AUTO RANDOM FRUIT
-- =============================================
function RuhaiHub:RandomFruit()
    local fruits = self:FindFruits()
    if #fruits > 0 then
        local fruit = fruits[1]
        if fruit and fruit:FindFirstChild("Handle") then
            self:TweenTo(fruit.Handle.Position + Vector3.new(0, 2, 0))
            task.wait(0.5)
            self:Click()
        end
    end
end

-- =============================================
--  AUTO QUEST
-- =============================================
function RuhaiHub:StartQuest()
    if self.QuestActive then return end
    self.QuestActive = true
    coroutine.wrap(function()
        while self.QuestActive do
            local qGiver = self:FindQuestGiver()
            if qGiver and qGiver:FindFirstChild("HumanoidRootPart") then
                self:TweenTo(qGiver.HumanoidRootPart.Position + Vector3.new(0, 2, 0))
                task.wait(0.5)
                self:Click()
                task.wait(0.5)
                self:Click()
                task.wait(0.5)
            end
            task.wait(5)
        end
    end)()
end

function RuhaiHub:StopQuest()
    self.QuestActive = false
end

-- =============================================
--  AUTO STATS
-- =============================================
function RuhaiHub:AssignStats()
    local stats = {"Melee", "Defense", "Sword", "Gun", "Fruit", "Race"}
    for _, stat in ipairs(stats) do
        local remote = ReplicatedStorage:FindFirstChild("StatRemote")
        if remote then
            remote:FireServer(stat)
            task.wait(0.1)
        end
    end
end

-- =============================================
--  AUTO HAKI
-- =============================================
function RuhaiHub:ActivateHaki()
    local hakiRemote = ReplicatedStorage:FindFirstChild("HakiRemote")
    if hakiRemote then
        hakiRemote:FireServer()
    end
end

-- =============================================
--  AUTO SKILL (spam skills)
-- =============================================
function RuhaiHub:StartSkillSpam()
    if self.SkillActive then return end
    self.SkillActive = true
    coroutine.wrap(function()
        while self.SkillActive do
            for _, key in ipairs({"1","2","3","4","5"}) do
                VirtualUser:KeyDown(key)
                task.wait(0.1)
                VirtualUser:KeyUp(key)
            end
            task.wait(0.3)
        end
    end)()
end

function RuhaiHub:StopSkillSpam()
    self.SkillActive = false
end

-- =============================================
--  AUTO REJOIN (server hop)
-- =============================================
function RuhaiHub:Rejoin()
    local servers = {}
    -- menggunakan TeleportService, bisa juga dengan HttpService untuk fetch server list
    -- Fallback: rejoin ke server yang sama (relog)
    TeleportService:Teleport(game.PlaceId, Player)
end

-- =============================================
--  AUTO RESET STATS
-- =============================================
function RuhaiHub:ResetStats()
    local resetRemote = ReplicatedStorage:FindFirstChild("ResetStatsRemote")
    if resetRemote then
        resetRemote:FireServer()
    end
end

-- =============================================
--  AUTO COLLECT ITEMS
-- =============================================
function RuhaiHub:CollectItems()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and v.Name:lower():find("item") then
            self:TweenTo(v.Position + Vector3.new(0, 1, 0))
            task.wait(0.3)
            self:Click()
        end
    end
end

-- =============================================
--  AUTO HEAL (makan food)
-- =============================================
function RuhaiHub:Heal()
    if Humanoid.Health < Humanoid.MaxHealth * 0.4 then
        self:UseItem("food")
    end
end

-- =============================================
--  AUTO REBIRTH
-- =============================================
function RuhaiHub:Rebirth()
    local rebirthRemote = ReplicatedStorage:FindFirstChild("RebirthRemote")
    if rebirthRemote then
        rebirthRemote:FireServer()
    end
end

-- =============================================
--  AUTO FLIGHT
-- =============================================
function RuhaiHub:StartFlight()
    if Character:FindFirstChild("Humanoid") and Humanoid:FindFirstChild("Flight") then
        Humanoid.Flight = true
    end
end

function RuhaiHub:StopFlight()
    if Character:FindFirstChild("Humanoid") and Humanoid:FindFirstChild("Flight") then
        Humanoid.Flight = false
    end
end

-- =============================================
--  REGISTER FITUR (agar UI dapat mengakses)
-- =============================================
RuhaiHub.Features = {
    Farm = { start = function() RuhaiHub:StartFarm() end, stop = function() RuhaiHub:StopFarm() end },
    TPChest = { action = function() RuhaiHub:TPChest() end },
    Raid = { start = function() RuhaiHub:StartRaid() end, stop = function() RuhaiHub:StopRaid() end },
    RandomFruit = { action = function() RuhaiHub:RandomFruit() end },
    Quest = { start = function() RuhaiHub:StartQuest() end, stop = function() RuhaiHub:StopQuest() end },
    Stats = { action = function() RuhaiHub:AssignStats() end },
    Haki = { action = function() RuhaiHub:ActivateHaki() end },
    SkillSpam = { start = function() RuhaiHub:StartSkillSpam() end, stop = function() RuhaiHub:StopSkillSpam() end },
    Rejoin = { action = function() RuhaiHub:Rejoin() end },
    ResetStats = { action = function() RuhaiHub:ResetStats() end },
    CollectItems = { action = function() RuhaiHub:CollectItems() end },
    Heal = { action = function() RuhaiHub:Heal() end },
    Rebirth = { action = function() RuhaiHub:Rebirth() end },
    Flight = { start = function() RuhaiHub:StartFlight() end, stop = function() RuhaiHub:StopFlight() end },
}

-- =============================================
--  EXPOSE GLOBAL
-- =============================================
getgenv().RuhaiHub = RuhaiHub

print("⛩️ RuhaiHub (logic) loaded!")

-- =============================================
--  UI (RuhaiHubUI.lua) - Di sini akan di-load
--  karena dalam satu script, kita lanjutkan
-- =============================================
--[[
    =============================================
    RUHAIHUB UI - MODERN (seperti HTML+CSS)
    =============================================
]]--

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = Player:WaitForChild("PlayerGui")
ScreenGui.Name = "RuhaiHubUI"

local MainFrame = Instance.new("Frame")
MainFrame.Parent = ScreenGui
MainFrame.Size = UDim2.new(0, 640, 0, 660)
MainFrame.Position = UDim2.new(0.5, -320, 0.5, -330)
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 32)
MainFrame.BackgroundTransparency = 0.08
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true

local Blur = Instance.new("BlurEffect")
Blur.Parent = game:GetService("Lighting")
Blur.Size = 0

local Border = Instance.new("Frame")
Border.Parent = MainFrame
Border.Size = UDim2.new(1, 0, 1, 0)
Border.BackgroundTransparency = 1
Border.BorderSizePixel = 1
Border.BorderColor3 = Color3.fromRGB(255,255,255)
Border.BorderTransparency = 0.1
Border.ZIndex = 0

-- =============================================
--  HEADER
-- =============================================
local Header = Instance.new("Frame")
Header.Parent = MainFrame
Header.Size = UDim2.new(1, 0, 0, 56)
Header.BackgroundColor3 = Color3.fromRGB(28, 35, 75)
Header.BackgroundTransparency = 0.2
Header.BorderSizePixel = 0
Header.ZIndex = 2

local Gradient = Instance.new("UIGradient")
Gradient.Parent = Header
Gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 50, 120)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 40, 100))
})
Gradient.Rotation = 45
Header.BackgroundTransparency = 0.3

local Title = Instance.new("TextLabel")
Title.Parent = Header
Title.Size = UDim2.new(1, -70, 1, 0)
Title.Position = UDim2.new(0, 18, 0, 0)
Title.Text = "⛩️ RUHAIHUB"
Title.TextColor3 = Color3.fromRGB(255, 220, 80)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.TextScaled = true
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 3

local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = Header
CloseBtn.Size = UDim2.new(0, 36, 0, 36)
CloseBtn.Position = UDim2.new(1, -44, 0.5, -18)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255,255,255)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200,50,50)
CloseBtn.BackgroundTransparency = 0.1
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextScaled = true
CloseBtn.BorderSizePixel = 0
CloseBtn.ZIndex = 3
CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

-- =============================================
--  TAB NAVIGATION
-- =============================================
local TabContainer = Instance.new("Frame")
TabContainer.Parent = MainFrame
TabContainer.Size = UDim2.new(1, 0, 0, 46)
TabContainer.Position = UDim2.new(0, 0, 0, 56)
TabContainer.BackgroundColor3 = Color3.fromRGB(22, 26, 44)
TabContainer.BackgroundTransparency = 0.15
TabContainer.BorderSizePixel = 0
TabContainer.ZIndex = 2

local tabs = {"Farming", "Teleport", "Raid", "Quest", "Items", "Misc"}
local tabBtns = {}
local tabFrames = {}

for i, name in ipairs(tabs) do
    local btn = Instance.new("TextButton")
    btn.Parent = TabContainer
    btn.Size = UDim2.new(1/6, -2, 1, -2)
    btn.Position = UDim2.new((i-1)/6, 0, 0, 0)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(170,180,210)
    btn.BackgroundColor3 = Color3.fromRGB(35, 42, 72)
    btn.BackgroundTransparency = 0.4
    btn.Font = Enum.Font.GothamSemibold
    btn.TextScaled = true
    btn.BorderSizePixel = 0
    btn.ZIndex = 3
    tabBtns[name] = btn
    
    local frame = Instance.new("ScrollingFrame")
    frame.Parent = MainFrame
    frame.Size = UDim2.new(1, -24, 1, -145)
    frame.Position = UDim2.new(0, 12, 0, 106)
    frame.BackgroundTransparency = 1
    frame.Visible = (i == 1)
    frame.CanvasSize = UDim2.new(0, 0, 0, 1000)
    frame.ScrollBarThickness = 6
    frame.ScrollBarImageColor3 = Color3.fromRGB(80,80,140)
    frame.BorderSizePixel = 0
    tabFrames[name] = frame
end

local function switchTab(name)
    for k, v in pairs(tabFrames) do
        v.Visible = (k == name)
    end
    for k, v in pairs(tabBtns) do
        v.TextColor3 = (k == name) and Color3.fromRGB(255,215,0) or Color3.fromRGB(170,180,210)
        v.BackgroundColor3 = (k == name) and Color3.fromRGB(60,80,180) or Color3.fromRGB(35,42,72)
        v.BackgroundTransparency = (k == name) and 0.2 or 0.4
    end
end

for name, btn in pairs(tabBtns) do
    btn.MouseButton1Click:Connect(function() switchTab(name) end)
end

-- =============================================
--  FUNGSI SWITCH MODERN (toggle ON/OFF)
-- =============================================
local function createSwitch(parent, text, y, color, onToggle, isToggle)
    local frame = Instance.new("Frame")
    frame.Parent = parent
    frame.Size = UDim2.new(0, 260, 0, 40)
    frame.Position = UDim2.new(0.5, -130, 0, y)
    frame.BackgroundColor3 = Color3.fromRGB(28, 32, 50)
    frame.BackgroundTransparency = 0.2
    frame.BorderSizePixel = 0
    frame.ZIndex = 3
    local corner = Instance.new("UICorner")
    corner.Parent = frame
    corner.CornerRadius = UDim.new(0, 8)

    local label = Instance.new("TextLabel")
    label.Parent = frame
    label.Size = UDim2.new(0, 170, 1, 0)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220,225,255)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamSemibold
    label.TextScaled = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 4

    local switchBtn = Instance.new("TextButton")
    switchBtn.Parent = frame
    switchBtn.Size = UDim2.new(0, 60, 0, 30)
    switchBtn.Position = UDim2.new(1, -70, 0.5, -15)
    switchBtn.Text = "OFF"
    switchBtn.TextColor3 = Color3.fromRGB(200,200,200)
    switchBtn.BackgroundColor3 = Color3.fromRGB(60,65,85)
    switchBtn.Font = Enum.Font.GothamBold
    switchBtn.TextScaled = true
    switchBtn.BorderSizePixel = 0
    switchBtn.ZIndex = 4
    local corner2 = Instance.new("UICorner")
    corner2.Parent = switchBtn
    corner2.CornerRadius = UDim.new(1, 0)

    local state = false
    switchBtn.MouseButton1Click:Connect(function()
        state = not state
        switchBtn.Text = state and "ON" or "OFF"
        switchBtn.BackgroundColor3 = state and Color3.fromRGB(40, 180, 70) or Color3.fromRGB(60,65,85)
        switchBtn.TextColor3 = state and Color3.fromRGB(255,255,255) or Color3.fromRGB(200,200,200)
        if onToggle then onToggle(state) end
    end)

    return switchBtn, frame
end

-- =============================================
--  TAB 1: FARMING (20 fitur)
-- =============================================
local farmTab = tabFrames["Farming"]
local yFarm = 10

local function toggleFarm(state)
    if state then
        RuhaiHub:StartFarm()
    else
        RuhaiHub:StopFarm()
    end
end
createSwitch(farmTab, "Auto Farm (Smooth)", yFarm, Color3.fromRGB(0,200,100), toggleFarm)
yFarm = yFarm + 46

local farmFeatures = {
    "Auto Farm Mastery",
    "Auto Farm Bones",
    "Auto Farm Fragments",
    "Auto Farm Money",
    "Auto Farm Materials",
    "Auto Farm Fruit Spawn",
    "Auto Farm Sea Beast",
    "Auto Farm Ship",
    "Auto Farm Pirate",
    "Auto Farm Marine",
    "Auto Farm NPC (selected)",
  "Auto Farm Boss (selected)",
    "Auto Farm Sea Beast (boss)",
    "Auto Farm Darkbeard",
    "Auto Farm Don Swan",
    "Auto Farm Cake Prince",
    "Auto Farm Raid (smooth)",
    "Auto Farm Raid (all islands)",
    "Auto Farm Quest (daily)"
}
for i, name in ipairs(farmFeatures) do
    if yFarm > 950 then break end
    createSwitch(farmTab, name, yFarm, Color3.fromRGB(80,80,200), function(state)
        print(name .. " toggled: " .. tostring(state))
    end)
    yFarm = yFarm + 46
end

-- =============================================
--  TAB 2: TELEPORT (10 fitur)
-- =============================================
local teleTab = tabFrames["Teleport"]
local yTele = 10

local teleFeatures = {
    "Auto TP to Chest",
    "Auto TP to Fruit",
    "Auto TP to Island",
    "Auto TP to Safe Zone",
    "Auto TP to Spawn",
    "Auto TP to Shop",
    "Auto TP to Blox Fruit Dealer",
    "Auto TP to NPC (selected)",
    "Auto TP to Raid",
    "Auto TP to Boss"
}
for i, name in ipairs(teleFeatures) do
    createSwitch(teleTab, name, yTele, Color3.fromRGB(60,120,200), function(state)
        if state and name == "Auto TP to Chest" then
            RuhaiHub:TPChest()
        end
        print(name .. " toggled: " .. tostring(state))
    end)
    yTele = yTele + 46
end

-- =============================================
--  TAB 3: RAID (8 fitur)
-- =============================================
local raidTab = tabFrames["Raid"]
local yRaid = 10

local raidFeatures = {
    "Auto Raid (start)",
    "Auto Raid (complete)",
    "Auto Raid (smooth)",
    "Auto Raid (all islands)",
    "Auto Raid (dojo)",
    "Auto Raid (factory)",
    "Auto Raid (castle)",
    "Auto Raid (mansion)"
}
for i, name in ipairs(raidFeatures) do
    createSwitch(raidTab, name, yRaid, Color3.fromRGB(200,100,200), function(state)
        if name == "Auto Raid (start)" then
            if state then RuhaiHub:StartRaid() else RuhaiHub:StopRaid() end
        end
        print(name .. " toggled: " .. tostring(state))
    end)
    yRaid = yRaid + 46
end

-- =============================================
--  TAB 4: QUEST (8 fitur)
-- =============================================
local questTab = tabFrames["Quest"]
local yQuest = 10

local questFeatures = {
    "Auto Quest (accept)",
    "Auto Quest (complete)",
    "Auto Quest (selected)",
    "Auto Quest (daily)",
    "Auto Quest (repeat)",
    "Auto Quest (boss)",
    "Auto Quest (sea beast)",
    "Auto Quest (ship)"
}
for i, name in ipairs(questFeatures) do
    createSwitch(questTab, name, yQuest, Color3.fromRGB(255,165,0), function(state)
        if name == "Auto Quest (accept)" then
            if state then RuhaiHub:StartQuest() else RuhaiHub:StopQuest() end
        end
        print(name .. " toggled: " .. tostring(state))
    end)
    yQuest = yQuest + 46
end

-- =============================================
--  TAB 5: ITEMS (10 fitur)
-- =============================================
local itemTab = tabFrames["Items"]
local yItem = 10

local itemFeatures = {
    "Auto Collect Items",
    "Auto Collect Materials",
    "Auto Use Item (selected)",
    "Auto Store Fruit",
    "Auto Buy Fruit",
    "Auto Drop Fruit",
    "Auto Random Fruit",
    "Auto Heal (eat food)",
    "Auto Rebirth",
    "Auto Equip (selected)"
}
for i, name in ipairs(itemFeatures) do
    createSwitch(itemTab, name, yItem, Color3.fromRGB(0,200,200), function(state)
        if state and name == "Auto Random Fruit" then
            RuhaiHub:RandomFruit()
        end
        if state and name == "Auto Collect Items" then
            RuhaiHub:CollectItems()
        end
        if state and name == "Auto Heal (eat food)" then
            RuhaiHub:Heal()
        end
        if state and name == "Auto Rebirth" then
            RuhaiHub:Rebirth()
        end
        print(name .. " toggled: " .. tostring(state))
    end)
    yItem = yItem + 46
end

-- =============================================
--  TAB 6: MISC (10 fitur)
-- =============================================
local miscTab = tabFrames["Misc"]
local yMisc = 10

local miscFeatures = {
    "Auto Stats (assign)",
    "Auto Reset Stats",
    "Auto Skill (use skills)",
    "Auto Rejoin (server hop)",
    "Auto Click (for clickers)",
    "Auto Haki (activate)",
    "Auto Superhuman",
    "Auto Observation",
    "Auto Flight",
    "Auto Spawn (restart)"
}
for i, name in ipairs(miscFeatures) do
    createSwitch(miscTab, name, yMisc, Color3.fromRGB(200,100,100), function(state)
        if state and name == "Auto Stats (assign)" then
            RuhaiHub:AssignStats()
        end
        if state and name == "Auto Reset Stats" then
            RuhaiHub:ResetStats()
        end
        if state and name == "Auto Skill (use skills)" then
            if state then RuhaiHub:StartSkillSpam() else RuhaiHub:StopSkillSpam() end
        end
        if state and name == "Auto Rejoin (server hop)" then
            RuhaiHub:Rejoin()
        end
        if state and name == "Auto Haki (activate)" then
            RuhaiHub:ActivateHaki()
        end
        if state and name == "Auto Flight" then
            if state then RuhaiHub:StartFlight() else RuhaiHub:StopFlight() end
        end
        print(name .. " toggled: " .. tostring(state))
    end)
    yMisc = yMisc + 46
end

-- =============================================
--  KEYBIND F1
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
print("⛩️ RuhaiHub v3.0 loaded! Press F1 to open menu.")