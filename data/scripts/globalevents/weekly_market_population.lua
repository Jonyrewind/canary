-- Keeps anonymous offers available for weekly task items which NPCs do not sell.
local config = {
	-- Datapacks supported by the weekly market population system.
	enabledDatapacks = {
		["data-otservbr-global"] = true,
	},
	maximumActiveOffers = 250,
	offerLifetimeDays = 7,

	-- Price = NPC purchase price (what an NPC pays players) + this markup,
	-- followed by an additional random markup in the configured range.
	npcSellPriceMarkupPercent = 10,
	extraMarkupMinPercent = 5,
	extraMarkupMaxPercent = 20,

	minimumAmount = 10,
	maximumAmount = 50,

	-- 0 disables periodic refresh; startup refresh always runs.
	refreshIntervalMinutes = 0,

	-- Empty lists allow every eligible weekly item. IDs in blacklist always win.
	whitelistItemIds = {},
	blacklistItemIds = {},

	minimumPrice = 1,
	maximumPrice = 999999999999,

	-- Do not create offers for an item already crowded by player listings.
	maximumOtherSellOffersPerItem = 8,
	logChanges = true,
}

-- Do not register market population events for unsupported datapacks.
if not config.enabledDatapacks[DATA_DIRECTORY] then
	return
end

local SECONDS_PER_DAY = 24 * 60 * 60
local weeklyItems = {}

local function log(message, ...)
	if config.logChanges then
		logger.info("[WeeklyMarketPopulation] " .. message, ...)
	end
end

local function contains(list, value)
	for _, entry in ipairs(list) do
		if tonumber(entry) == value then
			return true
		end
	end
	return false
end

local function loadWeeklyItems()
	local settings = {}
	local settingsPath = CORE_DIRECTORY .. "/modules/scripts/taskboard/settings.lua"
	local ok, err = pcall(function()
		dofile(settingsPath)(settings)
	end)
	if not ok or type(settings.config) ~= "table" or type(settings.config.weeklyItems) ~= "table" then
		logger.error("[WeeklyMarketPopulation] Unable to load weeklyItems from {}: {}", settingsPath, err or "missing weeklyItems")
		return false
	end
	weeklyItems = settings.config.weeklyItems
	return true
end

local function expireOldOffers(cutoff)
	local query = string.format("DELETE FROM `market_offers` WHERE `system_owned` = 1 AND `player_id` IS NULL AND `sale` = 1 AND `created` < %d", cutoff)
	if db.query(query) then
		log("Removed expired system offers older than {} days", config.offerLifetimeDays)
	end
end

local function countActiveOffers()
	local resultId = db.storeQuery(string.format("SELECT COUNT(*) AS `count` FROM `market_offers` WHERE `system_owned` = 1 AND `player_id` IS NULL AND `sale` = 1"))
	if not resultId then
		return nil
	end
	local count = Result.getNumber(resultId, "count")
	Result.free(resultId)
	return count
end

