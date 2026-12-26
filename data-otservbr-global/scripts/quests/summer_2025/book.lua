local quest = SummerQuests
local stage = quest.book
local voc = VOCATION.BASE_ID
local bookWorldEntry = Position(32541, 32520, 8)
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
	elseif progress == 9 then
		if not quest.give(player, 51749, "book-painting") then
			return "Make room for this painting before you go."
		end
		player:addOutfit(1860)
		player:addOutfit(1861)
		player:addAchievement("Power of Words")
		quest.advance(player, stage, 10)
		return "You brought your familiar home. Take this painting and the robes of an Illuminator. Ask me about the {paintings} if you want to recover our stolen supplies."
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

function quest.quill(player, word)
	local progress = player:getStorageValue(stage)
	local data = quest.data(player)
	if word == "return" and progress >= 7 then
		quest.travel(player, Position(33186, 31794, 7))
		return "The pages are open when you are ready to return."
	end
	if progress == 8 then
		if not data:get("familiar-freed") then
			return "Use your vocation's tool on the seal inside Sir Leonard's chamber."
		end
		local reward = ({ [voc.KNIGHT] = 51751, [voc.PALADIN] = 51752, [voc.SORCERER] = 51753, [voc.DRUID] = 51754, [voc.MONK] = 51755 })[player:getVocation():getBaseId()]
		if not reward or not quest.give(player, reward, "familiar-figurine") then
			return "Make room for your familiar's figurine."
		end
		quest.advance(player, stage, 9)
		return "Your familiar is safe. Report back to Wyrdin in Edron."
	elseif progress < 7 or progress > 8 then
		return "Ask Wyrdin in Edron if you need help with the book."
	end
	data:set("met-quill", true)
	return "Pull a dip pen out of the parchment floor. Dip it in ink and write on blank parchment to create a painted torch. Use the torch on a fire flower, then step into the hole."
end

local function enterBookWorld(player)
	local progress = player:getStorageValue(stage)
	if progress >= 10 or (progress >= 7 and player:getItemCount(bookmark) > 0) then
		quest.travel(player, bookWorldEntry)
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

local chapterReturns = {
	Position(32526, 32512, 9),
	Position(32552, 32595, 10),
	Position(32585, 32558, 11),
}
for _, pos in ipairs(chapterReturns) do
	quest.fixed(pos, 51756, enterBookWorld)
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

local pen = Action()
function pen.onUse(player, item, fromPosition, target, toPosition)
	if not inBook(toPosition) or player:getStorageValue(stage) < 7 or not target or not target:isItem() then
		return false
	end
	local id = target:getId()
	if quest.at(toPosition, id) ~= target then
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
		local torch = player:addItem(51236, 1, false)
		if not torch then
			quest.warn(player, "Make room for the painted torch.")
			return true
		end
		local drawing = math.random(50356, 50360)
		if drawing == id then
			drawing = drawing == 50360 and 50356 or drawing + 1
		end
		if not target:transform(drawing) then
			torch:remove(1)
			return true
		end
		scheduleReset(toPosition, id, drawing)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Just as you are writing down how you discover a torch one materialises in your hand.")
		return true
	end
	local reward
	local vocation = player:getVocation():getBaseId()
	if toPosition.z == 9 and vocation == voc.PALADIN then
		if toPosition:getDistance(Position(32538, 32515, 9)) <= 2 then
			reward = 51381
		elseif toPosition:getDistance(Position(32537, 32541, 9)) <= 2 then
			reward = 51380
		end
	elseif toPosition.z == 9 and vocation == voc.DRUID and toPosition:getDistance(Position(32548, 32565, 9)) <= 4 then
		reward = 51511
	elseif toPosition.z == 10 and toPosition:getDistance(Position(32546, 32603, 10)) <= 3 then
		reward = 51568
	end
	if not reward or not quest.data(player):get("met-quill") then
		return false
	end
	if reward == 51380 then
		if player:getItemCount(reward) < 3 then
			player:addItem(reward, 3 - player:getItemCount(reward), false)
		end
	elseif player:getItemCount(reward) == 0 then
		player:addItem(reward, 1, false)
	end
	return true
end
pen:id(51376, 51377)
pen:register()

