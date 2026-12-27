local quest = SummerQuests
local stage = quest.book
local voc = VOCATION.BASE_ID
local bookWorldEntry = Position(32520, 32514, 8)
local castleBook = Position(33185, 31794, 7)
local pages = {
	[50979] = { Position(33269, 31844, 3), 50976 },
	[50980] = { Position(33265, 31831, 5), 50977 },
	[50981] = { castleBook, 50978 },
}
local bookmark = 50975
local preparation = {
	[voc.KNIGHT] = {
		items = { 51440 },
		missing = "Bring me the ink-coated sword in your backpack.",
		reply = "Well done. With this ink-coated sword you will be able to break magical seals in the world of the written word should the need arise. ...",
	},
	[voc.PALADIN] = {
		items = { 51441 },
		missing = "Bring me the sacred writings of Getema in your backpack.",
		reply = "Well done. By reciting this holy text you will be able to break magical barriers in the world of the written word should the need arise. ...",
	},
	[voc.SORCERER] = {
		items = { 51439 },
		missing = "Bring me the phoenix feather quill in your backpack.",
		reply = "Well done. With this phoenix feather quill you will be able to write an opening spell on closed magic doors in the world of the written word should the need arise. ...",
	},
	[voc.DRUID] = {
		items = { 51078, 51079 },
		missing = "Bring me both jars of colour in your backpack.",
		reply = "Well done. With these colours you will be able to paint a door that you can open in the world of the written word should the need arise. ...",
	},
	[voc.MONK] = {
		items = {},
		missing = "Meditate somewhere high up in the Blue Valley first.",
		reply = "Well done. With the insight you gained you will be able to mentally end the existence of magical barriers in the world of the written word should the need arise. ...",
	},
}
local releaseTools = {
	[voc.KNIGHT] = 51440,
	[voc.PALADIN] = 51381,
	[voc.DRUID] = 51623,
	[voc.SORCERER] = 51439,
	[voc.MONK] = 51377,
}

local function huntingInkwing(player)
	return player:getStorageValue(stage) == 1 and not quest.data(player):get("inkwing-defeated")
end

local traces = {
	Position(32372, 31774, 7),
	Position(32378, 31777, 7),
	Position(32379, 31777, 7),
	Position(32382, 31783, 7),
	Position(32382, 31784, 7),
	Position(32396, 31784, 7),
	Position(32400, 31781, 7),
	Position(32401, 31781, 7),
	Position(32401, 31771, 7),
	Position(32401, 31759, 7),
	Position(32413, 31751, 7),
	Position(32424, 31751, 7),
	Position(32437, 31750, 7),
	Position(32447, 31750, 7),
	Position(32457, 31750, 7),
	Position(32477, 31753, 7),
	Position(32488, 31762, 7),
	Position(32506, 31759, 7),
	Position(32510, 31756, 7),
	Position(32510, 31751, 7),
	Position(32510, 31745, 7),
}
local traceId = 51662
local nearby = {}
local trail = GlobalEvent("PenAndSwordInkTrail")
function trail.onThink()
	local now = systemTime()
	local present = {}
	for _, player in ipairs(Game.getPlayers()) do
		local pos = player:getPosition()
		if pos.z == 4 or pos.z == 11 then
			quest.checkBookPosition(player, pos)
		end
		if pos.z == 7 and pos.x >= 32369 and pos.x <= 32513 and pos.y >= 31742 and pos.y <= 31787 and huntingInkwing(player) then
			local id = player:getId()
			local last = nearby[id] or {}
			local marks = {}
			for index, mark in ipairs(traces) do
				if pos:getDistance(mark) <= 3 then
					marks[index] = true
					if not last[index] then
						local ink = quest.at(mark, traceId) or Game.createItem(traceId, 1, mark)
						if ink then
							ink:setCustomAttribute("phillip-ink-until", now + 5000)
						end
					end
				end
			end
			present[id] = marks
		end
	end
	nearby = present
	for _, mark in ipairs(traces) do
		local ink = quest.at(mark, traceId)
		local expiry = ink and ink:getCustomAttribute("phillip-ink-until")
		if expiry and now >= expiry then
			ink:remove()
		end
	end
	return true
end
trail:interval(500)
trail:register()

function quest.phillip(player, accept)
	local progress = player:getStorageValue(stage)
	if progress < 1 then
		local familiar = player:getFamiliarName()
		local spell = familiar and (player:getVocation():getBaseId() == voc.MONK and familiar or "Summon " .. familiar)
		if not player:isPremium() or player:getLevel() < 200 or not spell or not player:hasLearnedSpell(spell) then
			return "I need a premium adventurer of level 200 who can summon a familiar."
		end
		if not accept then
			return {
				"Don't touch this book, please! You won't believe what just happened. A monster came out of the book! Yes, really! I don't understand it myself. Look, this is the book ... a children's book with a fairy tale story. ...",
				"On many pages, there are beautiful illustrations. But one of them, a dragon, jumped out of the book! Fortunately, school was already over and the children had gone home. ...",
				"I hid behind my desk and watched as the monster knocked over some chairs and then escaped through the open door. Now it's roaming around out there somewhere. Can you take care of this?",
			}
		end
		quest.advance(player, stage, 1)
		return "Please find the monster before it hurts anyone. It has left traces of ink. If you look around for such traces outside, you might be able to find the monster."
	elseif progress == 1 and huntingInkwing(player) then
		return "Follow the ink trail to the cellar and defeat Inkwing."
	elseif progress <= 2 then
		quest.advance(player, stage, 3)
		quest.data(player):remove("inkwing-defeated")
		return {
			"You killed the monster? Well done! But I still wonder why this happened. There has to be more to this - some kind of magic perhaps. Please travel to the Ivory Towers in Edron to investigate. ...",
			"Talk to Wyrdin, as a mage and a librarian, he might know more about this matter.",
		}
	end
	return "Wyrdin is investigating the book in Edron."
end

