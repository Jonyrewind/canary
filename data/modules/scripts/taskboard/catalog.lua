return function(api)
	local catalog = {
		ready = false,
		entries = {},
		byRaceId = {},
	}

	api.catalog = catalog

	local function safeCall(object, methodName, ...)
		if not object or type(object[methodName]) ~= "function" then
			return nil
		end
		local ok, value = pcall(object[methodName], object, ...)
		return ok and value or nil
	end

	local function isWeeklyDeliveryItem(itemType)
		local ammoWeaponType = tonumber(rawget(_G, "WEAPON_AMMO"))
		local weaponType = tonumber(safeCall(itemType, "getWeaponType"))
		return ammoWeaponType == nil or weaponType == nil or weaponType ~= ammoWeaponType
	end

	function catalog.rebuild()
		catalog.entries = {}
		catalog.byRaceId = {}

		local monsterTypes = Game.getMonsterTypes() or {}
		local discovered = 0
		local rewardBosses = 0
		local invalidRaceIds = 0
		local duplicateRaceIds = 0
		for fallbackName, monsterType in pairs(monsterTypes) do
			discovered = discovered + 1
			local raceId = tonumber(safeCall(monsterType, "raceId")) or 0
			local name = safeCall(monsterType, "name") or tostring(fallbackName)
			local rewardBoss = safeCall(monsterType, "isRewardBoss") == true
			if raceId > 0 and raceId <= 0xFFFF and name ~= "" and not rewardBoss and not catalog.byRaceId[raceId] then
				local entry = {
					raceId = raceId,
					name = name,
					stars = api.clampByte(safeCall(monsterType, "BestiaryStars") or 0),
					experience = api.toFiniteNumber(safeCall(monsterType, "experience"), 0),
					monsterType = monsterType,
				}
				catalog.byRaceId[raceId] = entry
				table.insert(catalog.entries, entry)
			elseif rewardBoss then
				rewardBosses = rewardBosses + 1
			elseif raceId <= 0 or raceId > 0xFFFF or name == "" then
				invalidRaceIds = invalidRaceIds + 1
			else
				duplicateRaceIds = duplicateRaceIds + 1
			end
		end

		table.sort(catalog.entries, function(left, right)
			return left.raceId < right.raceId
		end)
		catalog.ready = #catalog.entries > 0
		api.diagnostics.trace("catalog", "rebuild discovered={} usable={} rewardBosses={} invalid={} duplicates={} ready={}", discovered, #catalog.entries, rewardBosses, invalidRaceIds, duplicateRaceIds, catalog.ready)
	end

	local function ensureCatalog()
		if not catalog.ready then
			catalog.rebuild()
		end
		return catalog.entries
	end

	function catalog.get(raceId)
		ensureCatalog()
		return catalog.byRaceId[tonumber(raceId) or 0]
	end

	function catalog.isValidRace(raceId)
		return catalog.get(raceId) ~= nil
	end

	function catalog.getPool(difficulty)
		local entries = ensureCatalog()
		local settings = api.config.bounty.difficulties[api.normalizeDifficulty(difficulty, api.difficulty.beginner)]

		local pool = {}
		local function matchesDifficulty(entry)
			return entry.stars >= settings.minimumStars and entry.stars <= settings.maximumStars
		end

		for _, entry in ipairs(entries) do
			if matchesDifficulty(entry) then
				table.insert(pool, entry)
			end
		end

		if #pool == 0 then
			for _, entry in ipairs(entries) do
				table.insert(pool, entry)
			end
		end
		return pool
	end

	function catalog.randomUnique(amount, predicate, difficulty)
		local candidates = {}
		for _, entry in ipairs(catalog.getPool(difficulty)) do
			if not predicate or predicate(entry) then
				table.insert(candidates, entry)
			end
		end

		local result = {}
		amount = math.max(0, tonumber(amount) or 0)
		while #result < amount and #candidates > 0 do
			local index = math.random(1, #candidates)
			local entry = candidates[index]
			table.insert(result, entry)
			for candidateIndex = #candidates, 1, -1 do
				if candidates[candidateIndex].raceId == entry.raceId then
					table.remove(candidates, candidateIndex)
				end
			end
		end
		return result
	end

	function catalog.getSoulpitRaceIds()
		local raceIds = {}
		local adapter = rawget(_G, "SoulPit")
		local isEligible = type(adapter) == "table" and adapter.isSoloEligible
		local configured = api.config.soulpit.raceIds or {}
		if #configured == 0 and type(isEligible) == "function" then
			for _, entry in ipairs(ensureCatalog()) do
				if isEligible(entry.monsterType) then
					table.insert(raceIds, entry.raceId)
				end
			end
			return raceIds
		end

		local added = {}
		for _, raceId in ipairs(configured) do
			local normalizedRaceId = tonumber(raceId)
			local entry = normalizedRaceId and catalog.get(normalizedRaceId)
			if entry and not added[normalizedRaceId] and (type(isEligible) ~= "function" or isEligible(entry.monsterType)) then
				added[normalizedRaceId] = true
				table.insert(raceIds, normalizedRaceId)
			end
		end
		table.sort(raceIds)
		return raceIds
	end

	function catalog.getMasteredRaceIds(player)
		local raceIds = {}
		for _, raceId in ipairs(Game.getBestiaryList()) do
			local monsterType = MonsterType(raceId)
			if monsterType and player:hasAnimusMastery(monsterType:name()) then
				raceIds[#raceIds + 1] = raceId
			end
		end
		return raceIds
	end

	local function isRegisteredWeeklyItem(itemTypeFactory, itemId)
		if not itemId or itemId ~= math.floor(itemId) or itemId <= 0 or itemId > 0xFFFF then
			return false
		end
		local resolved, itemType = pcall(itemTypeFactory, itemId)
		return resolved and tonumber(safeCall(itemType, "getId")) == itemId and tostring(safeCall(itemType, "getName") or "") ~= "" and isWeeklyDeliveryItem(itemType)
	end

	function catalog.getWeeklyItems(requestedItemIds)
		if requestedItemIds and next(requestedItemIds) == nil then
			return {}
		end
		local configuredItems = api.config.weeklyItems or {}
		local itemTypeFactory = rawget(_G, "ItemType")
		if itemTypeFactory == nil and not requestedItemIds then
			return configuredItems
		end

		local usableItems = {}
		for _, configuredItem in ipairs(configuredItems) do
			local itemId = api.toFiniteNumber(configuredItem.id)
			if not requestedItemIds or requestedItemIds[itemId] then
				if itemTypeFactory == nil or isRegisteredWeeklyItem(itemTypeFactory, itemId) then
					table.insert(usableItems, configuredItem)
				else
					api.diagnostics.trace("catalog", "ignored invalid weekly delivery item id={}", tostring(configuredItem.id))
				end
			end
		end
		return usableItems
	end
end
