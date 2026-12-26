-- Run from the repository root with LuaJIT.
local scripts = "data-otservbr-global/scripts/quests/tibiadrome/"
local events, actions, moves, monsters, types, players, tiles = {}, {}, {}, {}, {}, {}, {}
local time = os.time
local now = time({ year = 2026, month = 12, day = 9, hour = 6 })
os.time = function(t)
	return t and time(t) or now
end
math.randomseed(31)

local function noop() end
local function yes()
	return true
end
local function key(p)
	return p.x .. "," .. p.y .. "," .. p.z
end
local meta = {
	__eq = function(a, b)
		return key(a) == key(b)
	end,
}
function Position(x, y, z)
	return setmetatable({
		x = x,
		y = y,
		z = z,
		getDistance = function(a, b)
			return math.max(math.abs(a.x - b.x), math.abs(a.y - b.y), math.abs(a.z - b.z))
		end,
		sendMagicEffect = noop,
	}, meta)
end
local zone = {
	addArea = function(self, a, b)
		self.a, self.b = a, b
	end,
	setRemoveDestination = noop,
	isInZone = function(self, p)
		return p.z == self.a.z and p.x >= self.a.x and p.x <= self.b.x and p.y >= self.a.y and p.y <= self.b.y
	end,
	getPlayers = function(self)
		local list = {}
		for _, player in pairs(players) do
			if self:isInZone(player.pos) then
				list[#list + 1] = player
			end
		end
		return list
	end,
}
function Zone()
	return zone
end
function ZoneEvent()
	return {
		register = function(self)
			events.zone = self
		end,
	}
end
local function event(registry, name)
	return {
		type = noop,
		interval = noop,
		position = function(self, p)
			self.key = key(p)
		end,
		id = function(self, id)
			self.key = id
		end,
		register = function(self)
			local k = self.key or name
			assert(not registry[k], "duplicate " .. k)
			registry[k] = self
		end,
	}
end
function Action()
	return event(actions)
end
function MoveEvent()
	return event(moves)
end
function GlobalEvent(name)
	return event(events, name)
end
CreatureEvent = GlobalEvent
function Condition(kind, _, sub)
	return {
		kind = kind,
		sub = sub,
		setParameter = function(self, k, v)
			self[k] = v
		end,
	}
end
CONDITION_ATTRIBUTES, CONDITION_DRUNK, CONDITION_ROOTED, CONDITION_FEARED = 1, 2, 3, 4
CONDITION_PARAM_BUFF_DAMAGEDEALT, CONDITION_PARAM_TICKS, CONDITION_PARAM_BUFF_DAMAGERECEIVED = 11, 12, 13
configManager = {
	getString = function()
		return "06:00:00"
	end,
}
configKeys = {}
local function makeTile(p, ground, object)
	local tile = {
		objects = {},
		getGround = function()
			return {
				getId = function()
					return ground
				end,
			}
		end,
		getItemById = function(self, id)
			return self.objects[id]
		end,
		getCreatures = function()
			local list = {}
			for _, group in ipairs({ players, monsters }) do
				for _, c in pairs(group) do
					if c.pos == p then
						list[#list + 1] = c
					end
				end
			end
			return list
		end,
		getTopCreature = function(self)
			return self:getCreatures()[1]
		end,
		hasFlag = function(self)
			return self.blocked
		end,
	}
	tiles[key(p)] = tile
	if object then
		tile.objects[object] = {
			setAttribute = function(self, _, v)
				self.action = v
			end,
			setDestination = function(self, dest)
				self.dest = dest
			end,
		}
	end
	return tile.objects[object]
end
function Tile(p)
	return tiles[key(p)]
end
function Player(id)
	return type(id) == "table" and players[id.id] or players[id]
end
function Monster(id)
	return monsters[id]
end
local function entity(id, name, pos)
	return {
		id = id,
		pos = pos,
		name = name,
		conditions = {},
		handlers = {},
		hp = 750,
		mana = 400,
		getId = function(self)
			return self.id
		end,
		getName = function(self)
			return self.name
		end,
		getPosition = function(self)
			return self.pos
		end,
		getMaster = noop,
		setTarget = noop,
		getPlayer = function(self)
			return players[self.id]
		end,
		getHealth = function(self)
			return self.hp
		end,
		setHealth = function(self, hp)
			self.hp = hp
		end,
		getMaxHealth = function(self)
			return self.maxHp
		end,
		setMaxHealth = function(self, hp)
			self.maxHp = hp
		end,
		addCondition = function(self, c)
			self.conditions[c.kind .. "-" .. c.sub] = c
			return true
		end,
		getCondition = function(self, kind, _, sub)
			return self.conditions[kind .. "-" .. sub]
		end,
		removeCondition = function(self, kind, _, sub)
			self.conditions[kind .. "-" .. sub] = nil
		end,
		teleportTo = function(self, dest)
			local inside = zone:isInZone(self.pos)
			if not inside and zone:isInZone(dest) and not events.zone.beforeEnter(zone, self) then
				return false
			end
			self.pos = dest
			if inside and not zone:isInZone(dest) then
				events.zone.afterLeave(zone, self)
			end
			return true
		end,
		registerEvent = function(self, name)
			assert(events[name] and not self.handlers[name])
			self.handlers[name] = events[name]
			return true
		end,
		unregisterEvent = function(self, name)
			self.handlers[name] = nil
		end,
		remove = function(self)
			monsters[self.id] = nil
		end,
	}
end
local function stage(id, level)
	local p = entity(id, "Player " .. id, Position(32289, 32198 + id, 12))
	p.level, p.session, p.guid, p.premium = level, 123, id + 10, true
	p.storage, p.titles, p.inbox = {}, {}, {}
	p.getLevel = function(self)
		return self.level
	end
	p.getExperience = function(self)
		return self.level * 100
	end
	p.isPremium = function(self)
		return self.premium
	end
	p.isPlayer = yes
	p.getGuid = function(self)
		return self.guid
	end
	p.getLastLoginSaved = function(self)
		return self.session
	end
	p.getStorageValue = function(self, k)
		return self.storage[k] or -1
	end
	p.setStorageValue = function(self, k, v)
		self.storage[k] = v
	end
	p.setTitleUnlocked = function(self, k, v)
		self.titles[k] = v
	end
	p.getMana = function(self)
		return self.mana
	end
	p.addMana = function(self, delta)
		self.mana = self.mana + delta
	end
	p.sendTextMessage = function(self, _, text)
		self.message = text
	end
	p.showTextDialog = function(self, _, text)
		self.dialog = text
	end
	p.getInbox = function(self)
		return {
			addItem = function(_, item)
				if self.full then
					return false
				end
				self.inbox[#self.inbox + 1] = item
				return true
			end,
		}
	end
	players[id] = p
	return p
end
local count, failSpawn, records, reward, npc = 0, nil, {}, {}, nil
Game = {
	getPlayers = function()
		return players
	end,
	createTile = function(pos)
		makeTile(pos)
		return Tile(pos)
	end,
	createItem = function(id, _, pos)
		makeTile(pos, id)
		return Tile(pos):getGround()
	end,
	createNpc = function(name, pos)
		npc = { name, pos }
	end,
	createMonsterType = function(name)
		return {
			register = function(_, spec)
				types[name] = spec
			end,
		}
	end,
	createMonster = function(name, pos)
		count = count + 1
		if count == failSpawn then
			return nil
		end
		assert(types[name] and not Tile(pos):hasFlag() and not Tile(pos):getTopCreature())
		local monster = entity(100 + count, name, pos)
		monsters[monster.id] = monster
		return monster
	end,
}
function doTargetCombatHealth(_, p, _, value)
	p.hp = p.hp + value
end
db = {
	storeQuery = function(sql)
		if sql:find("AS oldest") then
			return { oldest = 0 }
		end
		if sql:find("AS waves") then
			return reward
		end
		return false
	end,
	query = function(sql)
		records[#records + 1] = sql
		return true
	end,
}
Result = {
	getNumber = function(row, k)
		return row[k] or 0
	end,
	free = noop,
}
dofile("data-otservbr-global/lib/others/tibiadrome.lua")
dofile("data-otservbr-global/monster/tibiadrome/arena.lua")
dofile(scripts .. "arena.lua")
dofile(scripts .. "hall.lua")
local D = Tibiadrome
local k = D.keys
assert(D.rotation(now) == D.rotation(now - 1) + 1)
assert(D.rotation(now + 13 * 86400) == D.rotation(now))
for i = 950, 1050 do
	local pair = D.modifierPair(i)
	assert(pair[1] ~= pair[2] and D.modifiers[pair[1]] and D.modifiers[pair[2]])
end
local entrance = makeTile(Position(32352, 32221, 7), 429, 1959)
events.DromeStartup.onStartup()
assert(not D.ready and not entrance.dest)
makeTile(D.lever, 429, 8911)
makeTile(D.lobby, 7760)
makeTile(Position(32291, 32208, 12), 429, 1977)
makeTile(D.counter, 7760)
local back = makeTile(Position(32285, 32205, 11), 11000, 1959)
local gate = makeTile(Position(32291, 32205, 12), 410, 22504)
for i = 1, 5 do
	makeTile(Position(32289, 32198 + i, 12), 429)
end
for x = 32283, 32298 do
	for y = 32179, 32194 do
		makeTile(Position(x, y, 12), 103)
	end
end
makeTile(Position(32284, 32182, 12), 23900)
Tile(Position(32289, 32186, 12)).blocked = true
local center = Position(32290, 32186, 12)
makeTile(center, 103, 21298)
makeTile(D.exit, 103, 34111)
events.DromeStartup.onStartup()
assert(#D.tiles == 254)
assert(D.ready and entrance.dest == Position(32286, 32205, 11) and back.dest == Position(32353, 32222, 7))
assert(Tile(Position(32291, 32208, 11)):getGround():getId() == 469)
assert(gate.action == 1050 and npc[1] == "Lorenzo" and npc[2] == D.counter)
local function tick(seconds)
	now = now + seconds
	assert(events.DromeWaves.onThink())
end
local function use(p, pos)
	return actions[key(pos)].onUse(p, { itemid = 2342 }, pos, nil, pos)
end
local function start(p)
	assert(use(p, D.lever))
end
local function kill(m, p)
	m.handlers.DromeKill.onDeath(m, nil, p, p)
	m:remove()
end
local a, b = stage(1, 75), stage(2, 49)
local board = Position(32285, 32207, 11)
assert(not use(a, board))
makeTile(board, 429, 36830)
assert(use(a, board) and a.dialog:find("Active combat modifiers"))
assert(use(a, center))
local leverObject = D.object(D.lever, 8911)
Tile(D.lever).objects[8911] = nil
assert(not use(a, D.lever))
Tile(D.lever).objects[8911] = leverObject
start(a)
assert(not D.run)
b.level = 120
start(a)
assert(not D.run)
b.level, b.premium = 50, false
start(a)
assert(not D.run)
b.premium = true
start(b)
assert(not D.run)
a.storage[k.start], b.storage[k.start] = 101, 99
start(a)
assert(D.run.wave == 100)
assert(not events.zone.beforeEnter(zone, stage(3, 70)))
players[3] = nil
tick(7)
assert(not next(monsters))
tick(1)
assert(D.run.expected == 8)
local _, first = next(monsters)
kill(first, a)
events.DromeKill.onDeath(first, nil, a, a)
assert(D.run.kills == 1)
for _, monster in pairs(monsters) do
	kill(monster, a)
end
assert(#records == 1)
tick(1)
assert(D.run.wave == 101 and #records == 1 and a.titles[84] and b.titles[84])
assert(records[1]:find("100,7500") and records[1]:find("100,5000"))
b.hp, b.mana = 1, 700
assert(not b.handlers.DromeDefeat.onPrepareDeath(b))
assert(b.hp == 750 and b.mana == 400 and b.pos == D.lobby and b.storage[k.start] == 95)
assert(b.storage[k.cooldown] == now + 3600 and not D.isFighting(b))
tick(8)
assert(D.run.expected == 4)
tick(120)
assert(not D.run and not next(monsters) and #records == 1)
assert(a.storage[k.start] == 96 and a.pos == D.lobby)
a.pos = Position(32289, 32199, 12)
start(a)
assert(not D.run)

-- An interrupted wave must not pay out or consume the entry cooldown.
a = stage(1, 50)
failSpawn = count + 2
start(a)
tick(8)
assert(not D.run and not next(monsters) and #records == 1 and not a.storage[k.cooldown])
a = stage(1, 50)
start(a)
tick(8)
local _, stale = next(monsters)
D.reset("Interrupted", true)
a = stage(1, 50)
count = stale.id - 101
start(a)
tick(8)
assert(monsters[stale.id])
events.DromeKill.onDeath(stale, nil, a, a)
assert(D.run.kills == 0)
monsters[stale.id]:remove()
tick(1)
assert(not D.run and not next(monsters) and #records == 1)

for size, expected in ipairs({ 4, 8, 11, 14, 17 }) do
	for i = 1, size do
		stage(i, 50)
	end
	a = players[1]
	start(a)
	tick(8)
	assert(D.run.expected == expected)
	if size == 1 then
		local portal = moves[key(D.exit)]
		local item = D.object(D.exit, 34111)
		Tile(D.exit).objects[34111] = nil
		portal.onStepIn(a, nil, D.exit)
		assert(D.isFighting(a))
		Tile(D.exit).objects[34111] = item
		portal.onStepIn(a, item, D.exit)
		assert(a.pos == D.lobby and not D.isFighting(a))
	else
		events.DromeLogout.onLogout(a)
		assert(not D.isFighting(a))
	end
	events.DromeShutdown.onShutdown()
	assert(not D.run and not next(monsters) and #records == 1)
end

-- Failed ejection keeps the death guard until movement becomes possible again.
players = {}
a = stage(1, 50)
start(a)
local move = a.teleportTo
a.teleportTo = function()
	return false
end
assert(not events.DromeDefeat.onPrepareDeath(a))
assert(a.handlers.DromeDefeat and a.storage[k.health] == 750)
a.teleportTo = move
tick(1)
assert(a.pos == D.lobby and not a.handlers.DromeDefeat and not D.run)

-- Drive the delayed effects through the registered clock.
players = {}
a = stage(1, 55)
start(a)
D.run.pair = { 5, 9 }
D.run.active = { [5] = true, [9] = true }
tick(8)
tick(15)
assert(#D.run.effects[5].marked == 100)
a.pos = D.run.effects[5].marked[1]
tick(3)
assert(a.hp == 300)
tick(2)
assert(#D.run.effects[9].marked == 1)
tick(6)
assert(a:getCondition(CONDITION_ROOTED, nil, 64009))
events.DromeLogout.onLogout(a)
assert(a.hp == 750 and not a:getCondition(CONDITION_ROOTED, nil, 64009))
tick(1)
assert(not D.run)

-- Shared death effects, low-health damage and the remaining timed modifiers.
a = stage(1, 60)
start(a)
D.run.active = { true, true, true, true }
D.run.pair = { 6, 7 }
tick(8)
local _, enemy = next(monsters)
enemy.hp = 5
tick(2)
assert(enemy:getCondition(CONDITION_ATTRIBUTES, nil, 64104))
enemy.pos = a.pos
kill(enemy, a)
assert(a.hp == 338)
tick(13)
local warp = D.run.effects[6].marked[1]
a.pos = warp
D.run.effects[7].trigger = now + 4
tick(3)
assert(a.pos ~= warp)
a.pos = D.run.effects[7].marked[1]
tick(1)
assert(a:getCondition(CONDITION_DRUNK, nil, 64007))
D.reset("Interrupted", true)
assert(not a:getCondition(CONDITION_DRUNK, nil, 64007))
a = stage(1, 60)
start(a)
D.run.active, D.run.pair = { [8] = true }, { 8 }
tick(8)
tick(20)
a.pos = D.run.effects[8].marked[1]
tick(1)
assert(not D.run.effects[8].marked)
tick(19)
tick(6)
assert(a:getCondition(CONDITION_FEARED, nil, 64008))
D.reset("Interrupted", true)

-- Restart recovery, tied rankings, payout cursor and retrying an undelivered prize.
a.hp, a.mana, a.pos = 7, 40, center
a.storage[k.health], a.storage[k.mana] = 550, 120
events.DromeLogin.onLogin(a)
assert(a.hp == 550 and a.mana == 120 and a.pos == D.lobby)
local entries = {}
for i = 1, 320 do
	entries[i] = { id = i, best = 400 - i }
end
D.prizes(entries)
assert(entries[5].potions == 3 and entries[6].potions == 2 and entries[11].potions == 1)
local lottery = 0
for i = 21, #entries do
	lottery = lottery + entries[i].potions
end
assert(lottery == 50)
reward = { waves = 85, champion = 1, rewards = 3 }
a.storage[k.start] = 90
a.full = true
assert(D.claim(a, D.current + 1))
assert(a.storage[k.points] == 850 and a.storage[k.start] == 85 and a.storage[k.pending] == 3 and a.titles[33])
a.full = false
assert(D.claim(a, D.current + 1))
assert(D.claim(a, D.current + 1))
assert(a.storage[k.points] == 850 and #a.inbox == 3 and a.storage[k.pending] == 0)
for _, potion in ipairs(a.inbox) do
	assert(potion >= 36723 and potion <= 36742)
end
-- Close a rotation once. An unavailable database must leave it eligible for retry.
local store, query = db.storeQuery, db.query
local oldest, writes = D.current - 1, 0
db.storeQuery = function(sql)
	if sql:find("AS oldest") then
		return { oldest = oldest }
	end
	assert(sql:find("ORDER BY r.best DESC, r.experience ASC, r.player_id ASC", 1, true))
	return { player_id = a.guid, best = 85, name = a.name }
end
Result.getString = Result.getNumber
Result.next = function()
	return false
end
db.query = function(sql)
	assert(sql:find("p.drome_score = p.drome_score + r.best", 1, true))
	assert(sql:find("WHEN 11 THEN 3", 1, true) and sql:find("AND r.place IS NULL", 1, true))
	writes = writes + 1
	if writes == 1 then
		return false
	end
	oldest = 0
	return true
end
assert(not D.settle(D.current))
assert(D.settle(D.current) and D.settle(D.current) and writes == 2)
db.storeQuery, db.query = store, query

-- Drive Lorenzo's real dialogue callbacks. Confirming twice and failed delivery cost nothing extra.
dofile("data/npclib/npc_system/keyword_handler.lua")
dofile("data/npclib/npc_system/npc_handler.lua")
dofile("data/npclib/npc_system/modules.lua")
NpcHandler.checkInteraction = yes
NpcHandler.isInRange = yes
local reply
NpcHandler.say = function(_, message)
	reply = message
end
TALKTYPE_PRIVATE_PN = 1
MsgContains = function(message, keyword)
	return message == keyword
end
local lorenzo = { register = noop }
Game.createNpcType = function()
	return lorenzo
end
dofile("data-otservbr-global/npc/lorenzo.lua")
local function say(word)
	lorenzo.onSay(lorenzo, a, TALKTYPE_PRIVATE_PN, word)
end
for _, keyword in ipairs({ "trade", "offers", "rewards", "shop" }) do
	a.dialog = nil
	say(keyword)
	assert(a.dialog and a.dialog:find("7. drome cube - 2500", 1, true))
end
a.storage[k.points] = 25000
a.addItem = function(self, id)
	self.reward = id
	return not self.full
end
a.full = true
say("drome cube")
say("yes")
assert(a.storage[k.points] == 25000)
a.full = false
say("drome cube")
say("yes")
say("yes")
assert(a.storage[k.points] == 22500 and a.reward == 36827)
a.hasMount = function(self, id)
	return self.mount == id
end
a.addMount = function(self, id)
	self.mount = id
	return true
end
a.addAchievement = noop
a.premium = false
say("phant")
say("yes")
assert(not a.mount and a.storage[k.points] == 22500)
a.premium = true
for i = 1, 2 do
	say("phant")
	say("yes")
end
assert(a.storage[k.points] == 14500 and a.mount == 182)
say("lower")
say("yes")
assert(a.storage[k.start] == 80)
do
	local badges, delivered = 0, nil
	local hasRoom, takePayment = true, true
	local originalCreateItem = Game.createItem
	Game.createItem = function(itemId, count)
		return {
			id = itemId,
			count = count,
			remove = function()
				delivered = nil
			end,
		}
	end
	a.getItemCount = function(_, itemId)
		assert(itemId == 23487)
		return badges
	end
	a.removeItem = function(_, itemId, count)
		assert(itemId == 23487 and badges >= count)
		if takePayment then
			badges = badges - count
		end
		return takePayment
	end
	FLAG_IGNOREAUTOSTACK, RETURNVALUE_NOERROR = 128, 0
	a.addItemEx = function(_, item, drop, index, flags)
		assert(not drop and index == INDEX_WHEREEVER and flags == FLAG_IGNOREAUTOSTACK)
		if hasRoom then
			delivered = item
			return RETURNVALUE_NOERROR
		end
		return 1
	end
	for _, offer in ipairs({
		{ "health", "regular", 266, 1 },
		{ "health", "strong", 236, 2 },
		{ "health", "great", 239, 4 },
		{ "health", "ultimate", 7643, 7 },
		{ "health", "supreme", 23375, 10 },
		{ "mana", "regular", 268, 1 },
		{ "mana", "strong", 237, 2 },
		{ "mana", "great", 238, 3 },
		{ "mana", "ultimate", 23373, 7 },
		{ "spirit", "great", 7642, 4 },
		{ "spirit", "ultimate", 23374, 8 },
	}) do
		badges, delivered = offer[4], nil
		say("exchange")
		say(offer[1])
		say(offer[2])
		assert(reply:find(offer[4] .. " arena badge") and reply:find("100 " .. offer[2] .. " " .. offer[1]))
		say("yes")
		assert(badges == 0 and delivered.id == offer[3] and delivered.count == 100)
	end
	local function buyGreatMana()
		delivered = nil
		say("mana")
		say("great")
		say("yes")
		assert(delivered == nil)
	end
	badges = 2
	buyGreatMana()
	assert(badges == 2)
	badges, hasRoom = 3, false
	buyGreatMana()
	assert(badges == 3)
	hasRoom, takePayment = true, false
	buyGreatMana()
	assert(badges == 3 and a.storage[k.points] == 14500)
	lorenzo.isMerchant = function()
		return false
	end
	lorenzo.getId = function()
		return 1
	end
	local ended = false
	lorenzo.removePlayerInteraction = function(_, player)
		ended = player == a
	end
	say("mana")
	say("great")
	say("no")
	assert(ended and reply == "No problem, take your time!")
	takePayment = true
	say("yes")
	assert(badges == 3 and delivered == nil)
	Game.createItem = originalCreateItem
end
local cube = {
	getId = function()
		return 36827
	end,
	transform = function(self, id, n)
		self.item, self.count = id, n
		return true
	end,
}
assert(actions[36827].onUse(a, cube))
assert(cube.item >= 36723 and cube.item <= 36742 and cube.count == 1)
do
	local expected = {
		[3586] = 20,
		[3035] = 5,
		[3097] = 1,
		[3051] = 1,
		[3049] = 1,
		[3053] = 1,
		[3098] = 1,
		[16119] = 1,
		[16120] = 1,
		[16121] = 1,
		[16125] = 1,
		[16126] = 1,
		[16127] = 1,
		[7439] = 1,
		[7440] = 1,
		[7443] = 1,
		[23489] = 1,
		[23490] = 1,
		[23491] = 1,
		[23492] = 1,
		[23493] = 1,
	}
	local originalRandom = math.random
	local effects = 0
	CONST_ME_CRAPS = 27
	local position = {
		sendMagicEffect = function(_, effect)
			assert(effect == CONST_ME_CRAPS)
			effects = effects + 1
		end,
	}
	local opener = {
		getPosition = function()
			return position
		end,
	}
	for roll = 1, 21 do
		math.random = function(limit)
			assert(limit == 21)
			return roll
		end
		assert(actions[23488].onUse(opener, cube))
		assert(expected[cube.item] == cube.count and effects == roll)
		expected[cube.item] = nil
	end
	assert(next(expected) == nil)
	math.random = originalRandom
end

-- Use the same potion action inside and outside the arena.
local potionAction
Action = function()
	potionAction = { id = noop, register = noop }
	return potionAction
end
Combat = function()
	return { setParameter = noop }
end
Condition = function()
	return { setParameter = noop }
end
VOCATION = { BASE_ID = {} }
configManager.getNumber = function()
	return 1000
end
configManager.getBoolean = yes
CONTAINER_POSITION = 65535
dofile("data/scripts/actions/items/potions.lua")
a = stage(1, 55)
a.getGroup = function()
	return { getAccess = yes }
end
a.kv = function()
	return { get = noop }
end
a.addAchievementProgress, a.say, a.updateSupplyTracker, a.isInGhostMode = noop, noop, noop, noop
a.addItem = function(self, id)
	self.flask = id
end
local bottle = {
	getId = function()
		return 266
	end,
	remove = function(self)
		self.used = true
	end,
}
local function drink()
	a.pos.sendSingleSoundEffect = noop
	a.hp = 5
	assert(potionAction.onUse(a, bottle, { x = CONTAINER_POSITION }, a))
	assert(a.hp > 5)
end
start(a)
drink()
assert(not bottle.used and not a.flask)
D.reset("Interrupted", true)
drink()
assert(bottle.used and a.flask == 285)
local staminaPotion
Concoction = {
	Ids = {},
	new = function(spec)
		if spec.id == 36725 then
			staminaPotion = spec.config
		end
		return { register = noop }
	end,
}
Global = { Storage = { TibiaDrome = {} } }
local definitions = assert(io.open("src/utils/utils_definitions.hpp"))
for name, id in definitions:read("*a"):gmatch("(%w+) = (367%d%d),") do
	if tonumber(id) >= 36723 and tonumber(id) <= 36742 then
		Concoction.Ids[name] = tonumber(id)
		Global.Storage.TibiaDrome[name] = {}
	end
end
definitions:close()
dofile("data/scripts/systems/concoctions.lua")
local startingStamina = 500
a.getStamina = function()
	return startingStamina
end
a.setStamina = function(self, value)
	self.stamina = value
end
staminaPotion.callback(a, staminaPotion)
assert(a.stamina == startingStamina + staminaPotion.amount, "Stamina Extension must restore its configured amount")
print("Tibiadrome tests passed")