local academyDoor = quest.academyDoor
quest.fixed(academyDoor, 5113, function(player)
	if not quest.academyAccess(player, player:getPosition()) then
		quest.warn(player, "Speak to Wyrdin about the missing pages before entering.")
		return
	end
	local door = quest.at(academyDoor, 5113)
	if door and door:transform(5114) then
		academyDoor:sendSingleSoundEffect(SOUND_EFFECT_TYPE_ACTION_OPEN_DOOR)
		if not player:teleportTo(academyDoor, true) then
			if Tile(academyDoor):getCreatureCount() == 0 then
				door:transform(5113)
			end
			quest.warn(player, RETURNVALUE_NOTPOSSIBLE)
		end
	end
end)

local cavePages = {
	{ id = 50979, position = Position(33364, 31811, 10), container = 3634 },
	{ id = 50980, position = Position(33382, 31834, 10), container = 25762 },
	{ id = 50981, position = Position(33432, 31837, 10), container = 4830 },
}
for _, source in ipairs(cavePages) do
	quest.fixed(source.position, source.container, function(player)
		local progress = player:getStorageValue(stage)
		if progress < 4 then
			quest.warn(player, "Speak to Wyrdin about the missing pages first.")
		elseif progress > 6 or quest.data(player):get("placed-page-" .. source.id) then
			quest.warn(player, "You have already returned this page.")
		elseif player:getItemById(source.id, true) then
			quest.warn(player, "You already carry this page.")
		elseif not player:addItem(source.id, 1, false) then
			quest.warn(player, "Make room in your backpack for the page.")
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found an illuminated book page.")
		end
	end)
end

local function inBackpack(player, id)
	local backpack = player:getSlotItem(CONST_SLOT_BACKPACK)
	if backpack and backpack:isContainer() then
		for _, item in ipairs(backpack:getItems(true) or {}) do
			if item:getId() == id then
				return true
			end
		end
	end
	return false
end

local function restoredCastlePage(player)
	return player:getStorageValue(stage) >= 7 or quest.data(player):get("placed-page-50981")
end

local apology = "It seems that my spell had a certain side effect, after all. *cough* I am very embarrassed, of course. I apologise profusely for the inconvenience! ..."
local rescue = "But fortunately, there is a way to save your familiar. You must follow your friend into the book, but this requires some preparation. ..."
local report = {
	[voc.KNIGHT] = {
		apology,
		rescue,
		"I suspect that the book monsters are holding your familiar captive behind a magical seal. You will need a special weapon to break this seal, namely a sword covered in ink. ...",
		"Bring me an ink-coated sword.",
	},
	[voc.SORCERER] = {
		apology,
		rescue,
		"Since you will be entering the world of the written word, you will have to use your magic through writing rather than speaking. Thus, you should carry a magical writing implement with you. ...",
		"I think a phoenix feather quill would be well suited. Of course, these are difficult to find. Your best bet is to search for it in Kazordoon. ...",
		"At least, there they know about the blessing of the Spark of the Phoenix. Then come back to me and I will help you get into the book.",
	},
	[voc.MONK] = {
		apology,
		rescue,
		"The world in the book will certainly behave differently than ours. Only with the appropriate deeper insight will you be able to free your familiar. ...",
		"Well, I don't know so much about the path you're following, but I think meditating in the Blue Valley before you set off would be a good idea. ...",
		"And I guess you should wear something that will help you achieve enlightenment while meditating. Where exactly? Hmm, well ...",
		"I'm not entirely sure, but somewhere quiet and high up, I would assume. Then come back to me and I will help you get into the book.",
	},
	[voc.PALADIN] = {
		apology,
		rescue,
		"Since corrupted magic is probably at work here, you should carry a holy text with you. I think the sacred writings of Getema would be a good choice. Get yourself a copy to take with you. ...",
		"You should probably look for it in Thais, whose protectress Getema is. Then come back to me and I will help you get into the book.",
	},
	[voc.DRUID] = {
		"There is just one way to save your familiar: You have to enter the book as well. But you have to be properly prepared, druid. ...",
		"Since you will be entering a world where figures painted on parchment come to life, you may need to cast your magic with colours, too. ...",
		"You should take a few pigments with you, preferably red and blue, I think. Collect sling herb and star herb to make red and blue paint. ...",
		"You are welcome to use the alchemical equipment here at the academy to create these colours. Then come back to me and I will help you get into the book.",
	},
}

