-- Client identities and observed loot samples are recorded in docs/systems/winter-2025-content.md.
-- Incoming percentages are ordered physical, death, holy, ice, fire, energy, earth.
local elements = { COMBAT_PHYSICALDAMAGE, COMBAT_DEATHDAMAGE, COMBAT_HOLYDAMAGE, COMBAT_ICEDAMAGE, COMBAT_FIREDAMAGE, COMBAT_ENERGYDAMAGE, COMBAT_EARTHDAMAGE }
local function register(name, spec)
	local passive = spec.power == 0
	local boss = spec.bosstiary and spec.bosstiary.bossRace == RARITY_ARCHFOE
	local monster = {
		description = spec.bosstiary and name or "a " .. name:lower(),
		outfit = spec.outfit,
		experience = spec.experience or 0,
		raceId = spec.raceId,
		Bestiary = spec.bestiary,
		bosstiary = spec.bosstiary,
		health = spec.health,
		maxHealth = spec.health,
		speed = spec.speed,
		corpse = spec.corpse or 0,
		race = spec.undead and "undead" or "blood",
		manaCost = 0,
		changeTarget = { interval = 4000, chance = boss and 15 or 10 },
		strategiesTarget = { nearest = 80, damage = 20 },
		flags = {
			attackable = true,
			hostile = not passive,
			summonable = false,
			convinceable = false,
			illusionable = false,
			pushable = passive and spec.speed > 0,
			canPushItems = not passive,
			canPushCreatures = not passive,
			rewardBoss = boss and spec.corpse ~= 0 or false,
			staticAttackChance = 90,
			targetDistance = spec.distance or 1,
			runHealth = passive and spec.health or 0,
			canWalkOnEnergy = not passive,
			canWalkOnFire = not passive,
			canWalkOnPoison = not passive,
		},
		defenses = { defense = spec.armor or 0, armor = spec.armor or 0, mitigation = spec.mitigation or 0 },
		loot = spec.loot or {},
		elements = {},
		immunities = {
			{ type = "paralyze", condition = not passive },
			{ type = "invisible", condition = not passive },
		},
		attacks = {},
	}
	for i, percent in ipairs(spec.damageTaken or {}) do
		table.insert(monster.elements, { type = elements[i], percent = 100 - percent })
	end
	if not passive then
		local power = spec.power
		monster.attacks = {
			{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -power },
			{ name = "combat", interval = 2000, chance = spec.distance and 65 or 20, type = spec.element, minDamage = -math.floor(power / 3), maxDamage = -power, range = 7, target = true, effect = spec.effect },
			{ name = "combat", interval = 2500, chance = 18, type = spec.element, minDamage = -math.floor(power / 2), maxDamage = -power, radius = boss and 4 or 2, target = false, effect = spec.effect },
		}
	end
	if spec.nameOfSummon then
		monster.summon = { maxSummons = 1, summons = { { name = spec.nameOfSummon, chance = 15, interval = 5000, count = 1 } } }
	end
	Game.createMonsterType(name):register(monster)
end

register("Raubritter Skirmisher", {
	outfit = { lookType = 1900, lookHead = 94, lookBody = 19, lookLegs = 3, lookFeet = 19, lookAddons = 0 },
	raceId = 2750,
	bestiary = {
		class = "Human",
		race = BESTY_RACE_HUMAN,
		toKill = 2500,
		FirstUnlock = 100,
		SecondUnlock = 1000,
		CharmsPoints = 50,
		Stars = 4,
		Occurrence = 0,
		Locations = "Isle of Ada.",
	},
	health = 11000,
	experience = 8550,
	speed = 160,
	corpse = 52684,
	armor = 100,
	mitigation = 2.45,
	power = 740,
	element = COMBAT_PHYSICALDAMAGE,
	effect = CONST_ME_HITAREA,
	damageTaken = { 112, 100, 85, 80, 115, 91, 106 },
	loot = {
		{ id = 3035, chance = 100000, minCount = 5, maxCount = 10 }, -- platinum coin
		{ id = 52663, chance = 4000 }, -- cuirass plate
		{ id = 52662, chance = 2000 }, -- silver poniard
		{ id = 3063, chance = 2000 }, -- gold ring
		{ id = 22085, chance = 1200 }, -- fur armor
		{ id = 7386, chance = 1000 }, -- mercenary sword
		{ id = 3419, chance = 1000 }, -- crown shield
		{ id = 9058, chance = 930 }, -- gold ingot
		{ id = 3381, chance = 710 }, -- crown armor
		{ id = 50150, chance = 130 }, -- ring of orange plasma
		{ id = 23533, chance = 110 }, -- ring of red plasma
	},
})

register("Raubritter Marksman", {
	outfit = { lookType = 1901, lookHead = 94, lookBody = 19, lookLegs = 118, lookFeet = 2, lookAddons = 2 },
	raceId = 2751,
	bestiary = {
		class = "Human",
		race = BESTY_RACE_HUMAN,
		toKill = 2500,
		FirstUnlock = 100,
		SecondUnlock = 1000,
		CharmsPoints = 50,
		Stars = 4,
		Occurrence = 0,
		Locations = "Isle of Ada.",
	},
	health = 10500,
	experience = 9025,
	speed = 170,
	corpse = 52688,
	armor = 90,
	mitigation = 3.45,
	power = 705,
	element = COMBAT_PHYSICALDAMAGE,
	effect = CONST_ME_HITAREA,
	distance = 4,
	damageTaken = { 116, 100, 85, 85, 112, 88, 112 },
	loot = {
		{ id = 3035, chance = 100000, minCount = 6, maxCount = 12 }, -- platinum coin
		{ id = 52663, chance = 4900 }, -- cuirass plate
		{ id = 52664, chance = 2400, maxCount = 2 }, -- stag parchment
		{ id = 16121, chance = 1900 }, -- green crystal shard
		{ id = 16119, chance = 1900 }, -- blue crystal shard
		{ id = 16120, chance = 1900 }, -- violet crystal shard
		{ id = 3038, chance = 850 }, -- green gem
		{ id = 3041, chance = 760 }, -- blue gem
		{ id = 811, chance = 720 }, -- terra mantle
		{ id = 15793, chance = 530, minCount = 10, maxCount = 20 }, -- crystalline arrow
		{ id = 23529, chance = 490 }, -- ring of blue plasma
		{ id = 8027, chance = 440 }, -- composite hornbow
		{ id = 3036, chance = 260 }, -- violet gem
	},
})

