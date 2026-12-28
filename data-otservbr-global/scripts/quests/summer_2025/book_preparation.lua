local quest = SummerQuests
local voc = VOCATION.BASE_ID
local bridge = Position(32631, 31884, 11)
local lower = Position(32631, 31884, 13)
local apparatus = Position(33267, 31830, 2)

local function preparing(player, vocation)
	return player:getStorageValue(quest.book) == 6 and player:getVocation():getBaseId() == vocation and quest.data(player):get("wyrdin-preparation") == true
end

local function complete(player)
	quest.data(player):set("book-prepared", true)
	quest.syncBookJournal(player)
end

function quest.quentin(player)
	if not preparing(player, voc.PALADIN) then
		return "I share the writings with paladins who are preparing to enter the book."
	end
	if player:getItemCount(51441) == 0 and not player:addItem(51441, 1, false) then
		return "Make room to carry the writings."
	end
	complete(player)
	return "The sacred writings of Getema you seek, paladin? Well, I'm glad to give you a copy of this ancient book."
end

local coat = Action()
function quest.coatSword(player, item, fromPosition, target)
	if not preparing(player, voc.KNIGHT) or not target or not target:isItem() then
		return false
	end
	local ink, sword = item, target
	if item:getId() == 3264 then
		ink, sword = target, item
	end
	if ink:getId() ~= 3509 or sword:getId() ~= 3264 or ink:getTopParent() ~= player or sword:getTopParent() ~= player then
		return false
	end
	if sword:transform(51440) then
		if not ink:remove(1) then
			sword:transform(3264)
			return true
		end
		complete(player)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You cover the sword with ink.")
	end
	return true
end
coat.onUse = quest.coatSword
coat:id(3509)
coat:register()

local meditation = Position(33604, 31454, 4)
local function meditate(player)
	if not preparing(player, voc.MONK) or quest.data(player):get("blue-valley-meditation") then
		return
	end
	local hat = player:getSlotItem(CONST_SLOT_HEAD)
	if hat and hat:getId() == 50274 then
		quest.data(player):set("blue-valley-meditation", true)
		complete(player)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You gain some deeper insight about reality, imagination and their interdependency.")
	end
end

function quest.pydar(player)
	if not preparing(player, voc.SORCERER) then
		return "I have no feathers to spare."
	end
	quest.data(player):set("pydar-feather", true)
	return {
		"Unfortunately, I don't have any such feathers at the moment. I used them all to charge the Spark of the Phoenix blessings. However, I did drop one on my way down here, right at the beginning of the bridge. ...",
		"If you dare to climb down to the flames, you can take the feather.",
	}
end

local function searching(player)
	return preparing(player, voc.SORCERER) and quest.data(player):get("pydar-feather") and player:getItemCount(51439) == 0
end

function quest.checkBookPosition(player, pos)
	if pos == meditation then
		meditate(player)
	elseif pos.z == bridge.z and pos:getDistance(bridge) < 4 and searching(player) then
		local data = quest.data(player)
		if not data:get("noticed-feather") then
			data:set("noticed-feather", true)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Suddenly you notice something: a flickering below you, barely recognizable - like a lighter kind of spark amidst all the flames.")
		end
	end
end

function quest.bridgeRope(player, pos)
	if pos == lower and player:getPosition().z == lower.z and quest.at(lower, 5815) then
		if player:teleportTo(Position(32631, 31883, 11), true) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You climb back up")
		end
		return true
	elseif pos == bridge and player:getPosition().z == bridge.z and quest.at(bridge, 7066) and searching(player) then
		if player:teleportTo(lower, true) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You attach the rope to the edge of the rock bridge and climb down.")
		end
		return true
	end
	return false
end

quest.fixed(Position(32635, 31885, 13), 5815, function(player)
	if not searching(player) then
		quest.warn(player, "There is nothing here for you to take.")
	elseif player:addItem(51439, 1, false) then
		complete(player)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Carefully, you take the phoenix feather from the blazing flames.")
	else
		quest.warn(player, "Make room for the phoenix feather quill.")
	end
end)

local pigments = {
	[3738] = { id = 51079, effect = CONST_ME_PURPLESMOKE, message = "You extract some blue pigment from the sling herb." },
	[3736] = { id = 51078, effect = CONST_ME_REDSMOKE, message = "You extract some red pigment from the star herb." },
}

function quest.extractPigment(player, item, pos)
	if pos ~= apparatus or not quest.at(apparatus, 8995) or not preparing(player, voc.DRUID) or item:getTopParent() ~= player then
		return false
	end
	local pigment = pigments[item:getId()]
	if not pigment then
		return false
	end
	if player:getItemCount(pigment.id) > 0 then
		quest.warn(player, "You already have this pigment.")
		return true
	end
	local jar = player:addItem(pigment.id, 1, false)
	if not jar then
		quest.warn(player, "Make room for the pigment in your backpack.")
	elseif not item:remove(1) then
		jar:remove(1)
	else
		player:getPosition():sendMagicEffect(pigment.effect)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, pigment.message)
		if player:getItemCount(51078) > 0 and player:getItemCount(51079) > 0 then
			complete(player)
		end
	end
	return true
end

local sling = Action()
function sling.onUse(player, item, fromPosition, target, toPosition)
	return quest.extractPigment(player, item, toPosition)
end
sling:id(3738)
sling:register()