function quest.wyrdin(player, word)
	local progress = player:getStorageValue(stage)
	local data = quest.data(player)
	if word == "lost bookmark" or word == "bookmark" then
		if progress >= 10 then
			return "You can enter the Book World without a bookmark now."
		elseif progress < 7 then
			return "First we need to discuss the {book}."
		elseif player:getItemCount(bookmark) > 0 then
			return "You already have the magic bookmark."
		elseif word == "bookmark" then
			return "If you need another one, tell me {lost bookmark}."
		elseif not player:addItem(bookmark, 1, false) then
			return "Make room for a new bookmark."
		end
		return "Here is another magic bookmark. Keep it with you until you have finished your quest."
	end
	if progress < 3 then
		return "Ask Phillip in Carlin about the book."
	elseif progress == 3 then
		quest.advance(player, stage, 4)
		return {
			"The same happened in Carlin? Unbelievable! Phillip was right to send you here. Here, too, illustrations in books have come to life and left the pages. But not just one, dozens of them. ...",
			"It happened here in the academy and also in the castle. The monsters from the castle rampaged through the streets to find the others here in the academy. ...",
			"Then they retreated into the cave system underneath the towers, where they are now up to no good. But of course we investigated and found the cause of the problem: ...",
			"Some of the book pages act as a kind of portals that give the painted creatures access to our world. We haven't yet figured out who or what might be behind this. ...",
			"But we do know what can be done about it. The monsters also know about the portals. That's why they tore out the enchanted pages and took them with them. ...",
			"These pages allow more and more creatures to follow, so they have hidden them. Someone has to find these pages so I can break the spell. And by someone, I mean you! ...",
			"Please go down to the basement rooms of the academy where the elemental portals are located. There you will find a door that is usually locked, leading to the cave system I mentioned. ...",
			"But I will grant you access so that you can find the pages. Bring me all three torn out pages so that I can break the portal spell.",
		}
	elseif progress == 4 then
		for _, source in ipairs(cavePages) do
			if not inBackpack(player, source.id) then
				return "You don't have all three illuminated book pages in your backpack yet. Bring them all to me."
			end
		end
		quest.advance(player, stage, 5)
		return {
			"You found the missing pages. Well done. Please give them to me so I can break the spell that's been cast on them. ...",
			"Even with some experience in magic, it requires very special knowledge to do this. Knowledge that I fortunately possess. ...",
			"*After you give him the pages, he studies them carefully, spreads them out in front of him, and holds his hands over them while murmuring a complicated spell.* ...",
			"There. Wonderful! The counter spell for the two pages from the books here in the academy was successful. However, the spell on the page of the book in the castle is a little more challenging. ...",
			"I'll have to do some research first. Please put the two now harmless pages back in the books here in the academy. ...",
			"Come back then, and in the meantime, I'm sure I'll have figured out how to break the spell on the third page.",
		}
	elseif progress == 5 then
		if not data:get("placed-page-50979") or not data:get("placed-page-50980") then
			return "Please put both pages back in the academy books before you return."
		end
		if not inBackpack(player, 50981) then
			return "Bring me the third illuminated book page from the mushrooms."
		end
		quest.advance(player, stage, 6)
		return {
			"Ah, you're just in time! I've figured out how to neutralise the spell on the third page. It's a somewhat unorthodox method, I admit, but I'm confident there won't be any side effects. ...",
			"Hand me the page, please. *He studies the page again and then casts a spell, apparently a different one than the first time* Ha! It worked! The portal on this page is closed, too. ...",
			"Please go to the castle and put this page back in the book there. You can find it in Daniel Steelsoul's library.",
		}
	elseif progress == 6 then
		if not restoredCastlePage(player) then
			return "Put the third page back in the book in Daniel Steelsoul's library in Edron Castle."
		end
		local vocation = player:getVocation():getBaseId()
		local task = preparation[vocation]
		if not data:get("wyrdin-preparation") then
			if word ~= "book" or not report[vocation] then
				return "Tell me about the {book}."
			end
			data:set("wyrdin-preparation", true)
			quest.syncBookJournal(player)
			return report[vocation]
		end
		if word ~= "book" or not task then
			return "Ask me about the {book} when you are ready."
		end
		if vocation == voc.MONK and not data:get("blue-valley-meditation") then
			return task.missing
		end
		for _, id in ipairs(task.items) do
			if not inBackpack(player, id) then
				return task.missing
			end
		end
		if player:getItemCount(bookmark) == 0 and not player:addItem(bookmark, 1, false) then
			return "Make room for the bookmark."
		end
		data:set("book-prepared", true)
		quest.advance(player, stage, 7)
		return {
			task.reply,
			"Now take this magic bookmark, it will allow you to enter the pages of the book in Edron Castle to free your familiar.",
		}
	elseif progress == 7 or progress == 8 then
		return "Find Quill in the Book World. Your familiar is still awaiting rescue."
	elseif progress == 9 and word == "book" then
		if not quest.give(player, 51749, "book-painting") or not quest.give(player, 51750, "book-painting-51750") then
			return "Make room in your backpack and ask me about the {book} again."
		end
		player:addOutfit(1860)
		player:addOutfit(1861)
		player:addAchievement("Power of Words")
		player:addAchievement("Illuminator")
		quest.advance(player, stage, 10)
		return {
			"I am very relieved to hear that you were able to free your familiar. The story sounds incredible and very adventurous. I really have to write it down. ...",
			"And I also have something for you to remind you of this adventure: Here, an illuminator's robe - what could be more fitting? ...",
			"However, two accessories are still missing: a beautiful scallop shell that was used as a colour palette and a horn filled with fine sand to dry ink. ...",
			"Only with them will the outfit be truly complete, I guess. Unfortunately, these items were stolen a long time ago. ...",
			"It is said that a wrathful archivist took the horn with him when he left our academy. The shell is said to have been stolen by a malicious mariner. ...",
			"But others say it was one of the iks who took it. I'm not sure which story is true. But I do know that these thieves were able to cast powerful magic. ...",
			"They brought paintings to life, so to speak, and created a hideout for themselves, a little world of their own where they now hide. ...",
			"But since you already have experience with a book that has come to life, it should be no problem for you to enter the paintings and retrieve the two items. ...",
			"You will find the archivist's painting somewhere in the centre of Yalahar. The painting in which the mariner is hiding is supposed to be hanging somewhere in Venore. ...",
			"And the one in which the iks took shelter is located in Liberty Bay, in one of the houses near the coast. Good luck finding the lost items....",
			"And please, take this painting as a small compensation for the inconveniences with your familiar.",
		}
	elseif progress == 9 then
		return "Tell me about the {book}."
	end
	if word == "accessories" then
		for _, reward in ipairs({ 51656, 51657 }) do
			local key = "painting-reward-" .. reward
			if data:get(key) and player:addItem(reward, 1, false) then
				data:remove(key)
			end
		end
		return "Use the shell and horn to adorn your Illuminator robes."
	end
	return "The paintings are in Liberty Bay, Venore and Yalahar. After defeating their occupants, ask me for the {accessories}."
end

local lore = {
	search = {
		"I observed how some of those wild crusaders - half knight and half lion - kidnapped a creature I have never seen before. Maybe that was your familiar? ...",
		"I suspect their {leader} is holding your friend captive in the last chapter, at the heart of the story. You must advance that far to free your familiar.",
	},
	leader = {
		"His name is Sir Leonard. A dangerous fellow who has left his mark on many a story. Not only is he responsible for kidnapping your friend, he has also committed other misdeeds in this realm. ...",
		"Be warned, he is a cunning and powerful enemy. But I have some {advice} that might help you.",
	},
	advice = {
		"You are strangers here, but don't worry. There are ways you can interact with this world and {use} it to your advantage. Look around! ...",
		"You will notice that dip pens are growing out of the ground here and there, like plants. Just pick them and you can {use} them to write down your thoughts - or needs.",
	},
	use = "Dip them in ink! You will find pools or fountains of ink here and there, or large ink blots on the ground. Dip your pens in them and you will be able to {write} on the parchment floor.",
	write = {
		"See those blank spaces on the parchment floor? Go there and write down what you need. Let's say you need a torch ... just describe how you are finding one and one will appear. ...",
		"You can influence the world of the book by writing things into it. But I guess you will only be able to create things that help you on your {journey} to free your friend.",
	},
	journey = {
		"In some places you will spot symbols on the parchment floor. They look like stylized fire flowers. These spots are highly flammable. ...",
		"If you have a torch, you can light these symbols and burn the parchment. This will allow you to go further down, to the next {chapter}.",
	},
	chapter = {
		"During your journey, you will discover and experience the story of Joran and Yvette which is written down in this book. ...",
		"To free your familiar and defeat Sir Leonard, you will probably have to relive or reenact parts of this story. You must complete a specific task to be prepared for this {mission}.",
	},
}