register("Raubritter Chastener", {
	outfit = { lookType = 1902, lookHead = 94, lookBody = 19, lookLegs = 21, lookFeet = 78, lookAddons = 0 },
	raceId = 2752,
	bestiary = {
		class = "Human",
		race = BESTY_RACE_HUMAN,
		toKill = 2500,
		FirstUnlock = 100,
		SecondUnlock = 1000,
		CharmsPoints = 50,
		Stars = 4,
		Occurrence = 0,
		Locations = "Isle of Ada.",
	},
	health = 10000,
	experience = 9500,
	speed = 150,
	corpse = 52692,
	armor = 80,
	mitigation = 3.68,
	power = 690,
	element = COMBAT_ENERGYDAMAGE,
	effect = CONST_ME_ENERGYAREA,
	distance = 3,
	damageTaken = { 120, 100, 85, 75, 106, 85, 112 },
	loot = {
		{ id = 3035, chance = 100000, minCount = 4, maxCount = 10 }, -- platinum coin
		{ id = 3033, chance = 10000 }, -- small amethyst
		{ id = 3030, chance = 7800 }, -- small ruby
		{ id = 3039, chance = 5200 }, -- red gem
		{ id = 827, chance = 4100 }, -- magma monocle
		{ id = 3073, chance = 2500 }, -- wand of cosmic energy
		{ id = 52664, chance = 2100 }, -- stag parchment
		{ id = 52662, chance = 1900 }, -- silver poniard
		{ id = 8092, chance = 1400 }, -- wand of starstorm
		{ id = 25699, chance = 1000 }, -- wooden spellbook
		{ id = 3036, chance = 970 }, -- violet gem
		{ id = 825, chance = 860 }, -- lightning robe
		{ id = 23531, chance = 580 }, -- ring of green plasma
		{ id = 9304, chance = 550 }, -- shockwave amulet
		{ id = 817, chance = 450 }, -- magma amulet
		{ id = 52745, chance = 100 }, -- bottle of Raubritter Lager
		{ id = 3043, chance = 13, minCount = 56, maxCount = 149 }, -- crystal coin
	},
})

register("Cyclursus", {
	outfit = { lookType = 1884 },
	raceId = 2757,
	bestiary = {
		class = "Undead",
		race = BESTY_RACE_UNDEAD,
		toKill = 2500,
		FirstUnlock = 100,
		SecondUnlock = 1000,
		CharmsPoints = 50,
		Stars = 4,
		Occurrence = 0,
		Locations = "Forsaken Crypt.",
	},
	health = 13500,
	experience = 11775,
	speed = 200,
	corpse = 52551,
	armor = 95,
	mitigation = 3.19,
	power = 800,
	element = COMBAT_ICEDAMAGE,
	effect = CONST_ME_ICEAREA,
	damageTaken = { 100, 112, 103, 103, 103, 103, 103 },
	undead = true,
	loot = {
		{ id = 3035, chance = 24000, minCount = 10, maxCount = 20 }, -- platinum coin
		{ id = 3043, chance = 9800 }, -- crystal coin
		{ id = 16125, chance = 6000, maxCount = 4 }, -- cyan crystal fragment
		{ id = 52719, chance = 4100 }, -- crystallized death
		{ id = 3029, chance = 3500, maxCount = 15 }, -- small sapphire
		{ id = 16119, chance = 2400, maxCount = 4 }, -- blue crystal shard
		{ id = 52718, chance = 1100 }, -- deadly fangs
		{ id = 16163, chance = 890 }, -- crystal crossbow
		{ id = 3041, chance = 790, maxCount = 4 }, -- blue gem
		{ id = 52705, chance = 690 }, -- necromantic core
		{ id = 5741, chance = 400 }, -- skull helmet
		{ id = 5902, chance = 99 }, -- honeycomb
	},
})

register("Crypt Fiend", {
	outfit = { lookType = 1885 },
	raceId = 2758,
	bestiary = {
		class = "Undead",
		race = BESTY_RACE_UNDEAD,
		toKill = 5000,
		FirstUnlock = 200,
		SecondUnlock = 2000,
		CharmsPoints = 100,
		Stars = 5,
		Occurrence = 0,
		Locations = "Unhallowed Crypt.",
	},
	health = 30000,
	experience = 19070,
	speed = 240,
	corpse = 52555,
	armor = 140,
	mitigation = 2.75,
	power = 1250,
	element = COMBAT_DEATHDAMAGE,
	effect = CONST_ME_MORTAREA,
	damageTaken = { 106, 100, 103, 91, 109, 85, 112 },
	undead = true,
	loot = {
		{ id = 3043, chance = 33000 }, -- crystal coin
		{ id = 16125, chance = 5200, maxCount = 4 }, -- cyan crystal fragment
		{ id = 3029, chance = 5000, maxCount = 15 }, -- small sapphire
		{ id = 52707, chance = 4800 }, -- giant tusk
		{ id = 16119, chance = 2400, maxCount = 4 }, -- blue crystal shard
		{ id = 52719, chance = 2300 }, -- crystallized death
		{ id = 52705, chance = 2000 }, -- necromantic core
		{ id = 32626, chance = 1800 }, -- amber
		{ id = 32624, chance = 1100 }, -- amber with a bug
		{ id = 52720, chance = 980 }, -- cluster of crystallized death
		{ id = 3041, chance = 630, maxCount = 4 }, -- blue gem
		{ id = 32625, chance = 250 }, -- amber with a dragonfly
	},
})

register("Walking Dread", {
	outfit = { lookType = 1886 },
	raceId = 2759,
	bestiary = {
		class = "Undead",
		race = BESTY_RACE_UNDEAD,
		toKill = 5000,
		FirstUnlock = 200,
		SecondUnlock = 2000,
		CharmsPoints = 100,
		Stars = 5,
		Occurrence = 0,
		Locations = "Forgotten Crypt.",
	},
	health = 25000,
	experience = 18000,
	speed = 225,
	corpse = 52559,
	armor = 120,
	mitigation = 4.39,
	power = 1150,
	element = COMBAT_DEATHDAMAGE,
	effect = CONST_ME_MORTAREA,
	damageTaken = { 109, 103, 100, 112, 88, 109, 91 },
	undead = true,
	loot = {
		{ id = 3043, chance = 41000 }, -- crystal coin
		{ id = 52719, chance = 4500 }, -- crystallized death
		{ id = 52706, chance = 3500 }, -- toe nails
		{ id = 52705, chance = 1200 }, -- necromantic core
		{ id = 52720, chance = 1100 }, -- cluster of crystallized death
		{ id = 52708, chance = 150 }, -- fetid heart
		{ id = 3028, chance = 5400, maxCount = 12 }, -- small diamond
	},
})

