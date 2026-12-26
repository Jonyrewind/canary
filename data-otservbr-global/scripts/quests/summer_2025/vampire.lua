local quest = SummerQuests
local vampire = {}
quest.vampire = vampire
local current
local attackSeconds = 140
local cloudSeconds = 5
local vectors = {
	[DIRECTION_NORTH] = { 0, -1 },
	[DIRECTION_EAST] = { 1, 0 },
	[DIRECTION_SOUTH] = { 0, 1 },
	[DIRECTION_WEST] = { -1, 0 },
	[DIRECTION_NORTHEAST] = { 1, -1 },
	[DIRECTION_NORTHWEST] = { -1, -1 },
	[DIRECTION_SOUTHEAST] = { 1, 1 },
	[DIRECTION_SOUTHWEST] = { -1, 1 },
}

function vampire.prepare(run, owned, member, spawn, forget)
	run.vampire = { firstPhase = true }
	run.owned = owned
	run.member = member
	run.spawn = spawn
	run.forget = forget
	current = run
end

function vampire.start(run)
	local now = os.time()
	run.phaseAt = now + attackSeconds
	run.vampire.poolAt = now + 5
	run.vampire.waveAt = now + 3
end

function vampire.cleanup(run)
	if current == run then
		current = nil
	end
end

local function live(run)
	return run and run == current and run.started and not run.failed and not run.won and os.time() < run.deadline
end

local function threshold(state, boss)
	if state.firstPhase then
		return math.ceil(boss:getMaxHealth() / 2)
	elseif not state.nextCloud and not state.cloudUntil then
		return math.ceil(boss:getMaxHealth() / 4)
	end
end

local function protected(run, id)
	local actor = run.actors[id]
	return actor and (actor.role == "bat" or actor.role == "pool" or (id == run.objective and run.vampire.cloudUntil ~= nil))
end

-- Combat callbacks see signed amounts, while health-change events see magnitudes.
function vampire.combat(run, id, damage)
	if id == run.objective and run.vampire.cloudUntil then
		damage.primary.value = 0
		damage.secondary.value = 0
	end
end

local health = CreatureEvent("VampireProtection")
function health.onHealthChange(target, attacker, primary, primaryType, secondary, secondaryType)
	local run = current
	local id = target:getId()
	if not live(run) or run.owned(run, id) ~= target then
		return primary, primaryType, secondary, secondaryType
	end
	if id == run.objective and not run.vampire.cloudUntil then
		local floor = threshold(run.vampire, target)
		if floor then
			local available = math.max(0, target:getHealth() - floor)
			if primaryType ~= COMBAT_HEALING then
				primary = math.min(math.abs(primary), available)
				available = available - primary
			end
			if secondaryType ~= COMBAT_HEALING then
				secondary = math.min(math.abs(secondary), available)
			end
		end
		return primary, primaryType, secondary, secondaryType
	end
	if run.actors[id].role == "pool" or not protected(run, id) then
		return primary, primaryType, secondary, secondaryType
	end
	if run.actors[id].role == "bat" and attacker and attacker ~= target then
		local source = attacker:isPlayer() and attacker or attacker:getMaster()
		if source and source:isPlayer() and run.member(run, source:getId()) == source then
			local amount = primaryType == COMBAT_HEALING and 0 or math.abs(primary)
			if secondaryType ~= COMBAT_HEALING then
				amount = amount + math.abs(secondary)
			end
			if amount > 0 then
				source:addHealth(-amount, COMBAT_UNDEFINEDDAMAGE)
			end
		end
	end
	return 0, primaryType, 0, secondaryType
end
health:register()

-- Originless health changes bypass onHealthChange.
local mortality = CreatureEvent("VampireMortality")
function mortality.onPrepareDeath(creature)
	local run = current
	local id = creature:getId()
	if live(run) and id == run.objective and run.owned(run, id) == creature then
		local floor = threshold(run.vampire, creature)
		if floor then
			creature:setHealth(floor)
			return false
		end
	end
	if live(run) and protected(run, id) and run.owned(run, id) == creature then
		creature:setHealth(run.actors[id].role == "objective" and run.vampire.cloudHealth or creature:getMaxHealth())
		return false
	end
	return true
end
mortality:register()

local function regenerate(state, now)
	local elapsed = math.max(0, now - state.healedAt)
	state.health = math.min(state.maximum, state.health + math.ceil(state.maximum / 200) * elapsed)
	state.healedAt = now
end

local function removeBats(run)
	for id, actor in pairs(run.actors) do
		if actor.role == "bat" then
			local bat = run.owned(run, id)
			run.forget(run, id)
			if bat then
				bat:remove()
			end
		end
	end
end

function vampire.death(run, role, id)
	if not live(run) then
		return false
	end
	local state = run.vampire
	if role == "essence" and state.hidden and state.essences[id] then
		state.essences[id] = nil
		if not next(state.essences) then
			regenerate(state, os.time())
			removeBats(run)
			state.returning = true
		end
	elseif role == "objective" and id == run.objective and not state.hidden and not state.cloudUntil and not state.firstPhase and state.nextCloud then
		return true
	else
		run.failed = true
	end
	return false
end

