local quest = SummerQuests
local ritual = {}
quest.ritual = ritual

local altar = Position(32954, 31405, 15)
local retry = kv.scoped("blood-ritual")
local current
local weapons = {
	[51031] = { range = 1, spent = 51034 },
	[51032] = { range = 6, spent = 51035 },
}
local signs = { "circle", "trap", "wave" }

-- The western fog separates the summoning corridor from the adjacent map.
local mistGround = { 4407, 4397, 50816, 50819, 4397, 4404, 4397, 4400, 4394, 50819, 50816 }
for offset, groundId in ipairs(mistGround) do
	local border = Position(32918, 31399 + offset, 15)
	quest.step(border, groundId, function(player, previous)
		if player:getPosition() == border and previous.x > border.x and previous.z == border.z then
			quest.travel(player, previous)
			player:sendCancelMessage("You cannot pass through the mist.")
		end
	end)
end

local function participant(player)
	local run = current
	if not run or run.failed or run.won or os.time() >= run.deadline or run.member(run, player:getId()) ~= player then
		return nil
	end
	return run.team[player:getId()]
end

ritual.retry = retry

function ritual.prepare(run, owned, member, spawn)
	run.ritual = true
	run.owned = owned
	run.member = member
	run.spawn = spawn
	run.bodies = {}
	run.identity = systemTime() .. "-" .. run.token
	run.batAt = os.time() + 20
	run.protector = spawn(run, "Anaztassja Moroia", altar, "protector")
	if not run.protector then
		return false
	end
	current = run
	return true
end

function ritual.cleanup(run)
	if current ~= run then
		return
	end
	current = nil
	for serial, pos in pairs(run.bodies) do
		local tile = Tile(pos)
		for _, item in ipairs(tile and tile:getItems() or {}) do
			if item:getCustomAttribute("ritual-body") == serial then
				item:remove()
			end
		end
	end
end

local function fail(run)
	if run.failed or run.won then
		return
	end
	run.failed = true
	local untilTime = os.time() + 3600
	for id, ref in pairs(run.team) do
		retry:set(tostring(ref.guid), untilTime)
		local player = run.member(run, id)
		if player then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Anaztassja has fallen. You can try the ritual again in one hour.")
		end
	end
end

function ritual.death(run, role, corpse)
	if run ~= current or run.failed or run.won then
		return false
	end
	if role == "protector" then
		fail(run)
		return false
	end
	local protector = run.owned(run, run.protector)
	if not protector or protector:getHealth() <= 0 or protector:getPosition() ~= altar then
		return false
	end
	if role == "leader" and corpse and corpse:getId() == 51533 then
		run.bodyCount = (run.bodyCount or 0) + 1
		local serial = run.identity .. "-" .. run.bodyCount
		corpse:setCustomAttribute("ritual-body", serial)
		run.bodies[serial] = corpse:getPosition()
		corpse:getPosition():sendMagicEffect(CONST_ME_MAGIC_RED)
	end
	return true
end

local upgrade = MoveEvent()
function upgrade.onStepIn(player, item, pos)
	if not player:isPlayer() or player:getPosition() ~= pos or item:getPosition() ~= pos then
		return true
	end
	local ref = participant(player)
	local serial = item:getCustomAttribute("ritual-body")
	if ref and serial and current.bodies[serial] == pos and not ref[serial] then
		ref[serial] = true
		ref.power = (ref.power or 0) + 1
		pos:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Your ritual magic has grown stronger. Power: " .. ref.power)
	end
	return true
end
upgrade:type("stepin")
upgrade:id(51533, 51534, 51535, 51536)
upgrade:register()

local function chest(y, id)
	quest.fixed(Position(32956, y, 15), 2469, function(player)
		if not participant(player) then
			return
		end
		local key = "ritual-tool-" .. id
		local data = quest.data(player)
		if data:get(key) or player:getItemById(id, true) or player:getItemById(weapons[id].spent, true) then
			data:set(key, true)
			player:sendCancelMessage("You already received this weapon.")
			return
		end
		if quest.give(player, id, key) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You received " .. ItemType(id):getName() .. ".")
		end
	end)
end
chest(31400, 51031)
chest(31410, 51032)

for i, sign in ipairs(signs) do
	local pos = Position(32957, 31399 + i * 3, 15)
	quest.step(pos, 50691 + i, function(player)
		local ref = participant(player)
		if not ref or player:getPosition() ~= pos then
			return
		end
		if ref.sign then
			player:sendCancelMessage("Your sign is already fixed: " .. ref.sign .. ".")
			return
		end
		ref.sign = sign
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You chose " .. sign .. ". Your magic activates automatically every three seconds.")
	end)
end

local function enemy(run, id)
	local actor = run.actors[id]
	if actor and (actor.role == "wave" or actor.role == "leader" or actor.role == "objective") then
		return run.owned(run, id)
	end
end

-- Direct health changes bypass native weapon damage while retaining the engine death path.
local function strike(target, amount)
	if target:getHealth() > 0 then
		target:getPosition():sendMagicEffect(CONST_ME_DRAWBLOOD)
		target:addHealth(-amount, COMBAT_UNDEFINEDDAMAGE)
	end
end

