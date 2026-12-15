local quest = FeasterOfSouls
local storage = quest.storage
local bells = {
	[1] = { Position(32408, 31788, 7), Position(32177, 31836, 8), Position(32629, 32417, 9) },
	[8] = { Position(33000, 31611, 11), Position(32802, 31068, 7), Position(33296, 32861, 13) },
	[12] = { Position(33859, 31519, 8), Position(31964, 32591, 10), Position(33122, 32305, 8) },
}
local function tune(player)
	if quest.knellComplete(player, 1) and player:getStorageValue(storage.Potion) == 1 then
		quest.advance(player, 2)
	end
end

function quest.knellComplete(player, stage)
	return quest.stage(player) > stage or player:getStorageValue(storage.Bells) == 7
end

local function ring(player)
	local stage = quest.stage(player)
	local pos = player:getPosition()
	for index, site in ipairs(bells[stage] or {}) do
		if pos.z == site.z and pos:getDistance(site) <= 5 then
			local mask = math.max(0, player:getStorageValue(storage.Bells))
			local result = bit.bor(mask, 2 ^ (index - 1))
			player:setStorageValue(storage.Bells, result)
			pos:sendMagicEffect(CONST_ME_SOUND_PURPLE)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, result == 7 and "All three echoes have answered." or "An echo answers the knell.")
			if stage == 1 then
				tune(player)
			end
			return true
		end
	end
	player:sendCancelMessage("The knell falls silent here.")
	return true
end

local stump = Position(32008, 32353, 8)
local water = Position(31948, 32302, 8)
local loom = Position(31904, 32350, 9)
local setup = GlobalEvent("FeasterBrainGrounds")
function setup.onStartup()
	local tree = Tile(stump)
	if tree and not tree:getItemById(7957) then
		Game.createItem(7957, 1, stump)
	end
	local pool = Tile(water)
	local ground = pool and pool:getGround()
	if ground and ground:getId() == 1020 then
		ground:transform(32613)
	end
	return true
end
setup:register()

local tree = Action()
function tree.onUse(player, item, from)
	if from == stump and Tile(stump):getItemById(7957) and quest.access(player, 2) and player:getItemCount(32586) == 0 then
		player:addItem(32586, 1, false)
	end
	return true
end
tree:position(stump)
tree:register()

local distillers = { [5468] = true, [5469] = true, [5512] = true, [5513] = true, [8995] = true, [8996] = true }
local function convert(player, item, output)
	if player:addItem(output, 1, false) then
		item:remove(1)
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	else
		player:sendCancelMessage("Make space in your backpack.")
	end
	return true
end

local blisters = {}
local function clearBlister(key)
	local entry = blisters[key]
	local tile = Tile(entry.position)
	local ulcer = tile and tile:getItemById(entry.id)
	if ulcer then
		ulcer:remove()
	end
	blisters[key] = nil
end
local cleanup = GlobalEvent("FeasterUlcers")
function cleanup.onThink()
	for key, entry in pairs(blisters) do
		if entry.expires <= os.time() then
			clearBlister(key)
		end
	end
	return true
end
cleanup:interval(1000)
cleanup:register()

local fungus = MoveEvent()
function fungus.onStepIn(player, item, pos)
	if not player:isPlayer() or not pos:isInRange(Position(31900, 32288, 8), Position(32025, 32365, 10)) or math.random(4) ~= 1 then
		return true
	end
	local damage = -math.floor(player:getMaxHealth() * (15 + (pos.z - 8) * 5) / 100)
	doTargetCombatHealth(0, player, COMBAT_EARTHDAMAGE, damage, damage, CONST_ME_HITBYPOISON)
	local key = pos:toString()
	if quest.stage(player) == 4 and not blisters[key] then
		local id = 32173 + pos.z - 8
		if Game.createItem(id, 1, pos) then
			blisters[key] = { id = id, position = pos, expires = os.time() + 8, guid = player:getGuid() }
		end
	end
	return true
end
fungus:type("stepin")
for id = 12345, 12355 do
	fungus:id(id)
end
fungus:id(12083, 12084)
fungus:register()

local action = Action()
function action.onUse(player, item, from, target, pos)
	local id, stage = item:getId(), quest.stage(player)
	local targetId = target and target.itemid
	if id == 32582 then
		return ring(player)
	end
	if id == 3661 then
		if stage == 1 and distillers[targetId] then
			return convert(player, item, 32603)
		end
		return FerumbrasAscension.sacrifice(player, item, pos)
	end
	if stage == 1 then
		if id == 3114 and targetId == 21573 then
			return convert(player, item, 32602)
		end
		if id == 32602 and targetId == 32603 then
			if player:addItem(32584, 1, false) then
				item:remove(1)
				target:remove(1)
			end
			return true
		end
		if id == 32584 then
			item:remove(1)
			player:setStorageValue(storage.Potion, 1)
			tune(player)
			return true
		end
	end
	if stage >= 2 then
		if id == 32586 and pos == water and Tile(water):getGround():getId() == 32613 then
			return convert(player, item, 32587)
		elseif id == 32587 and pos == loom and Tile(loom):getItemById(32588) then
			return convert(player, item, 32585)
		end
	end
	if id == 32225 and stage == 4 then
		if not pos then
			return false
		end
		local key = pos:toString()
		local entry = blisters[key]
		if entry and entry.guid == player:getGuid() and entry.expires > os.time() and Tile(pos):getItemById(entry.id) and player:addItem(32197, 1, false) then
			clearBlister(key)
			player:setStorageValue(storage.Samples, math.min(20, math.max(0, player:getStorageValue(storage.Samples)) + 1))
		else
			player:sendCancelMessage("Use the scalpel on a fresh blister of your own.")
		end
		return true
	end
	if id == 32227 and stage == 5 and targetId == 32226 then
		if math.random(4) == 1 then
			item:remove(1)
			player:getPosition():sendMagicEffect(CONST_ME_POFF)
		elseif player:addItem(32228, 1, false) then
			item:remove(1)
			player:setStorageValue(storage.Purified, math.min(20, math.max(0, player:getStorageValue(storage.Purified)) + 1))
			player:getPosition():sendMagicEffect(CONST_ME_HOLYAREA)
		end
		return true
	end
	return false
end
action:id(32582, 3114, 3661, 32602, 32584, 32586, 32587, 32225, 32227)
action:register()