local function disappear(run, boss, now)
	local state = run.vampire
	state.hidden = true
	state.firstPhase = false
	state.healedAt = now
	state.health = boss:getHealth()
	state.maximum = boss:getMaxHealth()
	state.essences = {}
	local pos = boss:getPosition()
	pos:sendMagicEffect(CONST_ME_MAGIC_RED)
	run.forget(run, run.objective)
	run.objective = nil
	if not boss:remove() then
		return false
	end
	for _, tile in ipairs(run.room.essences) do
		local id = run.spawn(run, "Vampiric Essence", tile, "essence")
		if not id then
			return false
		end
		state.essences[id] = true
	end
	for _, tile in ipairs(run.room.bats) do
		local id = run.spawn(run, "Vampire Bat", tile, "bat")
		if not id then
			return false
		end
		run.owned(run, id):setStorageValue("ignore-challenge", 1)
	end
	for id in pairs(run.team) do
		local player = run.member(run, id)
		if player then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Vladrukh is regenerating! Destroy all four Essences. Hide from the Vampire Bats and avoid area attacks.")
		end
	end
	return true
end

local function returnBoss(run, now)
	local state = run.vampire
	local id = run.spawn(run, run.room.objective[1], run.room.objective[2], "objective")
	local boss = id and run.owned(run, id)
	if not boss then
		return false
	end
	run.objective = id
	boss:setHealth(state.health)
	state.hidden = false
	state.returning = false
	state.waveAt = now + 3
	run.phaseAt = now + attackSeconds
	boss:getPosition():sendMagicEffect(CONST_ME_MAGIC_RED)
	return true
end

local function wave(run, boss)
	local origin = boss:getPosition()
	local facing = vectors[boss:getDirection()]
	if not facing or not boss:getTarget() then
		return
	end
	local dx, dy = facing[1], facing[2]
	local healed = {}
	for distance = 1, 6 do
		local width = math.floor(distance / 2)
		for offset = -width, width do
			local pos = Position(origin.x + dx * distance - dy * offset, origin.y + dy * distance + dx * offset, origin.z)
			if origin:getDistance(pos) <= 6 and pos:isInRange(run.room.bounds[1], run.room.bounds[2]) and origin:isSightClear(pos, true) then
				local tile = Tile(pos)
				if tile then
					pos:sendMagicEffect(CONST_ME_DRAWBLOOD)
					for _, victim in ipairs(tile:getCreatures() or {}) do
						local id = victim:getId()
						local actor = run.actors[id]
						if actor and actor.role == "pool" and not healed[id] and run.owned(run, id) == victim then
							healed[id] = true
							boss:addHealth(4000)
							origin:sendMagicEffect(CONST_ME_MAGIC_RED)
						elseif victim:isPlayer() or victim:getMaster() then
							doTargetCombatHealth(boss, victim, COMBAT_DEATHDAMAGE, -900, -1800, CONST_ME_MORTAREA)
						end
					end
				end
			end
		end
	end
end

local function cloud(run, boss, now)
	local state = run.vampire
	if now >= state.cloudUntil then
		boss:setHealth(state.cloudHealth)
		boss:setOutfit(state.outfit)
		state.cloudUntil = nil
		state.nextCloud = now + 15
		return
	end
	if boss:getHealth() ~= state.cloudHealth then
		boss:setHealth(state.cloudHealth)
	end
	local center = boss:getPosition()
	center:sendMagicEffect(CONST_ME_POISONAREA)
	for _, target in ipairs(Game.getSpectators(center, false, false, 3, 3, 3, 3) or {}) do
		if target:isPlayer() or target:getMaster() then
			doTargetCombatHealth(boss, target, COMBAT_EARTHDAMAGE, -1600, -2600, CONST_ME_POISONAREA)
		end
	end
end

function vampire.tick(run, now)
	local state = run.vampire
	if not live(run) then
		return false
	end
	if state.poolAt and now >= state.poolAt then
		for _, pos in ipairs(run.room.pools) do
			if not run.spawn(run, "Blood Pool", pos, "pool") then
				return false
			end
		end
		state.poolAt = nil
	end
	for id, actor in pairs(run.actors) do
		local monster = run.owned(run, id)
		if not monster or not monster:getPosition():isInRange(run.room.bounds[1], run.room.bounds[2]) then
			return false
		end
		if actor.role == "bat" and monster:getHealth() < monster:getMaxHealth() then
			monster:setHealth(monster:getMaxHealth())
		end
	end
	if state.returning then
		return returnBoss(run, now)
	end
	if state.hidden then
		regenerate(state, now)
		return true
	end
	local boss = run.owned(run, run.objective)
	if not boss or boss:getHealth() <= 0 then
		return false
	end
	if state.cloudUntil then
		cloud(run, boss, now)
	elseif now >= run.phaseAt or (state.firstPhase and boss:getHealth() <= threshold(state, boss)) then
		return disappear(run, boss, now)
	elseif boss:getHealth() <= boss:getMaxHealth() / 4 and now >= (state.nextCloud or 0) then
		state.outfit = boss:getOutfit()
		state.cloudHealth = boss:getHealth()
		state.cloudUntil = now + cloudSeconds
		cloud(run, boss, now)
		boss:setOutfit({ lookTypeEx = 2134 })
	elseif now >= state.waveAt then
		state.waveAt = now + 3
		wave(run, boss)
	end
	return true
end
