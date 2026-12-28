return function(api)
	api.packet = {
		clientTaskboard = 0x5F,
		serverTaskboard = 0x5B,
		clientSoulpit = 0xBA,
		serverSoulpit = 0xBA,
		soulpitEligibility = 203, -- OTClient extended opcode
		resourceBalance = 0xEE,
		serverClientEvent = 0x75,
	}

	api.clientEvent = {
		bountyTaskFinished = 11,
		weeklyTaskSpecificCreatureFinished = 12,
	}

	api.window = {
		bounty = 0x00,
		weekly = 0x01,
		shop = 0x02,
	}

	api.action = {
		openBounty = 0x00,
		openWeekly = 0x01,
		chooseBountyDifficulty = 0x02,
		rerollBounty = 0x03,
		claimDailyReroll = 0x04,
		selectBounty = 0x05,
		claimBounty = 0x06,
		upgradeTalisman = 0x07,
		deliverWeeklyItem = 0x08,
		chooseWeeklyDifficulty = 0x09,
		openShop = 0x0A,
		buyShopOffer = 0x0B,
		unlockPreference = 0x0C,
		clearPreferred = 0x0D,
		clearUnwanted = 0x0E,
		assignPreferred = 0x0F,
		assignUnwanted = 0x10,
	}

	api.difficulty = {
		beginner = 0,
		adept = 1,
		expert = 2,
		master = 3,
	}

	api.taskState = {
		notSelected = 0,
		selected = 1,
		completed = 2,
	}

	api.taskKind = {
		normal = 0,
		silver = 1,
		gold = 2,
	}

	api.offerKind = {
		item = 0,
		mount = 1,
		outfit = 2,
		decoration = 3,
		wheelBonus = 4,
	}

	api.offerState = {
		available = 0,
		notAvailable = 1,
		notEnoughPoints = 2,
		requiresBaseOutfit = 3,
		bought = 4,
	}

	api.rerollState = {
		available = 0,
		claimed = 1,
		limitReached = 2,
	}

	api.resource = {
		bountyPoints = 0x56,
		taskHuntingPoints = 0x32,
		soulseals = 0x57,
	}

	api.creatureIcon = {
		weeklyTaskMonster = 8,
		bountyTaskMonster = 9,
	}

	function api.toFiniteNumber(value, fallback)
		value = tonumber(value)
		if value == nil or value ~= value or value == math.huge or value == -math.huge then
			return fallback
		end
		return value
	end

	local function clamp(value, minimum, maximum)
		value = tonumber(value)
		if value == nil or value ~= value then
			return minimum
		end
		if value < minimum then
			return minimum
		end
		if value > maximum then
			return maximum
		end
		return math.floor(value)
	end

	api.clampByte = function(value)
		return clamp(value, 0, 0xFF)
	end

	api.clampU16 = function(value)
		return clamp(value, 0, 0xFFFF)
	end

	api.clampU32 = function(value)
		return clamp(value, 0, 0xFFFFFFFF)
	end

	api.config = {
		enabled = true,
		runtimeDiagnostics = true,
		stateScope = "task-board",
		stateVersion = 1,
		preferenceSlots = 5,
		bounty = {
			slotCount = 3,
			maxDailyRerolls = 20,
			rerollCooldownSeconds = 12 * 60 * 60,
			goldTaskChance = 15,
			silverTaskChance = 20,
			preferredRaceChance = 35,
			unwantedRaceSkipChance = 25,
			preferenceClearCost = 10,
			preferenceUnlockBaseCost = 300,
			-- These multipliers apply to both base XP and Bounty Points.
			taskMultipliers = {
				[api.taskKind.normal] = 1,
				[api.taskKind.silver] = 2,
				[api.taskKind.gold] = 4,
			},
		},
		upgrades = {
			maxLevel = 355,
			baseCost = 5,
			costPerLevel = 12,
		},
		wheel = {
			maximumMultiplier = 50,
		},
		talisman = {
			itemId = 51978,
			damageActivationChance = 25,
			lifeLeechActivationChance = 20,
		},
		weekly = {
			baseAnyCreatureKills = 1000,
			killSlots = 5,
			expandedKillSlots = 8,
			itemSlots = 6,
			expandedItemSlots = 9,
		},
		rewards = {
			mode = "custom", -- "retail" or "custom" for new Bounties and weekly cycles
			retail = {
				bounty = {
					completionRerolls = 1,
					completionSeals = 0,
					levelBonusPerLevel = 0,
					-- Each tier's XP factor is a minimum per required kill.
					monsterExperiencePercent = 15,
					difficulties = {
						[api.difficulty.beginner] = { points = 3, experienceFactor = 15 },
						[api.difficulty.adept] = { points = 7, experienceFactor = 97.5 },
						[api.difficulty.expert] = { points = 16, experienceFactor = 510 },
						[api.difficulty.master] = { points = 27, experienceFactor = 1875 },
					},
				},
				weekly = {
					killCompletionPoints = {
						[api.difficulty.beginner] = 25,
						[api.difficulty.adept] = 50,
						[api.difficulty.expert] = 100,
						[api.difficulty.master] = 110,
					},
					itemCompletionPoints = 75,
					completionSeals = 1,
					experience = {
						lowLevelMax = 82,
						lowLevelPercent = 50,
						midLevelXpPerLevel = 1994.008,
						highLevelMin = 1000,
						highLevelPercent = 4,
						killCaps = {
							[api.difficulty.beginner] = 200000,
							[api.difficulty.adept] = 800000,
							[api.difficulty.expert] = 3000000,
							[api.difficulty.master] = 0,
						},
					},
				},
			},
			custom = {
				bounty = {
					completionRerolls = 2,
					completionSeals = 3,
					-- Fraction of the base reward added per player level above 1.
					levelBonusPerLevel = 0.001,
					monsterExperiencePercent = 0,
					difficulties = {
						[api.difficulty.beginner] = { points = 3 * 2, experienceFactor = 15 * 2 },
						[api.difficulty.adept] = { points = 7 * 3, experienceFactor = 97.5 * 3 },
						[api.difficulty.expert] = { points = 16 * 4, experienceFactor = 510 * 4 },
						[api.difficulty.master] = { points = 27 * 5, experienceFactor = 1875 * 2 },
					},
				},
				weekly = {
					killCompletionPoints = {
						[api.difficulty.beginner] = 50,
						[api.difficulty.adept] = 50,
						[api.difficulty.expert] = 50,
						[api.difficulty.master] = 50,
					},
					itemCompletionPoints = 150,
					completionSeals = 5,
					experience = {
						lowLevelMax = 82,
						lowLevelPercent = 50,
						midLevelXpPerLevel = 1994.008,
						highLevelMin = 1000,
						highLevelPercent = 8,
					},
				},
			},
		},
		weeklyItems = {
			-- Existing delivery items
			{ id = 3031, min = 50, max = 250 },
			{ id = 3582, min = 10, max = 40 },
			{ id = 3577, min = 10, max = 40 },
			{ id = 3592, min = 10, max = 40 },
			{ id = 3601, min = 10, max = 40 },
			{ id = 3578, min = 10, max = 40 },
			{ id = 3600, min = 10, max = 40 },
			{ id = 3586, min = 10, max = 40 },
			{ id = 3583, min = 10, max = 40 },
			-- Armors
			{ id = 17829, min = 10, max = 20 }, -- Buckle
			{ id = 8050, min = 10, max = 20 }, -- Crystalline Armor
			{ id = 8043, min = 10, max = 20 }, -- Focus Cape
			{ id = 22085, min = 10, max = 20 }, -- Fur Armor
			{ id = 824, min = 10, max = 20 }, -- Glacier Robe
			{ id = 21164, min = 10, max = 20 }, -- Glooth Cape
			{ id = 8045, min = 10, max = 20 }, -- Hibiscus Dress
			{ id = 825, min = 10, max = 20 }, -- Lightning Robe
			{ id = 826, min = 25, max = 50 }, -- Magma Coat
			{ id = 8061, min = 10, max = 20 }, -- Skullcracker Armor
			{ id = 10438, min = 10, max = 20 }, -- Spellweaver's Robe
			{ id = 811, min = 10, max = 20 }, -- Terra Mantle
			{ id = 10384, min = 10, max = 20 }, -- Zaoan Armor
			{ id = 10439, min = 10, max = 20 }, -- Zaoan Robe
			-- Boots
			{ id = 22086, min = 10, max = 20 }, -- Badger Boots
			{ id = 819, min = 25, max = 50 }, -- Glacier Shoes
			{ id = 820, min = 10, max = 20 }, -- Lightning Boots
			{ id = 818, min = 25, max = 50 }, -- Magma Boots
			{ id = 21169, min = 10, max = 20 }, -- Metal Spats
			{ id = 813, min = 100, max = 200 }, -- Terra Boots
			{ id = 10386, min = 10, max = 20 }, -- Zaoan Shoes
			-- Creature Products
			{ id = 36789, min = 10, max = 20 }, -- Afflicted Strider Head
			{ id = 36790, min = 25, max = 50 }, -- Afflicted Strider Worms
			{ id = 48508, min = 25, max = 50 }, -- Amber Souvenir
			{ id = 24384, min = 50, max = 100 }, -- Ancient Belt Buckle
			{ id = 9632, min = 100, max = 200 }, -- Ancient Stone
			{ id = 33933, min = 25, max = 50 }, -- Apron
			{ id = 11511, min = 10, max = 20 }, -- Banana Sash
			{ id = 43859, min = 5, max = 10 }, -- Basalt Core
			{ id = 43858, min = 10, max = 20 }, -- Basalt Crumbs
			{ id = 17856, min = 50, max = 100 }, -- Basalt Fetish
			{ id = 17857, min = 50, max = 100 }, -- Basalt Figurine
			{ id = 36820, min = 10, max = 20 }, -- Bashmu Fang
			{ id = 36823, min = 25, max = 50 }, -- Bashmu Feather
			{ id = 36821, min = 25, max = 50 }, -- Bashmu Tongue
			{ id = 36779, min = 50, max = 100 }, -- Blemished Spawn Abdomen
			{ id = 36778, min = 25, max = 50 }, -- Blemished Spawn Head
			{ id = 36780, min = 10, max = 20 }, -- Blemished Spawn Tail
			{ id = 43856, min = 10, max = 10 }, -- Bloated Maggot
			{ id = 51473, min = 25, max = 50 }, -- Blood Amulet
			{ id = 51480, min = 25, max = 50 }, -- Blood Hood
			{ id = 11449, min = 10, max = 20 }, -- Blood Preservation
			{ id = 18928, min = 25, max = 50 }, -- Blood Tincture in a Vial
			{ id = 43857, min = 10, max = 20 }, -- Blooded Worm
			{ id = 51482, min = 25, max = 50 }, -- Bloodshot Giant Eye
			{ id = 31559, min = 25, max = 50 }, -- Blue Goanna Scale
			{ id = 40584, min = 25, max = 50 }, -- Boar Man Hoof
			{ id = 9667, min = 50, max = 50 }, -- Boggy Dreads
			{ id = 17809, min = 50, max = 100 }, -- Bola
			{ id = 17831, min = 50, max = 100 }, -- Bone Fetish
			{ id = 51485, min = 25, max = 50 }, -- Bone Fibula
			{ id = 51478, min = 25, max = 50 }, -- Bone Rattle
			{ id = 10404, min = 50, max = 100 }, -- Bone Shoulderplate
			{ id = 24380, min = 50, max = 100 }, -- Bone Toothpick
			{ id = 17830, min = 25, max = 50 }, -- Bonecarving Knife
			{ id = 10277, min = 25, max = 50 }, -- Bony Tail
			{ id = 10320, min = 50, max = 100 }, -- Book of Necromantic Rituals
			{ id = 28569, min = 250, max = 500 }, -- Book Page
			{ id = 51423, min = 25, max = 50 }, -- Book with a Dragon
			{ id = 51425, min = 10, max = 20 }, -- Book with an Hourglass
			{ id = 20204, min = 50, max = 100 }, -- Bowl of Terror Sweat
			{ id = 48252, min = 10, max = 20 }, -- Brigadeiro
			{ id = 50056, min = 100, max = 200 }, -- Brinebrute Claw
			{ id = 11660, min = 50, max = 100 }, -- Broken Draken Mail
			{ id = 9656, min = 10, max = 20 }, -- Broken Gladiator Shield
			{ id = 10418, min = 50, max = 100 }, -- Broken Halberd
			{ id = 44438, min = 50, max = 100 }, -- Broken Mitmah Necklace
			{ id = 11661, min = 100, max = 200 }, -- Broken Slicer
			{ id = 17851, min = 25, max = 50 }, -- Broken Throwing Axe
			{ id = 50058, min = 10, max = 20 }, -- Broodrider Saddle
			{ id = 44738, min = 100, max = 200 }, -- Bulltaur Armor Scrap
			{ id = 44737, min = 25, max = 50 }, -- Bulltaur Hoof
			{ id = 44736, min = 50, max = 100 }, -- Bulltaur Horn
			{ id = 9688, min = 100, max = 200 }, -- Bundle of Cursed Straw
			{ id = 34138, min = 25, max = 50 }, -- Capricious Heart
			{ id = 34145, min = 25, max = 50 }, -- Capricious Robe
			{ id = 36806, min = 250, max = 500 }, -- Carnisylvan Bark
			{ id = 36805, min = 250, max = 500 }, -- Carnisylvan Finger
			{ id = 40586, min = 25, max = 50 }, -- Carnivostrich Feather
			{ id = 5479, min = 10, max = 20 }, -- Cat's Paw
			{ id = 36787, min = 10, max = 20 }, -- Cave Chimera Head
			{ id = 36788, min = 25, max = 50 }, -- Cave Chimera Leg
			{ id = 27599, min = 100, max = 200 }, -- Cave Devourer Eyes
			{ id = 27601, min = 100, max = 200 }, -- Cave Devourer Legs
			{ id = 27600, min = 100, max = 200 }, -- Cave Devourer Maw
			{ id = 10301, min = 25, max = 50 }, -- Centipede Leg
			{ id = 51472, min = 25, max = 50 }, -- Chain Leash
			{ id = 27603, min = 50, max = 100 }, -- Chasm Spawn Abdomen
			{ id = 27602, min = 250, max = 500 }, -- Chasm Spawn Head
			{ id = 27604, min = 250, max = 500 }, -- Chasm Spawn Tail
			{ id = 17817, min = 50, max = 100 }, -- Cheese Cutter
			{ id = 17818, min = 50, max = 100 }, -- Cheesy Figurine
			{ id = 52720, min = 10, max = 20 }, -- Cluster of Crystallized Death
			{ id = 31678, min = 50, max = 100 }, -- Cobra Crest
			{ id = 11514, min = 10, max = 20 }, -- Colourful Feather
			{ id = 25696, min = 50, max = 100 }, -- Colourful Snail Shell
			{ id = 14083, min = 50, max = 100 }, -- Compound Eye
			{ id = 51424, min = 10, max = 20 }, -- Cookbook
			{ id = 39406, min = 25, max = 50 }, -- Coral Branch
			{ id = 21204, min = 50, max = 100 }, -- Cowbell
			{ id = 40582, min = 50, max = 100 }, -- Crab Man Claws
			{ id = 24385, min = 50, max = 100 }, -- Cracked Alabaster Vase
			{ id = 33982, min = 10, max = 20 }, -- Crawler's Essence
			{ id = 33935, min = 10, max = 20 }, -- Crown (Plant)
			{ id = 39394, min = 25, max = 50 }, -- Cry-Stal
			{ id = 23521, min = 25, max = 50 }, -- Crystal Bone
			{ id = 44439, min = 100, max = 200 }, -- Crystal of the Mitmah
			{ id = 16138, min = 100, max = 200 }, -- Crystalline Spikes
			{ id = 52719, min = 50, max = 100 }, -- Crystallized Death
			{ id = 52663, min = 50, max = 100 }, -- Cuirass Plate
			{ id = 23511, min = 50, max = 100 }, -- Curious Matter
			{ id = 10410, min = 25, max = 50 }, -- Cursed Shoulder Spikes
			{ id = 28822, min = 10, max = 20 }, -- Damaged Armor Plates
			{ id = 17463, min = 50, max = 100 }, -- Damselfly Eye
			{ id = 25695, min = 50, max = 100 }, -- Dandelion Seeds
			{ id = 23515, min = 50, max = 100 }, -- Dangerous Proto Matter
			{ id = 43850, min = 25, max = 50 }, -- Dark Obsidian Splinter
			{ id = 10303, min = 25, max = 50 }, -- Dark Rosary
			{ id = 43852, min = 25, max = 50 }, -- Darklight Basalt Chunk
			{ id = 43853, min = 25, max = 50 }, -- Darklight Core (Object)
			{ id = 43851, min = 10, max = 20 }, -- Darklight Matter (Object)
			{ id = 20202, min = 50, max = 100 }, -- Dead Weight
			{ id = 52718, min = 50, max = 100 }, -- Deadly Fangs
			{ id = 43846, min = 10, max = 20 }, -- Decayed Finger Bone
			{ id = 14011, min = 50, max = 100 }, -- Deepling Breaktime Snack
			{ id = 14044, min = 25, max = 50 }, -- Deepling Claw
			{ id = 14010, min = 25, max = 50 }, -- Deepling Guard Belt Buckle
			{ id = 14041, min = 100, max = 200 }, -- Deepling Ridge
			{ id = 14017, min = 25, max = 50 }, -- Deepling Scales
			{ id = 14013, min = 100, max = 200 }, -- Deeptags
			{ id = 27594, min = 50, max = 100 }, -- Deepworm Jaws
			{ id = 27593, min = 100, max = 200 }, -- Deepworm Spike Roots
			{ id = 27592, min = 25, max = 50 }, -- Deepworm Spikes
			{ id = 48510, min = 10, max = 20 }, -- Demon Root
			{ id = 49894, min = 10, max = 20 }, -- Demonic Matter
			{ id = 27597, min = 50, max = 100 }, -- Diremaw Brainpan
			{ id = 27598, min = 50, max = 100 }, -- Diremaw Legs
			{ id = 11456, min = 25, max = 50 }, -- Dirty Turban
			{ id = 34142, min = 25, max = 50 }, -- Distorted Heart
			{ id = 34149, min = 25, max = 50 }, -- Distorted Robe
			{ id = 19110, min = 50, max = 100 }, -- Dowser
			{ id = 44746, min = 50, max = 100 }, -- Dragolisk Eye
			{ id = 44747, min = 50, max = 100 }, -- Dragolisk Poison Gland
			{ id = 10444, min = 25, max = 50 }, -- Dragon Priest's Wandtip
			{ id = 24938, min = 50, max = 100 }, -- Dragon Tongue
			{ id = 11457, min = 50, max = 100 }, -- Dragon's Tail
			{ id = 11659, min = 50, max = 100 }, -- Draken Wristbands
			{ id = 30005, min = 50, max = 100 }, -- Dream Essence Egg
			{ id = 14225, min = 50, max = 100 }, -- Dung Ball
			{ id = 17819, min = 50, max = 100 }, -- Earflap
			{ id = 10276, min = 50, max = 100 }, -- Elder Bonelord Tentacle
			{ id = 11465, min = 304, max = 471 }, -- Elven Astral Observer
			{ id = 39379, min = 50, max = 100 }, -- Emerald Tortoise Shell
			{ id = 31331, min = 10, max = 20 }, -- Empty Honey Glass
			{ id = 44739, min = 25, max = 50 }, -- Encrypted Notes
			{ id = 23523, min = 50, max = 100 }, -- Energy Ball
			{ id = 32698, min = 25, max = 50 }, -- Ensouled Essence
			{ id = 10306, min = 268, max = 402 }, -- Essence of a Bad Dream
			{ id = 21201, min = 25, max = 50 }, -- Execowtioner Mask
			{ id = 12730, min = 100, max = 200 }, -- Eye of a Deepling
			{ id = 16132, min = 25, max = 50 }, -- Eye of a Weeper
			{ id = 11671, min = 50, max = 100 }, -- Eye of Corruption
			{ id = 36776, min = 25, max = 50 }, -- Eyeless Devourer Legs
			{ id = 36775, min = 50, max = 100 }, -- Eyeless Devourer Maw
			{ id = 36777, min = 10, max = 20 }, -- Eyeless Devourer Tongue
			{ id = 31443, min = 25, max = 50 }, -- Fafnar Symbol
			{ id = 28823, min = 10, max = 20 }, -- Falcon Crest
			{ id = 25742, min = 25, max = 50 }, -- Fig Leaf
			{ id = 19111, min = 50, max = 100 }, -- Fir Cone
			{ id = 6558, min = 250, max = 500 }, -- Flask of Demonic Blood
			{ id = 39407, min = 50, max = 100 }, -- Flotsam
			{ id = 27462, min = 100, max = 200 }, -- Fox Paw
			{ id = 20198, min = 100, max = 100 }, -- Frazzle Tongue
			{ id = 23519, min = 50, max = 100 }, -- Frozen Lightning
			{ id = 9649, min = 50, max = 100 }, -- Gauze Bandage
			{ id = 10449, min = 25, max = 50 }, -- Ghastly Dragon Head
			{ id = 21199, min = 25, max = 50 }, -- Giant Pacifier
			{ id = 52707, min = 50, max = 100 }, -- Giant Tusk
			{ id = 11443, min = 25, max = 50 }, -- Girlish Hair Decoration
			{ id = 36971, min = 10, max = 20 }, -- Girtablilu Warrior Carapace
			{ id = 9054, min = 50, max = 100 }, -- Glob of Acid Slime
			{ id = 21182, min = 50, max = 100 }, -- Glob of Glooth
			{ id = 9055, min = 50, max = 100 }, -- Glob of Tar
			{ id = 21103, min = 100, max = 200 }, -- Glooth Injection Tube
			{ id = 28570, min = 250, max = 500 }, -- Glowing Rune
			{ id = 31561, min = 10, max = 20 }, -- Goanna Claw
			{ id = 31560, min = 100, max = 200 }, -- Goanna Meat
			{ id = 53002, min = 25, max = 50 }, -- Gold Tooth
			{ id = 21974, min = 50, max = 100 }, -- Golden Lotus Brooch
			{ id = 43734, min = 10, max = 20 }, -- Golden Sun Coin
			{ id = 39377, min = 50, max = 100 }, -- Gore Horn (Item)
			{ id = 39392, min = 25, max = 50 }, -- Gorerilla Mane
			{ id = 39393, min = 25, max = 50 }, -- Gorerilla Tail
			{ id = 50059, min = 10, max = 20 }, -- Gorger Antlers
			{ id = 35588, min = 50, max = 100 }, -- Grappling Hook
			{ id = 25697, min = 25, max = 50 }, -- Green Bandage
			{ id = 27369, min = 250, max = 500 }, -- Half-Digested Stones
			{ id = 9659, min = 25, max = 50 }, -- Half-Eaten Brain
			{ id = 33936, min = 25, max = 50 }, -- Hand
			{ id = 40585, min = 25, max = 50 }, -- Harpy Feathers
			{ id = 33937, min = 25, max = 50 }, -- Head (Brachiodemon)
			{ id = 33932, min = 25, max = 50 }, -- Head (Many Faces)
			{ id = 39387, min = 25, max = 50 }, -- Headpecker Beak
			{ id = 39388, min = 50, max = 100 }, -- Headpecker Feather
			{ id = 51484, min = 27, max = 45 }, -- Heart Amphora
			{ id = 9637, min = 100, max = 200 }, -- Hellhound Slobber
			{ id = 20206, min = 50, max = 100 }, -- Hemp Rope
			{ id = 16140, min = 25, max = 50 }, -- Hideous Chunk
			{ id = 10415, min = 25, max = 50 }, -- High Guard Flag
			{ id = 10416, min = 50, max = 100 }, -- High Guard Shoulderplates
			{ id = 17850, min = 100, max = 200 }, -- Holy Ash
			{ id = 18926, min = 25, max = 50 }, -- Horoscope
			{ id = 36807, min = 10, max = 20 }, -- Human Teeth
			{ id = 16139, min = 25, max = 50 }, -- Humongous Chunk
			{ id = 10282, min = 25, max = 50 }, -- Hydra Head
			{ id = 39410, min = 100, max = 200 }, -- Hydrophytes
			{ id = 30058, min = 250, max = 500 }, -- Ice Flower (Item)
			{ id = 44742, min = 25, max = 50 }, -- Idol of the Forge
			{ id = 34139, min = 25, max = 50 }, -- Infernal Heart
			{ id = 34146, min = 25, max = 50 }, -- Infernal Robe
			{ id = 53004, min = 25, max = 50 }, -- Infernoid Ember
			{ id = 28568, min = 250, max = 500 }, -- Inkwell (Black)
			{ id = 23516, min = 50, max = 100 }, -- Instable Proto Matter
			{ id = 33945, min = 50, max = 100 }, -- Ivory Carving
			{ id = 34014, min = 10, max = 20 }, -- Jaws
			{ id = 14009, min = 25, max = 50 }, -- Key to the Drowned Library
			{ id = 11471, min = 100, max = 200 }, -- Kongra's Shoulderpad
			{ id = 31441, min = 100, max = 200 }, -- Lamassu Hoof
			{ id = 31442, min = 50, max = 100 }, -- Lamassu Horn
			{ id = 10455, min = 50, max = 100 }, -- Lancer Beetle Shell
			{ id = 18925, min = 25, max = 50 }, -- Lancet
			{ id = 36785, min = 25, max = 50 }, -- Lavafungus Head
			{ id = 36786, min = 100, max = 200 }, -- Lavafungus Ring
			{ id = 36771, min = 10, max = 20 }, -- Lavaworm Jaws
			{ id = 36769, min = 50, max = 100 }, -- Lavaworm Spike Roots
			{ id = 36770, min = 25, max = 50 }, -- Lavaworm Spikes
			{ id = 48255, min = 10, max = 20 }, -- Lime Tart
			{ id = 40583, min = 25, max = 50 }, -- Liodile Fang
			{ id = 34162, min = 50, max = 100 }, -- Lion Cloak Patch
			{ id = 34160, min = 25, max = 50 }, -- Lion Crest
			{ id = 53003, min = 25, max = 50 }, -- Lizard Tail
			{ id = 17826, min = 25, max = 50 }, -- Lost Basher's Spike
			{ id = 17853, min = 25, max = 50 }, -- Lost Bracers
			{ id = 11454, min = 10, max = 20 }, -- Luminous Orb
			{ id = 10305, min = 250, max = 500 }, -- Lump of Earth
			{ id = 17854, min = 50, max = 100 }, -- Mad Froth
			{ id = 16130, min = 100, max = 200 }, -- Magma Clump
			{ id = 39401, min = 25, max = 50 }, -- Makara Fin
			{ id = 39402, min = 25, max = 50 }, -- Makara Tongue
			{ id = 10321, min = 50, max = 100 }, -- Mammoth Tusk
			{ id = 31440, min = 25, max = 50 }, -- Manticore Ear
			{ id = 31439, min = 50, max = 100 }, -- Manticore Tail
			{ id = 39386, min = 25, max = 50 }, -- Mantosaurus Jaw
			{ id = 44745, min = 10, max = 20 }, -- Mega Dragon Heart
			{ id = 39395, min = 50, max = 100 }, -- Mercurial Wing
			{ id = 21193, min = 50, max = 100 }, -- Metal Jaw
			{ id = 44744, min = 25, max = 50 }, -- Molten Dragon Essence
			{ id = 34141, min = 10, max = 20 }, -- Mould Heart
			{ id = 34148, min = 25, max = 50 }, -- Mould Robe
			{ id = 35596, min = 50, max = 100 }, -- Mouldy Powder
			{ id = 49908, min = 10, max = 20 }, -- Mummified Demon Finger
			{ id = 9662, min = 25, max = 50 }, -- Mutated Bat Ear
			{ id = 10308, min = 50, max = 100 }, -- Mutated Flesh
			{ id = 9668, min = 25, max = 50 }, -- Mutated Rat Tail
			{ id = 39413, min = 250, max = 500 }, -- Naga Archer Scales
			{ id = 39411, min = 25, max = 50 }, -- Naga Armring
			{ id = 39412, min = 50, max = 100 }, -- Naga Earring
			{ id = 39414, min = 250, max = 500 }, -- Naga Warrior Scales
			{ id = 52705, min = 25, max = 50 }, -- Necromantic Core
			{ id = 21196, min = 100, max = 200 }, -- Necromantic Rust
			{ id = 52633, min = 25, max = 50 }, -- Night Harpy Feathers
			{ id = 39381, min = 250, max = 500 }, -- Nighthunter Wing
			{ id = 44743, min = 50, max = 100 }, -- Nimmersatt's Seal
			{ id = 23510, min = 50, max = 100 }, -- Odd Organ
			{ id = 22188, min = 100, max = 200 }, -- Ogre Ear Stud
			{ id = 36972, min = 25, max = 50 }, -- Old Girtablilu Carapace
			{ id = 11477, min = 50, max = 100 }, -- Orcish Gear
			{ id = 51477, min = 25, max = 50 }, -- Orcish Toothbrush
			{ id = 22729, min = 50, max = 100 }, -- Pair of Hellflayer Horns
			{ id = 51420, min = 25, max = 50 }, -- Paper Boat
			--{ id = 51419, min = 50, max = 100 }, -- Paper Plane
			{ id = 5889, min = 10, max = 20 }, -- Piece of Draconian Steel
			{ id = 51474, min = 29, max = 42 }, -- Piece of Frozen Night
			{ id = 5888, min = 10, max = 20 }, -- Piece of Hell Steel
			{ id = 11482, min = 10, max = 20 }, -- Piece of Warrior Armor
			{ id = 35573, min = 50, max = 100 }, -- Pirat's Tail
			{ id = 35572, min = 250, max = 500 }, -- Pirate Coin
			{ id = 23506, min = 50, max = 100 }, -- Plasma Pearls
			{ id = 23520, min = 50, max = 100 }, -- Plasmatic Lightning
			{ id = 21195, min = 100, max = 200 }, -- Poisoned Fang
			{ id = 20207, min = 50, max = 100 }, -- Pool of Chitinous Glue
			{ id = 51476, min = 25, max = 50 }, -- Pot of Orcish Warpaint
			{ id = 39383, min = 50, max = 100 }, -- Prehemoth Claw
			{ id = 39382, min = 25, max = 50 }, -- Prehemoth Horns
			{ id = 51428, min = 10, max = 20 }, -- Pressed Flower
			{ id = 16133, min = 50, max = 100 }, -- Pulverized Ore
			{ id = 11491, min = 25, max = 50 }, -- Quara Bone
			{ id = 11488, min = 100, max = 200 }, -- Quara Eye
			{ id = 11490, min = 100, max = 200 }, -- Quara Pincers
			{ id = 11487, min = 100, max = 200 }, -- Quara Tentacle
			{ id = 22186, min = 100, max = 200 }, -- Raw Meat
			{ id = 31558, min = 50, max = 100 }, -- Red Goanna Scale
			{ id = 17855, min = 50, max = 100 }, -- Red Hair Dye
			{ id = 48511, min = 10, max = 20 }, -- Resin Parasite
			{ id = 48509, min = 10, max = 20 }, -- Resinous Fish Fin
			{ id = 40587, min = 25, max = 50 }, -- Rhindeer Antlers
			{ id = 39389, min = 25, max = 50 }, -- Ripptor Claw
			{ id = 39391, min = 25, max = 50 }, -- Ripptor Scales
			{ id = 51475, min = 25, max = 50 }, -- Ritual Bone Knife
			{ id = 40528, min = 25, max = 50 }, -- Ritual Tooth
			{ id = 33929, min = 25, max = 50 }, -- Rod (Creature Product)
			{ id = 33938, min = 25, max = 50 }, -- Roots
			{ id = 40527, min = 10, max = 20 }, -- Rotten Feather
			{ id = 10291, min = 100, max = 200 }, -- Rotten Piece of Cloth
			{ id = 43849, min = 25, max = 50 }, -- Rotten Roots
			{ id = 43847, min = 5, max = 10 }, -- Rotten Vermin Ichor
			{ id = 39378, min = 50, max = 100 }, -- Sabretooth Fur
			{ id = 10456, min = 10, max = 20 }, -- Sandcrawler Shell
			{ id = 11673, min = 25, max = 50 }, -- Scale of Corruption
			{ id = 9631, min = 50, max = 100 }, -- Scarab Pincers
			{ id = 36822, min = 10, max = 20 }, -- Scorpion Charm
			{ id = 11510, min = 25, max = 50 }, -- Scroll of Heroic Deeds
			{ id = 10312, min = 25, max = 50 }, -- Scythe Leg
			{ id = 51426, min = 25, max = 50 }, -- Sealing Wax
			{ id = 10407, min = 50, max = 100 }, -- Shaggy Tail
			{ id = 22184, min = 25, max = 50 }, -- Shamanic Talisman
			{ id = 35574, min = 50, max = 100 }, -- Shark Fins
			{ id = 25693, min = 100, max = 200 }, -- Shimmering Beetles
			{ id = 10310, min = 50, max = 100 }, -- Shiny Stone
			{ id = 20201, min = 50, max = 100 }, -- Silencer Resonating Chamber
			{ id = 28566, min = 250, max = 500 }, -- Silken Bookmark
			{ id = 43732, min = 10, max = 20 }, -- Silver Moon Coin
			{ id = 52662, min = 10, max = 20 }, -- Silver Poniard
			{ id = 50057, min = 10, max = 20 }, -- Sineater Wing
			{ id = 25701, min = 50, max = 100 }, -- Single Human Eye
			{ id = 22191, min = 50, max = 100 }, -- Skull Fetish
			{ id = 21197, min = 100, max = 200 }, -- Slimy Leaf Tentacle
			{ id = 11512, min = 25, max = 50 }, -- Small Flask of Eyedrops
			{ id = 11450, min = 10, max = 20 }, -- Small Notebook
			{ id = 35571, min = 10, max = 20 }, -- Small Treasure Chest
			{ id = 39408, min = 10, max = 20 }, -- Small Tropical Fish
			{ id = 23518, min = 50, max = 100 }, -- Spark Sphere
			{ id = 23502, min = 50, max = 100 }, -- Sparkion Claw
			{ id = 23504, min = 50, max = 100 }, -- Sparkion Legs
			{ id = 23505, min = 50, max = 100 }, -- Sparkion Stings
			{ id = 23503, min = 50, max = 100 }, -- Sparkion Tail
			{ id = 14008, min = 50, max = 100 }, -- Spellsinger's Seal
			{ id = 31438, min = 25, max = 50 }, -- Sphinx Tiara
			{ id = 51479, min = 25, max = 50 }, -- Spiked Bracers
			{ id = 51486, min = 25, max = 50 }, -- Spiked Gorget
			{ id = 10408, min = 25, max = 50 }, -- Spiked Iron Ball
			{ id = 14078, min = 50, max = 100 }, -- Spitter Nose
			{ id = 44741, min = 25, max = 50 }, -- Staff Piece
			{ id = 52664, min = 25, max = 50 }, -- Stag Parchment
			{ id = 39384, min = 100, max = 200 }, -- Stalking Seeds
			{ id = 12313, min = 25, max = 50 }, -- Stampor Talons
			{ id = 51422, min = 25, max = 50 }, -- Star Ink
			{ id = 10278, min = 50, max = 100 }, -- Stone Wing
			{ id = 27606, min = 100, max = 200 }, -- Stonerefiner's Skull
			{ id = 44740, min = 50, max = 100 }, -- Strange Substance
			{ id = 36772, min = 50, max = 100 }, -- Streaked Devourer Eyes
			{ id = 36774, min = 25, max = 50 }, -- Streaked Devourer Legs
			{ id = 36773, min = 100, max = 200 }, -- Streaked Devourer Maw
			{ id = 10293, min = 100, max = 200 }, -- Striped Fur
			{ id = 39375, min = 100, max = 200 }, -- Sulphider Shell
			{ id = 39376, min = 250, max = 500 }, -- Sulphur Powder
			{ id = 10315, min = 50, max = 100 }, -- Sulphurous Stone
			{ id = 14076, min = 50, max = 100 }, -- Swarmer Antenna
			{ id = 11672, min = 25, max = 50 }, -- Tail of Corruption
			{ id = 33934, min = 10, max = 20 }, -- Telescope Eye
			{ id = 10454, min = 50, max = 100 }, -- Terramite Legs
			{ id = 9643, min = 100, max = 200 }, -- Thorn
			{ id = 52706, min = 25, max = 50 }, -- Toe Nails
			{ id = 18924, min = 10, max = 20 }, -- Tooth File
			{ id = 51427, min = 50, max = 100 }, -- Torn Page
			{ id = 20203, min = 100, max = 200 }, -- Trapped Bad Dream Monster
			{ id = 36783, min = 10, max = 20 }, -- Tremendous Tyrant Head
			{ id = 36784, min = 25, max = 50 }, -- Tremendous Tyrant Shell
			{ id = 27595, min = 100, max = 200 }, -- Tunnel Tyrant Head
			{ id = 27596, min = 100, max = 200 }, -- Tunnel Tyrant Shell
			{ id = 39409, min = 25, max = 50 }, -- Two-Headed Turtle Heads
			{ id = 39380, min = 100, max = 200 }, -- Undertaker Fangs
			{ id = 10316, min = 266, max = 408 }, -- Unholy Bone
			{ id = 18927, min = 25, max = 50 }, -- Vampire's Cape Chain
			{ id = 36781, min = 25, max = 50 }, -- Varnished Diremaw Brainpan
			{ id = 36782, min = 25, max = 50 }, -- Varnished Diremaw Legs
			{ id = 16135, min = 250, max = 500 }, -- Vein of Ore
			{ id = 18995, min = 50, max = 100 }, -- Venison
			{ id = 34143, min = 10, max = 20 }, -- Vibrant Heart
			{ id = 34144, min = 10, max = 20 }, -- Vibrant Robe
			{ id = 23514, min = 50, max = 100 }, -- Volatile Proto Matter
			{ id = 44748, min = 50, max = 100 }, -- Wardragon Claw
			{ id = 44749, min = 50, max = 100 }, -- Wardragon Tooth
			{ id = 14080, min = 25, max = 50 }, -- Waspoid Claw
			{ id = 10397, min = 50, max = 100 }, -- Weaver's Wandtip
			{ id = 22051, min = 100, max = 200 }, -- Werebadger Claws
			{ id = 22055, min = 100, max = 200 }, -- Werebadger Skull
			{ id = 22057, min = 100, max = 200 }, -- Werebear Fur
			{ id = 22056, min = 100, max = 200 }, -- Werebear Skull
			{ id = 22054, min = 100, max = 200 }, -- Wereboar Tusks
			{ id = 43729, min = 100, max = 200 }, -- Werecrocodile Tongue
			{ id = 27463, min = 100, max = 200 }, -- Werefox Tail
			{ id = 33943, min = 50, max = 100 }, -- Werehyaena Nose
			{ id = 33944, min = 10, max = 20 }, -- Werehyaena Talisman
			{ id = 43731, min = 50, max = 100 }, -- Werepanther Claw
			{ id = 43730, min = 100, max = 200 }, -- Weretiger Tooth
			{ id = 10317, min = 50, max = 100 }, -- Werewolf Fur
			{ id = 10411, min = 50, max = 100 }, -- Widow's Mandibles
			{ id = 25691, min = 50, max = 100 }, -- Wild Flowers
			{ id = 17847, min = 50, max = 100 }, -- Wimp Tooth Chain
			{ id = 10313, min = 10, max = 20 }, -- Winged Tail
			{ id = 9652, min = 50, max = 100 }, -- Witch Broom
			{ id = 43848, min = 10, max = 20 }, -- Worm Sponge
			{ id = 44440, min = 50, max = 100 }, -- Yapunac Dagger
			{ id = 10413, min = 25, max = 50 }, -- Zaogun Flag
			{ id = 10414, min = 50, max = 100 }, -- Zaogun Shoulderplates
			-- Helmets
			{ id = 829, min = 50, max = 100 }, -- Glacier Mask
			{ id = 828, min = 25, max = 50 }, -- Lightning Headband
			{ id = 827, min = 10, max = 20 }, -- Magma Monocle
			{ id = 21165, min = 10, max = 20 }, -- Rubber Cap
			{ id = 3373, min = 10, max = 20 }, -- Strange Helmet
			{ id = 830, min = 100, max = 200 }, -- Terra Hood
			{ id = 3575, min = 10, max = 20 }, -- Wood Cape
			-- Legs
			{ id = 21168, min = 10, max = 20 }, -- Alloy Legs
			{ id = 3364, min = 5, max = 10 }, -- Golden Legs
			{ id = 3371, min = 25, max = 50 }, -- Knight Legs
			{ id = 3557, min = 100, max = 200 }, -- Plate Legs
			{ id = 22087, min = 10, max = 20 }, -- Wereboar Loincloth
			-- Others
			{ id = 37110, min = 5, max = 10 }, -- Exalted Core
			{ id = 37109, min = 50, max = 100 }, -- Sliver
			-- Shields
			{ id = 3413, min = 25, max = 50 }, -- Battle Shield
			{ id = 3429, min = 10, max = 20 }, -- Black Shield
			{ id = 3421, min = 25, max = 50 }, -- Dark Shield
			{ id = 3415, min = 50, max = 100 }, -- Guardian Shield
			{ id = 21175, min = 100, max = 200 }, -- Mino Shield
			{ id = 8074, min = 10, max = 20 }, -- Spellbook of Mind Control
			{ id = 25699, min = 10, max = 20 }, -- Wooden Spellbook
			-- Weapons
			{ id = 7436, min = 10, max = 20 }, -- Angelic Axe
			{ id = 3337, min = 25, max = 50 }, -- Bone Club
			{ id = 7428, min = 10, max = 20 }, -- Bonebreaker
			{ id = 3301, min = 10, max = 20 }, -- Broadsword
			{ id = 7427, min = 10, max = 20 }, -- Chaos Mace
			{ id = 3292, min = 10, max = 20 }, -- Combat Knife
			{ id = 16163, min = 10, max = 20 }, -- Crystal Crossbow
			{ id = 3333, min = 10, max = 20 }, -- Crystal Mace
			{ id = 7449, min = 25, max = 50 }, -- Crystal Sword
			{ id = 16160, min = 10, max = 20 }, -- Crystalline Sword
			{ id = 7387, min = 50, max = 100 }, -- Diamond Sceptre
			{ id = 3275, min = 25, max = 50 }, -- Double Axe
			{ id = 3322, min = 10, max = 20 }, -- Dragon Hammer
			{ id = 7402, min = 10, max = 20 }, -- Dragon Slayer
			{ id = 3320, min = 10, max = 20 }, -- Fire Axe
			{ id = 21180, min = 10, max = 20 }, -- Glooth Axe
			{ id = 21179, min = 10, max = 20 }, -- Glooth Blade
			{ id = 21178, min = 10, max = 20 }, -- Glooth Club
			{ id = 7454, min = 25, max = 50 }, -- Glorious Axe
			{ id = 3306, min = 50, max = 100 }, -- Golden Sickle
			{ id = 3269, min = 50, max = 100 }, -- Halberd
			{ id = 3330, min = 10, max = 20 }, -- Heavy Machete
			{ id = 12683, min = 10, max = 20 }, -- Heavy Trident
			{ id = 3291, min = 50, max = 100 }, -- Knife
			{ id = 3318, min = 25, max = 50 }, -- Knight Axe
			{ id = 7381, min = 10, max = 20 }, -- Mammoth Whopper
			{ id = 7386, min = 10, max = 20 }, -- Mercenary Sword
			{ id = 21171, min = 10, max = 20 }, -- Metal Bat
			{ id = 21174, min = 10, max = 20 }, -- Mino Lance
			{ id = 3316, min = 25, max = 50 }, -- Orcish Axe
			{ id = 14247, min = 10, max = 20 }, -- Ornate Crossbow
			{ id = 17812, min = 25, max = 50 }, -- Ratana
			{ id = 7383, min = 10, max = 20 }, -- Relic Sword
			{ id = 3346, min = 10, max = 20 }, -- Ripper Lance
			{ id = 3307, min = 25, max = 50 }, -- Scimitar
			{ id = 17859, min = 10, max = 20 }, -- Spiky Club
			{ id = 17824, min = 25, max = 50 }, -- Swampling Club
			{ id = 7425, min = 10, max = 20 }, -- Taurus Mace
			{ id = 7413, min = 25, max = 50 }, -- Titan Axe
			{ id = 7388, min = 10, max = 20 }, -- Vile Axe
			{ id = 3342, min = 10, max = 20 }, -- War Axe
		},
		shopOffers = {
			{
				kind = api.offerKind.outfit,
				lookType = { male = 1282, female = 1283 },
				name = "Falconer Outfit (Base)",
				description = "Requires Premium Account.",
				premium = true,
				price = 100000,
			},
			{
				kind = api.offerKind.outfit,
				lookType = { male = 1282, female = 1283 },
				addon = 1,
				name = "Falconer Outfit (Addon 1)",
				description = "Requires Premium Account.",
				premium = true,
				price = 35000,
			},
			{
				kind = api.offerKind.outfit,
				lookType = { male = 1282, female = 1283 },
				addon = 2,
				name = "Falconer Outfit (Addon 2)",
				description = "Requires Premium Account.",
				premium = true,
				price = 35000,
			},
			{
				kind = api.offerKind.mount,
				id = 1281,
				mountId = 163,
				name = "Antelope",
				description = "Requires Premium Account.",
				premium = true,
				price = 145000,
			},
			{
				kind = api.offerKind.item,
				id = 36750,
				wrapped = true,
				name = "Falcon Pet",
				price = 135000,
			},
			{
				kind = api.offerKind.item,
				id = 31464,
				wrapped = true,
				name = "Cerberus Champion Puppy",
				price = 75000,
			},
			{
				kind = api.offerKind.item,
				id = 32753,
				wrapped = true,
				name = "Hellflayer Trophy",
				price = 80000,
			},
			{
				kind = api.offerKind.item,
				id = 32756,
				wrapped = true,
				name = "Gold Hunter Trophy",
				price = 80000,
			},
			{
				kind = api.offerKind.item,
				id = 36748,
				wrapped = true,
				name = "Brachiodemon Trophy",
				price = 80000,
			},
			{
				kind = api.offerKind.item,
				id = 36749,
				wrapped = true,
				name = "Many Faces Trophy",
				price = 50000,
			},
			{
				kind = api.offerKind.item,
				id = 32752,
				wrapped = true,
				name = "Sea Serpent Trophy",
				price = 15000,
			},
			{
				kind = api.offerKind.item,
				id = 32755,
				wrapped = true,
				name = "Silver Hunter Trophy",
				price = 15000,
			},
			{
				kind = api.offerKind.item,
				id = 32754,
				wrapped = true,
				name = "Bronze Hunter Trophy",
				price = 3000,
			},
			{
				kind = api.offerKind.item,
				id = 32751,
				wrapped = true,
				name = "Gozzler Trophy",
				price = 3000,
			},
			{
				kind = api.offerKind.item,
				id = 32918,
				wrapped = true,
				name = "Demon Doll",
				price = 37500,
			},
			{
				kind = api.offerKind.item,
				id = 32943,
				wrapped = true,
				name = "Vexclaw Doll",
				price = 37500,
			},
			{
				kind = api.offerKind.decoration,
				id = 32795,
				secondId = 32796,
				name = "Bone Bed",
				price = 35000,
			},
			{
				kind = api.offerKind.outfit,
				lookType = { male = 1907, female = 1906 },
				name = "Feral Trapper Outfit (Base)",
				achievement = "Feral Trapper",
				description = "Requires Premium Account.",
				premium = true,
				price = 100000,
			},
			{
				kind = api.offerKind.outfit,
				lookType = { male = 1907, female = 1906 },
				addon = 1,
				name = "Feral Trapper Outfit (Addon 1)",
				achievement = "Feral Trapper",
				description = "Requires Premium Account.",
				premium = true,
				price = 35000,
			},
			{
				kind = api.offerKind.outfit,
				lookType = { male = 1907, female = 1906 },
				addon = 2,
				name = "Feral Trapper Outfit (Addon 2)",
				achievement = "Feral Trapper",
				description = "Requires Premium Account.",
				premium = true,
				price = 35000,
			},
			{
				kind = api.offerKind.mount,
				id = 1908,
				mountId = 238,
				name = "Tidal Seawater Predator",
				price = 145000,
			},
			{
				kind = api.offerKind.mount,
				id = 1909,
				mountId = 239,
				name = "Ashen Coast Predator",
				price = 145000,
			},
			{
				kind = api.offerKind.mount,
				id = 1910,
				mountId = 240,
				name = "Crimson Bay Predator",
				price = 145000,
			},
			{
				kind = api.offerKind.item,
				id = 0,
				name = "Soulseals",
				description = "Buy up to 60 Soulseals per week. The price increases by 5 HTP after each purchase.",
				price = 20,
				soulsealPurchase = {
					amount = 1,
					weeklyLimit = 60,
					basePrice = 20,
					priceIncrease = 5,
				},
			},
		},
		soulpit = {
			authorizationSeconds = 120,
			-- Leave empty to use the datapack's eligible creatures.
			raceIds = {},
		},
	}

	api.config.bounty.difficulties = {
		[api.difficulty.beginner] = {
			minimumLevel = 1,
			minimumStars = 2,
			maximumStars = 2,
			minimumKills = 50,
			maximumKills = 100,
			weeklyKillMinimum = 20,
			weeklyKillMaximum = 40,
			weeklyItemMinimum = 5,
			weeklyItemMaximum = 15,
		},
		[api.difficulty.adept] = {
			minimumLevel = 30,
			minimumStars = 2,
			maximumStars = 3,
			minimumKills = 100,
			maximumKills = 200,
			weeklyKillMinimum = 40,
			weeklyKillMaximum = 70,
			weeklyItemMinimum = 15,
			weeklyItemMaximum = 30,
		},
		[api.difficulty.expert] = {
			minimumLevel = 150,
			minimumStars = 3,
			maximumStars = 4,
			minimumKills = 200,
			maximumKills = 400,
			weeklyKillMinimum = 100,
			weeklyKillMaximum = 180,
			weeklyItemMinimum = 30,
			weeklyItemMaximum = 50,
		},
		[api.difficulty.master] = {
			minimumLevel = 400,
			minimumStars = 4,
			maximumStars = 5,
			minimumKills = 300,
			maximumKills = 600,
			weeklyKillMinimum = 200,
			weeklyKillMaximum = 800,
			weeklyItemMinimum = 50,
			weeklyItemMaximum = 100,
		},
	}

	function api.isEnabled()
		return api.config.enabled == true
	end

	function api.isTaskboardEligible(player)
		if not player then
			return false
		end
		if type(player.getGroup) == "function" then
			local groupRead, group = pcall(player.getGroup, player)
			if groupRead and group and type(group.getAccess) == "function" then
				local accessRead, hasAccess = pcall(group.getAccess, group)
				if accessRead and hasAccess == true then
					return true
				end
			end
		end
		if type(player.getVocation) ~= "function" then
			return true
		end

		local vocationRead, vocation = pcall(player.getVocation, player)
		if not vocationRead or not vocation or type(vocation.getId) ~= "function" then
			return true
		end

		local idRead, vocationId = pcall(vocation.getId, vocation)
		if not idRead then
			return true
		end
		return tonumber(vocationId) ~= tonumber(rawget(_G, "VOCATION_NONE") or 0)
	end

	function api.getDifficultyForLevel(level)
		level = api.toFiniteNumber(level, 1)
		local selected = api.difficulty.beginner
		for difficulty, settings in pairs(api.config.bounty.difficulties) do
			if level >= settings.minimumLevel and difficulty > selected then
				selected = difficulty
			end
		end
		return selected
	end

	function api.normalizeDifficulty(value, fallback)
		value = api.toFiniteNumber(value)
		if value == nil or api.config.bounty.difficulties[value] == nil then
			return fallback or api.difficulty.beginner
		end
		return clamp(value, api.difficulty.beginner, api.difficulty.master)
	end

	function api.getRewardMode(mode)
		return (mode or api.config.rewards.mode) == "retail" and "retail" or "custom"
	end

	function api.getRewardProfile(mode)
		return api.config.rewards[api.getRewardMode(mode)]
	end

	function api.updateWeeklyRewardTotals(weekly)
		local profile = api.getRewardProfile(weekly.rewardMode).weekly
		local difficulty = api.normalizeDifficulty(weekly.difficulty, api.difficulty.beginner)
		local kills = weekly.killsCompleted or 0
		local deliveries = weekly.itemsCompleted or 0
		weekly.points = api.clampU32(kills * profile.killCompletionPoints[difficulty] + deliveries * profile.itemCompletionPoints)
		weekly.soulseals = api.clampU32((kills + deliveries) * profile.completionSeals)
	end

	function api.getUpgradeCost(level)
		level = clamp(level, 0, api.config.upgrades.maxLevel)
		return api.clampU16(api.config.upgrades.baseCost + (level * api.config.upgrades.costPerLevel))
	end

	function api.getWheelPrice(multiplier)
		multiplier = math.min(api.normalizeWheelMultiplier(multiplier), api.config.wheel.maximumMultiplier)
		return api.clampU32((50 * multiplier * multiplier) - (50 * multiplier) + 100)
	end

	function api.normalizeWheelMultiplier(value)
		-- The persisted value identifies the next offer. One terminal value beyond
		-- the last offer records that all available Promotion Points were bought.
		return clamp(api.toFiniteNumber(value, 1), 1, api.config.wheel.maximumMultiplier + 1)
	end

	function api.getShopOfferCount()
		local offers = api.config.shopOffers
		if type(offers) ~= "table" then
			return 0
		end
		-- One byte carries the total count and the Wheel offer is always last.
		return math.min(#offers, 0xFE)
	end

	function api.getShopOfferPrice(offer, player, state)
		if type(offer) ~= "table" then
			return nil
		end
		local price = tonumber(offer.price)
		if offer.soulsealPurchase then
			local purchase = offer.soulsealPurchase
			local purchased = state and state.weekly and tonumber(state.weekly.soulsealPurchases) or 0
			local basePrice = tonumber(purchase.basePrice)
			local priceIncrease = tonumber(purchase.priceIncrease)
			if not basePrice or not priceIncrease or not purchased then
				return nil
			end
			price = basePrice + (math.max(0, math.floor(purchased)) * priceIncrease)
		end
		if not price or price ~= price or price % 1 ~= 0 or price < 0 or price > 0xFFFFFFFF then
			return nil
		end
		return price
	end

	local function outfitLookType(value)
		value = tonumber(value)
		if not value or value % 1 ~= 0 or value <= 0 or value > 0xFFFF then
			return nil
		end
		return value
	end

	function api.getOutfitOfferData(offer)
		if type(offer) ~= "table" then
			return nil
		end
		local addon = tonumber(offer.addon) or 0
		if addon ~= addon or addon % 1 ~= 0 or addon < 0 or addon > 2 then
			return nil
		end

		local value = offer.lookType or offer.outfitId
		local male
		local female
		if type(value) == "table" then
			male = outfitLookType(value.male)
			female = outfitLookType(value.female)
		else
			male = outfitLookType(value)
			female = male
		end
		if not male or not female then
			return nil
		end

		return {
			male = male,
			female = female,
			addon = addon,
			key = tostring(male) .. "-" .. tostring(female),
		}
	end

	function api.getOutfitLookType(player, offer)
		local outfit = api.getOutfitOfferData(offer)
		if not outfit then
			return nil
		end
		local femaleSex = rawget(_G, "PLAYERSEX_FEMALE")
		if femaleSex ~= nil and player and type(player.getSex) == "function" and player:getSex() == femaleSex then
			return outfit.female
		end
		return outfit.male
	end

	function api.getWeeklyResetTimestamp(now)
		now = math.floor(api.toFiniteNumber(now, os.time()))
		local date = os.date("*t", now)
		local daysUntilMonday = (2 - date.wday) % 7

		local hour, minute = 0, 0
		local runtimeConfig = rawget(_G, "configManager")
		local runtimeKeys = rawget(_G, "configKeys")
		if type(runtimeConfig) == "table" and type(runtimeConfig.getString) == "function" and type(runtimeKeys) == "table" and runtimeKeys.GLOBAL_SERVER_SAVE_TIME ~= nil then
			local ok, configuredTime = pcall(runtimeConfig.getString, runtimeKeys.GLOBAL_SERVER_SAVE_TIME)
			local configuredHour, configuredMinute
			if ok then
				configuredHour, configuredMinute = tostring(configuredTime):match("^(%d%d?):(%d%d?):%d%d$")
			end
			if configuredHour then
				configuredHour = tonumber(configuredHour)
				configuredMinute = tonumber(configuredMinute)
				if configuredHour and configuredHour >= 0 and configuredHour <= 23 and configuredMinute and configuredMinute >= 0 and configuredMinute <= 59 then
					hour, minute = configuredHour, configuredMinute
				end
			end
		end
		local reset = os.time({
			year = date.year,
			month = date.month,
			day = date.day + daysUntilMonday,
			hour = hour,
			min = minute,
			sec = 0,
		})
		if reset <= now then
			reset = os.time({
				year = date.year,
				month = date.month,
				day = date.day + daysUntilMonday + 7,
				hour = hour,
				min = minute,
				sec = 0,
			})
		end
		return math.max(now + 1, reset)
	end

	function api.usesWeeklySoulsealsTail(player)
		local client = player and player:getClient()
		local versionString = client and client.versionString
		local known1520Build = "15.20.f23bc3"
		if type(versionString) == "string" then
			local normalizedVersion = versionString:lower()
			if normalizedVersion:sub(1, #known1520Build) == known1520Build then
				return true
			end

			local major, minor = normalizedVersion:match("^(%d+)%.(%d+)")
			major = tonumber(major)
			minor = tonumber(minor)
			if major and minor then
				return major > 15 or (major == 15 and minor >= 21)
			end
		end

		local numericVersion = math.floor(api.toFiniteNumber(client and client.version, 0))
		return numericVersion >= 1521
	end

	function api.supportsOfficialTaskboard(player)
		local client = player and player:getClient()
		local numericVersion = tonumber(client and client.version) or 0
		if numericVersion >= 1520 then
			return true
		end
		local versionString = client and client.versionString
		return type(versionString) == "string" and versionString:match("^15%.20%.") ~= nil
	end
end
