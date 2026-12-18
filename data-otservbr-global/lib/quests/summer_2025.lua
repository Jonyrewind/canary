SummerQuests = {}
local quest = SummerQuests
quest.book = Storage.Quest.U15_10.BetweenTheLines
quest.tusks = Storage.Quest.U15_10.BloodyTusks

function quest.data(player)
	return player:kv():scoped("summer-2025")
end

function quest.advance(player, storage, stage)
	if player:getStorageValue(storage) < stage then
		player:setStorageValue(storage, stage)
	end
end

function quest.at(pos, id)
	local tile = Tile(pos)
	if not tile then
		return nil
	end
	local ground = tile:getGround()
	return ground and ground:getId() == id and ground or tile:getItemById(id)
end

function quest.travel(player, pos)
	if player:teleportTo(pos) then
		pos:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end
	player:sendCancelMessage(RETURNVALUE_NOTPOSSIBLE)
	return false
end

function quest.give(player, id, key)
	local data = quest.data(player)
	if data:get(key) then
		return true
	end
	if not player:addItem(id, 1, false) then
		player:sendCancelMessage("Make room in your backpack and try again.")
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

function quest.onTurn(player)
	if player:getStorageValue(quest.tusks) ~= 2 then
		return
	end
	local pos = player:getPosition()
	if pos.z ~= 6 or pos.x < 32960 or pos.x > 32974 or pos.y < 31415 or pos.y > 31424 or not quest.at(pos, 51655) then
		return
	end
	local data = quest.data(player)
	local now = os.mtime()
	if now < (data:get("next-dance") or 0) then
		return
	end
	data:set("next-dance", now + 500)
	local turns = (data:get("dance") or 0) + 1
	data:set("dance", turns)
	pos:sendMagicEffect(CONST_ME_MAGIC_RED)
	if turns >= 50 then
		quest.advance(player, quest.tusks, 3)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The ancestor recognises your dance.")
	end
end