local missions = {
	[voc.KNIGHT] = {
		"I see you have an ink-coated sword with you. Very good, that's a good start. ...",
		"If you defeat some of the creatures in this book, you should be able to break the magical wax seal that Sir Leonard has surely used to lock your friend's prison cell. ...",
		"However, they should be worthy opponents. Lion hydras! Yes, that sounds like a strong enough foe. Kill some of them and you will surely be able to free your friend.",
	},
	[voc.PALADIN] = {
		"I see you have the sacred writings of Getema with you. Very good, that's a good start. ...",
		"Now, if you learn a special archery technique, you should be able to hit the magical symbols that Sir Leonard has surely used to seal your friend's prison. ...",
		"The amazons are known as excellent archers. There is a passage in the book where Joran and Yvette encounter them. There you should be able to do some target practice. ...",
		"However, this will only be possible with a bow and arrows, which you create through writing them into existence here in the book.",
	},
	[voc.MONK] = {
		"The door to your friend's prison cell has undoubtedly been magically sealed by Sir Leonard. ...",
		"There is probably no way to open it without a specific magic word - and he will certainly not reveal it to you. ...",
		"But your wisdom will surely help you here. It is a matter of existing and ending. ...",
		"If you gain more insight into these questions, you may be able to ignore the existence of the prison door with pure willpower. ...",
		"There is a passage in the book where Yvette and Joran encounter Death. Maybe there you can find the wisdom you need.",
	},
	[voc.SORCERER] = {
		"I see you have a phoenix feather quill. Very good, that's a good start. ...",
		"Now, if you learn a special spell that can open magically locked doors, you should be able to open the door to your friend's prison, which Sir Leonard has certainly sealed with magic. ...",
		"There is a chapter in the book where Joran and Yvette discover the hidden library of the sorcerer Ferumbras. You will surely find such a spell there. ...",
		"However, it may be obscured by certain protective mechanisms. Sorcerers, you know ... Oh, I'm sorry, I didn't mean to generalise.",
	},
	[voc.DRUID] = {
		"I see you have red and blue pigment with you. Very good, that's a good start. ...",
		"If you now have a brush made from deer fur, you should be able to open the door to your friend's prison, which Sir Leonard has certainly sealed with magic. ...",
		"Just as you can write something with ink, you can also paint something with the colours and the proper brush. There is a chapter in the book where Joran and Yvette encounter a white deer. ...",
		"There you will surely find the fur you need to make the brush.",
	},
}

local function assigned(player, vocation)
	return player:getStorageValue(stage) == 7 and player:getVocation():getBaseId() == vocation and quest.data(player):get("met-quill") == true
end

local function finishTrial(player)
	quest.data(player):set("book-trial-ready", true)
	quest.syncBookJournal(player)
end

local function recordTask(player, key, index)
	local data = quest.data(player)
	data:set(key .. index, true)
	if data:get(key .. 1) and data:get(key .. 2) and data:get(key .. 3) then
		finishTrial(player)
		return true
	end
	return false
end

local function leaveBook(player)
	if player:teleportTo(Position(castleBook.x + 1, castleBook.y, castleBook.z)) then
		player:getPosition():sendMagicEffect(CONST_ME_OPENING_MAGIC_BOOK)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You are leaving the world of the written word.")
	end
end
quest.fixed(Position(32522, 32512, 8), 51528, leaveBook)

function quest.quill(player, word)
	local progress = player:getStorageValue(stage)
	local data = quest.data(player)
	if lore[word] then
		return lore[word]
	end
	if word == "return" and progress >= 7 then
		leaveBook(player)
		return "The pages are open when you are ready to return."
	end
	if progress == 8 then
		if not data:get("familiar-freed") then
			return "Use your vocation's tool on the seal inside Sir Leonard's chamber."
		end
		quest.advance(player, stage, 9)
		return "Your familiar is safe. Report back to Wyrdin in Edron."
	elseif progress < 7 or progress > 8 then
		return "Ask Wyrdin in Edron if you need help with the book."
	end
	if word ~= "mission" then
		return "Ask me about your {mission}."
	end
	local vocation = player:getVocation():getBaseId()
	if not missions[vocation] then
		return "Tell me about your vocation first."
	end
	if data:get("book-trial-ready") then
		return "You are prepared to free your familiar."
	end
	if not data:get("met-quill") then
		data:set("met-quill", true)
		quest.syncBookJournal(player)
		return missions[vocation]
	end
	if vocation == voc.KNIGHT then
		local kills = data:get("lion-hydras") or 0
		if kills >= 30 then
			finishTrial(player)
			return "I see, you have killed enough lion hydras. Now you are prepared to face Sir Leonard and free your familiar. You may also enter Emperor Kruzak's treasury now."
		end
		return string.format("You already killed %d of 30 lion hydras. Return to me once you have defeated enough lion hydras.", kills)
	end
	return missions[vocation]
end

local function enterBookWorld(player)
	local progress = player:getStorageValue(stage)
	if progress >= 10 or (progress >= 7 and player:getItemCount(bookmark) > 0) then
		if player:teleportTo(bookWorldEntry) then
			bookWorldEntry:sendMagicEffect(CONST_ME_OPENING_MAGIC_BOOK)
			local data = quest.data(player)
			if not data:get("entered-book") then
				data:set("entered-book", true)
				quest.syncBookJournal(player)
			end
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You are drawn into the pages of the book.")
		end
	elseif progress >= 7 then
		quest.warn(player, "You need your magic bookmark. Tell Wyrdin {lost bookmark} for a replacement.")
	else
		quest.warn(player, "The book remains closed. Speak to Wyrdin.")
	end
