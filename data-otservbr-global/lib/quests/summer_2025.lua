SummerQuests = {}
local quest = SummerQuests
quest.book = Storage.Quest.U15_10.BetweenTheLines
quest.tusks = Storage.Quest.U15_10.BloodyTusks
quest.tusksJournal = Storage.Quest.U15_10.BloodyTusksJournal

function quest.data(player)
	return player:kv():scoped("summer-2025")
end

-- Keep the original stages used by doors and levers. The journal also records
-- conversations that occur between two stages.
local journalByStage = { 1, 4, 5, 7, 9, 9, 10, 11, 13, 15, 16 }
local conversations = {
	[1] = { { "into-the-grave", 2 }, { "sent-to-spirit", 3 } },
	[3] = { { "bloodbath", 6 } },
	[4] = { { "breaking-in", 8 } },
	[8] = { { "shaman", 12 } },
	[9] = { { "father-of-vampires", 14 } },
}

function quest.syncTusksJournal(player)
	local stage = player:getStorageValue(quest.tusks)
	local entry = journalByStage[stage]
	if not entry then
		return
	end
	if conversations[stage] then
		local data = quest.data(player)
		for _, milestone in ipairs(conversations[stage]) do
			if data:get(milestone[1]) then
				entry = milestone[2]
			end
		end
	end
	if player:getStorageValue(quest.tusksJournal) < entry then
		player:setStorageValue(quest.tusksJournal, entry)
	end
end

function quest.tusksConversation(player, key)
	quest.data(player):set(key, true)
	quest.syncTusksJournal(player)
end

-- Each illustrated prison has its own seal, familiar and return portal.
quest.familiarRooms = {
	{ name = "Skullfrost", vocation = "KNIGHT", x = 32549, look = 991, seal = 51621 },
	{ name = "Grovebeast", vocation = "DRUID", x = 32572, look = 993, seal = 51622 },
	{ name = "Thundergiant", vocation = "SORCERER", x = 32597, look = 994, seal = 51621 },
	{ name = "Omniphant", vocation = "MONK", x = 32616, look = 1818, seal = 51622 },
	{ name = "Emberwing", vocation = "PALADIN", x = 32633, look = 992, seal = 51622 },
}

function quest.familiarRoom(player)
	local vocation = player:getVocation():getBaseId()
	for _, room in ipairs(quest.familiarRooms) do
		if VOCATION.BASE_ID[room.vocation] == vocation then
			return room
		end
	end
end

function quest.familiarCaptured(player)
	local stage = player:getStorageValue(quest.book)
	if stage < 6 or stage >= 9 then
		return false
	end
	local data = quest.data(player)
	return (stage >= 7 or data:get("placed-page-50981") == true) and not data:get("familiar-freed")
end

function quest.syncBookJournal(player)
	local stage = player:getStorageValue(quest.book)
	local entry = stage
	if stage >= 7 then
		local data = quest.data(player)
		if stage >= 10 then
			entry = 45
		elseif stage == 9 then
			entry = 44
		elseif stage >= 8 or data:get("book-trial-ready") then
			entry = 43
		elseif data:get("met-quill") then
			entry = 12 + math.min(30, data:get("lion-hydras") or 0)
		elseif data:get("entered-book") then
			entry = 11
		else
			entry = 10
		end
	elseif stage == 6 then
		local data = quest.data(player)
		if data:get("book-prepared") then
			entry = 9
		elseif data:get("wyrdin-preparation") then
			entry = 8
		elseif data:get("placed-page-50981") then
			entry = 7
		end
	end
	local storage = Storage.Quest.U15_10.BetweenTheLinesJournal
	if player:getStorageValue(storage) < entry then
		player:setStorageValue(storage, entry)
	end
end

function quest.advance(player, storage, stage)
	if player:getStorageValue(storage) < stage then
		player:setStorageValue(storage, stage)
	end
	if storage == quest.book then
		quest.syncBookJournal(player)
	elseif storage == quest.tusks then
		quest.syncTusksJournal(player)
	end
end

quest.academyDoor = Position(33274, 31835, 9)
function quest.academyAccess(player, from)
	return from.x > quest.academyDoor.x or player:getStorageValue(quest.book) >= 4
end

function quest.at(pos, id)
	local tile = Tile(pos)
	if not tile then
		return nil
	end
	local ground = tile:getGround()
	return ground and ground:getId() == id and ground or tile:getItemById(id)
end

function quest.warn(player, message)
	if type(message) == "number" then
		message = Game.getReturnMessage(message)
	end
	player:sendCancelMessage(message)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, message)
end

function quest.travel(player, pos, effect)
	if player:teleportTo(pos) then
		pos:sendMagicEffect(effect or CONST_ME_TELEPORT)
		return true
	end
	quest.warn(player, RETURNVALUE_NOTPOSSIBLE)
	return false
end

function quest.give(player, id, key)
	local data = quest.data(player)
	if data:get(key) then
		return true
	end
	if not player:addItem(id, 1, false) then
		quest.warn(player, "Make room in your backpack and try again.")
		return false
	end
	data:set(key, true)
	return true
end

function quest.fixed(pos, id, callback)
	local action = Action()
	function action.onUse(player, item, fromPosition)
		if fromPosition ~= pos or not quest.at(pos, id) then
			return false
		end
		callback(player)
		return true
	end
	action:position(pos)
	action:register()
end

function quest.step(pos, id, callback)
	local movement = MoveEvent()
	function movement.onStepIn(creature, item, position, previous)
		if creature:isPlayer() and quest.at(pos, id) then
			callback(creature, previous)
		end
		return true
	end
	movement:type("stepin")
	movement:position(pos)
	movement:register()
end
