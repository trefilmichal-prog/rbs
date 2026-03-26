local PlayerData = {}

local DEFAULT_DATA = {
	Clicks = 0,
	Rebirths = 0,
	AutoClickLevel = 0,
}

local BASE_REBIRTH_COST = 100
local REBIRTH_GROWTH = 1.75
local REBIRTH_CLICK_BONUS = 0.2

local sessions = {}

local function deepCopy(tbl)
	local out = {}
	for key, value in pairs(tbl) do
		out[key] = value
	end
	return out
end

function PlayerData.GetDefaultData()
	return deepCopy(DEFAULT_DATA)
end

function PlayerData.Sanitize(data)
	local sanitized = PlayerData.GetDefaultData()
	if type(data) ~= "table" then
		return sanitized
	end

	for key in pairs(DEFAULT_DATA) do
		local value = tonumber(data[key]) or 0
		sanitized[key] = math.max(0, math.floor(value))
	end

	return sanitized
end

function PlayerData.Set(player, data)
	sessions[player.UserId] = PlayerData.Sanitize(data)
end

function PlayerData.Get(player)
	if not player then
		return nil
	end
	return sessions[player.UserId]
end

function PlayerData.GetSnapshot(player)
	local data = PlayerData.Get(player) or PlayerData.GetDefaultData()
	local rebirthCost = PlayerData.GetRebirthCost(data.Rebirths)
	local clickMultiplier = PlayerData.GetClickMultiplier(data.Rebirths)
	return {
		Clicks = data.Clicks,
		Rebirths = data.Rebirths,
		AutoClickLevel = data.AutoClickLevel,
		RebirthCost = rebirthCost,
		ClickMultiplier = clickMultiplier,
		CanRebirth = data.Clicks >= rebirthCost,
	}
end

function PlayerData.Clear(player)
	if player then
		sessions[player.UserId] = nil
	end
end

function PlayerData.GetRebirthCost(rebirths)
	local scaled = BASE_REBIRTH_COST * (REBIRTH_GROWTH ^ math.max(0, rebirths or 0))
	return math.max(BASE_REBIRTH_COST, math.floor(scaled + 0.5))
end

function PlayerData.GetClickMultiplier(rebirths)
	return 1 + (math.max(0, rebirths or 0) * REBIRTH_CLICK_BONUS)
end

function PlayerData.GetAutoClickGainPerTick(autoClickLevel)
	return math.max(0, math.floor(autoClickLevel or 0))
end

function PlayerData.AddClicks(player, baseAmount)
	local data = PlayerData.Get(player)
	if not data then
		return false
	end

	local amount = math.max(0, tonumber(baseAmount) or 0)
	if amount <= 0 then
		return false
	end

	local multiplied = amount * PlayerData.GetClickMultiplier(data.Rebirths)
	data.Clicks += math.max(1, math.floor(multiplied + 0.5))
	return true
end

function PlayerData.TryRebirth(player)
	local data = PlayerData.Get(player)
	if not data then
		return false, "NO_DATA"
	end

	local cost = PlayerData.GetRebirthCost(data.Rebirths)
	if data.Clicks < cost then
		return false, "NOT_ENOUGH_CLICKS"
	end

	data.Clicks = 0
	data.Rebirths += 1
	return true
end

function PlayerData.SyncLeaderstats(player)
	local data = PlayerData.Get(player)
	if not data then
		return
	end

	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		leaderstats = Instance.new("Folder")
		leaderstats.Name = "leaderstats"
		leaderstats.Parent = player
	end

	local clicksValue = leaderstats:FindFirstChild("Clicks")
	if not clicksValue then
		clicksValue = Instance.new("IntValue")
		clicksValue.Name = "Clicks"
		clicksValue.Parent = leaderstats
	end

	local rebirthsValue = leaderstats:FindFirstChild("Rebirths")
	if not rebirthsValue then
		rebirthsValue = Instance.new("IntValue")
		rebirthsValue.Name = "Rebirths"
		rebirthsValue.Parent = leaderstats
	end

	clicksValue.Value = data.Clicks
	rebirthsValue.Value = data.Rebirths
end

return PlayerData
