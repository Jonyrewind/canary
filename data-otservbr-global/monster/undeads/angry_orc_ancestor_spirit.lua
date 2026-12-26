local mType = Game.createMonsterType("Angry Orc Ancestor Spirit")
local monster = {}

monster.description = "an angry orc ancestor spirit"
monster.outfit = { lookType = 1268, lookHead = 94, lookBody = 94, lookLegs = 94, lookFeet = 94 }
monster.health = 100
monster.maxHealth = 100
monster.experience = 0
monster.race = "undead"
monster.speed = 120
monster.flags = {
	attackable = false,
	hostile = true,
	pushable = false,
	targetDistance = 3,
	healthHidden = true,
}

monster.attacks = {
	{ name = "speed", interval = 2000, chance = 15, range = 1, target = true, speedChange = -500, duration = 2000 },
}

local effects = { CONDITION_DRUNK, CONDITION_ROOTED, CONDITION_FEARED }

mType.onThink = function(monster, interval)
	local target = monster:getTarget()
	if not target or not target:isPlayer() or monster:getPosition():getDistance(target:getPosition()) > 1 then
		return
	end
	if math.random(100) > 22 then
		return
	end
	local kind = effects[math.random(#effects)]
	local condition = Condition(kind)
	condition:setParameter(CONDITION_PARAM_TICKS, 2000)
	condition:setParameter(CONDITION_PARAM_OWNER, monster:getId())
	target:addCondition(condition)
end

mType:register(monster)
