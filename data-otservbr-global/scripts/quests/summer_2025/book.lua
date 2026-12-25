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
local preparation = {
	[voc.KNIGHT] = 51440,
	[voc.PALADIN] = 51441,
	[voc.SORCERER] = 51439,
	[voc.DRUID] = 51079,
	[voc.MONK] = 51376,
}
local releaseTools = {
	[voc.KNIGHT] = 51440,
	[voc.PALADIN] = 51381,
	[voc.DRUID] = 51623,
	[voc.SORCERER] = 51439,
	[voc.MONK] = 51377,
}

function quest.phillip(player)
	local progress = player:getStorageValue(stage)
	if progress < 1 then
		if not player:isPremium() or player:getLevel() < 200 or not player:getFamiliarName() then
			return "I need a premium adventurer of level 200 who can summon a familiar."
		end
		quest.advance(player, stage, 1)
		return "An illustrated book tore open and something escaped. Follow the ink trail to the cellar in northern Carlin. Step into the large ink stain to find Inkwing."
	elseif progress == 1 then
		return "Follow the ink trail to the cellar and defeat Inkwing."
	elseif progress == 2 then
		quest.advance(player, stage, 3)
		return "Tell Wyrdin at the Ivory Towers in Edron about the book. He may know how to close it."
	end
	return "Wyrdin is investigating the book in Edron."
end

quest.fixed(Position(33274, 31835, 9), 5113, function(player)
	if player:getPosition().x > 33274 then
		quest.travel(player, Position(33273, 31835, 9))
	elseif player:getStorageValue(stage) >= 4 then
		quest.travel(player, Position(33275, 31835, 9))
	else
		player:sendCancelMessage("Speak to Wyrdin about the missing pages before entering.")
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
			player:sendCancelMessage("Speak to Wyrdin about the missing pages first.")
		elseif progress > 5 or quest.data(player):get("placed-page-" .. source.id) then
			player:sendCancelMessage("You have already returned this page.")
		elseif player:getItemCount(source.id) > 0 then
			player:sendCancelMessage("You already carry this page.")
		elseif not player:addItem(source.id, 1, false) then
			player:sendCancelMessage("Make room in your backpack for the page.")
		end
	end)
end

function quest.wyrdin(player, word)
	local progress = player:getStorageValue(stage)
	local data = quest.data(player)
	if progress >= 7 and word == "bookmark" then
		if player:getItemCount(50975) == 0 and not player:addItem(50975, 1, false) then
			return "Make room for a new bookmark."
		end
		return "Use the bookmark to reopen the book at the castle."
	end
	if progress < 3 then
		return "Ask Phillip in Carlin about the book."
	elseif progress == 3 then
		quest.advance(player, stage, 4)
		return "Search the Crumbling Caverns. Look in a dead tree, a stump and a cluster of mushrooms for the three missing pages."
	elseif progress == 4 then
		for _, source in ipairs(cavePages) do
			if player:getItemCount(source.id) == 0 then
				return "Find all three pages in the Crumbling Caverns and bring them here."
			end
		end
		quest.advance(player, stage, 5)
		return "Return page A to the book in the south tower, page B to the book in the central tower, then page C to the book in the Edron castle library."
	elseif progress == 5 then
		return "Return the two Ivory Towers pages before approaching the castle library book."
	elseif progress == 6 then
		local vocation = player:getVocation():getBaseId()
		local item = preparation[vocation]
		if vocation == voc.KNIGHT and player:getItemCount(item) == 0 then
			return "Coat a sword with an inkwell and bring it back to me."
		elseif vocation == voc.PALADIN and player:getItemCount(item) == 0 then
			return "Ask Quentin in the Thais temple about the holy text of Getema."
		elseif vocation == voc.SORCERER and player:getItemCount(item) == 0 then
			return "Collect a phoenix feather quill below Pydar's bridge in Kazordoon."
		elseif vocation == voc.DRUID then
			if not quest.give(player, item, "book-preparation-" .. vocation) or not quest.give(player, 51078, "book-preparation-red") then
				return "Make room for both pigments."
			end
		end
		if not quest.give(player, 50975, "book-bookmark") then
			return "Make room for the bookmark."
		end
		quest.advance(player, stage, 7)
		return "The book has taken your familiar. Use the book in the castle library to enter it. Find Quill inside."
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
	if player:getItemCount(51376) == 0 and player:getItemCount(51377) == 0 and not player:addItem(51376, 1, false) then
		return "Make room for a dip pen."
	end
	data:set("met-quill", true)
	return "Fill your pen at one of the ink stains in the first chapter. Write on the parchment, burn the two fire flowers with a painted torch, then use a paper boat. Your journal follows the story through four chapters."
end

quest.fixed(castleBook, 50978, function(player)
	if player:getStorageValue(stage) >= 7 and player:getItemCount(50975) > 0 then
		quest.travel(player, bookWorldEntry)
	else
		player:sendCancelMessage("The book remains closed. Speak to Wyrdin.")
	end
end)

