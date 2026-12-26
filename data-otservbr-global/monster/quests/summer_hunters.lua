-- Race IDs and outfits come from the supplied client. Attack timings are provisional.
local hunters = {
	{
		name = "Bluebeak",
		raceId = 2673,
		outfit = { lookType = 1849 },
		health = 2430,
		experience = 2330,
		speed = 120,
		armor = 40,
		mitigation = 1.65,
		corpse = 51505,
		class = "Mammal",
		element = COMBAT_HOLYDAMAGE,
		damage = 270,
		area = "Book World.",
		damageTaken = { 100, 100, 105, 100, 105, 90, 100 },
		loot = {
			{ id = 3031, chance = 81000, maxCount = 100 }, -- gold coin
			{ id = 3035, chance = 62000, maxCount = 11 }, -- platinum coin
			{ id = 3029, chance = 8000, maxCount = 2 }, -- small sapphire
			{ id = 51420, chance = 6000 }, -- paper boat
			{ id = 51422, chance = 8000 }, -- star ink
			{ id = 16124, chance = 2000 }, -- blue crystal splinter
			{ id = 3592, chance = 2000, maxCount = 3 }, -- grapes
			{ id = 3067, chance = 1000 }, -- hailstorm rod
			{ id = 51443, chance = 500 }, -- etcher
			{ id = 815, chance = 1000 }, -- glacier amulet
			{ id = 16119, chance = 1000 }, -- blue crystal shard
			{ id = 3041, chance = 500 }, -- blue gem
			{ id = 819, chance = 1000 }, -- glacier shoes
		},
	},
	{
		name = "Dworc Shadowstalker",
		vanishes = true,
		drain = 625,
		raceId = 2667,
		outfit = { lookType = 1853 },
		health = 8900,
		experience = 7680,
		speed = 170,
		armor = 64,
		mitigation = 2.99,
		corpse = 51537,
		class = "Humanoid",
		element = COMBAT_DEATHDAMAGE,
		damage = 585,
		distance = 4,
		area = "Vengoth and the Norcferatu Dungeons.",
		damageTaken = { 95, 95, 105, 60, 105, 100, 105 },
		loot = {
			{ id = 3035, chance = 86000, maxCount = 23 }, -- platinum coin
			{ id = 51473, chance = 7000 }, -- blood amulet
			{ id = 3032, chance = 4000, maxCount = 3 }, -- small emerald
			{ id = 3029, chance = 5000, maxCount = 3 }, -- small sapphire
			{ id = 9685, chance = 4000 }, -- vampire teeth
			{ id = 3030, chance = 4000, maxCount = 3 }, -- small ruby
			{ id = 51478, chance = 5000 }, -- bone rattle
			{ id = 16121, chance = 3000 }, -- green crystal shard
			{ id = 51487, chance = 1000 }, -- norcferatu talisman
			{ id = 3299, chance = 2000 }, -- poison dagger
			{ id = 3081, chance = 1000 }, -- stone skin amulet
			{ id = 3346, chance = 500 }, -- ripper lance
			{ id = 3403, chance = 500 }, -- tribal mask
		},
	},
	{
		name = "Lion Hydra",
		raceId = 2678,
		outfit = { lookType = 1859 },
		health = 2760,
		experience = 2600,
		speed = 115,
		armor = 42,
		mitigation = 1.82,
		corpse = 51564,
		class = "Dragon",
		element = COMBAT_DEATHDAMAGE,
		damage = 270,
		area = "Book World.",
		damageTaken = { 100, 105, 100, 110, 100, 105, 100 },
		loot = {
			{ id = 3031, chance = 82000, maxCount = 100 }, -- gold coin
			{ id = 3035, chance = 64000, maxCount = 11 }, -- platinum coin
			{ id = 51426, chance = 8000 }, -- sealing wax
			{ id = 3017, chance = 2000 }, -- silver brooch
			{ id = 3028, chance = 3000, maxCount = 2 }, -- small diamond
			{ id = 3582, chance = 4000, maxCount = 2 }, -- ham
			{ id = 10282, chance = 2000 }, -- hydra head
			{ id = 22193, chance = 2000 }, -- onyx chip
			{ id = 7413, chance = 1000 }, -- titan axe
			{ id = 9302, chance = 1000 }, -- sacred tree amulet
			{ id = 9058, chance = 500 }, -- gold ingot
			{ id = 3436, chance = 500 }, -- medusa shield
		},
	},
	{
		name = "Orclops Bloodbreaker",
		raceId = 2668,
		outfit = { lookType = 1854 },
		health = 10300,
		experience = 8820,
		speed = 130,
		armor = 68,
		mitigation = 3.26,
		corpse = 51538,
		class = "Humanoid",
		element = COMBAT_DEATHDAMAGE,
		damage = 700,
		drain = 1200,
		area = "Vengoth and the Norcferatu Dungeons.",
		damageTaken = { 95, 100, 110, 70, 100, 100, 105 },
		loot = {
			{ id = 3035, chance = 81000, maxCount = 30 }, -- platinum coin
			{ id = 3316, chance = 9000 }, -- orcish axe
			{ id = 51477, chance = 8000 }, -- orcish toothbrush
			{ id = 51485, chance = 6000 }, -- bone fibula
			{ id = 16121, chance = 4000 }, -- green crystal shard
			{ id = 24380, chance = 5000 }, -- bone toothpick
			{ id = 51482, chance = 5000 }, -- bloodshot giant eye
			{ id = 3038, chance = 3000 }, -- green gem
			{ id = 7439, chance = 1000 }, -- berserk potion
			{ id = 51487, chance = 1000 }, -- norcferatu talisman
			{ id = 3081, chance = 500 }, -- stone skin amulet
			{ id = 9685, chance = 1000 }, -- vampire teeth
			{ id = 2966, chance = 500 }, -- war drum
		},
	},
	{
		name = "Gloom Maw",
		raceId = 2669,
		outfit = { lookType = 1867 },
		health = 8700,
		experience = 7550,
		speed = 190,
		armor = 68,
		mitigation = 2.81,
		corpse = 51584,
		class = "Mammal",
		element = COMBAT_DEATHDAMAGE,
		damage = 650,
		area = "Vengoth and the Norcferatu Dungeons.",
		damageTaken = { 100, 110, 100, 75, 110, 100, 100 },
		loot = {
			{ id = 3035, chance = 74000, maxCount = 26 }, -- platinum coin
			{ id = 51472, chance = 5000 }, -- chain leash
			{ id = 51474, chance = 8000 }, -- piece of frozen night
			{ id = 3027, chance = 5000 }, -- black pearl
			{ id = 22193, chance = 5000, maxCount = 2 }, -- onyx chip
			{ id = 3429, chance = 2000 }, -- black shield
			{ id = 5894, chance = 3000, maxCount = 2 }, -- bat wing
			{ id = 3039, chance = 2000 }, -- red gem
			{ id = 51487, chance = 1000 }, -- norcferatu talisman
			{ id = 3081, chance = 1000 }, -- stone skin amulet
			{ id = 51471, chance = 500 }, -- tiny bat coffin
			{ id = 9103, chance = 1000 }, -- batwing hat
		},
	},
	{
		name = "Norcferatu Nightweaver",
		raceId = 2666,
		outfit = { lookType = 1851 },
		health = 6100,
		experience = 6370,
		speed = 155,
		armor = 60,
		mitigation = 2.81,
		corpse = 51529,
		class = "Undead",
		element = COMBAT_DEATHDAMAGE,
		damage = 490,
		area = "Vengoth and the Norcferatu Dungeons.",
		damageTaken = { 100, 105, 100, 75, 90, 95, 110 },
		loot = {
			{ id = 3035, chance = 80000, maxCount = 14 }, -- platinum coin
			{ id = 237, chance = 6000, maxCount = 2 }, -- strong mana potion
			{ id = 51480, chance = 6000 }, -- blood hood
			{ id = 25737, chance = 5000, maxCount = 2 }, -- rainbow quartz
			{ id = 6299, chance = 1000 }, -- death ring
			{ id = 817, chance = 2000 }, -- magma amulet
			{ id = 16096, chance = 1000 }, -- wand of defiance
			{ id = 51275, chance = 1000 }, -- greater garlic necklace
			{ id = 51487, chance = 1000 }, -- norcferatu talisman
			{ id = 51479, chance = 4000 }, -- spiked bracers
		},
	},
	{
		name = "Norcferatu Heartless",
		raceId = 2664,
		outfit = { lookType = 1852 },
		health = 5700,
		experience = 5900,
		speed = 175,
		armor = 64,
		mitigation = 2.44,
		corpse = 51533,
		class = "Undead",
		element = COMBAT_DEATHDAMAGE,
		damage = 400,
		area = "Vengoth and the Norcferatu Dungeons.",
		damageTaken = { 90, 110, 100, 70, 95, 105, 100 },
		loot = {
			{ id = 3035, chance = 63000, maxCount = 15 }, -- platinum coin
			{ id = 51484, chance = 6000 }, -- heart amphora
			{ id = 16124, chance = 5000 }, -- blue crystal splinter
			{ id = 16122, chance = 5000 }, -- green crystal splinter
			{ id = 51476, chance = 5000 }, -- pot of orcish warpaint
			{ id = 16123, chance = 4000 }, -- brown crystal splinter
			{ id = 9685, chance = 2000 }, -- vampire teeth
			{ id = 3342, chance = 1000 }, -- war axe
			{ id = 51487, chance = 1000 }, -- norcferatu talisman
			{ id = 7427, chance = 1000 }, -- chaos mace
			{ id = 51275, chance = 1000 }, -- greater garlic necklace
			{ id = 3434, chance = 500 }, -- vampire shield
			{ id = 51486, chance = 2000 }, -- spiked gorget
		},
	},
	{
		name = "Varg",
		raceId = 2665,
		outfit = { lookType = 1855 },
		health = 5400,
		experience = 5630,
		speed = 175,
		armor = 63,
		mitigation = 2.67,
		corpse = 51539,
		class = "Mammal",
		element = COMBAT_DEATHDAMAGE,
		damage = 450,
		distance = 4,
		area = "Vengoth and the Norcferatu Dungeons.",
		damageTaken = { 95, 100, 105, 75, 90, 95, 105 },
		loot = {
			{ id = 3035, chance = 69000, maxCount = 22 }, -- platinum coin
			{ id = 51475, chance = 6000 }, -- ritual bone knife
			{ id = 7365, chance = 8000, maxCount = 3 }, -- onyx arrow
			{ id = 281, chance = 5000 }, -- giant shimmering pearl
			{ id = 5894, chance = 2000, maxCount = 2 }, -- bat wing
			{ id = 9685, chance = 2000 }, -- vampire teeth
			{ id = 22193, chance = 2000, maxCount = 3 }, -- onyx chip
			{ id = 51487, chance = 1000 }, -- norcferatu talisman
			{ id = 9103, chance = 500 }, -- batwing hat
		},
	},
	{
		name = "Cinder Wyrmling",
		raceId = 2670,
		outfit = { lookType = 1850, lookHead = 77, lookBody = 94, lookLegs = 94, lookFeet = 79, lookAddons = 1 },
		health = 2350,
		experience = 2350,
		speed = 125,
		armor = 38,
		mitigation = 1.48,
		corpse = 51509,
		class = "Dragon",
		element = COMBAT_FIREDAMAGE,
		damage = 270,
		area = "Book World.",
		damageTaken = { 95, 105, 80, 100, 100, 95, 110 },
		loot = {
			{ id = 3031, chance = 84000, maxCount = 100 }, -- gold coin
			{ id = 3035, chance = 65000, maxCount = 10 }, -- platinum coin
			{ id = 3030, chance = 6000, maxCount = 4 }, -- small ruby
			{ id = 16126, chance = 8000, maxCount = 3 }, -- red crystal fragment
			{ id = 51423, chance = 3000 }, -- book with a dragon
			{ id = 3075, chance = 500 }, -- wand of dragonbreath
			{ id = 3039, chance = 1000 }, -- red gem
			{ id = 826, chance = 500 }, -- magma coat
			{ id = 827, chance = 500 }, -- magma monocle
			{ id = 3416, chance = 500 }, -- dragon shield
		},
	},
	{
		name = "Shell Drake",
		raceId = 2675,
		outfit = { lookType = 1857, lookBody = 80, lookLegs = 86, lookFeet = 78, lookAddons = 3 },
		health = 2800,
		experience = 2900,
		speed = 90,
		armor = 43,
		mitigation = 1.65,
		corpse = 51556,
		class = "Dragon",
		element = COMBAT_FIREDAMAGE,
		damage = 270,
		distance = 4,
		area = "Book World.",
		damageTaken = { 95, 105, 80, 100, 100, 105, 105 },
		loot = {
			{ id = 3031, chance = 44000, maxCount = 100 }, -- gold coin
			{ id = 3035, chance = 73000, maxCount = 14 }, -- platinum coin
			{ id = 51419, chance = 8000 }, -- paper plane
			{ id = 237, chance = 5000 }, -- strong mana potion
			{ id = 678, chance = 3000, maxCount = 3 }, -- small enchanted amethyst
			{ id = 7452, chance = 1000 }, -- spiked squelcher
			{ id = 16120, chance = 2000 }, -- violet crystal shard
			{ id = 24383, chance = 3000 }, -- cave turnip
			{ id = 24962, chance = 2000 }, -- prismatic quartz
			{ id = 51442, chance = 500 }, -- blank imbuement scroll
			{ id = 14042, chance = 500 }, -- warrior's shield
		},
	},
	{
		name = "Bramble Wyrmling",
		raceId = 2671,
		outfit = { lookType = 1850, lookHead = 43, lookBody = 43, lookLegs = 52, lookFeet = 72, lookAddons = 3 },
		health = 2350,
		experience = 2350,
		speed = 125,
		armor = 38,
		mitigation = 1.48,
		corpse = 51501,
		class = "Dragon",
		element = COMBAT_EARTHDAMAGE,
		damage = 270,
		area = "Book World.",
		damageTaken = { 95, 80, 105, 110, 100, 95, 100 },
		loot = {
			{ id = 3031, chance = 85000, maxCount = 100 }, -- gold coin
			{ id = 3035, chance = 65000, maxCount = 10 }, -- platinum coin
			{ id = 3032, chance = 6000, maxCount = 4 }, -- small emerald
			{ id = 16127, chance = 8000, maxCount = 3 }, -- green crystal fragment
			{ id = 51423, chance = 4000 }, -- book with a dragon
			{ id = 830, chance = 500 }, -- terra hood
			{ id = 811, chance = 500 }, -- terra mantle
			{ id = 3038, chance = 500 }, -- green gem
			{ id = 3416, chance = 500 }, -- dragon shield
			{ id = 7430, chance = 500 }, -- dragonbone staff
		},
	},
	{
		name = "Hawk Hopper",
		raceId = 2674,
		outfit = { lookType = 1858 },
		health = 2180,
		experience = 2250,
		speed = 150,
		armor = 36,
		mitigation = 1.48,
		corpse = 51560,
		class = "Bird",
		element = COMBAT_EARTHDAMAGE,
		damage = 270,
		distance = 4,
		medium = true,
		area = "Book World.",
		damageTaken = { 105, 85, 110, 105, 90, 100, 100 },
		loot = {
			{ id = 3031, chance = 95000, maxCount = 100 }, -- gold coin
			{ id = 3035, chance = 71000, maxCount = 12 }, -- platinum coin
			{ id = 774, chance = 7000, maxCount = 10 }, -- earth arrow
			{ id = 9057, chance = 6000, maxCount = 3 }, -- small topaz
			{ id = 25737, chance = 5000, maxCount = 3 }, -- rainbow quartz
			{ id = 51428, chance = 8000 }, -- pressed flower
			{ id = 3578, chance = 3000, maxCount = 2 }, -- fish
			{ id = 3595, chance = 1000, maxCount = 5 }, -- carrot
			{ id = 22194, chance = 3000 }, -- opal
			{ id = 25759, chance = 2000, maxCount = 3 }, -- royal star
			{ id = 25698, chance = 1000 }, -- butterfly ring
			{ id = 51443, chance = 1000 }, -- etcher
			{ id = 7438, chance = 500 }, -- elvish bow
		},
	},
}

