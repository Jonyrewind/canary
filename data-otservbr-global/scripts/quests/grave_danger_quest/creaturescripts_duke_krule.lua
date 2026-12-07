local name = "duke krule"
local outfitSubId = 1758
local roundInterval = 8000
local pulseInterval = 2000
local elementals = {
	{ name = "Fire Elemental", damage = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA },
	{ name = "Water Elemental", damage = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEAREA },
}

local function removeOutfit(player)
	player:removeCondition(CONDITION_OUTFIT, CONDITIONID_COMBAT, outfitSubId)
end

local function clearOutfits(run)
	for _, player in ipairs(run.zone:getPlayers()) do
		removeOutfit(player)
	end
end

local function pulse(run, round)
	if round ~= run.round or not run:monster(run.boss) then
		return
	end
	local players = run.zone:getPlayers()
	for _, source in ipairs(players) do
		local form = run.forms[source:getId()]
		if form and source:getCondition(CONDITION_OUTFIT, CONDITIONID_COMBAT, outfitSubId) then
			local position = source:getPosition()
			position:sendMagicEffect(form.effect)
			for _, target in ipairs(players) do
				local targetForm = run.forms[target:getId()]
				if targetForm and targetForm ~= form and target:getPosition():getDistance(position) <= 3 and target:getCondition(CONDITION_OUTFIT, CONDITIONID_COMBAT, outfitSubId) then
					doTargetCombatHealth(0, target, form.damage, -2000, -2000, form.effect)
				end
			end
		end
	end
	run:after(pulseInterval, pulse, round)
end

local function assignForms(run)
	if not run:monster(run.boss) then
		return
	end
	run.round = run.round + 1
	run.forms = {}
	for _, player in ipairs(run.zone:getPlayers()) do
		local form = elementals[math.random(#elementals)]
		local elemental = MonsterType(form.name)
		if elemental then
			removeOutfit(player)
			local outfit = Condition(CONDITION_OUTFIT)
			outfit:setParameter(CONDITION_PARAM_SUBID, outfitSubId)
			outfit:setParameter(CONDITION_PARAM_TICKS, roundInterval + pulseInterval)
			outfit:setOutfit(elemental:outfit())
			if player:addCondition(outfit) then
				run.forms[player:getId()] = form
			end
		end
	end
	run:after(pulseInterval, pulse, run.round)
	run:after(roundInterval, assignForms)
end

function GraveDanger.startKrule()
	local run = GraveDanger.startRoom(name, clearOutfits)
	local boss = run:spawn("Duke Krule", Position(33456, 31473, 13))
	if not boss then
		run:finish()
		return false
	end
	run.boss = boss:getId()
	run.round = 0
	run.forms = {}
	boss:registerEvent("BossLeverOnDeath")
	run:after(5000, assignForms)
	return true
end

function GraveDanger.leaveKrule(creature)
	local player = creature:getPlayer()
	if not player then
		return
	end
	removeOutfit(player)
	local run = GraveDanger.room(name)
	if run then
		run.forms[player:getId()] = nil
	end
end

local death = CreatureEvent("GraveDangerKruleDeath")
function death.onDeath(creature)
	local run = GraveDanger.room(name, creature)
	if run and run.boss == creature:getId() then
		GraveDanger.awardBoss(run, creature, "DukeKrule", "Thais")
		run:finish()
	end
	return true
end
death:register()
