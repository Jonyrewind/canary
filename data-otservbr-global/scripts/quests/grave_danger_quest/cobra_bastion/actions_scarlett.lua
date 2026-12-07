local name = "scarlett etzel"
local armorId = 31482
local armorPos = Position(33398, 32640, 6)
local metalWallPos = Position(33395, 32667, 6)
local metalWallId = 31449
local storage = Storage.Quest.U12_20.GraveDanger
local mirrors = {
	[31474] = 31475,
	[31475] = 31476,
	[31476] = 31477,
	[31477] = 31474,
}

local function activateMirrors()
	for x = 33390, 33402, 4 do
		for y = 32642, 32654, 4 do
			local tile = Tile(Position(x, y, 6))
			local found
			for _, item in ipairs(tile and tile:getItems() or {}) do
				if mirrors[item:getId()] then
					item:setActionId(40003)
					found = true
					break
				end
			end
			if not found then
				return false
			end
		end
	end
	return true
end

local function recoverArmor(run)
	local tile = Tile(armorPos)
	local armor = tile and tile:getItemById(armorId)
	if not armor then
		armor = Game.createItem(armorId, 1, armorPos)
	end
	if not armor then
		return false
	end
	armor:setActionId(40003)
	armor:setCustomAttribute("grave-danger-run", run.number)
	return true
end

local function resetArmor(run)
	for _, item in ipairs(run.zone:getItems()) do
		if item:getId() == armorId and item:getCustomAttribute("grave-danger-run") == run.number and item:getPosition() ~= armorPos then
			item:remove()
		end
	end
end

local config = {
	boss = {
		name = "Scarlett Etzel",
		createFunction = function()
			local run = GraveDanger.startRoom(name, resetArmor)
			local scarlett = run:spawn("Scarlett Etzel", Position(33396, 32643, 6))
			if not scarlett or not activateMirrors() or not recoverArmor(run) then
				run:finish()
				return false
			end
			run.boss = scarlett:getId()
			run:setDamageImmune(scarlett, true)
			run.window = 0
			scarlett:registerEvent("BossLeverOnDeath")
			return true
		end,
	},
	requiredLevel = 250,
	playerPositions = {
		{ pos = Position(33395, 32661, 6), teleport = Position(33396, 32651, 6) },
		{ pos = Position(33394, 32662, 6), teleport = Position(33396, 32651, 6) },
		{ pos = Position(33396, 32662, 6), teleport = Position(33396, 32651, 6) },
		{ pos = Position(33395, 32662, 6), teleport = Position(33396, 32651, 6) },
		{ pos = Position(33395, 32663, 6), teleport = Position(33396, 32651, 6) },
	},
	specPos = {
		from = Position(33385, 32638, 6),
		to = Position(33406, 32660, 6),
	},
	onTimeout = function()
		GraveDanger.endRoom(name)
	end,
	exit = Position(33395, 32665, 6),
}

local lever = BossLever(config)
lever:position(Position(33395, 32660, 6))
lever:register()
GraveDanger.watchRoom(lever)

local function closeWindow(run, window)
	local scarlett = run:monster(run.boss)
	if scarlett and run.window == window then
		run.vulnerable = false
		run:setDamageImmune(scarlett, true)
		scarlett:setMoveLocked(false)
	end
end

local function respawnArmor(run)
	if not recoverArmor(run) then
		run:abort()
	end
end

local scarlettAction = Action()
function scarlettAction.onUse(player, item)
	local itemId = item:getId()
	local position = item:getPosition()
	if itemId == metalWallId and position == metalWallPos then
		local side = player:getPosition().y
		if side == 32666 then
			player:teleportTo(Position(33395, 32668, 6))
		elseif side == 32668 then
			if player:getStorageValue(storage.GaffirKilled) < 1 or player:getStorageValue(storage.CustodianKilled) < 1 or player:getStorageValue(storage.QuaidKilled) < 1 then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need to defeat the three Cobra Bastion guardians.")
			else
				player:teleportTo(Position(33395, 32666, 6))
			end
		end
		return true
	end

	local run = GraveDanger.room(name)
	if not run or not run.zone:isInZone(player:getPosition()) or not run.zone:isInZone(position) then
		return false
	end

	local scarlett = run:monster(run.boss)
	if not scarlett then
		return false
	end
	local mirror = mirrors[itemId]
	if mirror then
		item:transform(mirror)
		position:sendMagicEffect(CONST_ME_POFF)
		return true
	end

	if itemId ~= armorId or item:getCustomAttribute("grave-danger-run") ~= run.number or not item:remove() then
		return false
	end

	run.window = run.window + 1
	run.vulnerable = true
	run:setDamageImmune(scarlett, false)
	scarlett:setMoveLocked(true)
	scarlett:say("Galthen... is that you?", TALKTYPE_MONSTER_SAY)
	position:sendMagicEffect(CONST_ME_THUNDER)
	run:after(8000, closeWindow, run.window)
	run:after(30000, respawnArmor)
	return true
end
scarlettAction:aid(40003)
scarlettAction:register()
