local fires = {
	Position(33977, 31843, 8),
	Position(34000, 31855, 8),
	Position(34029, 31855, 8),
	Position(34062, 31777, 9),
	Position(34075, 31777, 9),
	Position(34062, 31789, 9),
	Position(34075, 31801, 9),
	Position(34035, 31884, 9),
	Position(34035, 31836, 10),
}
local fireRange = 5
local waveDuration = 15000
local waveSize = 5
local cycles = {}
local generation = 0

local function fireIsActive(index, now)
	local position = fires[index]
	local tile = Tile(position)
	return (now + (index - 1) * 30) % 300 < 60
		and tile
		and tile:getItemById(10965)
		and tile:getItemById(10966)
		and (tile:getItemById(1996) or tile:getItemById(1997))
end

local function spawnNear(name, center)
	for radius = 1, 3 do
		for dy = -radius, radius do
			for dx = -radius, radius do
				if math.max(math.abs(dx), math.abs(dy)) == radius then
					local position = Position(center.x + dx, center.y + dy, center.z)
					local tile = Tile(position)
					if tile and tile:isWalkable(true, true, true, true) and not tile:hasFlag(TILESTATE_TELEPORT) then
						local monster = Game.createMonster(name, position)
						if monster then
							return monster
						end
					end
				end
			end
		end
	end
end

local function expire(index, expectedGeneration)
	local cycle = cycles[index]
	if not cycle or cycle.generation ~= expectedGeneration or cycle.remaining == 0 then
		return
	end
	cycles[index] = nil
	for id in pairs(cycle.wave) do
		local monster = Monster(id)
		if monster and monster:getName() == "Iks Churrascan" then
			monster:remove()
		end
	end
end

local function startWave(index, now)
	generation = generation + 1
	local cycle = { generation = generation, wave = {}, remaining = waveSize, expiresAt = now + waveDuration / 1000 }
	cycles[index] = cycle
	for _ = 1, waveSize do
		local monster = spawnNear("Iks Churrascan", fires[index])
		if not monster then
			expire(index, cycle.generation)
			return
		end
		cycle.wave[monster:getId()] = true
		monster:registerEvent("IksupanCrossedSpearsWave")
	end
	cycle.timeout = addEvent(expire, waveDuration, index, cycle.generation)
end

local kills = CreatureEvent("IksupanCrossedSpearsKill")
function kills.onDeath(creature, corpse, killer)
	local master = killer and killer:getMaster()
	if not killer or not (killer:isPlayer() or (master and master:isPlayer())) then
		return true
	end

	local position = creature:getPosition()
	local now = os.time()
	local nearest, distance
	for index, fire in ipairs(fires) do
		if position.z == fire.z then
			local range = math.max(math.abs(position.x - fire.x), math.abs(position.y - fire.y))
			if range <= fireRange and (not distance or range < distance) and fireIsActive(index, now) then
				nearest, distance = index, range
			end
		end
	end
	if nearest then
		local cycle = cycles[nearest]
		if cycle and cycle.rareId and not Monster(cycle.rareId) then
			cycles[nearest] = nil
		end
		if not cycles[nearest] and math.random(5) == 1 then
			startWave(nearest, now)
		end
	end
	return true
end
kills:register()

local waveDeath = CreatureEvent("IksupanCrossedSpearsWave")
function waveDeath.onDeath(creature)
	local id = creature:getId()
	for index, cycle in pairs(cycles) do
		if cycle.wave[id] then
			cycle.wave[id] = nil
			if os.time() >= cycle.expiresAt then
				stopEvent(cycle.timeout)
				expire(index, cycle.generation)
				break
			end
			cycle.remaining = cycle.remaining - 1
			if cycle.remaining == 0 then
				stopEvent(cycle.timeout)
				local rare = spawnNear("Iks Ahpututu", fires[index])
				if rare then
					cycle.rareId = rare:getId()
					rare:registerEvent("IksupanCrossedSpearsRare")
				else
					cycles[index] = nil
				end
			end
			break
		end
	end
	return true
end
waveDeath:register()

local rareDeath = CreatureEvent("IksupanCrossedSpearsRare")
function rareDeath.onDeath(creature)
	for index, cycle in pairs(cycles) do
		if cycle.rareId == creature:getId() then
			cycles[index] = nil
			break
		end
	end
	return true
end
rareDeath:register()

local embers = GlobalEvent("IksupanCrossedSpearsEmbers")
function embers.onThink()
	local now = os.time()
	for index, position in ipairs(fires) do
		if fireIsActive(index, now) then
			position:sendMagicEffect(CONST_ME_FIREAREA)
		end
	end
	return true
end
embers:interval(4000)
embers:register()