end
quest.fixed(castleBook, 50978, enterBookWorld)

local page = Action()
function page.onUse(player, item, fromPosition, target, toPosition)
	local id = item:getId()
	local book = pages[id]
	if toPosition ~= book[1] or not quest.at(book[1], book[2]) then
		return false
	end
	local data = quest.data(player)
	local required = id == 50981 and 6 or 5
	if item:getTopParent() ~= player or player:getStorageValue(stage) ~= required or data:get("placed-page-" .. id) then
		quest.warn(player, "This page cannot be placed now.")
	elseif item:remove(1) then
		data:set("placed-page-" .. id, true)
		toPosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		if id ~= 50981 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You put the page back into the book.")
		else
			quest.syncBookJournal(player)
			player:kv():remove("familiar-summon-time")
			if player:getFamiliarName() then
				player:dispellFamiliar()
			end
			player:say("You put the page back into the book. But some claws reach out of the book and pull your familiar into the pages.", TALKTYPE_MONSTER_SAY, false, player, toPosition)
		end
	end
	return true
end
page:id(50979, 50980, 50981)
page:register()

local shortcuts = {
	{ from = Position(32526, 32512, 8), id = 51624, to = Position(32527, 32513, 9) },
	{ from = Position(32526, 32512, 9), id = 51756, to = Position(32527, 32513, 8) },
	{ from = Position(32536, 32512, 8), id = 51625, to = Position(32551, 32596, 10) },
	{ from = Position(32552, 32595, 10), id = 51756, to = Position(32537, 32513, 8) },
	{ from = Position(32540, 32512, 8), id = 51626, to = Position(32584, 32559, 11) },
	{ from = Position(32585, 32558, 11), id = 51756, to = Position(32541, 32513, 8) },
	{ from = Position(32584, 32587, 11), id = 51528, to = Position(33185, 31795, 7) },
}
for _, route in ipairs(shortcuts) do
	quest.fixed(route.from, route.id, function(player)
		if quest.data(player):get("book-shortcuts") then
			quest.travel(player, route.to, CONST_ME_OPENING_MAGIC_BOOK)
		elseif route.id == 51756 then
			enterBookWorld(player)
		else
			quest.warn(player, "Save your familiar first.")
		end
	end)
end

local function inBook(pos)
	return pos.z >= 8 and pos.z <= 11 and pos.x >= 32514 and pos.x <= 32688 and pos.y >= 32507 and pos.y <= 32644
end

-- Only the map position and a generation are retained across the one-minute reset.
local resets = {}
local function scheduleReset(pos, original, changed)
	local key = pos.x .. ":" .. pos.y .. ":" .. pos.z .. ":" .. (changed or original)
	local token = systemTime()
	local attribute = changed and "book-reset" or "book-pen-respawn"
	resets[key] = token
	local holder = changed and quest.at(pos, changed) or Tile(pos):getGround()
	holder:setCustomAttribute(attribute, token)
	addEvent(function(x, y, z, generation)
		if resets[key] ~= generation then
			return
		end
		resets[key] = nil
		local at = Position(x, y, z)
		local tile = Tile(at)
		local current = tile and (changed and quest.at(at, changed) or tile:getGround())
		if not current or current:getCustomAttribute(attribute) ~= generation then
			return
		end
		current:removeCustomAttribute(attribute)
		if changed then
			current:transform(original)
		elseif not quest.at(at, original) then
			Game.createItem(original, 1, at)
		end
	end, 60000, pos.x, pos.y, pos.z, token)
end

local harvest = Action()
function harvest.onUse(player, item, pos)
	if not inBook(pos) or quest.at(pos, 50741) ~= item or player:getStorageValue(stage) < 7 then
		return false
	end
	local reward = player:addItem(51376, 1, false)
	if not reward then
		quest.warn(player, "Make room for a dip pen.")
	elseif not item:remove(1) then
		reward:remove(1)
	else
		scheduleReset(pos, 50741)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Here, dip pens grow like carrots from the parchment floor. And just like a carrot, one of them can be pulled out.")
	end
	return true
end
harvest:id(50741)
harvest:register()

local emberwingMin, emberwingMax = Position(32630, 32620, 11), Position(32638, 32624, 11)
local arrowMessage = "Just as you are writing down how you discover an arrow one materialises in your hand."
local drawings = {
	{ pos = Position(32541, 32512, 9), vocation = voc.PALADIN, id = 51381, message = "Just as you are writing down how you discover a bow one materialises in your hand." },
	{ pos = Position(32531, 32540, 9), vocation = voc.PALADIN, id = 51380, message = arrowMessage },
	{ pos = Position(32546, 32559, 9), vocation = voc.DRUID, id = 51511, message = "Just as you are writing down how Edala gives you the bandages, some materialise in your hand." },
}

local ticket = 51568
local function ticketArea(pos)
	return pos.z == 10 and pos.x >= 32585 and pos.x <= 32600 and pos.y >= 32564 and pos.y <= 32576
end

local function draw(player, pos, floor, id)
	local reward = 51236
	local message = "Just as you are writing down how you discover a torch one materialises in your hand."
	if pos:isInRange(emberwingMin, emberwingMax) and player:getPosition():isInRange(emberwingMin, emberwingMax) and player:getVocation():getBaseId() == voc.PALADIN and quest.data(player):get("familiar-seal") then
		reward, message = 51380, arrowMessage
	end
	for _, recipe in ipairs(drawings) do
		if pos.z == recipe.pos.z and pos:getDistance(recipe.pos) <= 3 and assigned(player, recipe.vocation) then
			reward, message = recipe.id, recipe.message
			break
		end
	end
	if ticketArea(pos) then
		if player:getItemCount(ticket) > 0 then
			quest.warn(player, "You already have a boat ticket.")
			return true
		end
		reward = ticket
		message = "Just as you are writing down how you buy a boat ticket, one materialises in your hand."
	end
	local result = player:addItem(reward, 1, false)
	if not result then
		quest.warn(player, "Make room in your backpack for the drawing.")
		return true
	end
	local drawing = math.random(50356, 50360)
	if drawing == id then
		drawing = drawing == 50360 and 50356 or drawing + 1
	end
	if not floor:transform(drawing) then
		result:remove(1)
		return true
	end
	scheduleReset(pos, id, drawing)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, message)
	return true
