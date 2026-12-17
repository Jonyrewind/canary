local storage = Storage.Quest.U15_20.RoostOfTheGraveborn
return {
	name = "The Roost of the Graveborn",
	startStorageId = storage,
	startStorageValue = 1,
	missions = {
		{
			name = "The Roost of the Graveborn",
			missionId = 11202,
			storageId = storage,
			startValue = 1,
			endValue = 11,
			ignoreendvalue = true,
			states = {
				[1] = "Use the jade dragon head on the surface of Draconia.",
				[2] = "Find the Dragon Ancestor Spirit below the cemetery.",
				[3] = "Report to S'Zallar in Ab'Dendriel.",
				[4] = "Take the talisman to Greenshore. Defeat the adventurers and recover the charred skull. Report with the jade head.",
				[5] = "Confront the Eldritch Dragon Lord in the Pits of Inferno. Search the molten throne. Report with the jade head.",
				[6] = "Defeat the Ice Horror on Okolnir and retrieve the draconic rattle. Report with the jade head.",
				[7] = "Defeat The Gravedigger in Kha'zeel and recover the gilded wig. Report with the jade head.",
				[8] = "Report all four relics to S'Zallar.",
				[9] = "Use the left gate north of the spirit. Find the Bone Overlord in the southeast of the Forgotten Crypt.",
				[10] = "Ask S'Zallar for your reward.",
				[11] = "You freed the dragon spirits. Bring five different crypt runes to the guardian for a weapon.",
			},
		},
		{
			name = "The Spirits Are At Ease",
			missionId = 11203,
			storageId = storage,
			startValue = 11,
			endValue = 11,
			description = function(player)
				local data = WinterQuests.data(player)
				return string.format("You have %d entries to the Forsaken Crypt and %d to the Unhallowed Crypt.", data:get("Forsaken") or 0, data:get("Unhallowed") or 0)
			end,
		},
	},
}
