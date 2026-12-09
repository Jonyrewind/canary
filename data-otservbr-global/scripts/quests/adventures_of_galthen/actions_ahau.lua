local bossPosition = Position(34008, 31697, 10)
local roomFrom = Position(33999, 31692, 10)
local roomTo = Position(34018, 31705, 10)
local apePositions = { Position(34005, 31698, 10), Position(34012, 31701, 10) }
local amphoraPositions = { Position(34000, 31693, 10), Position(34011, 31694, 10), Position(34017, 31704, 10) }
local amphoraId, brokenAmphoraId, chiselId, idolId = 30927, 31125, 40522, 40578
local run
local lever

local function roomContains(position)
	return lever:getZone():isInZone(position)
end

local function reset()
	if run then
		local boss = Monster(run.bossId)
		if boss and boss:getName() == "Ahau" then
			boss:setReward(false)
		else
			GlobalBosses[run.bossId] = nil
		end
		lever:getZone():removeMonsters()
		run = nil
	end
	for _, position in ipairs(amphoraPositions) do
		local tile = Tile(position)
		local broken = tile and tile:getItemById(brokenAmphoraId)
		if broken then
			broken:transform(amphoraId)
		end
	end
end

local function createAhau()
	reset()
	local boss = Game.createMonster("Ahau", bossPosition, false, true)
	if not boss then
		return false
	end
	for _, position in ipairs(apePositions) do
		if not Game.createMonster("Cursed Ape", position, false, true) then
			lever:getZone():removeMonsters()
			return false
		end
	end
	local participants = {}
	for _, player in ipairs(lever.lever:getPlayers()) do
		participants[player:getGuid()] = true
	end
	run = { bossId = boss:getId(), participants = participants, spent = {} }
	boss:setReward(true)
	boss:registerEvent("IksupanAhauRevival")
	boss:registerEvent("IksupanAhauDefeated")
	boss:registerEvent("BossLeverOnDeath")
	return true
end

local function spendAmphora(index)
	run.spent[index] = true
	local position = amphoraPositions[index]
	local tile = Tile(position)
	local urn = tile and tile:getItemById(amphoraId)
	if urn then
		urn:transform(brokenAmphoraId)
	end
	position:sendMagicEffect(CONST_ME_POFF)
end

local revival = CreatureEvent("IksupanAhauRevival")
function revival.onPrepareDeath(creature)
	if not run or run.bossId ~= creature:getId() or not roomContains(creature:getPosition()) then
		return true
	end
	for index in ipairs(amphoraPositions) do
		if not run.spent[index] then
			spendAmphora(index)
			creature:addHealth(creature:getMaxHealth() - creature:getHealth())
			for _, player in ipairs(lever:getZone():getPlayers()) do
				doTargetCombatHealth(creature, player, COMBAT_EARTHDAMAGE, -500, -500, CONST_ME_STONE_STORM, ORIGIN_SPELL)
			end
			Game.createMonster("Cursed Ape", apePositions[(index - 1) % #apePositions + 1], true, false)
			return false
		end
	end
	return true
end
revival:register()

local defeated = CreatureEvent("IksupanAhauDefeated")
function defeated.onDeath(creature)
	if not run or run.bossId ~= creature:getId() or not roomContains(creature:getPosition()) then
		return true
	end
	local participants = run.participants
	run = nil
	reset()
	for _, monster in ipairs(lever:getZone():getMonsters()) do
		if monster:getName() == "Cursed Ape" then
			monster:remove()
		end
	end
	for _, player in ipairs(lever:getZone():getPlayers()) do
		if participants[player:getGuid()] then
			local progress = player:kv():scoped("iksupan")
			progress:set("ahau-defeated", true)
			if not progress:get("idol-awarded") then
				local lookType = player:getSex() == PLAYERSEX_FEMALE and 1598 or 1597
				local hasIdol = player:getItemCount(idolId) > 0 or player:hasOutfit(lookType)
				if hasIdol or player:addItem(idolId, 1, false) or player:getInbox():addItem(idolId, 1, INDEX_WHEREEVER, FLAG_NOLIMIT) then
					progress:set("idol-awarded", true)
				end
			end
		end
	end
	return true
end
defeated:register()

local chisel = Action()
function chisel.onUse(player, item, fromPosition, target, toPosition)
	if not run or not roomContains(player:getPosition()) or not Monster(run.bossId) or not target or not target:isItem() or target:getId() ~= amphoraId then
		return false
	end
	for index, position in ipairs(amphoraPositions) do
		if toPosition == position and not run.spent[index] then
			local tile = Tile(position)
			if tile and tile:getItemById(amphoraId) == target and item:remove(1) then
				spendAmphora(index)
				return true
			end
		end
	end
	return false
end
chisel:id(chiselId)
chisel:register()

local config = {
	boss = {
		name = "Ahau",
		createFunction = createAhau,
	},
	leverItemId = 33017,
	timeAfterKill = 60,
	onTimeout = reset,
	playerPositions = {
		{ pos = Position(34037, 31714, 10), teleport = Position(34008, 31703, 10) },
		{ pos = Position(34036, 31714, 10), teleport = Position(34008, 31703, 10) },
		{ pos = Position(34035, 31714, 10), teleport = Position(34008, 31703, 10) },
		{ pos = Position(34034, 31714, 10), teleport = Position(34008, 31703, 10) },
		{ pos = Position(34033, 31714, 10), teleport = Position(34008, 31703, 10) },
	},
	specPos = {
		from = roomFrom,
		to = roomTo,
	},
	exit = Position(34036, 31717, 10),
	exitTeleporter = Position(34002, 31706, 10),
}

lever = BossLever(config)
lever:position(Position(34038, 31714, 10))
lever:register()
