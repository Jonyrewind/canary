local OPCODE = 202
local REFRESH_SECONDS = 5
local WATCH_SECONDS = 35
local SNAPSHOT_COOLDOWN = 2
local KEYS_PER_PACKET = 512

local generation = {}
_G.MarketSellAvailabilityGeneration = generation

local watchers = {}
local available = {}
local snapshot
local snapshotExpires = 0
local nextRefresh = 0
local refreshing = false

local function pack(keys)
	table.sort(keys)
	local parts = {}
	for first = 1, #keys, KEYS_PER_PACKET do
		parts[#parts + 1] = table.concat(keys, ",", first, math.min(first + KEYS_PER_PACKET - 1, #keys))
	end
	if #parts == 0 then
		parts[1] = ""
	end
	return parts
end

local function sendParts(player, token, kind, parts)
	for index, part in ipairs(parts) do
		if not player:sendExtendedOpcode(OPCODE, string.format("%s/%s/%d/%d/%s", token, kind, index, #parts, part)) then
			return false
		end
	end
	return true
end

local function deliver(now, delta)
	local watching = false
	for id, watcher in pairs(watchers) do
		if watcher.expires <= now then
			watchers[id] = nil
		elseif watcher.token then
			local player = Player(id)
			if not player or player:getGuid() ~= watcher.guid then
				watchers[id] = nil
			else
				watching = true
				if watcher.hasSnapshot then
					if delta and not sendParts(player, watcher.token, "D", delta) then
						watcher.hasSnapshot = false
					end
				elseif snapshot and now < snapshotExpires and now >= watcher.nextSnapshot then
					watcher.hasSnapshot = sendParts(player, watcher.token, "S", snapshot)
					watcher.nextSnapshot = now + SNAPSHOT_COOLDOWN
				end
			end
		end
	end
	return watching
end

local function refresh(now)
	if refreshing or now < nextRefresh then
		return
	end
	refreshing = true
	nextRefresh = now + REFRESH_SECONDS
	local cutoff = now - configManager.getNumber(configKeys.MARKET_OFFER_DURATION)
	-- The sentinel keeps a market with no active sells distinct from a failed query.
	local query = string.format(
		[[
		SELECT DISTINCT itemtype, tier FROM market_offers
		WHERE sale = 1 AND amount > 0 AND created > %d AND itemtype BETWEEN 1 AND 65535
		UNION ALL SELECT 0, 0
	]],
		cutoff
	)
	db.asyncStoreQuery(query, function(resultId)
		if _G.MarketSellAvailabilityGeneration ~= generation then
			if resultId then
				Result.free(resultId)
			end
			return
		end
		refreshing = false
		if not resultId then
			return
		end

		local latest, keys, changes = {}, {}, {}
		repeat
			local itemId = Result.getNumber(resultId, "itemtype")
			if itemId > 0 then
				local key = itemId * 256 + Result.getNumber(resultId, "tier")
				latest[key] = true
				keys[#keys + 1] = key
				if not available[key] then
					changes[#changes + 1] = key
				end
			end
		until not Result.next(resultId)
		Result.free(resultId)

		for key in pairs(available) do
			if not latest[key] then
				changes[#changes + 1] = -key
			end
		end
		available = latest
		if not snapshot or #changes > 0 then
			snapshot = pack(keys)
		end
		local publishedAt = os.time()
		snapshotExpires = publishedAt + REFRESH_SECONDS
		deliver(publishedAt, #changes > 0 and pack(changes) or nil)
	end)
end

local opcode = CreatureEvent("MarketSellAvailabilityOpcode")
function opcode.onExtendedOpcode(player, code, buffer)
	if code ~= OPCODE or #buffer > 16 or not player:isUsingOtClient() then
		return
	end
	local command, token = buffer:match("^(%a+)/([1-9]%d*)$")
	if not token or (command ~= "watch" and command ~= "stop") then
		return
	end
	local id, guid, now = player:getId(), player:getGuid(), os.time()
	local watcher = watchers[id]
	if command == "stop" then
		if watcher and watcher.guid == guid and watcher.token == token then
			watcher.token = nil
			watcher.expires = now + SNAPSHOT_COOLDOWN
		end
		return
	end

	if not watcher or watcher.guid ~= guid then
		watcher = { guid = guid, nextSnapshot = 0 }
		watchers[id] = watcher
	end
	if watcher.token ~= token then
		watcher.token = token
		watcher.hasSnapshot = false
	end
	watcher.expires = now + WATCH_SECONDS
end
opcode:register()

local logout = CreatureEvent("MarketSellAvailabilityLogout")
function logout.onLogout(player)
	watchers[player:getId()] = nil
	return true
end
logout:register()

local login = CreatureEvent("MarketSellAvailabilityLogin")
function login.onLogin(player)
	player:registerEvent("MarketSellAvailabilityOpcode")
	player:registerEvent("MarketSellAvailabilityLogout")
	return true
end
login:register()

local tick = GlobalEvent("MarketSellAvailability")
function tick.onThink()
	local now = os.time()
	if deliver(now) then
		refresh(now)
	end
	return true
end
tick:interval(1000)
tick:register()
