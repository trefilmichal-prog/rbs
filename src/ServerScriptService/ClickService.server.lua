local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local AUTO_CLICK_TICK_SECONDS = 0.5
local CLICK_COOLDOWN = 0.05

local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
if not remotesFolder then
	remotesFolder = Instance.new("Folder")
	remotesFolder.Name = "Remotes"
	remotesFolder.Parent = ReplicatedStorage
end

local function getOrCreateRemoteEvent(name)
	local remote = remotesFolder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end

	if remote then
		remote:Destroy()
	end

	local created = Instance.new("RemoteEvent")
	created.Name = name
	created.Parent = remotesFolder
	return created
end

local function getOrCreateRemoteFunction(name)
	local remote = remotesFolder:FindFirstChild(name)
	if remote and remote:IsA("RemoteFunction") then
		return remote
	end

	if remote then
		remote:Destroy()
	end

	local created = Instance.new("RemoteFunction")
	created.Name = name
	created.Parent = remotesFolder
	return created
end

local clickRequest = getOrCreateRemoteEvent("ClickRequest")
local rebirthRequest = getOrCreateRemoteEvent("RebirthRequest")
local statsUpdated = getOrCreateRemoteEvent("StatsUpdated")
local requestStats = getOrCreateRemoteFunction("RequestStats")

local lastClickAt = {}
local autoClickTokens = {}

local function pushStats(player)
	PlayerData.SyncLeaderstats(player)
	statsUpdated:FireClient(player, PlayerData.GetSnapshot(player))
end

clickRequest.OnServerEvent:Connect(function(player)
	local now = os.clock()
	local last = lastClickAt[player.UserId] or 0
	if now - last < CLICK_COOLDOWN then
		return
	end
	lastClickAt[player.UserId] = now

	if PlayerData.AddClicks(player, 1) then
		pushStats(player)
	end
end)

rebirthRequest.OnServerEvent:Connect(function(player)
	local success = PlayerData.TryRebirth(player)
	if success then
		pushStats(player)
	else
		statsUpdated:FireClient(player, PlayerData.GetSnapshot(player))
	end
end)

requestStats.OnServerInvoke = function(player)
	return PlayerData.GetSnapshot(player)
end

Players.PlayerAdded:Connect(function(player)
	autoClickTokens[player.UserId] = (autoClickTokens[player.UserId] or 0) + 1
	local token = autoClickTokens[player.UserId]

	task.spawn(function()
		while player.Parent and autoClickTokens[player.UserId] == token do
			task.wait(AUTO_CLICK_TICK_SECONDS)

			local data = PlayerData.Get(player)
			if data then
				local perTick = PlayerData.GetAutoClickGainPerTick(data.AutoClickLevel)
				if perTick > 0 and PlayerData.AddClicks(player, perTick) then
					pushStats(player)
				end
			end
		end
	end)

	task.defer(function()
		pushStats(player)
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	autoClickTokens[player.UserId] = (autoClickTokens[player.UserId] or 0) + 1
	lastClickAt[player.UserId] = nil
end)
