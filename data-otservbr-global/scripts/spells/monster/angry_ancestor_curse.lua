local curses = {}
for _, kind in ipairs({ CONDITION_PARALYZE, CONDITION_DRUNK, CONDITION_ROOTED, CONDITION_FEARED }) do
	local condition = Condition(kind)
	condition:setParameter(CONDITION_PARAM_TICKS, 2000)
	if kind == CONDITION_PARALYZE then
		condition:setFormula(-0.5, 0, -0.5, 0)
	end
	local combat = Combat()
	combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_RED)
	combat:addCondition(condition)
	table.insert(curses, combat)
end

local spell = Spell("instant")

function spell.onCastSpell(creature, variant)
	return curses[math.random(#curses)]:execute(creature, variant)
end

spell:name("angry ancestor curse")
spell:words("###angryancestorcurse")
spell:blockWalls(true)
spell:needTarget(true)
spell:needLearn(true)
spell:register()
