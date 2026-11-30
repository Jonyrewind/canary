local callback = EventCallback("MonsterOnDropLootSoulCore")

function callback.monsterOnDropLoot(monster, corpse)
	if not monster or not corpse then
		return
	end

	local player = Player(corpse:getCorpseOwner())
	if not player or not player:canReceiveLoot() then
		return
	end

	if monster:getMonsterForgeClassification() ~= FORGE_FIENDISH_MONSTER then
		return
	end

	local mType = monster:getType()
	local config = SoulPit.SoulCoresConfiguration
	local lootTable = {}

	if math.random(100) <= config.chanceToDropOwnSoulCore then
		local soulCoreId = SoulPit.getCoreForMonster(mType)
		if soulCoreId then
			lootTable[soulCoreId] = { count = 1 }
		end
	end

	if math.random(100) <= config.chanceToDropAnotherSoulCore then
		local candidates = {}
		for _, candidate in ipairs(Game.getMonstersByRace(mType:Bestiaryrace())) do
			if candidate:raceId() ~= mType:raceId() and candidate:BestiaryOccurrence() > 0 then
				local soulCoreId = SoulPit.getCoreForMonster(candidate)
				if soulCoreId then
					table.insert(candidates, soulCoreId)
				end
			end
		end
		if #candidates > 0 then
			lootTable[candidates[math.random(#candidates)]] = { count = 1 }
		end
	end

	if math.random(100) <= config.chanceToDropSoulPrism then
		lootTable[SoulPit.soulPrismId] = { count = 1 }
	end

	corpse:addLoot(mType:generateLootRoll({}, lootTable, player))
end

callback:register()