register("Crypt Construct", {
	outfit = { lookType = 1887 },
	raceId = 2760,
	bestiary = {
		class = "Undead",
		race = BESTY_RACE_UNDEAD,
		toKill = 5000,
		FirstUnlock = 200,
		SecondUnlock = 2000,
		CharmsPoints = 100,
		Stars = 5,
		Occurrence = 0,
		Locations = "Forgotten Crypt, Unhallowed Crypt.",
	},
	health = 25000,
	experience = 19730,
	speed = 240,
	corpse = 52563,
	armor = 100,
	mitigation = 5.36,
	power = 1200,
	element = COMBAT_ENERGYDAMAGE,
	effect = CONST_ME_ENERGYAREA,
	damageTaken = { 106, 92, 92, 88, 106, 82, 109 },
	undead = true,
	loot = {
		{ id = 3043, chance = 43000 }, -- crystal coin
		{ id = 16125, chance = 7200, maxCount = 4 }, -- cyan crystal fragment
		{ id = 16119, chance = 5700, maxCount = 4 }, -- blue crystal shard
		{ id = 3029, chance = 5200, maxCount = 15 }, -- small sapphire
		{ id = 52719, chance = 4300 }, -- crystallized death
		{ id = 52706, chance = 3000 }, -- toe nails
		{ id = 52720, chance = 1800 }, -- cluster of crystallized death
		{ id = 3041, chance = 1500, maxCount = 4 }, -- blue gem
		{ id = 32626, chance = 1100 }, -- amber
		{ id = 7426, chance = 750 }, -- amber staff
		{ id = 32624, chance = 490 }, -- amber with a bug
		{ id = 52708, chance = 170 }, -- fetid heart
		{ id = 32625, chance = 160 }, -- amber with a dragonfly
	},
})

register("Haunted Hunter", {
	outfit = { lookType = 1889 },
	raceId = 2762,
	bestiary = {
		class = "Undead",
		race = BESTY_RACE_UNDEAD,
		toKill = 5000,
		FirstUnlock = 200,
		SecondUnlock = 2000,
		CharmsPoints = 100,
		Stars = 5,
		Occurrence = 0,
		Locations = "Forgotten Crypt.",
	},
	health = 23000,
	experience = 19500,
	speed = 240,
	corpse = 52571,
	armor = 90,
	mitigation = 3.04,
	power = 1000,
	element = COMBAT_ICEDAMAGE,
	effect = CONST_ME_ICEAREA,
	distance = 4,
	damageTaken = { 103, 112, 94, 109, 91, 106, 85 },
	undead = true,
	nameOfSummon = "Bone Bear",
	loot = {
		{ id = 3043, chance = 41000 }, -- crystal coin
		{ id = 52718, chance = 11000 }, -- deadly fangs
		{ id = 3033, chance = 6500, maxCount = 10 }, -- small amethyst
		{ id = 3041, chance = 3400, maxCount = 3 }, -- blue gem
		{ id = 52706, chance = 4000 }, -- toe nails
		{ id = 52719, chance = 5400 }, -- crystallized death
		{ id = 52705, chance = 1200 }, -- necromantic core
	},
})

register("Creepy Crawler", {
	outfit = { lookType = 1890 },
	raceId = 2763,
	bestiary = {
		class = "Undead",
		race = BESTY_RACE_UNDEAD,
		toKill = 5000,
		FirstUnlock = 200,
		SecondUnlock = 2000,
		CharmsPoints = 100,
		Stars = 5,
		Occurrence = 0,
		Locations = "Unhallowed Crypt.",
	},
	health = 27000,
	experience = 22380,
	speed = 260,
	corpse = 52575,
	armor = 100,
	mitigation = 6.6,
	power = 1180,
	element = COMBAT_EARTHDAMAGE,
	effect = CONST_ME_GREEN_RINGS,
	damageTaken = { 94, 97, 106, 94, 112, 88, 112 },
	undead = true,
	loot = {
		{ id = 3043, chance = 39000 }, -- crystal coin
		{ id = 52707, chance = 5000 }, -- giant tusk
		{ id = 16125, chance = 4700, maxCount = 4 }, -- cyan crystal fragment
		{ id = 52719, chance = 4400 }, -- crystallized death
		{ id = 32626, chance = 2800 }, -- amber
		{ id = 16119, chance = 2800, maxCount = 4 }, -- blue crystal shard
		{ id = 52705, chance = 2300 }, -- necromantic core
		{ id = 3041, chance = 1200, maxCount = 4 }, -- blue gem
		{ id = 52720, chance = 960 }, -- cluster of crystallized death
		{ id = 32624, chance = 780 }, -- amber with a bug
		{ id = 32625, chance = 540 }, -- amber with a dragonfly
	},
})

register("Night Harpy", {
	outfit = { lookType = 1899 },
	raceId = 2764,
	bestiary = {
		class = "Bird",
		race = BESTY_RACE_BIRD,
		toKill = 2500,
		FirstUnlock = 100,
		SecondUnlock = 1000,
		CharmsPoints = 50,
		Stars = 4,
		Occurrence = 1,
		Locations = "Isle of Ada.",
	},
	health = 14000,
	experience = 21000,
	speed = 190,
	corpse = 52680,
	armor = 90,
	mitigation = 2.45,
	power = 830,
	element = COMBAT_DEATHDAMAGE,
	effect = CONST_ME_MORTAREA,
	damageTaken = { 100, 109, 109, 112, 70, 100, 60 },
	loot = {
		{ id = 238, chance = 10600, minCount = 8, maxCount = 12 }, -- great mana potion
		{ id = 237, chance = 10100, minCount = 8, maxCount = 12 }, -- strong mana potion
		{ id = 7642, chance = 10100, minCount = 4, maxCount = 8 }, -- great spirit potion
		{ id = 52633, chance = 530, minCount = 5, maxCount = 10 }, -- night harpy feathers
		{ id = 32623, chance = 160 }, -- giant topaz
		{ id = 30061, chance = 150 }, -- giant sapphire
		{ id = 30060, chance = 110 }, -- giant emerald
		{ id = 32622, chance = 110 }, -- giant amethyst
		{ id = 3043, chance = 110, minCount = 100, maxCount = 100 }, -- crystal coin
		{ id = 30059, chance = 87 }, -- giant ruby
	},
})

