local quest = IksupanPartTwo
local wispName = "Ritualwater"
local guardName = "Ancient Ugly Monster"
local intake = { position = Position(34071, 31551, 11), ground = 38068, itemId = 7142 }
local pigment = { position = Position(34068, 31526, 11), ground = 38069, itemId = 30303 }
local basins = {
	{ position = Position(34069, 31527, 11), ground = 38067, itemId = 25661, receivingTile = Position(34069, 31528, 11) },
	{ position = Position(34074, 31527, 11), ground = 38069, itemId = 25661, receivingTile = Position(34074, 31528, 11) },
}
local wispSpawn = Position(34071, 31546, 11)
local guardSpawns = { Position(34069, 31546, 11), Position(34074, 31544, 11), Position(34071, 31539, 11) }
local run = quest.reservoirRun

local function inReservoir(position)
	return position.z == 11 and position.x >= 34067 and position.x <= 34075 and position.y >= 31526 and position.y <= 31551
end

local function releaseRun(transform)
	local finished = run
	run = nil
	quest.reservoirRun = nil
	local wisp = Monster(finished.wispId)
	if wisp and wisp:getName() == wispName then
		wisp:remove()
	end
	for _, id in ipairs(finished.guardIds) do
		local guard = Monster(id)
		if guard and guard:getName() == guardName then
			local position = guard:getPosition()
			guard:remove()
			if transform and inReservoir(position) then
				Game.createMonster("Cursed Ape", position)
			end
		end
	end
end

local function nearbyPlayers()
	return Game.getSpectators(Position(34071, 31539, 11), false, true, 4, 4, 13, 12)
end

local function validTarget(position, itemId, target, toPosition)
	return toPosition == position and target and target:isItem() and quest.fixture(position, itemId) == target
end

local fixtures = GlobalEvent("IksupanReservoirFixtures")
function fixtures.onStartup()
	local function place(fixture)
		local tile = Tile(fixture.position)
		local ground = tile and tile:getGround()
		if ground and ground:getId() == fixture.ground and not tile:getItemById(fixture.itemId) then
			Game.createItem(fixture.itemId, 1, fixture.position)
		end
	end
	place(intake)
	place(pigment)
	for _, basin in ipairs(basins) do
		place(basin)
	end
	return true
end
fixtures:register()