end

local rescues = {
	DRUID = {
		chest = Position(32576, 32621, 11),
		chestId = 12643,
		reward = 51754,
		effect = CONST_ME_OUTBURST_YELLOW,
		message = "With the colours you created in Edron and the brush you made from Alkestios' hair, you paint a handle on the door",
	},
	SORCERER = {
		chest = Position(32594, 32623, 11),
		chestId = 4077,
		reward = 51753,
		effect = CONST_ME_FIREATTACK,
		message = "You use the phoenix feather quill to write the opening spell on the door frame. The lock springs open.",
	},
	MONK = {
		chest = Position(32620, 32621, 11),
		chestId = 2478,
		reward = 51755,
		effect = CONST_ME_MELTING_CREAM,
		message = "You write down the insight you gained in the Blue Valley and from your conversation with Death on the door frame. Now you will be able to pass the door just as if it didn't exist.",
	},
	KNIGHT = {
		chest = Position(32546, 32623, 11),
		chestId = 30145,
		reward = 51751,
		effect = CONST_ME_HITAREA_RED,
		message = "With your ink-coated sword and the power of a lion-hydra slayer you destroy the wax seal that holds the door closed.",
	},
	PALADIN = {
		chest = Position(32637, 32621, 11),
		chestId = 23740,
		reward = 51752,
		effect = CONST_ME_HOLYAREA,
		message = "Now your new distance fighting technique pays off: After reading the holy writings of Getema you hit three symbols on the door simultaneously",
	},
}

local function ownsRoom(player, room)
	return player:getStorageValue(stage) >= 8 and quest.familiarRoom(player) == room
end

local function unlockSeal(player, item, pos)
	local room = quest.familiarRoom(player)
	local spec = room and rescues[room.vocation]
	if not spec or item:getId() ~= releaseTools[player:getVocation():getBaseId()] then
		return false
	end
	local seal = Position(room.x, 32625, 11)
	if pos ~= seal or not quest.at(seal, room.seal) or item:getTopParent() ~= player then
		return false
	end
	local data = quest.data(player)
	if not ownsRoom(player, room) or not data:get("book-trial-ready") then
		quest.warn(player, "Finish Quill's mission first.")
	elseif data:get("familiar-seal") then
		quest.warn(player, "You have already broken the seal.")
	elseif room.vocation == "PALADIN" and player:getItemCount(51380) < 3 then
		quest.warn(player, "You need at least three painted arrows.")
	else
		data:set("familiar-seal", true)
		seal:sendMagicEffect(spec.effect)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, spec.message)
	end
	return true
end

local pen = Action()
function pen.onUse(player, item, fromPosition, target, toPosition)
	if item:getId() == 51377 and toPosition == Position(32616, 32625, 11) then
		return unlockSeal(player, item, toPosition)
	end
	if not inBook(toPosition) or not target or not target:isItem() then
		return false
	end
	local id = target:getId()
	if quest.at(toPosition, id) ~= target then
		return false
	end
	if player:getStorageValue(stage) < 7 and not (item:getId() == 51377 and ticketArea(toPosition)) then
		return false
	end
	if item:getId() == 51376 then
		if id < 50629 or id > 50632 then
			return false
		end
		if item:transform(51377) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You take a little ink with the dip pen.")
		end
		return true
	end
	if id >= 50343 and id <= 50447 then
		if target:getCustomAttribute("book-reset") then
			quest.warn(player, "Someone has already drawn here.")
			return true
		end
		return draw(player, toPosition, target, id)
	end
	return false
end
pen:id(51376, 51377)
pen:register()

local candles = {
	{ id = 51633, pos = Position(32586, 32517, 11), message = "When you light the candles of the summoning circle, you are able to read the runes. But this is forbidden knowledge and it hurts." },
	{ id = 51631, pos = Position(32616, 32557, 11), message = "When you light the candles on the cage, you are able to read the spell in the notebook. But this is forbidden knowledge and it hurts." },
	{ id = 51629, pos = Position(32645, 32520, 11), message = "When you light the candles on the bookstand, you are able to read the spell in the book. But this is forbidden knowledge and it hurts." },
}

local torch = Action()
function torch.onUse(player, item, fromPosition, target, toPosition)
	if not inBook(toPosition) or player:getStorageValue(stage) < 7 then
		return false
	end
	for index, candle in ipairs(candles) do
		local object = toPosition == candle.pos and quest.at(candle.pos, candle.id)
		if object then
			if not assigned(player, voc.SORCERER) then
				return false
			end
			local data = quest.data(player)
			if data:get("book-candle-" .. index) then
				quest.warn(player, "You have already read this part of the spell.")
				return true
			end
			if object:transform(candle.id + 1) then
				scheduleReset(candle.pos, candle.id, candle.id + 1)
				if recordTask(player, "book-candle-", index) then
					data:set("book-seals", true)
				end
				player:addHealth(-math.floor(player:getHealth() * 0.49), COMBAT_UNDEFINEDDAMAGE)
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, candle.message)
			end
			return true
		end
	end
	local flower = quest.at(toPosition, 50611)
	if not flower or not flower:transform(51366) then
		return false
	end
	scheduleReset(toPosition, 50611, 51366)
	return true
end
torch:id(51236)
torch:register()

-- The floor change moves the player before the step-in callback runs.
local descent = MoveEvent()
function descent.onStepIn(creature, item, pos)
	local landing = creature:getPosition()
	if creature:isPlayer() and inBook(pos) and landing.x == pos.x and landing.z == pos.z + 1 and math.abs(landing.y - pos.y) <= 1 and quest.at(pos, 51366) then
		if pos == Position(32518, 32516, 8) then
			quest.data(creature):set("flower-1", true)
		elseif pos == Position(32544, 32609, 9) then
			quest.data(creature):set("flower-2", true)
		end
	end
	return true