register("Roaming Dread", {
	outfit = { lookType = 1904 },
	raceId = 2765,
	bestiary = {
		class = "Undead",
		race = BESTY_RACE_UNDEAD,
		toKill = 2500,
		FirstUnlock = 100,
		SecondUnlock = 1000,
		CharmsPoints = 50,
		Stars = 4,
		Occurrence = 0,
		Locations = "Forsaken Crypt.",
	},
	health = 14500,
	experience = 10350,
	speed = 190,
	corpse = 52559,
	armor = 120,
	mitigation = 2.75,
	power = 810,
	element = COMBAT_PHYSICALDAMAGE,
	effect = CONST_ME_HITAREA,
	damageTaken = { 100, 118, 100, 109, 109, 109, 109 },
	undead = true,
	loot = {
		{ id = 3035, chance = 24000, minCount = 10, maxCount = 20 }, -- platinum coin
		{ id = 3043, chance = 11400 }, -- crystal coin
		{ id = 16127, chance = 5000, maxCount = 4 }, -- green crystal fragment
		{ id = 52719, chance = 4300 }, -- crystallized death
		{ id = 3032, chance = 3000, maxCount = 15 }, -- small emerald
		{ id = 52706, chance = 2500 }, -- toe nails
		{ id = 16121, chance = 1700, maxCount = 4 }, -- green crystal shard
		{ id = 7422, chance = 1500 }, -- jade hammer
		{ id = 52705, chance = 900 }, -- necromantic core
		{ id = 3333, chance = 830 }, -- crystal mace
		{ id = 8050, chance = 830 }, -- crystalline armor
		{ id = 3038, chance = 150, minCount = 2, maxCount = 4 }, -- green gem
	},
})

register("Crypt Mage", {
	outfit = { lookType = 1905 },
	raceId = 2766,
	bestiary = {
		class = "Undead",
		race = BESTY_RACE_UNDEAD,
		toKill = 2500,
		FirstUnlock = 100,
		SecondUnlock = 1000,
		CharmsPoints = 50,
		Stars = 4,
		Occurrence = 0,
		Locations = "Forsaken Crypt.",
	},
	health = 14000,
	experience = 14200,
	speed = 180,
	corpse = 52563,
	armor = 105,
	mitigation = 3.04,
	power = 780,
	element = COMBAT_DEATHDAMAGE,
	effect = CONST_ME_MORTAREA,
	distance = 3,
	damageTaken = { 100, 109, 100, 100, 100, 100, 100 },
	undead = true,
	loot = {
		{ id = 3035, chance = 24000, minCount = 10, maxCount = 20 }, -- platinum coin
		{ id = 3043, chance = 11200 }, -- crystal coin
		{ id = 16127, chance = 4100, maxCount = 4 }, -- green crystal fragment
		{ id = 16121, chance = 3400, maxCount = 4 }, -- green crystal shard
		{ id = 3324, chance = 3200 }, -- skull staff
		{ id = 3032, chance = 2600, maxCount = 15 }, -- small emerald
		{ id = 52719, chance = 2200 }, -- crystallized death
		{ id = 52706, chance = 1900 }, -- toe nails
		{ id = 8074, chance = 860 }, -- spellbook of mind control
		{ id = 52709, chance = 650 }, -- cryptic fossil
		{ id = 3038, chance = 650, maxCount = 3 }, -- green gem
		{ id = 52705, chance = 650 }, -- necromantic core
	},
})

register("Stag", {
	outfit = { lookType = 1913 },
	raceId = 2774,
	bestiary = {
		class = "Mammal",
		race = BESTY_RACE_MAMMAL,
		toKill = 250,
		FirstUnlock = 10,
		SecondUnlock = 100,
		CharmsPoints = 5,
		Stars = 1,
		Occurrence = 0,
		Locations = "Isle of Ada.",
	},
	health = 50,
	experience = 0,
	speed = 98,
	corpse = 52841,
	armor = 2,
	mitigation = 0,
	power = 0,
	loot = {
		{ id = 3577, chance = 80000, maxCount = 4 }, -- meat
		{ id = 3582, chance = 50000, maxCount = 2 }, -- ham
		{ id = 10297, chance = 10000 }, -- antlers
		{ id = 52636, chance = 35000 }, -- tender venison
	},
})

register("Imperial", {
	outfit = { lookType = 1914 },
	raceId = 2775,
	bestiary = {
		class = "Mammal",
		race = BESTY_RACE_MAMMAL,
		toKill = 5,
		FirstUnlock = 1,
		SecondUnlock = 3,
		CharmsPoints = 10,
		Stars = 1,
		Occurrence = 3,
		Locations = "Isle of Ada.",
	},
	health = 100,
	experience = 0,
	speed = 98,
	corpse = 52845,
	armor = 2,
	mitigation = 0,
	power = 0,
	loot = {
		{ id = 3577, chance = 80000, maxCount = 4 }, -- meat
		{ id = 3582, chance = 50000, maxCount = 2 }, -- ham
		{ id = 10297, chance = 17000 }, -- antlers
		{ id = 52636, chance = 75000 }, -- tender venison
	},
})

