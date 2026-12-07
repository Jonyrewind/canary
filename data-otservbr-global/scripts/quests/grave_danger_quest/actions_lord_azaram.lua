local config = {
	boss = {
		name = "Lord Azaram",
		createFunction = function()
			return GraveDanger.startAzaram()
		end,
	},
	requiredLevel = 250,
	onTimeout = function()
		GraveDanger.endRoom("lord azaram")
	end,
	playerPositions = {
		{ pos = Position(33422, 31493, 13), teleport = Position(33423, 31465, 13), effect = CONST_ME_TELEPORT },
		{ pos = Position(33423, 31493, 13), teleport = Position(33423, 31465, 13), effect = CONST_ME_TELEPORT },
		{ pos = Position(33424, 31493, 13), teleport = Position(33423, 31465, 13), effect = CONST_ME_TELEPORT },
		{ pos = Position(33425, 31493, 13), teleport = Position(33423, 31465, 13), effect = CONST_ME_TELEPORT },
		{ pos = Position(33426, 31493, 13), teleport = Position(33423, 31465, 13), effect = CONST_ME_TELEPORT },
	},
	specPos = {
		from = Position(33416, 31463, 13),
		to = Position(33432, 31481, 13),
	},
	exit = Position(32192, 31819, 8),
}

local lever = BossLever(config)
lever:position(Position(33421, 31493, 13))
lever:register()
GraveDanger.watchRoom(lever)
