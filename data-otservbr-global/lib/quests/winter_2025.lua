WinterQuests = {}
local quest = WinterQuests
quest.stag = Storage.Quest.U15_20.OrderOfTheStag
quest.roost = Storage.Quest.U15_20.RoostOfTheGraveborn

function quest.data(player)
	return player:kv():scoped("winter-2025")
end

function quest.advance(player, key, stage)
	if player:getStorageValue(key) < stage then
		player:setStorageValue(key, stage)
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	end
end

function quest.hasHead(player)
	return player:getItemCount(51976) + player:getItemCount(52873) + player:getItemCount(52874) > 0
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
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end
	player:sendCancelMessage(RETURNVALUE_NOTPOSSIBLE)
	return false
end

function quest.give(player, id, key)
	local item = player:addItem(id, 1, false)
	if not item then
		player:sendCancelMessage("Make room in your backpack and try again.")
		return false
	end
	if key then
		item:setActionId(key)
	end
	return item
end

-- Commit a turn-in only when every required item and the reward fit.
function quest.exchange(player, costs, reward)
	for _, cost in ipairs(costs) do
		if player:getItemCount(cost[1]) < cost[2] then
			return false
		end
	end
	local item = reward and quest.give(player, reward)
	if reward and not item then
		return false
	end
	for i, cost in ipairs(costs) do
		if not player:removeItem(cost[1], cost[2]) then
			if item then
				item:remove(1)
			end
			for j = 1, i - 1 do
				player:addItem(costs[j][1], costs[j][2])
			end
			return false
		end
	end
	return true
end

function quest.openVault(player, pos)
	if pos ~= Position(32402, 32467, 4) or not quest.at(pos, 516) then
		return false
	end
	local stand = Position(32402, 32465, 4)
	if player:getStorageValue(quest.stag) < 1 or not quest.at(stand, 9101) or not quest.at(stand, 3249) then
		player:sendCancelMessage("The seal needs starlight on the northern stand.")
	else
		quest.data(player):set("vault", os.time() + 60)
		pos:sendMagicEffect(CONST_ME_POFF)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The stone shifts. Use it to descend.")
	end
	return true
end

quest.locks = {
	[7770] = { pos = Position(33860, 32106, 3), id = 51860, key = 2969 },
	[7772] = { pos = Position(33871, 32108, 5), id = 51860, key = 2969 },
	[7909] = { pos = Position(33888, 32141, 7), id = 5737, key = 2969 },
}

function quest.useKey(player, key, pos)
	local number = key:getActionId()
	local lock = quest.locks[number]
	if not lock or lock.pos ~= pos or key:getId() ~= lock.key or not quest.at(pos, lock.id) then
		return false
	end
	quest.data(player):set("lock-" .. number, true)
	pos:sendMagicEffect(CONST_ME_MAGIC_BLUE)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You unlock the door.")
	return true
end

function quest.fixed(pos, id, callback, create)
	local action = Action()
	function action.onUse(player, item, fromPosition)
		if fromPosition ~= pos or not quest.at(pos, id) then
			return false
		end
		callback(player, pos)
		return true
	end
	action:position(pos, create and id or nil)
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
