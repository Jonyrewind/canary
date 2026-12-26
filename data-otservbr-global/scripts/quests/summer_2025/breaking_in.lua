local quest = SummerQuests
local portal = Position(32931, 31427, 7)
local stone = Position(32919, 31427, 7)
local rubble = Position(32918, 31428, 7)
local impact = Position(32914, 31427, 7)
local guardPos = Position(32913, 31427, 7)
local gate = Position(32912, 31431, 7)
local guardianName = "Blood Guardian"
local beastName = "Ancestral Behemoth"
local talisman = 51487
local guardianId
local trail
local openUntil = 0
local sequence = 0

local function owned(id, name, token)
	local monster = id and Monster(id)
	if monster and monster:getName() == name and monster:getStorageValue("tusk-gate") == token then
		return monster
	end
end

local function spawn(name, pos, token)
	local monster = Game.createMonster(name, pos, false, false)
	if monster then
		monster:setStorageValue("tusk-gate", token)
	end
	return monster
end

local function resetTrail()
	if trail then
		local beast = owned(trail.id, beastName, trail.token)
		trail = nil
		if beast then
			beast:remove()
		end
	end
end

local function restore()
	local fallen = quest.at(stone, 1793)
	local debris = quest.at(rubble, 1792)
	if fallen and not fallen:transform(1791) then
		return false
	end
	if debris and not debris:remove() then
		return false
	end
	if not quest.at(stone, 1791) and not Game.createItem(1791, 1, stone) then
		return false
	end
	openUntil = 0
	return true
end

local initialized = false
local function update(now)
	if not initialized then
		-- A script reload can leave actors and fallen stones from the previous run.
		for _, creature in ipairs(Game.getSpectators(stone, false, false, 6, 12, 1, 1) or {}) do
			if creature:isMonster() and not creature:getMaster() and (creature:getName() == guardianName or creature:getName() == beastName) then
				creature:remove()
			end
		end
		if not restore() then
			return
		end
		initialized = true
	end
	if now < openUntil then
		return
	end
	if not trail and (openUntil > 0 or not quest.at(stone, 1791)) and not restore() then
		return
	end
	if not owned(guardianId, guardianName, 0) then
		if trail then
			resetTrail()
			restore()
		end
		local guardian = spawn(guardianName, guardPos, 0)
		guardianId = guardian and guardian:getId()
	end
	if trail then
		local beast = owned(trail.id, beastName, trail.token)
		if now >= trail.expires or not beast or beast:getPosition() ~= trail.pos then
			resetTrail()
			restore()
		end
	end
end

local function summon(item, now)
	sequence = sequence + 1
	local beast = spawn(beastName, portal, sequence)
	if not beast then
		return
	end
	-- The upright stone blocks the behemoth's path across this tile.
	local upright = quest.at(stone, 1791)
	if not upright or not upright:remove() or not item:remove(1) then
		beast:remove()
		restore()
		return
	end
	trail = { token = sequence, id = beast:getId(), pos = portal, expires = now + 300 }
	portal:sendMagicEffect(CONST_ME_STONE_STORM)
end

local function topple(item, guardian, now)
	local upright = Game.createItem(1791, 1, stone)
	if not upright then
		return
	end
	local debris = Game.createItem(1792, 1, rubble)
	if not debris or not upright:transform(1793) or not item:remove(1) then
		resetTrail()
		restore()
		return
	end
	openUntil = now + 300
	Position(32914, 31426, 7):sendMagicEffect(CONST_ME_STONE_STORM)
	Position(32914, 31429, 7):sendMagicEffect(CONST_ME_STONE_STORM)
	guardian:say("WHACK!!!", TALKTYPE_MONSTER_SAY, false, nil, impact)
	guardian:remove()
	guardianId = nil
	resetTrail()
end

local lure = EventCallback("BloodyTusksTalisman")
function lure.playerOnItemMoved(player, item, count, from, pos)
	if pos.z ~= portal.z or pos.y ~= portal.y or pos.x <= impact.x or pos.x > portal.x then
		return
	end
	-- The engine also calls this hook after a rejected move. Verify the moved item itself.
	if count ~= 1 or from == pos or item:getId() ~= talisman or item:getPosition() ~= pos or quest.at(pos, talisman) ~= item then
		return
	end
	local now = os.time()
	update(now)
	local guardian = owned(guardianId, guardianName, 0)
	if not guardian or guardian:getPosition() ~= guardPos or openUntil > 0 then
		return true
	end
	if not trail then
		if pos == portal then
			summon(item, now)
		end
		return true
	end

	local beast = owned(trail.id, beastName, trail.token)
	if trail.pos.x == impact.x + 1 then
		if pos == stone then
			topple(item, guardian, now)
		end
	elseif pos == Position(trail.pos.x - 1, portal.y, portal.z) then
		local tile = Tile(pos)
		if tile and beast:move(tile) == RETURNVALUE_NOERROR and beast:getPosition() == pos then
			if not item:remove(1) then
				resetTrail()
				return true
			end
			trail.pos = pos
			pos:sendMagicEffect(CONST_ME_HEARTS)
		end
	end
	return true
end
lure:register()

quest.step(gate, 36973, function(player)
	if player:getPosition() ~= gate then
		return
	end
	local progress = player:getStorageValue(quest.tusks)
	local data = quest.data(player)
	if progress >= 5 or data:get("passed-guardian") or (progress == 4 and os.time() < openUntil) then
		if quest.travel(player, Position(32912, 31429, 8)) then
			data:set("passed-guardian", true)
			quest.advance(player, quest.tusks, 5)
		end
	else
		player:sendCancelMessage("The blood guardian still guards the portal.")
	end
end)

local clock = GlobalEvent("BloodyTusksGate")
function clock.onThink()
	update(os.time())
	return true
end
clock:interval(1000)
clock:register()
