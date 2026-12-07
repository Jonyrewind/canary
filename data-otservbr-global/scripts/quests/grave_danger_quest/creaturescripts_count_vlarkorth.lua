local name = "count vlarkorth"
local clones = {
	[1] = "Dark Sorcerer",
	[2] = "Dark Druid",
	[3] = "Dark Paladin",
	[4] = "Dark Knight",
	[9] = "Dark Merudri",
}
local minionPositions = {
	Position(33453, 31434, 13),
	Position(33459, 31434, 13),
	Position(33453, 31437, 13),
	Position(33459, 31437, 13),
	Position(33456, 31439, 13),
}
local remainsKey = "grave-danger-vlarkorth-wave"

local function summonClones(run)
	local boss = run:monster(run.boss)
	if not boss then
		return
	end
	run.wave = run.wave + 1
	run.pending = 0
	run.clones = {}
	for _, player in ipairs(run.zone:getPlayers()) do
		local vocation = player:getVocation():getBase():getId()
		local monsterName = clones[vocation]
		if monsterName then
			local clone = run:spawn(monsterName, boss:getPosition(), true)
			if not clone then
				run:abort()
				return
			end
			clone:registerEvent("GraveDangerCloneDeath")
			run.clones[clone:getId()] = true
			run.pending = run.pending + 1
		end
	end
	if run.pending > 0 then
		run:setDamageImmune(boss, true)
		boss:say("Face your own darkness!", TALKTYPE_MONSTER_SAY)
	else
		run:after(30000, summonClones)
	end
end

local function healFromMinions(run)
	local boss = run:monster(run.boss)
	if not boss then
		return
	end
	for _, id in ipairs(run.minions) do
		local minion = run:monster(id)
		if minion then
			local position = minion:getPosition()
			if boss:getPosition():getDistance(position) <= 3 then
				boss:addHealth(500)
			end
			for cloneId in pairs(run.clones) do
				local clone = run:monster(cloneId)
				if clone and clone:getPosition():getDistance(position) <= 3 then
					clone:addHealth(500)
				end
			end
		end
	end
	run:after(2500, healFromMinions)
end

function GraveDanger.startVlarkorth()
	local run = GraveDanger.startRoom(name)
	local boss = run:spawn("Count Vlarkorth", Position(33456, 31434, 13))
	if not boss then
		run:finish()
		return false
	end
	run.boss = boss:getId()
	run.pending = 0
	run.wave = 0
	run.clones = {}
	run.minions = {}
	boss:registerEvent("BossLeverOnDeath")
	for _, position in ipairs(minionPositions) do
		local minion = run:spawn("Soulless Minion", position, true)
		if not minion then
			run:finish()
			return false
		end
		table.insert(run.minions, minion:getId())
	end
	run:after(2500, healFromMinions)
	run:after(30000, summonClones)
	return true
end

local function getWave(run)
	return string.format("%d/%d/%d/%d", run.started, run.boss, run.number, run.wave)
end

local cloneDeath = CreatureEvent("GraveDangerCloneDeath")
function cloneDeath.onDeath(creature, corpse)
	local run = GraveDanger.room(name, creature)
	if run and run.clones[creature:getId()] then
		run.clones[creature:getId()] = nil
		run:forget(creature:getId())
		if corpse then
			corpse:setCustomAttribute(remainsKey, getWave(run))
		else
			run:abort()
		end
	end
	return true
end
cloneDeath:register()

function GraveDanger.useDarkRemains(player, item, target)
	local run = target and target:isCreature() and GraveDanger.room(name, target)
	if not run or target:getId() ~= run.boss or run.pending < 1 or not run.zone:isInZone(player:getPosition()) or item:getCustomAttribute(remainsKey) ~= getWave(run) then
		return false
	end

	if not item:remove() then
		return false
	end
	run.pending = run.pending - 1
	target:say("The magic shield of protection is weakened!", TALKTYPE_MONSTER_SAY)
	target:getPosition():sendMagicEffect(CONST_ME_HOLYAREA)
	if run.pending == 0 then
		run:setDamageImmune(target, false)
		run:after(30000, summonClones)
	end
	return true
end

local shield = CreatureEvent("count_vlarkorth_transform")
function shield.onHealthChange(creature, attacker, primary, primaryType, secondary, secondaryType)
	local run = GraveDanger.room(name, creature)
	if run and run.pending > 0 and primaryType ~= COMBAT_HEALING then
		creature:getPosition():sendMagicEffect(CONST_ME_BLOCKHIT)
		return 0, primaryType, 0, secondaryType
	end
	return primary, primaryType, secondary, secondaryType
end
shield:register()

local death = CreatureEvent("GraveDangerVlarkorthDeath")
function death.onDeath(creature)
	local run = GraveDanger.room(name, creature)
	if run and run.boss == creature:getId() then
		GraveDanger.awardBoss(run, creature, "CountVlarkorth", "Edron")
		run:finish()
	end
	return true
end
death:register()
