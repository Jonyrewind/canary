local function explode(creature)
	local pos = creature:getPosition()
	for _, player in ipairs(Game.getSpectators(pos, false, true, 2, 2, 2, 2)) do
		doTargetCombatHealth(0, player, COMBAT_EARTHDAMAGE, -750, -750, CONST_ME_HITBYPOISON)
	end
	return true
end
for _, name in ipairs({ "GreedWormDeath", "WormlingDeath" }) do
	local event = CreatureEvent(name)
	event.onDeath = explode
	event:register()
end
