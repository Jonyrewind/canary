if SoulPit and SoulPit.reset then
	SoulPit.reset()
end

SoulPit = {
	SoulCoresConfiguration = {
		chanceToDropOwnSoulCore = 15,
		chanceToDropAnotherSoulCore = 5,
		chanceToGetOminousSoulCore = 2, -- 2%
		chanceToDropSoulPrism = 4, -- 4%
		monsterVariationsSoulCore = {
			["Horse"] = "horse soul core (taupe)",
			["Brown Horse"] = "horse soul core (brown)",
			["Grey Horse"] = "horse soul core (gray)",
			["Nomad"] = "nomad soul core (basic)",
			["Nomad Blue"] = "nomad soul core (blue)",
			["Nomad Female"] = "nomad soul core (female)",
			["Purple Butterfly"] = "butterfly soul core (purple)",
			["Pink Butterfly"] = "butterfly soul core (purple)",
			["Butterfly"] = "butterfly soul core (blue)",
			["Blue Butterfly"] = "butterfly soul core (blue)",
			["Red Butterfly"] = "butterfly soul core (red)",
		},
	},
	nextRunId = SoulPit and SoulPit.nextRunId or 0,
	getSoulCores = function()
		return Game.getSoulCoreItems()
	end,
	ominousCoreId = 49163,
	soulPrismId = 49164,
	keepsakeWins = 758,
	keepsakeId = 49174,
	titleId = 94,
	playerPositions = {
		{
			pos = Position(32375, 31158, 8),
			teleport = Position(32373, 31151, 8),
			effect = CONST_ME_TELEPORT,
		},
		{
			pos = Position(32375, 31159, 8),
			teleport = Position(32374, 31151, 8),
			effect = CONST_ME_TELEPORT,
		},
		{
			pos = Position(32375, 31160, 8),
			teleport = Position(32375, 31151, 8),
			effect = CONST_ME_TELEPORT,
		},
		{
			pos = Position(32375, 31161, 8),
			teleport = Position(32376, 31151, 8),
			effect = CONST_ME_TELEPORT,
		},
		{
			pos = Position(32375, 31162, 8),
			teleport = Position(32377, 31151, 8),
			effect = CONST_ME_TELEPORT,
		},
	},
	waves = {
		[1] = {
			stacks = {
				[1] = 7,
			},
		},
		[2] = {
			stacks = {
				[1] = 4,
				[5] = 3,
			},
		},
		[3] = {
			stacks = {
				[1] = 5,
				[15] = 2,
			},
		},
		[4] = {
			stacks = {
				[1] = 3,
				[5] = 3,
				[40] = 1,
			},
		},
	},
	effects = {
		[1] = CONST_ME_TELEPORT,
		[5] = CONST_ME_ORANGETELEPORT,
		[15] = CONST_ME_REDTELEPORT,
		[40] = CONST_ME_PURPLETELEPORT,
	},
	possibleAbilities = {
		"overpowerSoulPit",
		"enrageSoulPit",
		"opressorSoulPit",
	},
	bossAbilities = {
		overpowerSoulPit = {
			name = "Overpower",
			criticalChance = 50, -- 50%
			criticalDamage = 25, -- 25%
			apply = function(monster)
				monster:criticalChance(SoulPit.bossAbilities.overpowerSoulPit.criticalChance)
				monster:criticalDamage(SoulPit.bossAbilities.overpowerSoulPit.criticalDamage)
			end,
		},
		enrageSoulPit = {
			name = "Enrage",
			bounds = {
				[{ 0.8, 0.6 }] = 0.9, -- 10% damage reduction
				[{ 0.6, 0.4 }] = 0.75, -- 25% damage reduction
				[{ 0.4, 0.2 }] = 0.6, -- 40% damage reduction
				[{ 0.2, 0.0 }] = 0.4, -- 60% damage reduction
			},
			apply = function(monster)
				monster:registerEvent("enrageSoulPit")
			end,
		},
		opressorSoulPit = {
			name = "Oppressor",
			spells = {
				{ name = "soulpit opressor", interval = 2000, chance = 25, minDamage = 0, maxDamage = 0 },
				{ name = "soulpit powerless", interval = 2000, chance = 30, minDamage = 0, maxDamage = 0 },
				{ name = "soulpit intensehex", interval = 2000, chance = 15, minDamage = 0, maxDamage = 0 },
			},
			apply = function(monster)
				-- Applying spells
				for _, spell in pairs(SoulPit.bossAbilities.opressorSoulPit.spells) do
					monster:addAttackSpell(readSpell(spell, monster:getType()))
				end

				return true
			end,
		},
	},
	timeToKick = 10 * 60 * 1000, -- 10 minutes
	waveAdvanceDelay = 500,
	timeToSpawnMonsters = 4 * 1000, -- 4 seconds
	obeliskActive = 47379,
	obeliskInactive = 47367,
	obeliskPosition = Position(32375, 31157, 8),
	bossPosition = Position(32376, 31144, 8),
	exit = Position(32373, 31158, 8),
	zone = Zone("soulpit"),
}

SoulPit.zone:addArea(Position(32362, 31132, 8), Position(32390, 31153, 8))
SoulPit.zone:setRemoveDestination(SoulPit.exit)

local function getCoreLookupTables()
	local coresByName = {}
	local coresById = {}

	for _, itemType in ipairs(SoulPit.getSoulCores()) do
		if itemType:getId() ~= SoulPit.soulPrismId then
			local name = itemType:getName():lower()
			coresByName[name] = itemType:getId()
			coresById[itemType:getId()] = name
		end
	end

	return coresByName, coresById
