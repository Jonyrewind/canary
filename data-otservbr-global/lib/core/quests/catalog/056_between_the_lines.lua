local storage = Storage.Quest.U15_10.BetweenTheLines
return {
	name = "Between the Lines",
	startStorageId = storage,
	startStorageValue = 1,
	missions = {
		{
			name = "Between the Lines",
			missionId = 11204,
			storageId = storage,
			startValue = 1,
			endValue = 10,
			ignoreendvalue = true,
			states = {
				[1] = "Follow the ink trail into the cellar in Carlin and defeat Inkwing.",
				[2] = "Tell Phillip what you found in the cellar.",
				[3] = "Ask Wyrdin about the book in Edron.",
				[4] = "Recover the scattered pages in the Crumbling Caverns. Bring them to Wyrdin.",
				[5] = "Return the first two pages to the Ivory Towers books, then put the last page into the castle library book.",
				[6] = "Return to Wyrdin for a bookmark and use it to enter the castle library book.",
				[7] = "Meet Quill and follow the story through the four chapters. Rescue your familiar from Sir Leonard.",
				[8] = "Tell Quill that Sir Leonard has fallen.",
				[9] = "Tell Wyrdin that your familiar is safe.",
				[10] = "Your familiar is safe. Ask Wyrdin about the stolen paintings.",
			},
		},
	},
}
