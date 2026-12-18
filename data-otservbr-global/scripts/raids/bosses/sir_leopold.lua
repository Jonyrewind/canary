local zone = Zone("book-world.sir-leopold")
zone:addArea(Position(32535, 32512, 10), Position(32545, 32523, 10))
local raid = Raid("book-world.sir-leopold", { zone = zone })

raid
	:addSpawnMonsters({
		{ name = "Lion Hydra", amount = 7 },
		{ name = "Bluebeak", amount = 2 },
		{ name = "Bramble Wyrmling", amount = 2 },
		{ name = "Cinder Wyrmling", amount = 2 },
		{ name = "Hawk Hopper", amount = 2 },
		{ name = "Crusader", amount = 1 },
		{ name = "Headwalker", amount = 1 },
		{ name = "Shell Drake", amount = 1 },
	})
	:autoAdvance("10m")

raid
	:addSpawnMonsters({
		{ name = "Cinder Wyrmling", amount = 2 },
		{ name = "Lion Hydra", amount = 2 },
		{ name = "Bluebeak", amount = 2 },
		{ name = "Hawk Hopper", amount = 2 },
		{ name = "Bramble Wyrmling", amount = 1 },
		{ name = "Crusader", amount = 1 },
		{ name = "Headwalker", amount = 1 },
		{ name = "Shell Drake", amount = 1 },
	})
	:autoAdvance("10m")

raid
	:addSpawnMonsters({
		{ name = "Bluebeak", amount = 6 },
		{ name = "Hawk Hopper", amount = 2 },
		{ name = "Lion Hydra", amount = 1 },
		{ name = "Crusader", amount = 1 },
		{ name = "Headwalker", amount = 1 },
		{ name = "Shell Drake", amount = 1 },
	})
	:autoAdvance("10m")

raid:addBroadcast("Sir Leopold has arrived in the third chapter of the Book World."):autoAdvance()
raid
	:addSpawnMonsters({
		{ name = "Sir Leopold", amount = 1, position = Position(32538, 32512, 10) },
		{ name = "Crusader", amount = 9 },
	})
	:autoAdvance("23h")

raid:register()
