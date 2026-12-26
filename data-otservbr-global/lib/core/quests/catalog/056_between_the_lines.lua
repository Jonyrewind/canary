local storage = Storage.Quest.U15_10.BetweenTheLines

local accepted = "Carlin's school teacher Phillip told about something strange that happened at his school: an illustration in a book came to life, left the page and is now roaming around freely. Follow the ink traces that the creature left behind to find it and fight it if necessary."

return {
	name = "Between the Lines",
	startStorageId = storage,
	startStorageValue = 1,
	missions = {
		{
			name = "Pen and Sword",
			missionId = 11204,
			storageId = storage,
			startValue = 1,
			endValue = 6,
			ignoreendvalue = true,
			states = {
				[1] = accepted,
				[2] = accepted,
				[3] = "Phillip was very pleased that you killed the strange parchment monster. But he suspects that there's more to this incident. He asked you to travel to Edron's Ivory Towers and talk to Wyrdin to investigate further.",
				[4] = "In Edron, there are the same problems. Creatures from books come to life. Wyrdin knows why: some of the pages are portals. But the pages have been torn from the books and hidden in the caves beneath the Ivory Towers. Find these pages and bring them to Wyrdin.",
				[5] = "You have found all missing pages. Wyrdin was able to break the spell on two of them. Put these two pages back in the books in the academy while Wyrdin looks for a way to break the spell on the third page.",
				[6] = "Wyrdin was able to neutralise the spell on the third page. Put this page back into the book from which it was torn. You will find the book in Edron Castle, in Daniel Steelsoul's library.",
			},
		},
	},
}
