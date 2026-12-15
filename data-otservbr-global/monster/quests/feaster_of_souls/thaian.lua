local boss = Game.createMonsterType("Thaian")
local elements = {}
for _, damage in ipairs({ COMBAT_PHYSICALDAMAGE, COMBAT_EARTHDAMAGE, COMBAT_FIREDAMAGE, COMBAT_DEATHDAMAGE, COMBAT_ENERGYDAMAGE, COMBAT_HOLYDAMAGE, COMBAT_ICEDAMAGE, COMBAT_LIFEDRAIN }) do
	table.insert(elements, { type = damage, percent = 90 })
end
boss:register({
	description = "the Thaian",
	outfit = { lookTypeEx = 32695 },
	health = 50000,
	maxHealth = 50000,
	experience = 9000,
	speed = 0,
	corpse = 32710,
	race = "undead",
	bosstiary = { bossRaceId = 1893, bossRace = RARITY_ARCHFOE },
	events = { "FeasterOfSoulsBossDeath" },
	flags = { rewardBoss = true, attackable = true, hostile = true, pushable = false, convinceable = false, summonable = false, illusionable = false, targetDistance = 1, staticAttackChance = 100 },
	attacks = { { name = "melee", interval = 2000, chance = 100, minDamage = -450, maxDamage = -950 } },
	elements = elements,
	loot = {
		{ id = 3038, chance = 63000 },
		{ id = 3037, chance = 45000 },
		{ id = 3041, chance = 37000 },
		{ id = 32626, chance = 7000 },
		{ id = 32703, chance = 6000 },
		{ id = 32705, chance = 3000 },
		{ id = 32711, chance = 1000 },
		{ id = 32633, chance = 31000 },
		{ id = 32704, chance = 1000 },
	},
})