local categories = {
	Mammal = BESTY_RACE_MAMMAL,
	Humanoid = BESTY_RACE_HUMANOID,
	Dragon = BESTY_RACE_DRAGON,
	Bird = BESTY_RACE_BIRD,
	Undead = BESTY_RACE_UNDEAD,
}
local elements = { COMBAT_PHYSICALDAMAGE, COMBAT_EARTHDAMAGE, COMBAT_FIREDAMAGE, COMBAT_DEATHDAMAGE, COMBAT_ENERGYDAMAGE, COMBAT_HOLYDAMAGE, COMBAT_ICEDAMAGE }
local effects = {
	[COMBAT_DEATHDAMAGE] = CONST_ME_MORTAREA,
	[COMBAT_EARTHDAMAGE] = CONST_ME_GREEN_RINGS,
	[COMBAT_FIREDAMAGE] = CONST_ME_FIREAREA,
	[COMBAT_HOLYDAMAGE] = CONST_ME_HOLYDAMAGE,
}

for _, hunter in ipairs(hunters) do
	local resistances = {}
	for index, percent in ipairs(hunter.damageTaken) do
		if percent ~= 100 then
			table.insert(resistances, { type = elements[index], percent = 100 - percent })
		end
	end
	local rangedChance = hunter.distance and 35 or 15
	local damage = hunter.damage
	local attacks = {
		{ name = "melee", interval = 2000, chance = 100, minDamage = -math.floor(damage / 4), maxDamage = -damage },
	}
	if hunter.drain then
		table.insert(attacks, { name = "combat", interval = 2000, chance = 35, type = COMBAT_LIFEDRAIN, minDamage = -math.floor(hunter.drain / 2), maxDamage = -hunter.drain, range = 6, target = true, effect = CONST_ME_DRAWBLOOD })
	else
		table.insert(attacks, { name = "combat", interval = 2000, chance = rangedChance, type = hunter.element, minDamage = -math.floor(damage / 2), maxDamage = -damage, range = 6, target = true, effect = effects[hunter.element] })
		table.insert(attacks, { name = "combat", interval = 3000, chance = 15, type = hunter.element, minDamage = -math.floor(damage / 2), maxDamage = -damage, radius = 2, effect = effects[hunter.element] })
	end
	if hunter.vanishes then
		table.insert(attacks, { name = "invisible", interval = 4000, chance = 20, target = false, duration = 3000, effect = CONST_ME_MAGIC_BLUE })
	end
	Game.createMonsterType(hunter.name):register({
		description = (hunter.name == "Orclops Bloodbreaker" and "an " or "a ") .. hunter.name:lower(),
		outfit = hunter.outfit,
		experience = hunter.experience,
		raceId = hunter.raceId,
		Bestiary = {
			class = hunter.class,
			race = categories[hunter.class],
			toKill = hunter.medium and 1000 or 2500,
			FirstUnlock = hunter.medium and 50 or 100,
			SecondUnlock = hunter.medium and 500 or 1000,
			CharmsPoints = hunter.medium and 25 or 50,
			Stars = hunter.medium and 3 or 4,
			Occurrence = 0,
			Locations = hunter.area,
		},
		health = hunter.health,
		maxHealth = hunter.health,
		race = hunter.class == "Undead" and "undead" or "blood",
		corpse = hunter.corpse,
		speed = hunter.speed,
		changeTarget = { interval = 4000, chance = 10 },
		strategiesTarget = { nearest = 90, damage = 10 },
		flags = {
			attackable = true,
			hostile = true,
			pushable = false,
			canPushItems = true,
			canPushCreatures = true,
			canWalkOnEnergy = true,
			canWalkOnFire = true,
			canWalkOnPoison = true,
			targetDistance = hunter.distance or 1,
			isBlockable = false,
		},
		defenses = { defense = hunter.armor, armor = hunter.armor, mitigation = hunter.mitigation },
		elements = resistances,
		immunities = { { type = "paralyze", condition = true }, { type = "invisible", condition = true } },
		attacks = attacks,
		loot = hunter.loot,
	})
end
