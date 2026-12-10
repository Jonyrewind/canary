local mType = Game.createMonsterType("Ritualwater")
local health = 100

mType:register({
	description = "ritualwater",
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
