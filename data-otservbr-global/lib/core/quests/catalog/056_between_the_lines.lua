local storage = Storage.Quest.U15_10.BetweenTheLinesJournal

local accepted = "Carlin's school teacher Phillip told about something strange that happened at his school: an illustration in a book came to life, left the page and is now roaming around freely. Follow the ink traces that the creature left behind to find it and fight it if necessary."

local function preparation(player)
	local voc = VOCATION.BASE_ID
	local tasks = {
		[voc.KNIGHT] = "Coat a simple sword with ink.",
		[voc.SORCERER] = "Find a phoenix feather quill. You should search for it in Kazordoon.",
		[voc.MONK] = "Meditate somewhere high up in the Blue Valley to gain more insight about reality, imagination and their interdependency.",
		[voc.PALADIN] = "Get a holy text, the sacred writings of Getema. You might find one in Thais.",
		[voc.DRUID] = "You have to create red and blue pigment from star herb and sling herb.",
	}
	return "Wyrdin told you that it is possible to enter the book and save your familiar. But before you do so, you have to be prepared. " .. (tasks[player:getVocation():getBaseId()] or "Speak to Wyrdin.")
end

local function prepared(player)
	local voc = VOCATION.BASE_ID
	local results = {
		[voc.KNIGHT] = "You have successfully coated a sword in ink.",
		[voc.PALADIN] = "You got a copy of the sacred writings of Getema.",
		[voc.MONK] = "You have gained insight about reality, imagination and their interdependency.",
		[voc.SORCERER] = "You have found a phoenix feather quill.",
		[voc.DRUID] = "You have created red and blue pigment.",
	}
	return (results[player:getVocation():getBaseId()] or "You are prepared.") .. " You should return to Wyrdin and tell him about it."
end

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
			endValue = 11,
			ignoreendvalue = true,
			states = {
				[1] = accepted,
				[2] = accepted,
				[3] = "Phillip was very pleased that you killed the strange parchment monster. But he suspects that there's more to this incident. He asked you to travel to Edron's Ivory Towers and talk to Wyrdin to investigate further.",
				[4] = "In Edron, there are the same problems. Creatures from books come to life. Wyrdin knows why: some of the pages are portals. But the pages have been torn from the books and hidden in the caves beneath the Ivory Towers. Find these pages and bring them to Wyrdin.",
				[5] = "You have found all missing pages. Wyrdin was able to break the spell on two of them. Put these two pages back in the books in the academy while Wyrdin looks for a way to break the spell on the third page.",
				[6] = "Wyrdin was able to neutralise the spell on the third page. Put this page back into the book from which it was torn. You will find the book in Edron Castle, in Daniel Steelsoul's library.",
				[7] = "Something went wrong. When you put back the third page, large claws suddenly emerged from the pages. They pulled your familiar into the book and apparently kidnapped them. You should tell Wyrdin about it.",
				[8] = preparation,
				[9] = prepared,
				[10] = "You got a magic bookmark from Wyrdin and are now ready to enter the book and save your familiar.",
			},
		},
	},
}
