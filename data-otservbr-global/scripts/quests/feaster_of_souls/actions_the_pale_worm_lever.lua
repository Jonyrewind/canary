local config = {
	boss = { name = "The Pale Worm", position = Position(33805, 31504, 14) },
	requiredLevel = 250,
	timeToDefeat = 25 * 60,
	playerPositions = {
		{ pos = Position(33772, 31504, 14), teleport = Position(33808, 31513, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33773, 31504, 14), teleport = Position(33808, 31513, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33774, 31504, 14), teleport = Position(33808, 31513, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33775, 31504, 14), teleport = Position(33808, 31513, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33773, 31503, 14), teleport = Position(33808, 31513, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33774, 31503, 14), teleport = Position(33808, 31513, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33775, 31503, 14), teleport = Position(33808, 31513, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33773, 31505, 14), teleport = Position(33808, 31513, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33774, 31505, 14), teleport = Position(33808, 31513, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33775, 31505, 14), teleport = Position(33808, 31513, 14), effect = CONST_ME_TELEPORT },
	},
	specPos = {
		from = Position(33793, 31496, 14),
		to = Position(33817, 31515, 14),
	},
	exit = Position(33572, 31451, 10),
}
local quest = FeasterOfSouls
FeasterOfSouls.registerLever(config, Position(33771, 31504, 14), {
	extra = { from = Position(33793, 31496, 15), to = Position(33818, 31516, 15) },
	access = function(player)
		if not quest.finalAccess(player) then
			return false
		end
		if player:getStorageValue(quest.storage.PaleWormEntrance) ~= 1 then
			player:sendCancelMessage("Cross the labyrinth before joining the fight.")
			return false
		end
		return true
	end,
	start = function(run, boss)
		return quest.startWorm(run, boss)
	end,
	cleanup = function(run)
		quest.cleanWorm(run)
	end,
	leave = function(player)
		quest.removeHex(player)
	end,
	victory = function(player)
		quest.wormVictory(player)
	end,
})
