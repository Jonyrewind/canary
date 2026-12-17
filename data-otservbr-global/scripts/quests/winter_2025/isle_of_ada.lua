local quest = WinterQuests
local stage = quest.stag

local function notice(player, text)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, text)
end

quest.fixed(Position(32402, 32467, 4), 516, function(player)
	if (quest.data(player):get("vault") or 0) >= os.time() then
		quest.travel(player, Position(32402, 32468, 5))
	end
end)

quest.fixed(Position(32401, 32469, 5), 28905, function(player)
	local current = player:getStorageValue(stage)
	if current >= 1 and current <= 3 and player:getItemCount(52586) == 0 then
		if not quest.give(player, 52586) then
			return
		end
		quest.advance(player, stage, 2)
	end
	quest.travel(player, Position(32402, 32467, 4))
end)

local function depart(player)
	if player:isPremium() and player:getStorageValue(stage) >= 3 and not player:isPzLocked() then
		quest.travel(player, Position(33873, 32242, 7))
	else
		player:sendCancelMessage("You need Kesar's permission and a safe departure.")
	end
end
quest.fixed(Position(32397, 32512, 7), 10830, depart)
quest.fixed(Position(32398, 32512, 7), 10834, depart)

local function markMines(player)
	if player:getStorageValue(stage) == 4 then
		quest.data(player):set("mines", true)
		notice(player, "You have crossed the mines. Report to Lieutenant Harlan.")
	end
end
quest.step(Position(33872, 32192, 7), 1952, markMines)
quest.step(Position(33871, 32192, 6), 291, markMines)

quest.fixed(Position(33829, 32184, 7), 52582, function(player)
	if player:getStorageValue(stage) >= 4 then
		quest.data(player):set("herald-found", true)
		notice(player, "The dead man wears the herald's badge. Tell Harlan.")
	end
end)

local function gate(x, y, z, id, horizontal, required, key)
	quest.fixed(Position(x, y, z), id, function(player, pos)
		local data = quest.data(player)
		if key and not data:get("lock-" .. key) then
			player:sendCancelMessage("It is locked. Use key " .. key .. ".")
			return
		end
		if player:getStorageValue(stage) < required then
			player:sendCancelMessage("You have no orders to pass here.")
			return
		end
		if id == 34215 and not data:get("tapestry") then
			local weapon = player:getSlotItem(CONST_SLOT_LEFT)
			if not weapon or not table.contains({ WEAPON_SWORD, WEAPON_CLUB, WEAPON_AXE, WEAPON_FIST }, weapon:getType():getWeaponType()) then
				player:sendCancelMessage("Equip a physical weapon to cut the tapestry.")
				return
			end
			data:set("tapestry", true)
		end
		local origin = player:getPosition()
		local dx = horizontal and 0 or (origin.x < pos.x and 1 or -1)
		local dy = horizontal and (origin.y < pos.y and 1 or -1) or 0
		quest.travel(player, Position(x + dx, y + dy, z))
	end)
end

gate(33843, 32214, 7, 42313, false, 4)
gate(33896, 32212, 7, 42313, false, 4)
gate(33868, 32114, 2, 34215, false, 7)
gate(33868, 32109, 3, 51862, false, 7)
gate(33860, 32106, 3, 51860, true, 7, 7770)
gate(33871, 32108, 5, 51860, true, 7, 7772)
for _, y in ipairs({ 32124, 32128, 32132 }) do
	gate(33871, y, 6, 42313, false, 10)
end

local function keyReward(player, number)
	local data = quest.data(player)
	local key = "key-" .. number
	if (data:get(key) or 0) <= os.time() and quest.give(player, quest.locks[number].key, number) then
		data:set(key, os.time() + 86400)
	end
end
quest.fixed(Position(33864, 32102, 2), 2473, function(player)
	if player:getStorageValue(stage) >= 7 then
		keyReward(player, 7770)
	end
end)
quest.fixed(Position(33828, 32193, 6), 32354, function(player)
	if player:getStorageValue(stage) >= 4 then
		quest.travel(player, Position(33827, 32192, 7))
	end
end)
quest.fixed(Position(33826, 32192, 7), 4285, function(player)
	keyReward(player, 7909)
	quest.travel(player, Position(33828, 32194, 6))
end)

-- The mine gate is already open in the supplied map. Check the key at the chest too.
local chests = {
	{ 33794, 32173, 8 },
	{ 33870, 32098, 4 },
	{ 33857, 32101, 3 },
	{ 33859, 32104, 5 },
	{ 33828, 32191, 6 },
	{ 33875, 32134, 2 },
	{ 33881, 32134, 4 },
	{ 33884, 32139, 7 },
	{ 33864, 32166, 2 },
	{ 33924, 32129, 7 },
	{ 33881, 32210, 4 },
	{ 33827, 32180, 7, 52792 },
	{ 33879, 32130, 5, 52790 },
}
local rewards = { 3031, 3035, 3043, 52745, 3048, 9058, 3039, 3037, 3305, 3054, 30060, 52783, 52781, 7772 }
for _, entry in ipairs(chests) do
	local x, y, z = unpack(entry)
	quest.fixed(Position(x, y, z), entry[4] or 28827, function(player)
		local data = quest.data(player)
		local key = "chest-" .. x .. "-" .. y .. "-" .. z
		if player:getStorageValue(stage) < 3 or (x == 33884 and not data:get("lock-7909")) then
			player:sendCancelMessage("You lack access to this chest.")
		elseif (data:get(key) or 0) > os.time() then
			player:sendCancelMessage("This chest is empty.")
		else
			local id = rewards[math.random(#rewards)]
			if math.random(10) == 1 then
				notice(player, "The chest snaps at your fingers!")
				player:addAchievementProgress("Mimic", 20)
			elseif not quest.give(player, id == 7772 and 2969 or id, id == 7772 and id or nil) then
				return
			end
			data:set(key, os.time() + 86400)
		end
	end)
end

for _, p in ipairs({ Position(33858, 32117, 5), Position(33870, 32113, 5), Position(33869, 32134, 5) }) do
	quest.fixed(p, 52741, function(player, pos)
		if player:getStorageValue(stage) ~= 8 then
			return
		end
		local data = quest.data(player)
		data:set("pile-" .. pos.y, true)
		pos:sendMagicEffect(CONST_ME_FIREAREA)
		if data:get("pile-32117") and data:get("pile-32113") and data:get("pile-32134") then
			quest.advance(player, stage, 9)
		end
	end)
end

local function panel(player)
	if quest.data(player):get("banner") then
		quest.travel(player, Position(33833, 32138, 3))
	else
		player:sendCancelMessage("Ask Captain Banner about your mission.")
	end
end
quest.fixed(Position(33834, 32139, 4), 52735, panel)
quest.step(Position(33833, 32137, 4), 1949, panel)
quest.step(Position(33833, 32137, 3), 37001, function(player)
	quest.travel(player, Position(33833, 32138, 4))
end)