end
descent:type("stepin")
descent:id(51366)
descent:register()

local archery = {
	{ from = Position(32542, 32527, 9), mark = 50644, to = Position(32542, 32522, 9), target = 51635 },
	{ from = Position(32537, 32540, 9), mark = 50645, to = Position(32531, 32540, 9), target = 51658 },
	{ from = Position(32553, 32542, 9), mark = 50646, to = Position(32553, 32537, 9), target = 51635 },
}
local bow = Action()
function bow.onUse(player, item, fromPosition, target, toPosition)
	if toPosition == Position(32633, 32625, 11) then
		return unlockSeal(player, item, toPosition)
	end
	for i, shot in ipairs(archery) do
		if toPosition == shot.to and quest.at(shot.to, shot.target) then
			if not assigned(player, voc.PALADIN) or player:getPosition() ~= shot.from or not quest.at(shot.from, shot.mark) then
				quest.warn(player, "Stand on the firing mark for this target.")
			elseif not player:removeItem(51380, 1) then
				quest.warn(player, "You need a painted arrow.")
			elseif math.random(100) <= 70 then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You hit the target")
				recordTask(player, "target-", i)
			else
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You miss the target. Try again.")
			end
			return true
		end
	end
	return false
end
bow:id(51381)
bow:allowFarUse(true)
bow:register()

local function hasTicket(player)
	if player:getItemCount(ticket) > 0 then
		return true
	end
	quest.warn(player, "You need a boat ticket. Write one with your inked pen on blank parchment.")
	return false
end

for _, pos in ipairs({ Position(32583, 32557, 11), Position(32584, 32557, 11) }) do
	quest.step(pos, 50649, function(player, previous)
		if player:getPosition() == pos and not hasTicket(player) then
			player:teleportTo(previous, true)
		end
	end)
end

quest.fixed(Position(32546, 32604, 10), 51567, function(player)
	if hasTicket(player) then
		quest.travel(player, Position(32622, 32586, 11))
	end
end)

local deer = Position(32548, 32565, 9)
for _, pos in ipairs({ Position(32532, 32553, 9), Position(32540, 32582, 9), Position(32517, 32576, 9) }) do
	quest.fixed(pos, 51417, function(player)
		if not assigned(player, voc.DRUID) or quest.data(player):get("book-trial-ready") then
			return
		end
		local parchment = quest.at(pos, 51417)
		local herb = player:addItem(51510, 1, false)
		if not herb then
			quest.warn(player, "Make room for the healing herbs.")
		elseif not parchment:transform(50404) then
			herb:remove(1)
		else
			scheduleReset(pos, 51417, 50404)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You rip open the parchment floor and discover some healing herbs in the grass underneath")
		end
	end)
end