register("Court Warlock", {
	outfit = { lookType = 1903 },
	bosstiary = { bossRaceId = 2741, bossRace = RARITY_ARCHFOE },
	health = 120000,
	experience = 147000,
	speed = 180,
	corpse = 52696,
	armor = 115,
	mitigation = 0,
	power = 1200,
	element = COMBAT_DEATHDAMAGE,
	effect = CONST_ME_MORTAREA,
	distance = 3,
	loot = {
		{ id = 3043, chance = 100000, maxCount = 2 }, -- crystal coin
		{ id = 3035, chance = 100000, minCount = 26, maxCount = 100 }, -- platinum coin
		{ id = 3039, chance = 62000, maxCount = 4 }, -- red gem
		{ id = 237, chance = 57000, minCount = 15, maxCount = 25 }, -- strong mana potion
		{ id = 23373, chance = 48000, minCount = 24, maxCount = 40 }, -- ultimate mana potion
		{ id = 23374, chance = 43000, minCount = 10, maxCount = 20 }, -- ultimate spirit potion
		{ id = 3037, chance = 38000, maxCount = 2 }, -- yellow gem
		{ id = 6299, chance = 38000, maxCount = 2 }, -- death ring
		{ id = 3041, chance = 38000, maxCount = 4 }, -- blue gem
		{ id = 7642, chance = 33000, minCount = 25, maxCount = 30 }, -- great spirit potion
		{ id = 3062, chance = 29000 }, -- mind stone
		{ id = 7643, chance = 24000, minCount = 10, maxCount = 14 }, -- ultimate health potion
		{ id = 238, chance = 24000, minCount = 25, maxCount = 30 }, -- great mana potion
		{ id = 25699, chance = 19000, maxCount = 2 }, -- wooden spellbook
		{ id = 23375, chance = 19000, minCount = 5, maxCount = 8 }, -- supreme health potion
		{ id = 3324, chance = 19000 }, -- skull staff
		{ id = 827, chance = 19000 }, -- magma monocle
		{ id = 829, chance = 19000 }, -- glacier mask
		{ id = 16096, chance = 9500 }, -- wand of defiance
		{ id = 30060, chance = 9500 }, -- giant emerald
		{ id = 828, chance = 9500 }, -- lightning headband
		{ id = 32622, chance = 9500 }, -- giant amethyst
		{ id = 824, chance = 4800 }, -- glacier robe
		{ id = 3048, chance = 4800 }, -- might ring
		{ id = 8074, chance = 4800 }, -- spellbook of mind control
		{ id = 30061, chance = 4800 }, -- giant sapphire
		{ id = 52747, chance = 4800 }, -- broken staff of mind control
		{ id = 830, chance = 4800 }, -- terra hood
		{ id = 30059, chance = 4800 }, -- giant ruby
		{ id = 9056, chance = 4800 }, -- black skull
		{ id = 811, chance = 4800 }, -- terra mantle
		{ id = 52746, chance = 10000 }, -- twisted marionette
		{ id = 52348, chance = 350 }, -- stag helmet
		{ id = 52349, chance = 350 }, -- stag robe
		{ id = 52350, chance = 350 }, -- stag plate
		{ id = 52351, chance = 350 }, -- stag legs
		{ id = 52352, chance = 350 }, -- stag shinguards
		{ id = 52353, chance = 350 }, -- stag boots
		{ id = 52354, chance = 350 }, -- stag footwraps
		{ id = 52355, chance = 350 }, -- stag spellbook
		{ id = 52356, chance = 350 }, -- stag scrolls
		{ id = 52357, chance = 350 }, -- stag shield
	},
})

register("Adlerauge", {
	outfit = { lookType = 1901, lookHead = 94, lookBody = 38, lookLegs = 67, lookFeet = 19, lookAddons = 2 },
	bosstiary = { bossRaceId = 2754, bossRace = RARITY_BANE },
	health = 45000,
	experience = 75000,
	speed = 160,
	corpse = 52853,
	armor = 90,
	mitigation = 0,
	power = 920,
	element = COMBAT_PHYSICALDAMAGE,
	effect = CONST_ME_HITAREA,
	distance = 4,
	loot = {
		{ id = 3035, chance = 100000, minCount = 10, maxCount = 50 }, -- platinum coin
		{ id = 3028, chance = 46000, maxCount = 5 }, -- small diamond
		{ id = 3030, chance = 46000, maxCount = 5 }, -- small ruby
		{ id = 3039, chance = 25000 }, -- red gem
		{ id = 3041, chance = 23000 }, -- blue gem
		{ id = 52663, chance = 13000 }, -- cuirass plate
		{ id = 52637, chance = 6500 }, -- repair kit for boats
		{ id = 52743, chance = 10000 }, -- salvaged silver parts
		{ id = 52819, chance = 3500 }, -- personal letter of Adlerauge I
		{ id = 52820, chance = 1000 }, -- personal letter of Adlerauge II
		{ id = 52821, chance = 500 }, -- personal letter of Adlerauge III
	},
})

register("Michael the Stalwart", {
	outfit = { lookType = 1900, lookHead = 94, lookBody = 31, lookLegs = 19, lookFeet = 38, lookAddons = 3 },
	bosstiary = { bossRaceId = 2753, bossRace = RARITY_BANE },
	health = 60000,
	experience = 75000,
	speed = 155,
	corpse = 52849,
	armor = 100,
	mitigation = 0,
	power = 980,
	element = COMBAT_PHYSICALDAMAGE,
	effect = CONST_ME_HITAREA,
	loot = {
		{ id = 3035, chance = 100000, minCount = 10, maxCount = 50 }, -- platinum coin
		{ id = 3037, chance = 34000 }, -- yellow gem
		{ id = 3039, chance = 29000 }, -- red gem
		{ id = 52637, chance = 24000 }, -- repair kit for boats
		{ id = 3029, chance = 21000, minCount = 3, maxCount = 5 }, -- small sapphire
		{ id = 3030, chance = 19900, minCount = 3, maxCount = 5 }, -- small ruby
		{ id = 3028, chance = 18700, minCount = 3, maxCount = 5 }, -- small diamond
		{ id = 3027, chance = 16600 }, -- black pearl
		{ id = 3383, chance = 16600 }, -- dark armor
		{ id = 6299, chance = 16300 }, -- death ring
		{ id = 3091, chance = 15300 }, -- sword ring
		{ id = 52663, chance = 14000 }, -- cuirass plate
		{ id = 3041, chance = 13700 }, -- blue gem
		{ id = 3038, chance = 13200 }, -- green gem
		{ id = 3026, chance = 13200 }, -- white pearl
		{ id = 9058, chance = 10900 }, -- gold ingot
		{ id = 52744, chance = 10100 }, -- personal letter of Michael the Stalwart I
		{ id = 52662, chance = 8500 }, -- silver poniard
		{ id = 3421, chance = 6000 }, -- dark shield
		{ id = 3036, chance = 5400 }, -- violet gem
		{ id = 32769, chance = 4700 }, -- white gem
		{ id = 52758, chance = 4400 }, -- salvaged bronze parts
		{ id = 812, chance = 4100 }, -- terra legs
		{ id = 3373, chance = 4100 }, -- strange helmet
		{ id = 22085, chance = 4100 }, -- fur armor
		{ id = 7386, chance = 3600 }, -- mercenary sword
		{ id = 8050, chance = 3100 }, -- crystalline armor
		{ id = 3419, chance = 2600 }, -- crown shield
		{ id = 3381, chance = 1600 }, -- crown armor
		{ id = 52822, chance = 520 }, -- personal letter of Michael the Stalwart II
		{ id = 52823, chance = 500 }, -- personal letter of Michael the Stalwart III
	},
})