local chalice = Action()
function chalice.onUse(player, item, _, target, toPosition)
	if not validTarget(intake.position, intake.itemId, target, toPosition) then
		return false
	end
	if not quest.requireStarted(player) then
		return true
	end
	if quest.progress(player):get("reservoir-cleared") then
		player:sendCancelMessage("You have already restored the reservoir.")
		return true
	end
	if run then
		player:sendCancelMessage("The reservoir trial is already underway.")
		return true
	end
	if not quest.fixture(basins[1].position, basins[1].itemId) or not quest.fixture(basins[2].position, basins[2].itemId) then
		return false
	end
	local wisp = Game.createMonster(wispName, wispSpawn)
	if not wisp then
		return false
	end
	run = { wispId = wisp:getId(), guardIds = {}, deadline = os.time() + 300 }
	quest.reservoirRun = run
	for _, position in ipairs(guardSpawns) do
		local guard = Game.createMonster(guardName, position)
		if not guard then
			releaseRun(false)
			return false
		end
		guard:setDropLoot(false)
		run.guardIds[#run.guardIds + 1] = guard:getId()
	end
	if not item:remove(1) then
		releaseRun(false)
		return false
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Push the Ritualwater into either empty basin to the north. You have five minutes.")
	return true
end
chalice:id(44432)
chalice:register()

local push = EventCallback("IksupanReservoirPush")
function push.playerOnMoveCreature(player, creature, fromPosition, toPosition)
	if creature:getName() ~= wispName then
		return true
	end
	return run and run.wispId == creature:getId() and os.time() < run.deadline and inReservoir(fromPosition) and inReservoir(toPosition) and quest.requireStarted(player) or false
end
push:register()

local finish = MoveEvent()
function finish.onStepIn(creature, _, position)
	if not run or run.wispId ~= creature:getId() or creature:getName() ~= wispName or creature:getPosition() ~= position or os.time() >= run.deadline then
		return true
	end
	for _, basin in ipairs(basins) do
		if position == basin.receivingTile and quest.fixture(basin.position, basin.itemId) then
			releaseRun(true)
			for _, player in ipairs(nearbyPlayers()) do
				local progress = quest.progress(player)
				if inReservoir(player:getPosition()) and progress:get("part-two-started") then
					progress:set("reservoir-cleared", true)
					player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The reservoir is flowing. Collect pigment from the barrel and consecrate three Undercity doors.")
				end
			end
			break
		end
	end
	return true
end
finish:type("stepin")
for _, basin in ipairs(basins) do
	finish:position(basin.receivingTile)
end
finish:register()

local watchdog = GlobalEvent("IksupanReservoirWatchdog")
function watchdog.onThink()
	if run then
		local wisp = Monster(run.wispId)
		if not wisp or not inReservoir(wisp:getPosition()) or os.time() >= run.deadline then
			releaseRun(false)
			for _, player in ipairs(nearbyPlayers()) do
				player:sendCancelMessage("The reservoir trial ended. Use another chalice to try again.")
			end
		else
			for _, basin in ipairs(basins) do
				basin.receivingTile:sendMagicEffect(CONST_ME_WATERSPLASH)
			end
		end
	end
	return true
end
watchdog:interval(1000)
watchdog:register()

local bridge = MoveEvent()
function bridge.onStepIn(creature, _, position, fromPosition)
	local player = creature:getPlayer()
	if not player or fromPosition.z ~= position.z or fromPosition.y <= position.y then
		return true
	end
	local bridgeId = position.x == 34070 and 15059 or 15058
	if quest.fixture(position, bridgeId) and not quest.progress(player):get("reservoir-cleared") then
		quest.travel(player, Position(position.x, 31524, position.z))
		player:sendCancelMessage("The way north is sealed until the reservoir flows again.")
	end
	return true
end
bridge:type("stepin")
bridge:position(Position(34070, 31523, 11))
bridge:position(Position(34071, 31523, 11))
bridge:register()

quest.registerAction(pigment.position, pigment.itemId, function(player)
	local progress = quest.progress(player)
	if not progress:get("reservoir-cleared") then
		player:sendCancelMessage("Restore the reservoir before taking pigment.")
	elseif player:getItemCount(44434) > 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You already have Pilchi with Paint.")
	elseif player:addItem(44434, 1) then
		progress:set("reservoir-pigment", true)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You collect Pilchi with Paint. Use a ceremonial brush on three consecration doors.")
	else
		player:sendCancelMessage("Make room in your inventory to receive Pilchi with Paint.")
	end
	return true
end)

local doors = {
	{ position = Position(34008, 31611, 10), itemId = 8363, key = "consecrated-north" },
	{ position = Position(34002, 31618, 10), itemId = 8361, key = "consecrated-west" },
	{ position = Position(34007, 31622, 10), itemId = 8363, key = "consecrated-south" },
}

local brush = Action()
function brush.onUse(player, item, _, target, toPosition)
	for _, door in ipairs(doors) do
		if validTarget(door.position, door.itemId, target, toPosition) or validTarget(door.position, door.itemId + 1, target, toPosition) then
			local progress = quest.progress(player)
			if not progress:get("reservoir-cleared") or not progress:get("reservoir-pigment") or player:getItemCount(44434) < 1 then
				player:sendCancelMessage("Collect Pilchi with Paint from the restored reservoir first.")
				return true
			end
			if progress:get(door.key) then
				player:sendCancelMessage("You have already consecrated this door.")
				return true
			end
			local count = 1
			for _, entry in ipairs(doors) do
				if progress:get(entry.key) then
					count = count + 1
				end
			end
			if count == #doors and not item:remove(1) then
				return false
			end
			progress:set(door.key, true)
			door.position:sendMagicEffect(CONST_ME_MAGIC_GREEN)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, count == #doors and "All three doors are consecrated. Search the skeleton in the opened room for the Mitmah North Key." or ("Doors consecrated: %d of %d."):format(count, #doors))
			return true
		end
	end
	return false
end
brush:id(44433)
brush:register()

quest.registerAction(Position(34025, 31474, 11), 4024, function(player)
	local progress = quest.progress(player)
	for _, door in ipairs(doors) do
		if not progress:get(door.key) then
			player:sendCancelMessage("The bone pile is accessible after all three doors are consecrated.")
			return true
		end
	end
	if not quest.hasKey(player, "north") then
		if quest.giveKey(player, "north") then
			progress:set("seal-north", true)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You find the Mitmah North Key in the skeleton.")
		else
			player:sendCancelMessage("Make room in your inventory to receive the Mitmah North Key.")
		end
	end
	return true
end)