local bandages = Action()
function bandages.onUse(player, item, fromPosition, target, toPosition)
	if not assigned(player, voc.DRUID) or item:getTopParent() ~= player or quest.data(player):get("book-trial-ready") then
		return false
	end
	if item:getId() == 51510 and target and target:isItem() and target:getId() == 51511 and target:getTopParent() == player then
		local count = target:getCustomAttribute("book-herbs") or 0
		if not item:remove(1) then
			return false
		end
		if count < 2 then
			target:setCustomAttribute("book-herbs", count + 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You saturate the bandages with the healing herbs. But you need some more herbs.")
		else
			target:removeCustomAttribute("book-herbs")
			target:transform(51512)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You saturate the bandages with the healing herbs. Now you can heal Alkestios.")
		end
		return true
	end
	if item:getId() == 51512 and toPosition == deer and quest.at(deer, 51492) and item:transform(51623) then
		quest.data(player):set("deer-fur-brush", true)
		finishTrial(player)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You bandage the hurt white deer Alkestios. In thanks he gives you a tuft of his fur which you use to create a brush.")
		return true
	end
	return false
end
bandages:id(51510, 51512)
bandages:register()

local conversation = {
	{ keyword = "death", reply = "Indeed. But do not fear me. I am not the enemy you expect. I am a companion, a {guide}, a transition." },
	{ keyword = "guide", reply = {
		"I am here to give you perspective. In your journey through Tibia, you have been confronted with darkness and loss. ...",
		"It is natural to fear death, the end of everything you know. But I am not the end. I am a {transition}.",
	} },
	{ keyword = "transition", reply = {
		"To something new. Life is a dance, and death is the turn that leads us in a new direction. Every ending is a new beginning, a blank slate, a chance for change. ...",
		"If you ask me the right questions, I can give you the insight you need to successfully complete your journey.",
	} },
	{ keyword = "loss", reply = "That is true, I take. But I also give something back: peace. Freedom from suffering and pain. And the memory of shared love will remain in your hearts forever." },
	{ keyword = "acceptance", reply = {
		"You can accept me by embracing life. By cherishing every moment, every encounter, every experience. By knowing that everything is fleeting, and that is precisely what makes it so precious. ...",
		"So hear my {advice}.",
	} },
	{
		keyword = "advice",
		reply = {
			"Live! Love! Laugh! Cry! Feel! Experience everything life has to offer with all your heart. And when your time comes, go with dignity and without fear. For I will be there to welcome you. ...",
			"Now go on. Your journey is not over. And remember: death is not the end of the story. It is only a chapter. *He turns away, but the conversation leaves you with new thoughts and a deeper understanding*",
		},
	},
}

function quest.death(player, word)
	if not assigned(player, voc.MONK) then
		return "The pages are quiet here."
	end
	local data = quest.data(player)
	local index = (data:get("death-conversation") or 0) + 1
	local line = conversation[index]
	if not line then
		return "Your journey is not over."
	end
	if word ~= line.keyword then
		return "Ask me about {" .. line.keyword .. "}."
	end
	data:set("death-conversation", index)
	if index == #conversation then
		data:set("book-meditation", true)
		finishTrial(player)
	end
	return line.reply
end

for _, door in ipairs({
	{ pos = Position(32546, 32588, 10), id = 51433, dx = 0, dy = -1 },
	{ pos = Position(32550, 32582, 10), id = 51436, dx = -1, dy = 0 },
}) do
	local function inside(pos)
		return (pos.x - door.pos.x) * door.dx + (pos.y - door.pos.y) * door.dy > 0
	end
	local function allowed(player, pos)
		return inside(pos) or (player:getStorageValue(stage) >= 7 and quest.data(player):get("book-trial-ready"))
	end
	quest.fixed(door.pos, door.id, function(player)
		if not allowed(player, player:getPosition()) then
			quest.warn(player, "Finish your mission before entering the treasury.")
			return
		end
		local closed = quest.at(door.pos, door.id)
		if closed and closed:transform(door.id + 1) and not player:teleportTo(door.pos, true) then
			closed:transform(door.id)
		end
	end)
	local enter = MoveEvent()
	function enter.onStepIn(creature, item, pos, previous)
		if creature:isPlayer() and creature:getPosition() == door.pos and quest.at(door.pos, door.id + 1) and not allowed(creature, previous) then
			creature:teleportTo(previous, true)
			quest.warn(creature, "Finish your mission before entering the treasury.")
			return false
		end
		return true
	end
	enter:type("stepin")
	enter:position(door.pos)
	enter:register()
	local leave = MoveEvent()
	function leave.onStepOut()
		local opened = quest.at(door.pos, door.id + 1)
		if opened and Tile(door.pos):getCreatureCount() == 0 then
			opened:transform(door.id)
		end
		return true
	end
	leave:type("stepout")
	leave:position(door.pos)
	leave:register()
end

local function registerPortal(x, y, onStep)
	for _, quadrant in ipairs({ { 0, 0, 50672 }, { 1, 0, 50673 }, { 0, 1, 50670 }, { 1, 1, 50671 } }) do
		local tile = Position(x + quadrant[1], y + quadrant[2], 11)
		quest.step(tile, quadrant[3], function(player, previous)
			if player:getPosition() == tile then
				onStep(player, previous)
			end
		end)
	end
end

quest.fixed(Position(32620, 32588, 11), 51565, function(player)
	quest.travel(player, Position(32546, 32603, 10))
end)

registerPortal(32630, 32560, function(player, previous)
	if not quest.start(player, "leonard") then
		if previous.z == 11 and previous.x >= 32630 and previous.x <= 32631 and previous.y >= 32560 and previous.y <= 32561 then
			previous = Position(32631, 32559, 11)
		end
		player:teleportTo(previous, true)
	end
end)
registerPortal(32667, 32555, function(player)
	quest.leave(player, "leonard")
end)
function quest.canRescue(player, name)
	local room = quest.familiarRoom(player)
	return room and room.name == name and player:getStorageValue(stage) == 8 and quest.data(player):get("familiar-seal") and not quest.data(player):get("familiar-freed")
end

local function saveFamiliar(player, name)
	if not quest.canRescue(player, name) then
		return false
	end
	local data = quest.data(player)
	data:set("familiar-freed", true)
	data:set("book-shortcuts", true)
	quest.advance(player, stage, 9)
	return true
end

local rescueDialogue = {
	{ keyword = "experience", reply = "Those lion knights ... knight lions? Well, those crusaders ... They just grabbed me and dragged me here. They said I would make a good servant. And they have a sinister {plan}." },
	{ keyword = "plan", reply = "Well, I heard Sir Leonard talking to someone. Unfortunately I couldn't see the other person. But Sir Leonard said they would change Tibia forever and usher in a new era of {darkness}." },
	{ keyword = "darkness", reply = "I am sorry, I was not able to learn more about their plans. But I will help you as best I can to thwart them once we find out what they are up to. And thank you again for {saving} me!" },
	{ keyword = "saving", reply = "I'm more than happy, my friend! Let's get out of here and rid this world of evil. Together. Today we have won a victory, but tomorrow another battle awaits us" },
}

function quest.rescueDialogue(handler, npc, player, word)
	local id = player:getId()
	local index = (handler:getTopic(id) or 0) + 1
	local line = rescueDialogue[index]
	if not line or line.keyword ~= word then
		return false
	end
	if index == #rescueDialogue and not saveFamiliar(player, npc:getName()) then
		return false
	end
	handler:setTopic(id, index)
	local reply = line.reply
	if index == #rescueDialogue and npc:getName() ~= "Skullfrost" then
		reply = "I'm more than happy, my friend! Let's get out of here. I will follow you."
	end
	handler:say(reply, npc, player)
	return true
end

local function registerRescue(room, spec)
	local seal = Position(room.x, 32625, 11)
	quest.fixed(seal, room.seal, function(player)
		local pos = player:getPosition()
		if not ownsRoom(player, room) or not quest.data(player):get("familiar-seal") then
			quest.warn(player, "Break the seal with your vocation's tool first.")
		elseif math.abs(pos.y - seal.y) == 1 then
			player:teleportTo(Position(seal.x, 2 * seal.y - pos.y, seal.z), true)
		end
	end)

	quest.fixed(spec.chest, spec.chestId, function(player)
		if not ownsRoom(player, room) or not quest.data(player):get("familiar-seal") then
			quest.warn(player, "Break the seal first.")
		elseif quest.data(player):get("familiar-figurine") then
			quest.warn(player, "You already claimed your figurine.")
		elseif quest.give(player, spec.reward, "familiar-figurine") then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a " .. room.name:lower() .. " figurine.")
		end
	end)
end

local sealTools = Action()
function sealTools.onUse(player, item, fromPosition, target, toPosition)
	return unlockSeal(player, item, toPosition)
end
sealTools:id(51440, 51439, 51623)
sealTools:register()

for _, room in ipairs(quest.familiarRooms) do
	registerPortal(room.x - 2, 32631, function(player)
		if ownsRoom(player, room) and quest.data(player):get("familiar-freed") then
			if quest.travel(player, Position(32617, 32545, 11)) then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You escape with your familiar.")
			end
		else
			quest.warn(player, "Save " .. room.name .. " before leaving.")
		end
	end)
	registerRescue(room, rescues[room.vocation])
end

local trialKills