register("Clavius", {
	outfit = { lookType = 1902, lookHead = 94, lookBody = 19, lookLegs = 36, lookFeet = 56, lookAddons = 0 },
	bosstiary = { bossRaceId = 2755, bossRace = RARITY_BANE },
	health = 40000,
	experience = 75000,
	speed = 155,
	corpse = 52857,
	armor = 80,
	mitigation = 0,
	power = 910,
	element = COMBAT_ENERGYDAMAGE,
	effect = CONST_ME_ENERGYAREA,
	distance = 3,
	loot = {
		{ id = 3035, chance = 100000, minCount = 10, maxCount = 50 }, -- platinum coin
		{ id = 3028, chance = 46000, maxCount = 5 }, -- small diamond
		{ id = 3030, chance = 46000, maxCount = 5 }, -- small ruby
		{ id = 3039, chance = 25000 }, -- red gem
		{ id = 3041, chance = 23000 }, -- blue gem
		{ id = 52663, chance = 13000 }, -- cuirass plate
		{ id = 52637, chance = 6500 }, -- repair kit for boats
		{ id = 52635, chance = 25000 }, -- salvaged iron parts
		{ id = 52816, chance = 3500 }, -- personal letter of Clavius I
		{ id = 52817, chance = 1000 }, -- personal letter of Clavius II
		{ id = 52818, chance = 500 }, -- personal letter of Clavius III
	},
})

register("Overseer Osverger", {
	outfit = { lookType = 1902, lookHead = 114, lookBody = 76, lookLegs = 57, lookFeet = 57, lookAddons = 0 },
	bosstiary = { bossRaceId = 2756, bossRace = RARITY_BANE },
	health = 75000,
	experience = 75000,
	speed = 165,
	corpse = 52861,
	armor = 105,
	mitigation = 0,
	power = 1100,
	element = COMBAT_DEATHDAMAGE,
	effect = CONST_ME_MORTAREA,
	loot = {
		{ id = 3035, chance = 100000, minCount = 10, maxCount = 50 }, -- platinum coin
		{ id = 3028, chance = 46000, maxCount = 5 }, -- small diamond
		{ id = 3030, chance = 46000, maxCount = 5 }, -- small ruby
		{ id = 3039, chance = 25000 }, -- red gem
		{ id = 3041, chance = 23000 }, -- blue gem
		{ id = 52663, chance = 13000 }, -- cuirass plate
		{ id = 52637, chance = 6500 }, -- repair kit for boats
		{ id = 52748, chance = 7500 }, -- battle tactics
		{ id = 52664, chance = 15000 }, -- stag parchment
	},
})

register("Bone Overlord", {
	outfit = { lookTypeEx = 52831 },
	bosstiary = { bossRaceId = 2771, bossRace = RARITY_ARCHFOE },
	health = 450000,
	experience = 750000,
	speed = 0,
	corpse = 6037,
	armor = 115,
	mitigation = 0,
	power = 1400,
	element = COMBAT_DEATHDAMAGE,
	effect = CONST_ME_MORTAREA,
	loot = {
		{ id = 3043, chance = 100000, minCount = 40, maxCount = 50 }, -- crystal coin
		{ id = 52717, chance = 12000 }, -- bone spikes
		{ id = 5898, chance = 12000 }, -- bonelord eye
		{ id = 3041, chance = 21000, maxCount = 3 }, -- blue gem
		{ id = 238, chance = 29000, maxCount = 66 }, -- great mana potion
		{ id = 3037, chance = 22000, maxCount = 3 }, -- yellow gem
		{ id = 23373, chance = 29000, maxCount = 12 }, -- ultimate mana potion
		{ id = 23374, chance = 29000, minCount = 20, maxCount = 60 }, -- ultimate spirit potion
		{ id = 7642, chance = 29000, minCount = 20, maxCount = 60 }, -- great spirit potion
		{ id = 3039, chance = 22000, maxCount = 3 }, -- red gem
		{ id = 23375, chance = 29000, minCount = 10, maxCount = 15 }, -- supreme health potion
		{ id = 7407, chance = 6000 }, -- haunted blade
		{ id = 3418, chance = 6000 }, -- bonelord shield
		{ id = 3324, chance = 6000 }, -- skull staff
		{ id = 52716, chance = 3500 }, -- ancient eye stalk
		{ id = 52713, chance = 3500 }, -- ancient scales
		{ id = 52715, chance = 3500 }, -- skull tendril
		{ id = 52714, chance = 3500 }, -- soul trap
		{ id = 52661, chance = 1500 }, -- necromantic crypt rune
	},
})

register("The Gravedigger", {
	outfit = { lookType = 1880 },
	bosstiary = { bossRaceId = 2721, bossRace = RARITY_ARCHFOE },
	health = 420000,
	experience = 750000,
	speed = 180,
	corpse = 52344,
	armor = 115,
	mitigation = 0,
	power = 1550,
	element = COMBAT_DEATHDAMAGE,
	effect = CONST_ME_MORTAREA,
	loot = {
		{ id = 3043, chance = 100000, minCount = 32, maxCount = 64 }, -- crystal coin
		{ id = 7642, chance = 50000, minCount = 33, maxCount = 58 }, -- great spirit potion
		{ id = 5898, chance = 39000, maxCount = 2 }, -- bonelord eye
		{ id = 23373, chance = 39000, minCount = 12, maxCount = 25 }, -- ultimate mana potion
		{ id = 3037, chance = 33000, minCount = 4, maxCount = 10 }, -- yellow gem
		{ id = 7643, chance = 33000, minCount = 23, maxCount = 38 }, -- ultimate health potion
		{ id = 23375, chance = 33000, minCount = 9, maxCount = 17 }, -- supreme health potion
		{ id = 237, chance = 33000, minCount = 76, maxCount = 93 }, -- strong mana potion
		{ id = 3069, chance = 33000 }, -- necrotic rod
		{ id = 3065, chance = 28000 }, -- terra rod
		{ id = 238, chance = 28000, minCount = 36, maxCount = 63 }, -- great mana potion
		{ id = 3039, chance = 28000, minCount = 3, maxCount = 9 }, -- red gem
		{ id = 7368, chance = 28000, minCount = 2, maxCount = 26 }, -- assassin star
		{ id = 23374, chance = 22000, minCount = 12, maxCount = 23 }, -- ultimate spirit potion
		{ id = 3418, chance = 16700, maxCount = 2 }, -- bonelord shield
		{ id = 3661, chance = 16700 }, -- grave flower
		{ id = 11512, chance = 11100 }, -- small flask of eyedrops
		{ id = 30061, chance = 11100, maxCount = 2 }, -- giant sapphire
		{ id = 30059, chance = 11100 }, -- giant ruby
		{ id = 3041, chance = 11100, minCount = 2, maxCount = 2 }, -- blue gem
		{ id = 7404, chance = 11100 }, -- assassin dagger
		{ id = 32622, chance = 5600, minCount = 2, maxCount = 2 }, -- giant amethyst
		{ id = 52712, chance = 5600 }, -- shrunken head
		{ id = 3457, chance = 12000 }, -- shovel
		{ id = 52659, chance = 1500 }, -- deathly crypt rune
	},
})

