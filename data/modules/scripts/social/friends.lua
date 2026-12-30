-- Account relationships are one row per unordered pair, so accepting, blocking
-- or cancelling is a single conditional database mutation for both accounts.
local MAX_RELATIONS = 100
-- Older OTClient builds do not handle 0x74. Only notify connections that used Social.
local listening = {}
local nextCleanup = 0

local function subscribe(player)
	local now = os.time()
	if now >= nextCleanup then
		local active = {}
		for _, other in ipairs(Game.getPlayers()) do
			local id = other:getId()
			if listening[id] == other:getLastLoginSaved() then
				active[id] = listening[id]
			end
		end
		listening = active
		nextCleanup = now + 300
	end
	listening[player:getId()] = player:getLastLoginSaved()
end
local world = configManager.getString(configKeys.SERVER_NAME)
local function packet(kind)
	local msg = NetworkMessage()
	msg:addByte(0x74)
	msg:addByte(kind)
	return msg
end

local function failure(player, text)
	local msg = packet(0)
	msg:addByte(text and 1 or 2)
	if text then
		msg:addString(text)
	end
	msg:sendToPlayer(player)
end

local function rows(sql, columns, strings)
	local handle = db.storeQuery(sql)
	local list = {}
	if handle then
		repeat
			local row = {}
			for _, key in ipairs(columns) do
				row[key] = result.getNumber(handle, key)
			end
			for _, key in ipairs(strings or {}) do
				row[key] = result.getString(handle, key)
			end
			list[#list + 1] = row
		until not result.next(handle)
		result.free(handle)
	end
	return list
end

local function prefs(id)
	return kv.scoped("social"):scoped(tostring(id))
end

local function flag(mask, bit)
	return math.floor(mask / bit) % 2 == 1
end

local function groupMask(id, group)
	return prefs(id):get("group-" .. group) or 0
end

local function permission(account, viewer, group, bit)
	return viewer == account or flag(groupMask(account, 0), bit) or flag(groupMask(account, group), bit)
end

local function accountCharacters(account, mainOnly)
	local sql = "SELECT p.id,p.name,p.level,p.vocation,p.looktype,p.lookhead,p.lookbody,p.looklegs,p.lookfeet,p.lookaddons,p.lastlogin,a.lastday FROM players p JOIN accounts a ON a.id=p.account_id WHERE p.deletion=0 AND p.account_id=" .. account .. " ORDER BY p.experience DESC,p.id ASC LIMIT " .. (mainOnly and 1 or 100)
	return rows(sql, { "id", "level", "vocation", "looktype", "lookhead", "lookbody", "looklegs", "lookfeet", "lookaddons", "lastlogin", "lastday" }, { "name" })
end

local function title(character)
	local online = Player(character.id)
	if not online then
		return ""
	end
	local id = online:kv():scoped("titles"):get("current-title")
	if id and id > 0 then
		for _, entry in ipairs(online:getTitles()) do
			if entry.id == id then
				return entry.name
			end
		end
	end
	return ""
end

local function vocation(character)
	local voc = Vocation(character.vocation)
	return voc and voc:getName() or ""
end

local function outfit(msg, character, visible)
	local look = visible and character.looktype or 0
	msg:addU16(look)
	if look == 0 then
		msg:addU16(0)
	else
		for _, key in ipairs({ "lookhead", "lookbody", "looklegs", "lookfeet", "lookaddons" }) do
			msg:addByte(character[key])
		end
	end
end

local function wherePair(a, b)
	return "low_id=" .. math.min(a, b) .. " AND high_id=" .. math.max(a, b)
end

local columns = { "low_id", "high_id", "inviter", "low_group", "high_group", "low_block", "high_block", "changed" }
local function relationships(account, other)
	local where = other and wherePair(account, other) or ("low_id=" .. account .. " OR high_id=" .. account)
	return rows("SELECT * FROM social_relationships WHERE " .. where .. " ORDER BY changed DESC", columns)
end

local function side(account, other)
	return account < other and "low" or "high"
end

local names = { "Fledegeling Hero", "Veteran Hero", "Senior Hero", "Ancient Hero", "Exalted Hero" }
for _, name in ipairs({ "Tibia Loyalist", "Global Player", "Master Class" }) do
	for grade = 1, 3 do
		names[#names + 1] = name .. " (Grade " .. grade .. ")"
	end
end
for _, name in ipairs({ "Freshman of the Tournament", "Regular of the Tournament", "Hero of the Tournament", "Tournament Competitor", "Tournament Challenger", "Tournament Master", "Tournament Champion" }) do
	names[#names + 1] = name
end

local function badgeList(id, characters)
	local earned = {}
	for _, c in ipairs(characters) do
		local keys = kv.scoped("player"):scoped(tostring(c.id)):scoped("badges"):scoped("unlocked"):keys()
		for _, key in ipairs(keys) do
			earned[key] = true
		end
	end
	local displayed = prefs(id):get("badges") or 0
	local list = {}
	for index, name in ipairs(names) do
		list[index] = { id = index, name = name, unlocked = earned[name] == true, visible = earned[name] and flag(displayed, 2 ^ (index - 1)) }
	end
	return list
end

local function sendBadges(player)
	local id = player:getAccountId()
	local badges = badgeList(id, accountCharacters(id))
	local msg = packet(6)
	msg:addByte(#badges)
	for _, b in ipairs(badges) do
		msg:addU32(b.id)
		msg:addString(b.name)
		msg:addString("") -- client has localized descriptions for the catalog IDs
		msg:addByte(b.unlocked and 1 or 0)
		msg:addByte(b.visible and 1 or 0)
	end
	msg:sendToPlayer(player)
end

local function sendSettings(player)
	local msg = packet(8)
	msg:addByte(4)
	for group = 0, 3 do
		msg:addByte(group)
		local mask = groupMask(player:getAccountId(), group)
		for _, bit in ipairs({ 1, 2, 4 }) do
			msg:addByte(flag(mask, bit) and 1 or 0)
		end
	end
	msg:sendToPlayer(player)
end

local function sendList(player, kind)
	local me = player:getAccountId()
	local filters = {
		[2] = "r.low_group > 0",
		[3] = "r.inviter <> 0",
		[4] = ("CASE WHEN r.low_id=%d THEN r.low_block ELSE r.high_block END = 1"):format(me),
	}
	local query = [[
		SELECT p.id,p.account_id,p.name,p.level,p.vocation,p.looktype,p.lookhead,p.lookbody,
		       p.looklegs,p.lookfeet,p.lookaddons,r.inviter,r.low_group,r.high_group,r.changed
		FROM social_relationships r JOIN players p ON p.id=(
			SELECT m.id FROM players m
			WHERE m.account_id=CASE WHEN r.low_id=%d THEN r.high_id ELSE r.low_id END AND m.deletion=0
			ORDER BY m.experience DESC,m.id LIMIT 1
		)
		WHERE (r.low_id=%d OR r.high_id=%d) AND %s ORDER BY r.changed DESC,p.name
	]]
	local list = rows(query:format(me, me, me, filters[kind]), {
		"id",
		"account_id",
		"level",
		"vocation",
		"looktype",
		"lookhead",
		"lookbody",
		"looklegs",
		"lookfeet",
		"lookaddons",
		"inviter",
		"low_group",
		"high_group",
		"changed",
	}, { "name" })
	local msg = packet(kind)
	msg:addU16(#list)
	for _, c in ipairs(list) do
		local other = c.account_id
		if kind == 3 then
			msg:addByte(c.inviter == other and 1 or 0)
		end
		msg:addU32(other)
		if kind == 2 then
			msg:addU32(c.id)
		end
		msg:addString(c.name)
		if kind == 2 then
			local visible = permission(other, me, c[side(other, me) .. "_group"], 1)
			msg:addString(visible and title(c) or "")
			msg:addString(visible and vocation(c) or "")
			msg:addString(world)
			msg:addU16(visible and math.min(c.level, 65535) or 0)
			outfit(msg, c, visible)
			msg:addByte(c[side(me, other) .. "_group"])
		elseif kind == 3 then
			msg:addString("")
			msg:addString(c.inviter == other and c.name or player:getName())
		end
		msg:addU32(c.changed)
	end
	msg:sendToPlayer(player)
end

local function lookup(name)
	return rows("SELECT id,account_id FROM players WHERE deletion=0 AND name=" .. db.escapeString(name) .. " LIMIT 1", { "id", "account_id" })[1]
end

local function search(player, name)
	local found = lookup(name)
	if not found then
		return failure(player)
	end
	local me, other = player:getAccountId(), found.account_id
	local r = relationships(me, other)[1] or {}
	local group = r[side(other, me) .. "_group"] or 0
	if r[side(other, me) .. "_block"] == 1 then
		return failure(player)
	end
	local chars = accountCharacters(other)
	local main = chars[1]
	local details = permission(other, me, group, 1)
	if not main or (not details and found.id ~= main.id) then
		return failure(player)
	end
	local accountInfo = permission(other, me, group, 2)
	local msg = packet(5)
	msg:addU32(other)
	msg:addByte((me == other or group > 0 or (r.inviter or 0) ~= 0) and 1 or 0)
	msg:addByte(r[side(me, other) .. "_block"] or 0)
	msg:addByte(accountInfo and 1 or 0)
	if accountInfo then
		local last, online = 0, nil
		for _, c in ipairs(chars) do
			last = math.max(last, c.lastlogin)
			online = online or Player(c.id)
		end
		msg:addByte(online and 1 or 0)
		msg:addU32(last)
		msg:addByte(((online and online:isPremium()) or main.lastday > os.time()) and 1 or 0)
		msg:addString(online and online:getLoyaltyTitle() or "")
		local visible = {}
		for _, b in ipairs(badgeList(other, chars)) do
			if b.visible then
				visible[#visible + 1] = b
			end
		end
		msg:addByte(#visible)
		for _, b in ipairs(visible) do
			msg:addU32(b.id)
			msg:addString(b.name)
		end
	end
	if not details then
		chars = { main }
	end
	msg:addByte(#chars)
	for _, c in ipairs(chars) do
		msg:addU32(c.id)
		msg:addString(c.name)
		msg:addByte(c.id == main.id and 1 or 0)
		msg:addString(details and title(c) or "")
		msg:addString(details and vocation(c) or "")
		msg:addString(world)
		msg:addU16(details and math.min(c.level, 65535) or 0)
		msg:addByte(details and Player(c.id) and 1 or 0)
		outfit(msg, c, details)
	end
	msg:sendToPlayer(player)
end

local function inspect(player, id)
	local c = rows("SELECT id,name,account_id FROM players WHERE deletion=0 AND id=" .. id, { "id", "account_id" }, { "name" })[1]
	if not c then
		return failure(player, "Character unavailable.")
	end
	local target = Player(id)
	local me, other = player:getAccountId(), c.account_id
	local r = relationships(me, other)[1] or {}
	if not target or r[side(other, me) .. "_block"] == 1 or not permission(other, me, r[side(other, me) .. "_group"] or 0, 4) then
		return failure(player, "This character is offline or does not allow inspection.")
	end
	local msg = packet(9)
	msg:addU32(id)
	msg:addString(c.name)
	local items = {}
	for slot = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
		local item = target:getSlotItem(slot)
		if item then
			items[#items + 1] = item:getName()
		end
	end
	msg:addByte(#items)
	for _, item in ipairs(items) do
		msg:addString(item)
	end
	msg:sendToPlayer(player)
end

local function atListLimit(id)
	local query = [[SELECT COUNT(*) AS n FROM social_relationships
		WHERE (low_id=%d AND (inviter<>0 OR low_block<>0 OR low_group<>0))
		   OR (high_id=%d AND (inviter<>0 OR high_block<>0 OR high_group<>0))]]
	local count = rows(query:format(id, id), { "n" })[1]
	return not count or count.n >= MAX_RELATIONS
end

local function changeRelation(player, action, other, group)
	local me = player:getAccountId()
	if me == other or not accountCharacters(other, true)[1] then
		return failure(player, "Invalid account.")
	end
	local mine = side(me, other)
	local theirs = side(other, me)
	local where = wherePair(me, other)
	local old = relationships(me, other)[1]
	local sql
	if action == 3 or action == 7 then
		if not old and (atListLimit(me) or (action == 3 and atListLimit(other))) then
			return failure(player, "One of the accounts has reached its Social list limit.")
		end
		local prefix = "INSERT INTO social_relationships (low_id,high_id,changed,"
		local values = (") VALUES (%d,%d,UNIX_TIMESTAMP(),"):format(math.min(me, other), math.max(me, other))
		if action == 3 then
			if old then
				return failure(player, "This invitation is unavailable.")
			end
			sql = prefix .. "inviter" .. values .. me .. ")"
		else
			sql = prefix .. mine .. "_block" .. values .. "1) ON DUPLICATE KEY UPDATE " .. mine .. "_block=1,inviter=0,low_group=0,high_group=0,changed=UNIX_TIMESTAMP()"
		end
	elseif action == 4 and old and old.inviter == other and group >= 1 and group <= 3 then
		sql = "UPDATE social_relationships SET inviter=0,changed=UNIX_TIMESTAMP()," .. mine .. "_group=" .. group .. "," .. theirs .. "_group=2 WHERE " .. where .. " AND inviter=" .. other
	elseif action == 5 or action == 6 then
		sql = "DELETE FROM social_relationships WHERE " .. where .. " AND inviter=" .. (action == 5 and other or me)
	elseif action == 8 and old and old[mine .. "_block"] == 1 then
		if old[theirs .. "_block"] == 1 then
			sql = "UPDATE social_relationships SET " .. mine .. "_block=0 WHERE " .. where
		else
			sql = "DELETE FROM social_relationships WHERE " .. where .. " AND " .. theirs .. "_block=0 AND " .. mine .. "_block=1"
		end
	elseif action == 9 then
		sql = "DELETE FROM social_relationships WHERE " .. where .. " AND low_group>0 AND high_group>0"
	elseif action == 10 and group >= 1 and group <= 3 then
		sql = "UPDATE social_relationships SET " .. mine .. "_group=" .. group .. " WHERE " .. where .. " AND low_group>0 AND high_group>0"
	end
	if not sql or not db.query(sql) then
		return failure(player, "Could not update this account relationship.")
	end
	sendList(player, 2)
	sendList(player, 3)
	sendList(player, 4)
	for _, p in ipairs(Game.getPlayers()) do
		if p:getAccountId() == other or (p:getAccountId() == me and p:getId() ~= player:getId()) then
			if listening[p:getId()] == p:getLastLoginSaved() then
				packet(action == 3 and 1 or 7):sendToPlayer(p)
			end
		end
	end
end

function onRecvbyte(player, msg)
	if msg:getUnreadBytes() < 1 then
		return
	end
	subscribe(player)
	local action = msg:getByte()
	if action <= 2 then
		sendList(player, action + 2)
	elseif action >= 3 and action <= 10 then
		local withGroup = action == 4 or action == 10
		if msg:getUnreadBytes() < (withGroup and 5 or 4) then
			return
		end
		local account = msg:getU32()
		changeRelation(player, action, account, withGroup and msg:getByte() or 0)
	elseif action == 11 then
		if msg:getUnreadBytes() < 2 then
			return
		end
		local length = msg:getU16()
		if length < 2 or length > 40 or msg:getUnreadBytes() < length then
			return failure(player)
		end
		msg:skipBytes(-2)
		search(player, msg:getString())
	elseif action == 12 then
		sendBadges(player)
	elseif action == 13 then
		if msg:getUnreadBytes() < 5 then
			return
		end
		local index = msg:getU32()
		local visible = msg:getByte() == 1
		local id = player:getAccountId()
		local badge = names[index] and badgeList(id, accountCharacters(id))[index]
		if badge and badge.unlocked then
			local scope = prefs(id)
			local mask, bit = scope:get("badges") or 0, 2 ^ (index - 1)
			if flag(mask, bit) ~= visible and not scope:setPersistent("badges", mask + (visible and bit or -bit)) then
				return failure(player, "Could not save badge visibility.")
			end
		end
		sendBadges(player)
	elseif action == 15 then
		sendSettings(player)
	elseif action == 16 then
		if msg:getUnreadBytes() < 4 then
			return
		end
		local group = msg:getByte()
		if group > 3 then
			return
		end
		local mask = 0
		for _, bit in ipairs({ 1, 2, 4 }) do
			if msg:getByte() == 1 then
				mask = mask + bit
			end
		end
		if not prefs(player:getAccountId()):setPersistent("group-" .. group, mask) then
			return failure(player, "Could not save privacy settings.")
		end
		sendSettings(player)
	elseif action == 17 and msg:getUnreadBytes() >= 4 and player:isUsingOtClient() then
		inspect(player, msg:getU32())
	end
end
