local stakes = {
	{ 0, 0, 1, 0, 0 },
	{ 0, 1, 0, 1, 0 },
	{ 1, 0, 3, 0, 1 },
	{ 0, 1, 0, 1, 0 },
	{ 0, 0, 1, 0, 0 },
}

local function register(name, words, area, element, effect)
	local combat = Combat()
	combat:setParameter(COMBAT_PARAM_TYPE, element)
	combat:setParameter(COMBAT_PARAM_EFFECT, effect)
	combat:setArea(createCombatArea(area))

	local spell = Spell("instant")
	function spell.onCastSpell(creature)
		return combat:execute(creature, Variant(creature:getPosition()))
	end
	spell:name(name)
	spell:words(words)
	spell:needTarget(false)
	spell:needLearn(true)
	spell:register()
end

register("vladrukh stakes", "###9261", stakes, COMBAT_EARTHDAMAGE, CONST_ME_WOODEN_STAKES)
register("vladrukh death burst", "###9262", AREA_CIRCLE5X5, COMBAT_DEATHDAMAGE, CONST_ME_MORTAREA)