register("Ice Horror", {
	outfit = { lookType = 1881 },
	bosstiary = { bossRaceId = 2733, bossRace = RARITY_ARCHFOE },
	health = 542700,
	experience = 259000,
	speed = 130,
	corpse = 52721,
	armor = 120,
	mitigation = 0,
	power = 1300,
	element = COMBAT_ICEDAMAGE,
	effect = CONST_ME_ICEAREA,
	loot = {
		{ id = 3043, chance = 100000, minCount = 33, maxCount = 49 }, -- crystal coin
		{ id = 7642, chance = 48000, minCount = 31, maxCount = 58 }, -- great spirit potion
		{ id = 23375, chance = 43000, minCount = 8, maxCount = 17 }, -- supreme health potion
		{ id = 3284, chance = 43000 }, -- ice rapier
		{ id = 3039, chance = 33000, minCount = 5, maxCount = 10 }, -- red gem
		{ id = 7643, chance = 33000, minCount = 23, maxCount = 36 }, -- ultimate health potion
		{ id = 238, chance = 33000, minCount = 36, maxCount = 67 }, -- great mana potion
		{ id = 9661, chance = 29000 }, -- frosty heart
		{ id = 7459, chance = 24000, maxCount = 2 }, -- pair of earmuffs
		{ id = 3007, chance = 24000 }, -- crystal ring
		{ id = 237, chance = 24000, minCount = 52, maxCount = 90 }, -- strong mana potion
		{ id = 23373, chance = 24000, minCount = 13, maxCount = 25 }, -- ultimate mana potion
		{ id = 3037, chance = 19000, minCount = 5, maxCount = 10 }, -- yellow gem
		{ id = 23374, chance = 19000, minCount = 12, maxCount = 24 }, -- ultimate spirit potion
		{ id = 3041, chance = 19000, maxCount = 3 }, -- blue gem
		{ id = 815, chance = 14300 }, -- glacier amulet
		{ id = 30061, chance = 9500, minCount = 2, maxCount = 2 }, -- giant sapphire
		{ id = 30060, chance = 9500, maxCount = 2 }, -- giant emerald
		{ id = 30059, chance = 9500, minCount = 2, maxCount = 2 }, -- giant ruby
		{ id = 3333, chance = 9500 }, -- crystal mace
		{ id = 52727, chance = 4800 }, -- icy horns
		{ id = 7441, chance = 4800 }, -- ice cube
		{ id = 52728, chance = 4800 }, -- frozen crapace
		{ id = 52726, chance = 4800 }, -- icy scales
		{ id = 829, chance = 4800, minCount = 2, maxCount = 2 }, -- glacier mask
		{ id = 7290, chance = 4800 }, -- shard
		{ id = 52729, chance = 3500 }, -- frozen claw
		{ id = 52658, chance = 1500 }, -- icy crypt rune
	},
})

register("Eldritch Dragon Lord", {
	outfit = { lookType = 1879 },
	bosstiary = { bossRaceId = 2739, bossRace = RARITY_ARCHFOE },
	health = 480000,
	experience = 750000,
	speed = 180,
	corpse = 5984,
	armor = 120,
	mitigation = 0,
	power = 1480,
	element = COMBAT_FIREDAMAGE,
	effect = CONST_ME_FIREAREA,
	loot = {
		{ id = 3043, chance = 100000, minCount = 25, maxCount = 60 }, -- crystal coin
		{ id = 237, chance = 48000, maxCount = 90 }, -- strong mana potion
		{ id = 238, chance = 48000, maxCount = 60 }, -- great mana potion
		{ id = 7642, chance = 48000, maxCount = 60 }, -- great spirit potion
		{ id = 7643, chance = 48000, maxCount = 38 }, -- ultimate health potion
		{ id = 23373, chance = 48000, maxCount = 20 }, -- ultimate mana potion
		{ id = 23374, chance = 48000, maxCount = 25 }, -- ultimate spirit potion
		{ id = 23375, chance = 48000, maxCount = 20 }, -- supreme health potion
		{ id = 3037, chance = 48000 }, -- yellow gem
		{ id = 3041, chance = 20000, maxCount = 8 }, -- blue gem
		{ id = 3039, chance = 20000, maxCount = 8 }, -- red gem
		{ id = 7430, chance = 6000 }, -- dragonbone staff
		{ id = 7402, chance = 6000 }, -- dragon slayer
		{ id = 32622, chance = 6000 }, -- giant amethyst
		{ id = 30059, chance = 6000 }, -- giant ruby
		{ id = 3071, chance = 6000 }, -- wand of inferno
		{ id = 52711, chance = 3500 }, -- golden claw
		{ id = 52657, chance = 1500 }, -- fiery crypt rune
	},
})

register("Fatal Bug", {
	outfit = { lookType = 45 },
	bosstiary = { bossRaceId = 2773, bossRace = RARITY_ARCHFOE },
	health = 250000,
	experience = 750000,
	speed = 200,
	corpse = 5990,
	armor = 110,
	mitigation = 0,
	power = 1350,
	element = COMBAT_PHYSICALDAMAGE,
	effect = CONST_ME_HITAREA,
	loot = {
		{ id = 3043, chance = 100000, minCount = 20, maxCount = 65 }, -- crystal coin
		{ id = 7439, chance = 11000 }, -- berserk potion
		{ id = 7443, chance = 11000 }, -- bullseye potion
		{ id = 49271, chance = 11000 }, -- transcendence potion
		{ id = 3039, chance = 25000, minCount = 3, maxCount = 10 }, -- red gem
		{ id = 3037, chance = 25000, minCount = 3, maxCount = 10 }, -- yellow gem
		{ id = 238, chance = 32000, minCount = 40, maxCount = 70 }, -- great mana potion
		{ id = 7642, chance = 32000, minCount = 35, maxCount = 60 }, -- great spirit potion
		{ id = 237, chance = 32000, minCount = 50, maxCount = 100 }, -- strong mana potion
		{ id = 23375, chance = 26000, minCount = 8, maxCount = 15 }, -- supreme health potion
		{ id = 7643, chance = 29000, minCount = 20, maxCount = 35 }, -- ultimate health potion
		{ id = 23373, chance = 29000, minCount = 10, maxCount = 25 }, -- ultimate mana potion
		{ id = 23374, chance = 29000, minCount = 10, maxCount = 25 }, -- ultimate spirit potion
		{ id = 3041, chance = 8000, maxCount = 3 }, -- blue gem
		{ id = 23542, chance = 5000 }, -- collar of blue plasma
		{ id = 23543, chance = 5000 }, -- collar of green plasma
		{ id = 23544, chance = 5000 }, -- collar of red plasma
		{ id = 8027, chance = 5000 }, -- composite hornbow
		{ id = 32622, chance = 8000, maxCount = 3 }, -- giant amethyst
		{ id = 30059, chance = 8000, maxCount = 2 }, -- giant ruby
		{ id = 30061, chance = 8000, maxCount = 2 }, -- giant sapphire
		{ id = 7386, chance = 5000 }, -- mercenary sword
		{ id = 16117, chance = 5000 }, -- muck rod
		{ id = 23529, chance = 5000 }, -- ring of blue plasma
		{ id = 23531, chance = 5000 }, -- ring of green plasma
		{ id = 10389, chance = 5000 }, -- traditional sai
		{ id = 16115, chance = 5000 }, -- wand of everblazing
		{ id = 52710, chance = 3500 }, -- worn guide book
		{ id = 52660, chance = 1500 }, -- ancient crypt rune
	},
})