local function getEligibleItems()
	local eligible = {}
	for _, entry in ipairs(weeklyItems) do
		local itemId = tonumber(entry.id)
		if itemId and itemId > 0 and not contains(config.blacklistItemIds, itemId) and (#config.whitelistItemIds == 0 or contains(config.whitelistItemIds, itemId)) then
			local itemType = ItemType(itemId)
			local npcSellPrice = itemType and tonumber(itemType:getSellPrice())
			local isSoldByNpc = itemType and itemType:getBuyPrice() > 0
			if itemType and itemType:getId() == itemId and itemType:isMarketable() and itemType:isPickupable() and not isSoldByNpc and npcSellPrice and npcSellPrice > 0 then
				table.insert(eligible, { id = itemId, npcSellPrice = npcSellPrice })
			end
		end
	end
	return eligible
end

local function getOtherOfferCount(itemId)
	local resultId = db.storeQuery(string.format("SELECT COUNT(*) AS `count` FROM `market_offers` WHERE `sale` = 1 AND `itemtype` = %d AND `system_owned` = 0", itemId))
	if not resultId then
		return nil
	end
	local count = Result.getNumber(resultId, "count")
	Result.free(resultId)
	return count
end

local function buildPrice(npcSellPrice)
	local basePrice = math.floor(npcSellPrice * (100 + config.npcSellPriceMarkupPercent) / 100)
	local extraPercent = math.random(config.extraMarkupMinPercent, config.extraMarkupMaxPercent)
	local price = math.floor(basePrice * (100 + extraPercent) / 100)
	local minimumAboveNpc = math.max(config.minimumPrice, npcSellPrice + 1)
	if minimumAboveNpc > config.maximumPrice then
		return nil
	end
	return math.max(minimumAboveNpc, math.min(config.maximumPrice, price))
end

local function createOffer(item, amount)
	local price = buildPrice(item.npcSellPrice)
	if not price then
		return false
	end
	local query = string.format("INSERT INTO `market_offers` (`player_id`, `system_owned`, `sale`, `itemtype`, `amount`, `created`, `anonymous`, `price`, `tier`) VALUES (NULL, 1, 1, %d, %d, %d, 1, %d, 0)", item.id, amount, os.time(), price)
	if db.query(query) then
		log("Created anonymous sell offer: item={} amount={} price={}", item.id, amount, price)
		return true
	end
	logger.error("[WeeklyMarketPopulation] Failed to create offer for item {}", item.id)
	return false
end

local function refresh()
	if not loadWeeklyItems() then
		return false
	end
	local nativeLifetime = configManager.getNumber(configKeys.MARKET_OFFER_DURATION)
	if config.offerLifetimeDays <= 0 or config.offerLifetimeDays * SECONDS_PER_DAY > nativeLifetime then
		logger.error("[WeeklyMarketPopulation] offerLifetimeDays must be positive and no longer than marketOfferDuration ({} days)", math.floor(nativeLifetime / SECONDS_PER_DAY))
		return false
	end
	if config.minimumAmount <= 0 or config.maximumAmount < config.minimumAmount or config.maximumPrice < config.minimumPrice or config.maximumActiveOffers < 0 or config.maximumPrice > 999999999999 or config.npcSellPriceMarkupPercent < 0 or config.extraMarkupMinPercent < 0 or config.extraMarkupMaxPercent < config.extraMarkupMinPercent then
		logger.error("[WeeklyMarketPopulation] Invalid amount, price, offer cap, or markup configuration")
		return false
	end

	expireOldOffers(os.time() - config.offerLifetimeDays * SECONDS_PER_DAY)
	local activeCount = countActiveOffers()
	if not activeCount then
		logger.error("[WeeklyMarketPopulation] Could not count system offers; skipping refresh")
		return false
	end
	local capacity = config.maximumActiveOffers - activeCount
	if capacity <= 0 then
		return true
	end

	local eligible = getEligibleItems()
	if #eligible == 0 then
		logger.warn("[WeeklyMarketPopulation] No weekly items passed marketability and NPC price checks")
		return true
	end

	-- Shuffle so the configured cap does not always favor the first settings.lua entries.
	for index = #eligible, 2, -1 do
		local other = math.random(index)
		eligible[index], eligible[other] = eligible[other], eligible[index]
	end

	local created = 0
	local index = 1
	local blockedInRow = 0
	while created < capacity and blockedInRow < #eligible do
		local item = eligible[index]
		local otherOfferCount = getOtherOfferCount(item.id)
		if otherOfferCount and otherOfferCount < config.maximumOtherSellOffersPerItem then
			local itemType = ItemType(item.id)
			local amountLimit = itemType:isStackable() and 64000 or 2000
			local minimum = math.max(1, config.minimumAmount)
			local maximum = math.min(config.maximumAmount, amountLimit)
			if minimum <= maximum then
				local amount = math.random(minimum, maximum)
				if createOffer(item, amount) then
					created = created + 1
					blockedInRow = 0
				else
					blockedInRow = blockedInRow + 1
				end
			else
				blockedInRow = blockedInRow + 1
			end
		else
			blockedInRow = blockedInRow + 1
		end
		index = index + 1
		if index > #eligible then
			index = 1
		end
	end
	log("Refresh complete: active={} maximum={} created={}", countActiveOffers(), config.maximumActiveOffers, created)
	return true
end

local startup = GlobalEvent("WeeklyMarketPopulationStartup")
function startup.onStartup()
	math.randomseed(os.time())
	refresh()
	return true
end
startup:register()

local registerAdminJob = dofile(CORE_DIRECTORY .. "/libs/systems/server_manager_job.lua")
registerAdminJob("WeeklyMarketPopulationAdminRefresh", "weekly_market_refresh", function()
	return refresh() and "done" or "failed"
end)

if config.refreshIntervalMinutes > 0 then
	local periodic = GlobalEvent("WeeklyMarketPopulationPeriodic")
	function periodic.onThink()
		refresh()
		return true
	end
	periodic:interval(config.refreshIntervalMinutes * 60 * 1000)
	periodic:register()
end
