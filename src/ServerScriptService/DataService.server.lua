local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local DATASTORE_NAME = "ClickerPlayerData_v1"
local AUTOSAVE_INTERVAL = 60
local MAX_LOAD_ATTEMPTS = 3
local MAX_SAVE_ATTEMPTS = 3

local dataStore = DataStoreService:GetDataStore(DATASTORE_NAME)

local function getKey(userId)
	return string.format("player_%d", userId)
end

local function loadPlayerData(player)
	local loadedData
	for attempt = 1, MAX_LOAD_ATTEMPTS do
		local ok, result = pcall(function()
			return dataStore:GetAsync(getKey(player.UserId))
		end)

		if ok then
			loadedData = result
			break
		end

		warn(string.format("[DataService] Load failed for %s (attempt %d): %s", player.Name, attempt, tostring(result)))
		task.wait(1 + attempt)
	end

	local sanitized = PlayerData.Sanitize(loadedData)
	PlayerData.Set(player, sanitized)
	PlayerData.SyncLeaderstats(player)
end

local function savePlayerData(player)
	local snapshot = PlayerData.Get(player)
	if not snapshot then
		return false
	end

	local payload = PlayerData.Sanitize(snapshot)

	for attempt = 1, MAX_SAVE_ATTEMPTS do
		local ok, err = pcall(function()
			dataStore:SetAsync(getKey(player.UserId), payload)
		end)

		if ok then
			return true
		end

		warn(string.format("[DataService] Save failed for %s (attempt %d): %s", player.Name, attempt, tostring(err)))
		task.wait(1 + attempt)
	end

	return false
end

Players.PlayerAdded:Connect(function(player)
	loadPlayerData(player)
end)

Players.PlayerRemoving:Connect(function(player)
	savePlayerData(player)
	PlayerData.Clear(player)
end)

task.spawn(function()
	while true do
		task.wait(AUTOSAVE_INTERVAL)
		for _, player in ipairs(Players:GetPlayers()) do
			savePlayerData(player)
		end
	end
end)

game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		savePlayerData(player)
	end
end)