register("Yorik Youngbook", {
	outfit = { lookType = 268, lookHead = 57, lookBody = 77, lookLegs = 79, lookFeet = 114, lookAddons = 3 },
	bosstiary = { bossRaceId = 2712, bossRace = RARITY_ARCHFOE },
	health = 155000,
	experience = 0,
	speed = 180,
	corpse = 0,
	armor = 100,
	mitigation = 0,
	power = 900,
	element = COMBAT_PHYSICALDAMAGE,
	effect = CONST_ME_HITAREA,
	distance = 1,
})

register("Percy Peacetinker", {
	outfit = { lookType = 137, lookHead = 79, lookBody = 31, lookLegs = 101, lookFeet = 130, lookAddons = 3 },
	bosstiary = { bossRaceId = 2713, bossRace = RARITY_ARCHFOE },
	health = 155000,
	experience = 0,
	speed = 180,
	corpse = 0,
	armor = 100,
	mitigation = 0,
	power = 900,
	element = COMBAT_HOLYDAMAGE,
	effect = CONST_ME_HOLYDAMAGE,
	distance = 4,
})

register("Grendel Greenlunch", {
	outfit = { lookType = 144, lookHead = 22, lookBody = 62, lookLegs = 101, lookFeet = 58, lookAddons = 3 },
	bosstiary = { bossRaceId = 2714, bossRace = RARITY_ARCHFOE },
	health = 155000,
	experience = 0,
	speed = 180,
	corpse = 0,
	armor = 100,
	mitigation = 0,
	power = 900,
	element = COMBAT_EARTHDAMAGE,
	effect = CONST_ME_GREEN_RINGS,
	distance = 4,
})

register("Fiona Firstdream", {
	outfit = { lookType = 1681, lookHead = 92, lookBody = 91, lookLegs = 94, lookFeet = 79, lookAddons = 3 },
	bosstiary = { bossRaceId = 2715, bossRace = RARITY_ARCHFOE },
	health = 155000,
	experience = 0,
	speed = 180,
	corpse = 0,
	armor = 100,
	mitigation = 0,
	power = 900,
	element = COMBAT_ENERGYDAMAGE,
	effect = CONST_ME_ENERGYAREA,
	distance = 3,
})

register("Nigel Neverguess", {
	outfit = { lookType = 1837, lookHead = 38, lookBody = 4, lookLegs = 8, lookFeet = 11, lookAddons = 3 },
	bosstiary = { bossRaceId = 2716, bossRace = RARITY_ARCHFOE },
	health = 155000,
	experience = 0,
	speed = 180,
	corpse = 0,
	armor = 100,
	mitigation = 0,
	power = 900,
	element = COMBAT_PHYSICALDAMAGE,
	effect = CONST_ME_HITAREA,
	distance = 1,
})

register("Tamed Frazzlemaw", { outfit = { lookType = 594 }, health = 1000, speed = 80, power = 0, corpse = 20233 })
register("Bone Bear", { outfit = { lookType = 1888 }, health = 5000, speed = 190, power = 420, corpse = 52567, element = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEAREA, undead = true })

-- Encounter actors have no independent loot or bestiary progress.
local function actor(name, outfit, health, speed, power, element, effect)
	register(name, { outfit = outfit, health = health, speed = speed, power = power, element = element, effect = effect, distance = name == "Energised Raubritter" and 4 or nil })
end

actor("Raging Raubritter", { lookType = 1900, lookBody = 94 }, 35000, 185, 900, COMBAT_FIREDAMAGE, CONST_ME_FIREAREA)
actor("Poisoned Raubritter", { lookType = 1901, lookBody = 64 }, 35000, 185, 900, COMBAT_EARTHDAMAGE, CONST_ME_GREEN_RINGS)
actor("Frozen Raubritter", { lookType = 1902, lookBody = 88 }, 35000, 185, 900, COMBAT_ICEDAMAGE, CONST_ME_ICEAREA)
actor("Energised Raubritter", { lookType = 1900, lookBody = 79 }, 35000, 185, 900, COMBAT_ENERGYDAMAGE, CONST_ME_ENERGYAREA)
actor("Bright Crystal", { lookTypeEx = 8634 }, 3000, 0, 0)
actor("Ice Blockade", { lookTypeEx = 6712 }, 600, 0, 0)
actor("Ice Crawler", { lookType = 1890 }, 4000, 175, 420, COMBAT_ICEDAMAGE, CONST_ME_ICEAREA)
actor("Pulsating Lava", { lookTypeEx = 390 }, 6000, 0, 0)
actor("Eruption", { lookTypeEx = 391 }, 9000, 0, 0)
actor("Flame Totem", { lookTypeEx = 1487 }, 12000, 0, 0)
actor("Bone Barrier", { lookTypeEx = 6412 }, 10000, 0, 0)
actor("An Eye", { lookType = 108 }, 5000, 160, 400, COMBAT_DEATHDAMAGE, CONST_ME_MORTAREA)
actor("Enthralled Dragon", { lookType = 39 }, 15000, 165, 800, COMBAT_FIREDAMAGE, CONST_ME_FIREAREA)
for _, dragon in ipairs({ "Zharvorin", "Elyrax", "Scarith", "Myzareth" }) do
	actor(dragon .. "'s Soulcage", { lookTypeEx = 52631 }, 60000, 0, 0)
	actor(dragon .. "'s Spirit", { lookType = 1879 }, 60000, 175, 670, COMBAT_DEATHDAMAGE, CONST_ME_MORTAREA)
end