local torch = Action()
function torch.onUse(player, item, fromPosition, target, toPosition)
	if not inBook(toPosition) or player:getStorageValue(stage) < 7 then
		return false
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
	for i, shot in ipairs(archery) do
		if toPosition == shot.to and quest.at(shot.to, shot.target) then
			local data = quest.data(player)
			if player:getStorageValue(stage) ~= 7 or player:getPosition() ~= shot.from or not quest.at(shot.from, shot.mark) or not data:get("flower-1") then
				quest.warn(player, "Stand on the firing seal for this target.")
			elseif not data:get("target-" .. i) and player:removeItem(51380, 1) then
				data:set("target-" .. i, true)
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The painted arrow finds its mark.")
			end
			return true
		end
	end
	return false
end
bow:id(51381)
bow:allowFarUse(true)
bow:register()

quest.fixed(Position(32546, 32604, 10), 51567, function(player)
	local data = quest.data(player)
	if player:getStorageValue(stage) < 7 or not data:get("flower-2") or player:getItemCount(51568) == 0 then
		quest.warn(player, "Write a ticket with your inked pen near this boat first.")
	elseif quest.travel(player, Position(32622, 32586, 11)) then
		data:set("chapter-four", true)
	end
end)

local deer = Position(32548, 32565, 9)
for i, blossom in ipairs({ { 32529, 32563 }, { 32536, 32572 }, { 32529, 32579 } }) do
	quest.fixed(Position(blossom[1], blossom[2], 9), 50876, function(player)
		local data = quest.data(player)
		if player:getStorageValue(stage) == 7 and player:getVocation():getBaseId() == voc.DRUID and data:get("flower-1") and player:getItemCount(51510) < 3 and player:getItemCount(51512) == 0 and not data:get("deer-fur-brush") and (data:get("healing-herb-" .. i) or 0) <= os.time() then
			if player:addItem(51510, 1, false) then
				data:set("healing-herb-" .. i, os.time() + 30)
			else
				quest.warn(player, "Make room for the painted healing herb.")
			end
		end
	end)
end

local bandages = Action()
function bandages.onUse(player, item, fromPosition, target, toPosition)
	if player:getStorageValue(stage) ~= 7 or player:getVocation():getBaseId() ~= voc.DRUID or not quest.data(player):get("flower-1") then
		return false
	end
	if item:getId() == 51510 and target and target:isItem() and target:getId() == 51511 and target:getTopParent() == player then
		if player:removeItem(51510, 3) then
			target:transform(51512)
		else
			quest.warn(player, "You need three painted healing herbs to soak the bandages.")
		end
		return true
	end
	if item:getId() == 51512 and toPosition == deer and quest.at(deer, 51492) then
		if not quest.data(player):get("deer-fur-brush") and quest.give(player, 51623, "deer-fur-brush") then
			item:remove(1)
			deer:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		end
		return true
	end
	return false
end
bandages:id(51510, 51512)
bandages:register()

function quest.death(player, word)
	local data = quest.data(player)
	if player:getStorageValue(stage) ~= 7 or player:getVocation():getBaseId() ~= voc.MONK or not data:get("flower-2") then
		return "The pages are quiet here."
	end
	if word == "loss" then
		data:set("book-loss", true)
		return "Loss is part of every life. What do you know of {acceptance}?"
	elseif word == "acceptance" and data:get("book-loss") then
		data:set("book-meditation", true)
		return "You can make peace with a loss without forgetting who was lost."
	end
	return "Tell me what you know of {loss}."
end
quest.fixed(Position(32586, 32517, 11), 51633, function(player)
	if player:getStorageValue(stage) == 7 and player:getVocation():getBaseId() == voc.SORCERER and quest.data(player):get("chapter-four") then
		quest.data(player):set("book-seals", true)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The book teaches you how to unseal painted doors.")
	end
end)

local function bookTrial(player, data)
	local vocation = player:getVocation():getBaseId()
	local tool = releaseTools[vocation]
	if not tool or player:getItemCount(tool) == 0 then
		return false
	end
	if vocation == voc.KNIGHT then
		return (data:get("lion-hydras") or 0) >= 30
	elseif vocation == voc.PALADIN then
		return data:get("target-1") and data:get("target-2") and data:get("target-3")
	elseif vocation == voc.SORCERER then
		return data:get("book-seals")
	elseif vocation == voc.MONK then
		return data:get("book-meditation")
	end
	return true
end

