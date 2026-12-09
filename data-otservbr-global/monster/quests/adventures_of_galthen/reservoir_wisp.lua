local mType = Game.createMonsterType("Reservoir Wisp")
local health = 100

mType:register({
	description = "a reservoir wisp",
	outfit = { lookType = 286 },
	health = health,
	maxHealth = health,
	corpse = 0,
	speed = 120,
	light = { level = 3, color = 35 },
	flags = {
		attackable = false,
		hostile = false,
		pushable = true,
		isPreyable = false,
		isForgeCreature = false,
	},
})
