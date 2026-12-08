local function getChainValue()
	return 4, 4, false
end

local function canChain(_, target)
	local tile = target:getTile()
	return target:isPlayer() and tile ~= nil and not tile:hasFlag(TILESTATE_PROTECTIONZONE)
end

local function registerDrainChain(name, words, damageType, effect, chainEffect)
	local combat = Combat()
	combat:setParameter(COMBAT_PARAM_TYPE, damageType)
	combat:setParameter(COMBAT_PARAM_EFFECT, effect)
	combat:setParameter(COMBAT_PARAM_CHAIN_EFFECT, chainEffect)
	-- The combat API consumes the globals as it registers the callbacks.
	oskayaatDrainChainValue = getChainValue
	oskayaatDrainChainTarget = canChain
	combat:setCallback(CALLBACK_PARAM_CHAINVALUE, "oskayaatDrainChainValue")
	combat:setCallback(CALLBACK_PARAM_CHAINPICKER, "oskayaatDrainChainTarget")

	local spell = Spell("instant")

	function spell.onCastSpell(creature, variant)
		return combat:execute(creature, variant)
	end

	spell:name(name)
	spell:words(words)
	spell:needLearn(true)
	spell:needTarget(true)
	spell:register()
end

registerDrainChain("oskayaat life drain chain", "###9801", COMBAT_LIFEDRAIN, CONST_ME_MAGIC_RED, CONST_ME_MAGIC_RED)
registerDrainChain("oskayaat mana drain chain", "###9802", COMBAT_MANADRAIN, CONST_ME_LOSEENERGY, CONST_ME_ENERGYHIT)