local page = Action()
function page.onUse(player, item, fromPosition, target, toPosition)
	local id = item:getId()
	local book = pages[id]
	if toPosition ~= book[1] or not quest.at(book[1], book[2]) then
		return false
	end
	local data = quest.data(player)
	if player:getStorageValue(stage) ~= 5 or data:get("placed-page-" .. id) then
		player:sendCancelMessage("This page cannot be placed now.")
	elseif id == 50981 and (not data:get("placed-page-50979") or not data:get("placed-page-50980")) then
		player:sendCancelMessage("Place both pages in the Ivory Towers first.")
	elseif item:remove(1) then
		data:set("placed-page-" .. id, true)
		toPosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		if id == 50981 then
			for _, summon in ipairs(player:getSummons()) do
				local familiar = player:getFamiliarName()
				if familiar and summon:getName():lower() == familiar:lower() then
					summon:remove()
				end
			end
			quest.advance(player, stage, 6)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Ink spills out of the book and drags your familiar into the page.")
		end
	end
	return true
end
page:id(50979, 50980, 50981)
page:register()

function quest.quentin(player)
	local progress = player:getStorageValue(stage)
	if player:getVocation():getBaseId() ~= voc.PALADIN or progress < 6 then
		return "Quentin shares the writings with paladins who are preparing to enter the book."
	end
	if player:getItemCount(51441) == 0 and not player:addItem(51441, 1, false) then
		return "Make room to carry the writings."
	end
	return "Take the writings of Getema to Wyrdin. Keep them with you inside the book."
end

local inkwell = Action()
function inkwell.onUse(player, item, fromPosition, target)
	if player:getStorageValue(stage) < 6 or player:getVocation():getBaseId() ~= voc.KNIGHT or not target or not target:isItem() or target:getId() ~= 3264 or target:getTopParent() ~= player then
		return false
	end
	if item:remove(1) then
		target:transform(51440)
	end
	return true
end
inkwell:id(3509)
inkwell:register()

quest.fixed(Position(32630, 31884, 11), 7062, function(player)
	if player:getStorageValue(stage) >= 6 and player:getVocation():getBaseId() == voc.SORCERER and player:getItemCount(51439) == 0 then
		if not player:addItem(51439, 1, false) then
			player:sendCancelMessage("Make room for the phoenix feather quill.")
		end
	end
end)

local chapterReturns = {
	Position(32526, 32512, 9),
	Position(32552, 32595, 10),
	Position(32585, 32558, 11),
}
for _, pos in ipairs(chapterReturns) do
	quest.fixed(pos, 51756, function(player)
		quest.travel(player, bookWorldEntry)
	end)
end

local function inBook(pos)
	return pos.z >= 8 and pos.z <= 11 and pos.x >= 32514 and pos.x <= 32688 and pos.y >= 32507 and pos.y <= 32644
end

local ink = { [50356] = true, [50344] = true, [51489] = true }
local pen = Action()
function pen.onUse(player, item, fromPosition, target, toPosition)
	if not inBook(toPosition) or player:getStorageValue(stage) < 7 or not quest.data(player):get("met-quill") then
		return false
	end
	if item:getId() == 51376 then
		if not target or not target:isItem() or not ink[target:getId()] or not quest.at(toPosition, target:getId()) then
			return false
		end
		item:transform(51377)
		return true
	end
	local reward = 51236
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
	if not target or not target:isItem() or not quest.at(toPosition, target:getId()) then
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

local flowers = {
	{ pos = Position(32518, 32516, 8), land = Position(32518, 32515, 9) },
	{ pos = Position(32544, 32609, 9), land = Position(32544, 32608, 10) },
}
local torch = Action()
function torch.onUse(player, item, fromPosition, target, toPosition)
	for i, flower in ipairs(flowers) do
		if toPosition == flower.pos and quest.at(flower.pos, 50611) then
			local data = quest.data(player)
			if player:getStorageValue(stage) < 7 or not data:get("met-quill") or (i == 2 and not data:get("flower-1")) then
				player:sendCancelMessage("Follow Quill's instructions and use the first fire flower before descending again.")
			elseif quest.travel(player, flower.land) then
				data:set("flower-" .. i, true)
			end
			return true
		end
	end
	return false
end
torch:id(51236)
torch:register()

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
				player:sendCancelMessage("Stand on the firing seal for this target.")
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
		player:sendCancelMessage("Write a ticket with your inked pen near this boat first.")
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
				player:sendCancelMessage("Make room for the painted healing herb.")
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
			player:sendCancelMessage("You need three painted healing herbs to soak the bandages.")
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
		player:sendCancelMessage("Complete Quill's trial for your vocation before entering.")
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
		player:sendCancelMessage("The seal responds to the instrument you used in Quill's trial.")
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
		player:sendCancelMessage("You need premium access and the Illuminator outfit.")
		return true
	end
	local data = quest.data(player)
	local addon = item:getId() == 51656 and 1 or 2
	local key = "illuminator-addon-" .. addon
	if data:get(key) then
		player:sendCancelMessage("Your robes already have this adornment.")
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
