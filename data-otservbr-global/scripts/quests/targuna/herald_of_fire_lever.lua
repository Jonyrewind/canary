local lever = BossLever({
	boss = { name = "Herald of Fire", position = Position(32497, 32656, 15) },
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
