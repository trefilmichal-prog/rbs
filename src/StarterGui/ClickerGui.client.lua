local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local clickRequest = remotesFolder:WaitForChild("ClickRequest")
local rebirthRequest = remotesFolder:WaitForChild("RebirthRequest")
local statsUpdated = remotesFolder:WaitForChild("StatsUpdated")
local requestStats = remotesFolder:WaitForChild("RequestStats")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ClickerGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(260, 190)
panel.Position = UDim2.new(0, 20, 0, 20)
panel.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
panel.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = panel

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 12)
padding.PaddingBottom = UDim.new(0, 12)
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = panel

local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Vertical
layout.Padding = UDim.new(0, 8)
layout.Parent = panel

local function makeLabel(name, size)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Size = UDim2.new(1, 0, 0, size)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(240, 240, 240)
	label.Font = Enum.Font.GothamSemibold
	label.TextSize = 16
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = panel
	return label
end

local title = makeLabel("Title", 28)
title.Text = "Clicker Simulator"

local clicksLabel = makeLabel("Clicks", 22)
local rebirthsLabel = makeLabel("Rebirths", 22)
local autoClickLabel = makeLabel("AutoClick", 22)

local clickButton = Instance.new("TextButton")
clickButton.Name = "ClickButton"
clickButton.Size = UDim2.new(1, 0, 0, 40)
clickButton.BackgroundColor3 = Color3.fromRGB(0, 165, 100)
clickButton.TextColor3 = Color3.fromRGB(255, 255, 255)
clickButton.Font = Enum.Font.GothamBold
clickButton.TextSize = 18
clickButton.Text = "Click"
clickButton.Parent = panel

local clickCorner = Instance.new("UICorner")
clickCorner.CornerRadius = UDim.new(0, 8)
clickCorner.Parent = clickButton

local rebirthButton = Instance.new("TextButton")
rebirthButton.Name = "RebirthButton"
rebirthButton.Size = UDim2.new(1, 0, 0, 36)
rebirthButton.BackgroundColor3 = Color3.fromRGB(160, 60, 60)
rebirthButton.TextColor3 = Color3.fromRGB(255, 255, 255)
rebirthButton.Font = Enum.Font.GothamBold
rebirthButton.TextSize = 16
rebirthButton.Text = "Rebirth"
rebirthButton.Parent = panel

local rebirthCorner = Instance.new("UICorner")
rebirthCorner.CornerRadius = UDim.new(0, 8)
rebirthCorner.Parent = rebirthButton

local function setRebirthState(canRebirth)
	if canRebirth then
		rebirthButton.BackgroundColor3 = Color3.fromRGB(60, 150, 220)
	else
		rebirthButton.BackgroundColor3 = Color3.fromRGB(160, 60, 60)
	end
end

local function renderStats(snapshot)
	snapshot = snapshot or {
		Clicks = 0,
		Rebirths = 0,
		AutoClickLevel = 0,
		RebirthCost = 0,
		CanRebirth = false,
		ClickMultiplier = 1,
	}

	clicksLabel.Text = string.format("Clicks: %d (x%.1f)", snapshot.Clicks, snapshot.ClickMultiplier)
	rebirthsLabel.Text = string.format("Rebirths: %d | Cost: %d", snapshot.Rebirths, snapshot.RebirthCost)
	autoClickLabel.Text = string.format("AutoClick Level: %d", snapshot.AutoClickLevel)
	rebirthButton.Text = string.format("Rebirth (%d)", snapshot.RebirthCost)
	setRebirthState(snapshot.CanRebirth)
end

clickButton.Activated:Connect(function()
	clickRequest:FireServer()
end)

rebirthButton.Activated:Connect(function()
	rebirthRequest:FireServer()
end)

statsUpdated.OnClientEvent:Connect(function(snapshot)
	renderStats(snapshot)
end)

local ok, snapshot = pcall(function()
	return requestStats:InvokeServer()
end)

if ok then
	renderStats(snapshot)
else
	renderStats(nil)
end