end

local variantsByName = {}
for monsterName, coreName in pairs(SoulPit.SoulCoresConfiguration.monsterVariationsSoulCore) do
	variantsByName[coreName] = monsterName
end
variantsByName["butterfly soul core (blue)"] = "Butterfly"
variantsByName["butterfly soul core (purple)"] = "Purple Butterfly"

function SoulPit.getMonsterForCore(coreId, coresById)
	if not coresById then
		local _, lookup = getCoreLookupTables()
		coresById = lookup
	end

	local coreName = coresById[coreId]
	if coreName and coreId ~= SoulPit.ominousCoreId then
		local monsterName = variantsByName[coreName] or coreName:match("^(.-) soul core$")
		local monsterType = monsterName and MonsterType(monsterName)

		if monsterType and monsterType:raceId() > 0 and monsterType:Bestiaryrace() > 0 and not monsterType:isRewardBoss() then
			return monsterType
		end
	end
end

function SoulPit.getCoreForMonster(monsterType, coresByName, coresById)
	if not coresByName or not coresById then
		coresByName, coresById = getCoreLookupTables()
	end

	local name = monsterType:name()
	local itemName = SoulPit.SoulCoresConfiguration.monsterVariationsSoulCore[name] or name:lower() .. " soul core"
	local coreId = coresByName[itemName]
	local resolvedType = coreId and SoulPit.getMonsterForCore(coreId, coresById)

	if resolvedType and resolvedType:raceId() == monsterType:raceId() then
		return coreId
	end
end

function SoulPit.isSoloEligible(monsterType)
	local occurrence = monsterType:BestiaryOccurrence()
	local stars = monsterType:BestiaryStars()
	return (occurrence == 0 or occurrence == 1) and stars >= 0 and stars <= 5 and SoulPit.getCoreForMonster(monsterType) ~= nil
end

function SoulPit.randomCore(stars)
	local candidates = {}
	local coresByName, coresById = getCoreLookupTables()

	if stars then
		for _, monsterType in ipairs(Game.getMonstersByBestiaryStars(stars)) do
			local coreId = SoulPit.getCoreForMonster(monsterType, coresByName, coresById)
			if coreId then
				table.insert(candidates, coreId)
			end
		end
	else
		for _, name in ipairs(Game.getBestiaryList(nil, true)) do
			local monsterType = MonsterType(name)
			local coreId = monsterType and SoulPit.getCoreForMonster(monsterType, coresByName, coresById)
			if coreId then
				table.insert(candidates, coreId)
			end
		end
	end

	if #candidates > 0 then
		return candidates[math.random(#candidates)]
	end
end

function SoulPit.exchangeCores(player, item, target, resultId, keepTarget)
	if not resultId then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "No Soul Core is available for that Bestiary difficulty.")
		return true
	end
	local result = player:addItem(resultId, 1, false)
	if not result then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You do not have room for the new Soul Core.")
		return true
	end
	item:remove(1)
	if not keepTarget then
		target:remove(1)
	end
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You received a %s.", ItemType(resultId):getName()))
	return true
end

function SoulPit.onFuseSoulCores(player, item, target)
	local _, coresById = getCoreLookupTables()

	if not coresById[item:getId()] or not coresById[target:getId()] then
		return false
	end

	if item == target and item:getCount() < 2 then
		return false
	end

	return SoulPit.exchangeCores(player, item, target, SoulPit.randomCore())
end

function SoulPit.refreshTitle(player)
	local found = false
	local coresByName, coresById = getCoreLookupTables()
	for _, name in ipairs(Game.getBestiaryList(nil, true)) do
		local monsterType = MonsterType(name)
		if monsterType and SoulPit.getCoreForMonster(monsterType, coresByName, coresById) then
			found = true
			if not player:hasAnimusMastery(name) then
				player:setTitleUnlocked(SoulPit.titleId, false)
				return
			end
		end
	end
	player:setTitleUnlocked(SoulPit.titleId, found)
end

function SoulPit.rewardVictory(player, monsterName)
	local hadMastery = player:hasAnimusMastery(monsterName)
	if not hadMastery then
		player:addAnimusMastery(monsterName)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You unlocked Animus Mastery for %s.", monsterName))
		SoulPit.refreshTitle(player)
	end

	local progress = player:kv():scoped("soulpit")
	local wins = (progress:get("wins") or 0) + 1
	progress:set("wins", wins)
	if wins == SoulPit.keepsakeWins then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Visit Gnomadness in Gnomprona for a keepsake commemorating your Soulpit victories.")
	end

	if hadMastery or player:hasAchievement(554) then
		return
	end
	local missingClasses = {}
	local coresByName, coresById = getCoreLookupTables()
	for _, name in ipairs(Game.getBestiaryList(nil, true)) do
		local monsterType = MonsterType(name)
		if monsterType and SoulPit.getCoreForMonster(monsterType, coresByName, coresById) then
			local class = monsterType:Bestiaryrace()
			if player:hasAnimusMastery(name) then
				missingClasses[class] = false
			elseif missingClasses[class] == nil then
				missingClasses[class] = true
			end
		end
	end
	for _, missing in pairs(missingClasses) do
		if missing then
			return
		end
	end
	if next(missingClasses) ~= nil then
		player:addAchievement(554)
	end
end
