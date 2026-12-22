local waterIds = { 5404, 5405, 5406, 5407, 5408, 5409, 5743, 5764, 8755, 8756, 8757, 9291 }
local seacrestIds = { 21575, 21576, 21577, 21578, 21579, 21580, 21968 }
local water = {}
for _, id in ipairs(waterIds) do
	water[id] = true
end
if SeacrestGrounds then
	for _, id in ipairs(seacrestIds) do
		table.insert(waterIds, id)
	end
end

local function isUnderwater(pos)
	local tile = Tile(pos)
	local ground = tile and tile:getGround()
	if not ground then
		return false
	end
	local id = ground:getId()
	return water[id] or (SeacrestGrounds and table.contains(seacrestIds, id) and pos:isInRange(SeacrestGrounds.fromPosition, SeacrestGrounds.toPosition))
end

local subId = 5460 -- environmental conditions, separate from spell and equipment conditions
local drown = Condition(CONDITION_DROWN, CONDITIONID_DEFAULT, subId)
drown:setParameter(CONDITION_PARAM_PERIODICDAMAGE, -20)
drown:setParameter(CONDITION_PARAM_TICKS, -1)
drown:setParameter(CONDITION_PARAM_TICKINTERVAL, 2000)

local haste = Condition(CONDITION_HASTE, CONDITIONID_DEFAULT, subId)
haste:setTicks(-1)
haste:setParameter(CONDITION_PARAM_SPEED, 300)

local function setEffect(player, kind, condition, active)
	local applied = player:getCondition(kind, CONDITIONID_DEFAULT, subId)
	if active and not applied then
		player:addCondition(condition)
	elseif applied and not active then
		player:removeCondition(kind, CONDITIONID_DEFAULT, subId)
	end
end

local function updateEquipment(player)
	local head = player:getSlotItem(CONST_SLOT_HEAD)
	local id = head and head:getId()
	local protected = id == 5460 or id == 13995 or id == 11585
	setEffect(player, CONDITION_DROWN, drown, not protected)
	-- The older enchanted helmet (11585) already grants its speed through items.xml.
	setEffect(player, CONDITION_HASTE, haste, protected and id ~= 11585 and player:hasExhaustion("coconut-shrimp-bake"))
end

-- Recheck gear and food expiry even while a diver stands still.
local eventName = "UnderwaterEquipment"
local function leaveWater(player)
	player:unregisterEvent(eventName)
	setEffect(player, CONDITION_DROWN, drown, false)
	setEffect(player, CONDITION_HASTE, haste, false)
end

local equipment = CreatureEvent(eventName)
function equipment.onThink(player)
	if isUnderwater(player:getPosition()) then
		updateEquipment(player)
	else
		leaveWater(player)
	end
	return true
end
equipment:register()

local enter = MoveEvent()
function enter.onStepIn(creature, item, position)
	local player = creature:getPlayer()
	if player and player:getPosition() == position and isUnderwater(position) then
		player:registerEvent(eventName)
		updateEquipment(player)
		if math.random(10) == 1 then
			position:sendMagicEffect(CONST_ME_BUBBLES)
		end
	end
	return true
end
enter:type("stepin")
enter:id(unpack(waterIds))
enter:register()

local leave = MoveEvent()
function leave.onStepOut(creature, item, position)
	local player = creature:getPlayer()
	if player and not isUnderwater(player:getPosition()) then
		leaveWater(player)
	end
	return true
end
leave:type("stepout")
leave:id(unpack(waterIds))
leave:register()
