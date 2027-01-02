local bossPosition = Position(32497, 32656, 15)
local portalPosition = Position(32496, 32661, 15)
local activeBossId
local lever
local defeated = CreatureEvent("TargunaHeraldDefeated")

function defeated.onDeath(creature)
	if activeBossId ~= creature:getId() or not lever:getZone():isInZone(creature:getPosition()) then
		return true
	end
	activeBossId = nil

	local portal = Game.createItem(25051, 1, portalPosition)
	if portal then
		portal:setDestination(Position(32418, 32686, 13))
	end
	local key = "targuna.burning-heat"
	for _, player in ipairs(lever:getZone():getPlayers()) do
		if player:getQuestProgress(key) == 2 then
			player:kv():set(key, 3)
			player:updateStorage(key, 3, 2, systemTime())
		end
	end
	return true
end
defeated:register()

local function createHerald()
	activeBossId = nil
	local boss = Game.createMonster("Herald of Fire", bossPosition, true, true)
	if not boss then
		return false
	end
	local tile = Tile(portalPosition)
	local oldPortal = tile and tile:getItemById(25051)
	if oldPortal and not oldPortal:remove() then
		boss:remove()
		return false
	end
	activeBossId = boss:getId()
	boss:registerEvent("TargunaHeraldDefeated")
	boss:registerEvent("BossLeverOnDeath")
	return true
end

lever = BossLever({
	boss = { name = "Herald of Fire", position = bossPosition, createFunction = createHerald },
	leverItemId = 8911,
	timeToFightAgain = 60 * 60,
	playerPositions = {
		{ pos = Position(32435, 32654, 15), teleport = Position(32491, 32656, 15) },
		{ pos = Position(32435, 32655, 15), teleport = Position(32491, 32655, 15) },
		{ pos = Position(32435, 32656, 15), teleport = Position(32491, 32657, 15) },
		{ pos = Position(32435, 32657, 15), teleport = Position(32490, 32656, 15) },
		{ pos = Position(32435, 32658, 15), teleport = Position(32490, 32657, 15) },
	},
	specPos = { from = Position(32488, 32648, 15), to = Position(32504, 32664, 15) },
	exit = Position(32432, 32656, 15),
})

lever:position(Position(32435, 32653, 15)):register()
