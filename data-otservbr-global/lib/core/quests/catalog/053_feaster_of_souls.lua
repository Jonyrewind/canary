local storage = Storage.Quest.U12_30.FeasterOfSouls
local function mission(id, name, first, last, states)
	return {
		name = name,
		missionId = id,
		storageId = storage.Questline,
		startValue = first,
		endValue = last,
		ignoreendvalue = true,
		states = states,
	}
end

return {
	name = "Feaster of Souls Quest",
	startStorageId = storage.Questline,
	startStorageValue = 1,
	missions = {
		mission(11001, "Drain the Brain", 1, 8, {
			[1] = "Ring the Death Knell at Carlin cemetery, the Ghostlands shrine and Dark Cathedral. Drink the potion made from bone meal and grave flower extract.",
			[2] = "Explore the Brain Grounds below the sands by Para Norbert. Find the barrier on the third floor.",
			[3] = "Return to Para Norbert and report the barrier.",
			[4] = function(player)
				return "Use the scalpel on fresh ulcers in the Brain Grounds. Samples collected " .. math.max(0, player:getStorageValue(storage.Samples)) .. "/20."
			end,
			[5] = function(player)
				return "Use lost souls on your purifier. Souls purified " .. math.max(0, player:getStorageValue(storage.Purified)) .. "/20."
			end,
			[6] = "Defeat Brain Head in the deepest part of the Brain Grounds.",
			[7] = "Report your victory to Para Norbert.",
			[8] = "The way through the Brain Grounds is open.",
		}),
		mission(11002, "Journey to the Netherworld", 8, 10, {
			[8] = "Ring the knell in Edron Vampire Crypt, Yalahar Cemetery Quarter and Shadow Tomb. Soak yarn from the stump in ghostly water and weave it on the loom. Wear the shroud east of Banuta.",
			[9] = "Defeat Irgix, Unaz and Vok alone. Collect three skull coins and return to Para Norbert.",
			[10] = "You have crossed the Netherworld.",
		}),
		mission(11003, "The Thaian", 10, 17, {
			[10] = "Ask Spectulus in Edron about the Thaian after completing Sea of Light.",
			[11] = "Visit the Thaian in the tavern north of Edron. Tell him what you need.",
			[12] = "Ring the knell in Kilmaresh Catacombs, Ramoa and the Lion's Rock sanctum. Bring three skull coins to the Thaian.",
			[13] = "Mine 100 luminescent crystals in Barren Drift. Take them straight back to the Thaian.",
			[14] = "Mine again until the crystals pull you into a hidden chamber. Use the raw deposit there.",
			[15] = "Take the raw eye to the Thaian and defeat him.",
			[16] = "Report the Thaian's defeat to Spectulus.",
			[17] = "The route to Zarganash is open.",
		}),
		mission(11004, "Zarganash", 17, 19, {
			[17] = function(player)
				local missing = FeasterOfSouls.missingBosses(player)
				return #missing > 0 and "Travel to Vengoth and defeat " .. table.concat(missing, ", ") .. "." or "Pay two death tolls to cross the labyrinth and defeat The Pale Worm."
			end,
			[18] = "Report the Pale Worm's defeat to Para Norbert north of Jakundaf Desert.",
			[19] = "You survived Zarganash and returned to Para Norbert.",
		}),
	},
}
