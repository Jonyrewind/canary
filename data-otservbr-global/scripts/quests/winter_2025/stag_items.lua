local quest = WinterQuests
local plans = Action()
function plans.onUse(player, item, fromPosition, target, toPosition)
	local anvil = Position(33870, 32103, 5)
	if toPosition ~= anvil or not quest.at(anvil, 35185) then
		return false
	end
	local shield = item:getId() == 52357 and item or player:getItemById(52357, true)
	local blueprint = item:getId() == 52781 and item or player:getItemById(52781, true)
	if not shield or not blueprint or item:getTopParent() ~= player or not quest.data(player):get("lock-7772") then
		player:sendCancelMessage("Unlock the forge and bring the plans and a stag shield.")
	elseif shield:transform(52649) then
		blueprint:remove(1)
		toPosition:sendMagicEffect(CONST_ME_FIREAREA)
	end
	return true
end
plans:id(52357, 52781)
plans:register()

local repair = Action()
function repair.onUse(player, item, fromPosition, target, toPosition)
	local boat = Position(33830, 32230, 7)
	if toPosition ~= boat or not quest.at(boat, 1755) or player:getStorageValue(quest.stag) < 4 or player:isPzLocked() then
		return false
	end
	if math.random(2) == 1 then
		player:sendCancelMessage("The repairs did not hold. Try again.")
	elseif quest.travel(player, Position(33901, 32105, 7)) then
		item:remove(1)
	end
	return true
end
repair:id(52637)
repair:register()

local recipe = Action()
function recipe.onUse(player, item, fromPosition, target)
	if not target or not target:isItem() or not table.contains({ 52745, 52785 }, target:getId()) or target:getTopParent() ~= player then
		return false
	end
	if target:transform(52789) then
		item:remove(1)
	end
	return true
end
recipe:id(52788)
recipe:register()

local supplies = Action()
function supplies.onUse(player, item)
	local lager = item:getId() == 52789
	if item:remove(1) then
		quest.data(player):set(lager and "lager" or "tactics", os.time() + 4 * 3600)
		if lager then
			player:addAchievementProgress("Stagmeister", 20)
		end
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	end
	return true
end
supplies:id(52789, 52748)
supplies:register()

local buffs = EventCallback("StagDefenses")
function buffs.creatureOnCombat(caster, target, damage)
	if not caster or not caster:isMonster() or not target or not target:isPlayer() then
		return
	end
	local name = caster:getName()
	local key
	if name == "Night Harpy" then
		key = "lager"
	elseif name == "Raubritter Skirmisher" or name == "Raubritter Marksman" or name == "Raubritter Chastener" then
		local pos = target:getPosition()
		if pos.x >= 33848 and pos.x <= 33904 and pos.y >= 32090 and pos.y <= 32140 and pos.z <= 7 then
			key = "tactics"
		end
	end
	if key and (quest.data(target):get(key) or 0) > os.time() then
		for _, part in ipairs({ damage.primary, damage.secondary }) do
			if part.type ~= COMBAT_HEALING and part.value < 0 then
				part.value = math.ceil(part.value * 0.9)
			end
		end
	end
end
buffs:register()

-- Original correspondence, ordered by sender and part.
local letters = {
	{ 52744, "The order has called me back. I have left my cloak beside the fire for you." },
	{ 52822, "We keep watch in pairs now. Even so, men walk away from their posts without a word." },
	{ 52823, "If I return carrying a sword, ask me first for the name of our old dog. Run if I cannot answer." },
	{ 52816, "I heard the bells below the silver works long before the bell tower was finished." },
	{ 52817, "The smith swears he heard them too. With each peal a dozen hammers fell in perfect time." },
	{ 52818, "Tell the steward to close the mine. I can feel the rhythm in my bones even as I write." },
	{ 52819, "From this tower I can see the wreck. Her colours still fly above the waterline." },
	{ 52820, "Every night I count the lanterns in the camp. Every morning I find another arrow missing." },
	{ 52821, "I have unstrung my bow. Whatever the court demands of me tonight, I will be of little use to it." },
}
local letter = Action()
function letter.onUse(player, item)
	local data = quest.data(player)
	local read = data:get("letters") or 0
	for i, entry in ipairs(letters) do
		if entry[1] == item:getId() then
			player:showTextDialog(entry[1], item:getName() .. "\n\n" .. entry[2])
			read = bit.bor(read, bit.lshift(1, i - 1))
			data:set("letters", read)
			if read == 511 then
				player:addAchievement("Lost Letters")
			end
			return true
		end
	end
	return false
end
for _, entry in ipairs(letters) do
	letter:id(entry[1])
end
letter:register()

local records = {
	{ Position(33879, 32099, 4), 27896, "Galthen's Record of the Adaean", "Eldoran's crossing separated his line from the court of Bounac. The descendants who settled on Ada preserved their own account of the Etzel family." },
	{ Position(33878, 32127, 3), 3121, "Settling of Deer on the Adaean Isle", "The first deer were brought across the sea. The woods sheltered the herd, and the stag became the emblem of the order." },
	{ Position(33860, 32121, 2), 3121, "The Line and Heritage of the Venerable Eldoran Etzel", "Cadwgan Etzel's son Eldoran founded the Adaean branch. The heir who now commands the bastion bears his name." },
}
for _, record in ipairs(records) do
	quest.fixed(record[1], record[2], function(player)
		player:showTextDialog(record[2], record[3] .. "\n\n" .. record[4])
	end)
end

local chest = Action()
function chest.onUse(player, item, position)
	local tile = Tile(position)
	local house = tile and tile:getHouse()
	if not house or house:getOwnerGuid() ~= player:getGuid() or item:getParent() ~= tile or tile:getTopCreature() then
		player:sendCancelMessage("Place the parcel on a free floor tile in your own house first.")
		return true
	end
	item:transform(52827)
	return true
end
chest:id(52828)
chest:register()
