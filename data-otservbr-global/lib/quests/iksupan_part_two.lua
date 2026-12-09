IksupanPartTwo = IksupanPartTwo or {}

local start = Position(34073, 31673, 9)
local directions = { "north", "east", "south", "west" }
local seals = { "east", "south", "west", "north" }

function IksupanPartTwo.progress(player)
	return player:kv():scoped("iksupan")
end

function IksupanPartTwo.hasDefeatedAhau(player)
	return IksupanPartTwo.progress(player):get("ahau-defeated") or (player:getBosstiaryKills("Ahau") or 0) > 0
end

function IksupanPartTwo.hasAucarAddon(player)
	local lookType = player:getSex() == PLAYERSEX_FEMALE and 1598 or 1597
	return player:hasOutfit(lookType, 1)
end

function IksupanPartTwo.resetTrapCounter(player)
	local count = IksupanPartTwo.hasAucarAddon(player) and 99 or 3
	IksupanPartTwo.progress(player):set("trap-steps", count)
	return count
end

function IksupanPartTwo.triggerTrap(player)
	local progress = IksupanPartTwo.progress(player)
	if not progress:get("part-two-started") then
		return
	end
	local count = (progress:get("trap-steps") or IksupanPartTwo.resetTrapCounter(player)) - 1
	if count > 0 then
		progress:set("trap-steps", count)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, ("Spike trap! Wards remaining: %d."):format(count))
		return
	end
	if IksupanPartTwo.travel(player, start) then
		IksupanPartTwo.resetTrapCounter(player)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Your wards gave out. You are back at the start of Last Stand.")
	end
end

function IksupanPartTwo.travel(player, destination)
	if not player:teleportTo(destination) then
		return false
	end
	player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	return true
end

function IksupanPartTwo.fixture(position, itemId)
	local tile = Tile(position)
	return tile and tile:getItemById(itemId)
end

function IksupanPartTwo.registerAction(position, itemId, onUse)
	local action = Action()
	function action.onUse(player)
		if not IksupanPartTwo.fixture(position, itemId) then
			return false
		end
		return onUse(player)
	end
	action:position(position)
	action:register()
end

function IksupanPartTwo.requireStarted(player)
	if IksupanPartTwo.progress(player):get("part-two-started") then
		return true
	end
	player:sendCancelMessage("Speak to the Archivist's Echo near Ahau's waiting room first.")
	return false
end

function IksupanPartTwo.hasAllPipes(progress)
	for _, direction in ipairs(directions) do
		if not progress:get("pipe-" .. direction) then
			return false
		end
	end
	return true
end

function IksupanPartTwo.missingSeals(progress)
	local missing = {}
	for _, seal in ipairs(seals) do
		if not progress:get("seal-" .. seal) then
			missing[#missing + 1] = seal
		end
	end
	return missing
end

function IksupanPartTwo.checkSanctuaryAccess(player)
	if (player:getBosstiaryKills("Mitmah Vanguard") or 0) > 0 then
		return true
	end
	local missing = IksupanPartTwo.missingSeals(IksupanPartTwo.progress(player))
	if #missing == 0 then
		return true
	end
	player:sendCancelMessage("The sanctuary is missing these seals: " .. table.concat(missing, ", ") .. ".")
	return false
end
