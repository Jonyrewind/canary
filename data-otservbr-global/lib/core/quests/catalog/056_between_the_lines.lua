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

local function mission(player)
	local voc = VOCATION.BASE_ID
	local vocation = player:getVocation():getBaseId()
	if vocation == voc.KNIGHT then
		local kills = SummerQuests.data(player):get("lion-hydras") or 0
		return ("Quill gave you some advice on how to save your familiar. Fight some lion hydras to grow strong enough to break the seal that imprisions your friend.\n\nYou already killed %d of 30 lion hydras.\n\nReturn to Quill once you have defeated enough lion hydras."):format(kills)
	end
	local tasks = {
		[voc.PALADIN] = "Quill gave you some advice on how to save your familiar. Find the amazon camp to learn a special distance fighting technique. Write a bow and arrows into existence and hit the targets in the camp.",
		[voc.MONK] = "Quill gave you some advice on how to save your familiar. Gain more insight on the nature of life and death, of existing and ending. There is a chapter in the book, where Joran and Yvette meet Death itself. Perhaps this is where you have to search.",
		[voc.SORCERER] = "Quill gave you some advice on how to save your familiar. Find a spell that can open a magically sealed door. There has to be a library somewhee in the book where you should look for it. Search for some kind of spellbooks or runes.",
		[voc.DRUID] = "Quill gave you some advice on how to save your familiar. To paint with the pigment you created, you need a brush made of deer fur. There has to be a passage in the book, where Yvette and Joran met a white deer. Maybe you can get some fur there.",
	}
	return tasks[vocation] or "Speak to Quill."
end

local function ready(player)
	local voc = VOCATION.BASE_ID
	local results = {
		[voc.KNIGHT] = "You killed enough lion hydras. You are now prepared to free your familiar and may enter Emperor Kruzak's treasury.",
		[voc.PALADIN] = "You have learned a special distance fighting technique from the amazons. You are now prepared to free your familiar.",
		[voc.MONK] = "You have learned some of the secrets of life and death and gained insight about existing and ending. You are now prepared to free your familiar.",
		[voc.SORCERER] = "You discovered the spell for opening a magicaly sealed door. You are now prepared to free your familiar.",
		[voc.DRUID] = "You have healed Alkestios and he gave you some of his fur from which you crafted a brush. You are now prepared to free your familiar.",
	}
	return results[player:getVocation():getBaseId()] or "Speak to Quill."
end

local catalog = {
	name = "Between the Lines",
	startStorageId = storage,
	startStorageValue = 1,
	missions = {
		{
			name = "Pen and Sword",
			missionId = 11204,
			storageId = storage,
			startValue = 1,
			endValue = 45,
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
				[11] = "You have entered the world of the written word. Now you have to find your familiar. Perhaps you can also find someone here who might give you some more information about this strange world.",
				[43] = ready,
				[44] = function(player)
					local room = SummerQuests.familiarRoom(player)
					return "You found and saved your familiar " .. room.name .. " and can now leave the book. You should return to Wyrdin and tell him about your adventures."
				end,
			},
		},
	},
}

-- One storage advance per credited kill refreshes the tracked mission.
catalog.missions[1].states[45] = catalog.missions[1].states[44]
for state = 12, 42 do
	catalog.missions[1].states[state] = mission
end
return catalog
