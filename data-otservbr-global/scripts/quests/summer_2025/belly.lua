local quest = SummerQuests
local belly = { retry = kv.scoped("belly-of-the-beast") }
quest.belly = belly

local walls = {
	{ 32921, 31504, 31506 },
	{ 32920, 31506, 31508 },
	{ 32906, 31517, 31519 },
	{ 32907, 31517, 31519 },
	{ 32937, 31520, 31520 },
	{ 32936, 31520, 31523 },
	{ 32935, 31521, 31523 },
}
local fluid = { [50753] = true, [50754] = true }
local current

local function scan(room)
	local pools, centers = {}, {}
	local low, high = room.bounds[1], room.bounds[2]
	for x = low.x, high.x do
		for y = low.y, high.y do
			local pos = Position(x, y, low.z)
			local tile = Tile(pos)
			if tile and tile:isWalkable(true, false, true) then
				table.insert(centers, pos)
			end
			for _, item in ipairs(tile and tile:getItems() or {}) do
				local id = item:getId()
				if fluid[id] then
					table.insert(pools, { pos = pos, id = id })
				end
			end
		end
	end
	return pools, centers
end

local function damage(player, amount, kind, effect)
	if player:getHealth() > 0 then
		player:getPosition():sendMagicEffect(effect)
		player:addHealth(-amount, kind)
	end
end

local function agony(player)
	damage(player, math.random(600, 1200), COMBAT_AGONYDAMAGE, CONST_ME_AGONY)
end

local function toggle(run, visible)
	if run.visible == visible then
		return
	end
	run.visible = visible
	for _, pool in ipairs(run.pools) do
		local item = quest.at(pool.pos, pool.id)
		if visible then
			if not item and Game.createItem(pool.id, 1, pool.pos) and current == run then
				local tile = Tile(pool.pos)
				for _, creature in ipairs(tile and tile:getCreatures() or {}) do
					if creature:isPlayer() and creature:getPosition() == pool.pos and run.member(run, creature:getId()) == creature then
						agony(creature)
					end
				end
			end
		elseif item then
			item:remove()
		end
	end
end

function belly.prepare(run, owned, member, spawn)
	run.belly = true
	run.owned = owned
	run.member = member
	run.spawn = spawn
	run.pending = {}
	run.visible = true
	run.pools, run.centers = scan(run.room)
	for _, column in ipairs(walls) do
		for y = column[2], column[3] do
			if not spawn(run, "Vampiric Flesh", Position(column[1], y, 15), "wall") then
				return false
			end
		end
	end
	current = run
	return true
end

function belly.cleanup(run)
	if current ~= run then
		return
	end
	current = nil
	run.pending = {}
	if run.started and not run.won then
		local expires = os.time() + 3600
		for id, ref in pairs(run.team) do
			belly.retry:set(tostring(ref.guid), expires)
			local player = run.member(run, id)
			if player then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You failed to destroy the Vampiric Heart. You may try again in one hour.")
			end
		end
	end
	toggle(run, true)
end

function belly.respawn(run, home)
	if run == current then
		table.insert(run.pending, { home = home, due = os.time() + 8 })
	end
end

local function live(run)
	return run and run == current and run.started and not run.won and not run.failed and os.time() < run.deadline
end

local step = MoveEvent()
function step.onStepIn(player, item, pos)
	local run = current
	if live(run) and run.visible and player:isPlayer() and player:getPosition() == pos and item:getPosition() == pos and fluid[item:getId()] and run.member(run, player:getId()) == player then
		agony(player)
	end
	return true
end
step:type("stepin")
step:id(50753, 50754)
step:register()

local reflection = CreatureEvent("BellyReflection")
function reflection.onHealthChange(target, attacker, primary, primaryType, secondary, secondaryType)
	local run = current
	if live(run) and attacker and run.owned(run, target:getId()) == target then
		local player = attacker:isPlayer() and attacker or attacker:getMaster()
		if player and player:isPlayer() and run.member(run, player:getId()) == player then
			local dealt = primaryType == COMBAT_HEALING and 0 or math.abs(primary)
			if secondaryType ~= COMBAT_HEALING then
				dealt = dealt + math.abs(secondary)
			end
			local damageDealt = math.min(dealt, target:getHealth())
			local reflected = target:getName() == "Vampiric Flesh" and damageDealt or math.floor(damageDealt / 4)
			if reflected > 0 then
				damage(player, reflected, COMBAT_UNDEFINEDDAMAGE, CONST_ME_DRAWBLOOD)
			end
		end
	end
	return primary, primaryType, secondary, secondaryType
end
reflection:register()

local function explosion(run, now)
	if #run.centers == 0 or run.lastPulse == now then
		return
	end
	run.lastPulse = now
	if not run.blastUntil or now >= run.blastUntil then
		local index = math.random(#run.centers)
		if index == run.blastIndex then
			index = index % #run.centers + 1
		end
		run.blastIndex = index
		run.blastUntil = now + 4
	end
	local center = run.centers[run.blastIndex]
	local radius = math.floor(#AREA_CIRCLE5X5 / 2)
	for y, row in ipairs(AREA_CIRCLE5X5) do
		for x, value in ipairs(row) do
			if value ~= 0 then
				local pos = Position(center.x + x - radius - 1, center.y + y - radius - 1, center.z)
				local tile = Tile(pos)
				if tile and pos:isInRange(run.room.bounds[1], run.room.bounds[2]) and center:isSightClear(pos, true) then
					pos:sendMagicEffect(CONST_ME_HITBYPOISON)
					for _, player in ipairs(tile:getCreatures() or {}) do
						if player:isPlayer() and player:getPosition() == pos and run.member(run, player:getId()) == player then
							player:addHealth(-1200, COMBAT_EARTHDAMAGE)
						end
					end
				end
			end
		end
	end
end

function belly.tick(run, now)
	local heart = run.owned(run, run.objective)
	if not live(run) or not heart or heart:getPosition() ~= run.room.objective[2] then
		return false
	end
	if heart:getHealth() <= 0 then
		return true
	end
	for i = #run.pending, 1, -1 do
		local slot = run.pending[i]
		if now >= slot.due then
			local tile = Tile(slot.home)
			if tile and not tile:getTopCreature() and run.spawn(run, "Digestive Ooze", slot.home, "ooze") then
				table.remove(run.pending, i)
			else
				slot.due = now + 1
			end
		end
	end

	local elapsed = run.room.duration - (run.deadline - now)
	toggle(run, elapsed % 10 < 6)
	explosion(run, now)
	local center = heart:getPosition()
	for _, creature in ipairs(Game.getSpectators(center, false, false, 4, 4, 4, 4) or {}) do
		local pos = creature:getPosition()
		if creature ~= heart and pos.z == center.z and center:getDistance(pos) <= 4 and (creature:isPlayer() or creature:isMonster()) then
			damage(creature, 1000, COMBAT_EARTHDAMAGE, CONST_ME_GREEN_RINGS)
		end
	end
	return true
end