local function weapon(id, spec)
	local range = spec.range
	local action = Action()
	function action.onUse(player, item, fromPosition, target)
		local ref = participant(player)
		if not ref or item:getId() ~= id or item:getTopParent() ~= player then
			return false
		end
		if not ref.sign then
			player:sendCancelMessage("Step on a magic sign before using the ritual weapons.")
			return true
		end
		if not target or not target:isCreature() or not target:isMonster() or enemy(current, target:getId()) ~= target then
			return false
		end
		local from, to = player:getPosition(), target:getPosition()
		if from.z ~= to.z or from:getDistance(to) > range or not from:isSightClear(to, true) or target:getHealth() <= 0 then
			return false
		end
		if not item:transform(spec.spent) then
			return false
		end
		item:decay()
		if range > 1 then
			from:sendDistanceEffect(to, CONST_ANI_SMALLSTONE)
			strike(target, 1100)
		else
			strike(target, 2200)
		end
		return true
	end
	action:allowFarUse(range > 1)
	action:id(id)
	action:register()
end
for id, spec in pairs(weapons) do
	weapon(id, spec)
end

local function cast(run, player, ref, now)
	local center = player:getPosition()
	if ref.sign == "trap" and now >= (ref.nextCast or 0) then
		ref.trap = center
		ref.nextCast = now + 3
		center:sendMagicEffect(CONST_ME_MAGIC_RED)
	end
	if ref.sign ~= "trap" then
		if now < (ref.nextCast or 0) then
			return
		end
		ref.nextCast = now + 3
	end
	if ref.sign == "circle" then
		for x = -2, 2 do
			for y = -2, 2 do
				if math.max(math.abs(x), math.abs(y)) == 2 then
					Position(center.x + x, center.y + y, center.z):sendMagicEffect(CONST_ME_MAGIC_BLUE)
				end
			end
		end
	elseif ref.sign == "wave" then
		for x = center.x - 1, math.max(32919, center.x - 7), -1 do
			Position(x, center.y, center.z):sendMagicEffect(CONST_ME_MAGIC_RED)
		end
	end
	local power = 1 + (ref.power or 0) * 0.5
	for id in pairs(run.actors) do
		local monster = enemy(run, id)
		if monster then
			local pos = monster:getPosition()
			local dx, dy = center.x - pos.x, math.abs(center.y - pos.y)
			if ref.sign == "circle" and center:getDistance(pos) <= 2 then
				strike(monster, 2200 * power)
			elseif ref.sign == "wave" and dx > 0 and dx <= 7 and dy <= 1 and center:isSightClear(pos, true) then
				strike(monster, 2600 * power)
			elseif ref.trap and pos == ref.trap then
				ref.trap = nil
				strike(monster, 5000 * power)
			end
		end
	end
end

local function advanceEnemy(run, monster, role, now)
	local pos = monster:getPosition()
	if role == "leader" and now % 3 == 0 then
		for id in pairs(run.team) do
			local player = run.member(run, id)
			if player and player:getPosition():getDistance(pos) <= 2 then
				local fear = Condition(CONDITION_FEARED)
				fear:setParameter(CONDITION_PARAM_TICKS, 1500)
				player:addCondition(fear)
			end
		end
	end
	if pos:getDistance(altar) <= 1 then
		local protector = run.owned(run, run.protector)
		if role == "objective" then
			strike(protector, protector:getHealth())
		elseif role == "leader" then
			strike(protector, 1200)
		else
			strike(protector, 400)
		end
		return
	end
	if role == "leader" and now % 2 == 1 then
		return
	end
	monster:setMoveLocked(false)
	local path = monster:getPathTo(altar, 0, 1, true, true, 50)
	if path and #path > 0 then
		-- Canary consumes the path from the back, starting at the monster.
		-- Moving by direction uses FLAG_NOLIMIT. Respect defenders blocking this tile.
		pos:getNextPosition(path[#path])
		local tile = Tile(pos)
		if tile and not tile:getTopCreature() then
			monster:move(tile)
		end
	end
	monster:setMoveLocked(true)
end

function ritual.tick(run, now)
	local protector = run.owned(run, run.protector)
	if not protector or protector:getPosition() ~= altar then
		return false
	end
	if protector:getHealth() <= 0 then
		fail(run)
		return false
	end
	if now >= run.batAt then
		if not run.bat or not run.owned(run, run.bat) then
			run.bat = run.spawn(run, "Ritual Bat", Position(32953, 31405, 15), "bat")
		end
		run.batAt = now + 30
	end
	local bat = run.bat and run.owned(run, run.bat)
	local nearest
	for id, actor in pairs(run.actors) do
		local monster = enemy(run, id)
		if monster and monster:getHealth() > 0 then
			advanceEnemy(run, monster, actor.role, now)
			if protector:getHealth() <= 0 then
				fail(run)
				return false
			end
			if not nearest or monster:getPosition():getDistance(altar) < nearest:getPosition():getDistance(altar) then
				nearest = monster
			end
		elseif not monster and actor.role ~= "bat" and actor.role ~= "protector" then
			return false
		end
	end
	if bat and nearest and bat:getPosition():getDistance(nearest:getPosition()) <= 7 then
		bat:getPosition():sendDistanceEffect(nearest:getPosition(), CONST_ANI_SMALLSTONE)
		strike(nearest, 400)
	end
	for id, ref in pairs(run.team) do
		local player = run.member(run, id)
		if player and ref.sign then
			cast(run, player, ref, now)
		end
	end
	return true
end

local protection = CreatureEvent("RitualHealth")
function protection.onHealthChange(creature, attacker, primary, primaryType, secondary, secondaryType)
	return 0, primaryType, 0, secondaryType
end
protection:register()