local function registerPortal(x, y, onStep)
	for _, quadrant in ipairs({ { 0, 0, 50672 }, { 1, 0, 50673 }, { 0, 1, 50670 }, { 1, 1, 50671 } }) do
		quest.step(Position(x + quadrant[1], y + quadrant[2], 11), quadrant[3], onStep)
	end
end

quest.fixed(Position(32620, 32588, 11), 51565, function(player)
	if quest.data(player):get("chapter-four") then
		quest.travel(player, Position(32546, 32603, 10))
	end
end)

registerPortal(32630, 32560, function(player)
	local data = quest.data(player)
	local progress = player:getStorageValue(stage)
	if progress == 8 and not data:get("familiar-freed") then
		quest.travel(player, Position(32549, 32626, 11))
	elseif progress == 7 and data:get("chapter-four") and bookTrial(player, data) then
		quest.start(player, "leonard")
	else
		quest.warn(player, "Complete Quill's trial for your vocation before entering.")
	end
end)
registerPortal(32667, 32555, function(player)
	quest.leave(player, "leonard")
end)
registerPortal(32547, 32631, function(player)
	if player:getStorageValue(stage) >= 8 then
		quest.travel(player, Position(32540, 32574, 11))
	end
end)

quest.fixed(Position(32549, 32625, 11), 51621, function(player)
	local data = quest.data(player)
	if player:getStorageValue(stage) == 8 and bookTrial(player, data) and (player:getVocation():getBaseId() ~= voc.PALADIN or player:getItemCount(51380) >= 3) then
		if quest.travel(player, Position(32549, 32624, 11)) then
			data:set("familiar-seal", true)
		end
	else
		quest.warn(player, "The seal responds to the instrument you used in Quill's trial.")
	end
end)

function quest.familiar(player)
	if player:getStorageValue(stage) == 8 and quest.data(player):get("familiar-seal") then
		quest.data(player):set("familiar-freed", true)
		quest.travel(player, Position(32540, 32574, 11))
		return "You broke the seal. Tell Quill that I am coming home."
	end
	return "The seal must be broken first."
end

local trialKills = EventCallback("SummerBookTrialKills")
function trialKills.playerOnKill(player, monster)
	local progress = player:getStorageValue(stage)
	local pos = monster:getPosition()
	local data = quest.data(player)
	local name = monster:getName()
	if progress == 7 and name == "Lion Hydra" and pos.z == 10 and inBook(pos) and data:get("flower-2") and player:getVocation():getBaseId() == voc.KNIGHT then
		data:set("lion-hydras", math.min(30, (data:get("lion-hydras") or 0) + 1))
	end
end
trialKills:register()

quest.fixed(Position(32314, 32855, 6), 51607, function(player)
	quest.start(player, "tropical")
end)
quest.fixed(Position(32314, 32856, 6), 51608, function(player)
	quest.start(player, "tropical")
end)
local paintings = {
	{ 32999, 32033, 3, 51601, "mariner" },
	{ 32999, 32034, 3, 51602, "mariner" },
	{ 32999, 32033, 4, 51603, "mariner" },
	{ 32999, 32034, 4, 51604, "mariner" },
	{ 32821, 31221, 5, 51597, "archivist" },
	{ 32822, 31221, 5, 51598, "archivist" },
	{ 32821, 31221, 6, 51599, "archivist" },
	{ 32822, 31221, 6, 51600, "archivist" },
}
for _, painting in ipairs(paintings) do
	quest.fixed(Position(painting[1], painting[2], painting[3]), painting[4], function(player)
		quest.start(player, painting[5])
	end)
end

local accessories = Action()
function accessories.onUse(player, item)
	if player:getStorageValue(stage) < 10 or not player:isPremium() then
		quest.warn(player, "You need premium access and the Illuminator outfit.")
		return true
	end
	local data = quest.data(player)
	local addon = item:getId() == 51656 and 1 or 2
	local key = "illuminator-addon-" .. addon
	if data:get(key) then
		quest.warn(player, "Your robes already have this adornment.")
	elseif item:remove(1) then
		player:addOutfitAddon(1860, addon)
		player:addOutfitAddon(1861, addon)
		data:set(key, true)
		if data:get("illuminator-addon-1") and data:get("illuminator-addon-2") then
			player:addAchievement("Illuminator")
		end
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You adorn your Illuminator robes.")
	end
	return true
end
accessories:id(51656, 51657)
accessories:register()
