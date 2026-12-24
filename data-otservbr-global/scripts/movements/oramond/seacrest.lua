local quest = SeacrestGrounds
local stage = quest.stage
local teleports = {
	{ position = Position(33548, 31869, 7), destination = Position(33543, 31868, 7) }, -- Shore to the swimming channel
	{ position = Position(33543, 31869, 7), destination = Position(33549, 31869, 7) }, -- Channel to the shore
	{ position = Position(33552, 31628, 13), destination = Position(33397, 31808, 13), requires = stage.west }, -- Lost Mountains
	{ position = Position(33399, 31808, 13), destination = Position(33551, 31623, 13) }, --Lost Mountains > the western teleport
	{ position = Position(33558, 31628, 13), destination = Position(33558, 31775, 13), requires = stage.east }, -- Sunken City
	{ position = Position(33562, 31775, 13), destination = Position(33558, 31626, 13) }, --Sunken City > the eastern teleport
	{ position = Position(33555, 31624, 13), destination = Position(33421, 31664, 13), requires = stage.north }, -- Birthing Grounds
	{ position = Position(33423, 31663, 13), destination = Position(33553, 31622, 13) }, --Birthing Grounds > the northern teleport
	{ position = Position(33545, 31859, 7), destination = quest.hubLanding, itemId = 21739, premium = true }, -- Oramond dive
	{ position = Position(33555, 31632, 13), destination = Position(33545, 31861, 7) }, --Seacrest Grounds > Oramond
	{ position = Position(33553, 31624, 15), destination = Position(33569, 31626, 15) }, --North West TP >
	{ position = Position(33567, 31624, 15), destination = Position(33552, 31626, 15) }, --North West TP <
	{ position = quest.vaultEntrance, destination = Position(33424, 31899, 15), requires = stage.salvage },
	{ position = Position(33424, 31900, 15), destination = Position(33406, 31863, 14) },
	{ position = quest.crossing, destination = quest.chamberLanding, requires = stage.crossing, chamber = true },
	{ position = Position(33426, 31741, 13), destination = quest.chamberLanding, requires = stage.crossing, chamber = true },
	{ position = Position(33398, 31805, 15), destination = quest.chamberLanding, requires = stage.crossing, chamber = true },
	{ position = Position(33395, 31804, 15), destination = quest.hubLanding },
	{ position = Position(33479, 31699, 15), destination = Position(33476, 31712, 15) },
}

local verticalTeleports = {
	[21741] = -1,
	[21740] = 1,
}

local oramondSeacrestPosition = MoveEvent()

local function followCurrent(player, position)
	local index = quest.nextCurrent(player)
	if quest.progress(player) ~= stage.crossing or not quest.renegadesActive() or position ~= quest.currents[index].passage then
		if player:teleportTo(quest.hubLanding, true) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The stream carries you back to the Guardian. Your last good sounding is marked.")
		end
		return
	end
	local nextRoom = quest.currents[index + 1]
	if not player:teleportTo(nextRoom and nextRoom.landing or quest.chamberLanding, true) then
		return
	end
	if nextRoom then
		player:setStorageValue(quest.storage.Current, index)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, nextRoom.hint)
	else
		player:addAchievement("Mind the Step!")
		quest.advance(player, stage.chamber)
		quest.markRoute(player)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You crossed the last current. Tune the three marked anchors to the sounds you collected.")
	end
end

function oramondSeacrestPosition.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player or player:getPosition() ~= position then
		return true
	end

	for _, teleport in ipairs(teleports) do
		if position == teleport.position and position:hasItem(teleport.itemId or 1949) then
			local freeRoute = not teleport.chamber and configManager.getBoolean(configKeys.TOGGLE_FREE_QUEST)
			if (teleport.premium or teleport.requires) and not freeRoute and not player:isPremium() then
				player:sendCancelMessage("A premium account is required to dive here.")
				return true
			end
			if teleport.requires and quest.progress(player) < teleport.requires then
				player:sendCancelMessage("This route is closed to you. Speak to Mr Brandon or the Guardian about your mission.")
				return true
			end
			if teleport.chamber and not quest.renegadesActive() then
				player:sendCancelMessage("The chamber current opens when the renegade quaras are here.")
				return true
			end
			if teleport.chamber and quest.progress(player) == stage.crossing then
				local room = quest.currents[quest.nextCurrent(player)]
				if player:teleportTo(room.landing, true) then
					player:sendTextMessage(MESSAGE_EVENT_ADVANCE, room.hint)
				end
			else
				player:teleportTo(teleport.destination, true)
			end
			break
		end
	end

	return true
end

oramondSeacrestPosition:type("stepin")
for _, teleport in ipairs(teleports) do
	oramondSeacrestPosition:position(teleport.position)
end
oramondSeacrestPosition:register()

local undertow = MoveEvent()
function undertow.onStepIn(creature, item, position)
	local player = creature:getPlayer()
	if player and player:getPosition() == position and position:hasItem(21739) then
		followCurrent(player, position)
	end
	return true
end
undertow:type("stepin")
for _, room in ipairs(quest.currents) do
	undertow:position(room.passage)
	undertow:position(room.undertow)
end
undertow:register()

local oramondSeacrestVertical = MoveEvent()

function oramondSeacrestVertical.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player or not item or player:getPosition() ~= position or not position:isInRange(quest.fromPosition, quest.toPosition) then
		return true
	end

	local zOffset = verticalTeleports[item:getId()]
	if zOffset then
		player:teleportTo(Position(position.x, position.y, position.z + zOffset), true)
	end
	return true
end

oramondSeacrestVertical:type("stepin")
for itemId in pairs(verticalTeleports) do
	oramondSeacrestVertical:id(itemId)
end
oramondSeacrestVertical:register()
