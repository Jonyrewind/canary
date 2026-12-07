local name = "sir nictros"
local nictrosHome = Position(33427, 31428, 13)
local baelocHome = Position(33422, 31428, 13)
local nictrosFight = Position(33426, 31437, 13)
local baelocFight = Position(33426, 31435, 13)
local healthThreshold = 0.60
local storage = Storage.Quest.U12_20.GraveDanger

local function releaseBrother(run, id, x, y, z)
	local brother = run:monster(id)
	if brother then
		brother:teleportTo(Position(x, y, z))
		brother:setMoveLocked(false)
		run:setDamageImmune(brother, false)
	end
end

function GraveDanger.startBrothers()
	local run = GraveDanger.startRoom(name)
	-- Both alcoves are protection zones, which block normal monster placement.
	local nictros = run:spawn("Sir Nictros", nictrosHome, false, true)
	local baeloc = run:spawn("Sir Baeloc", baelocHome, false, true)
	if not nictros or not baeloc then
		run:finish()
		return false
	end
	run.nictros, run.baeloc = nictros:getId(), baeloc:getId()
	run.phase = "intro"
	run.participants = {}
	nictros:setMoveLocked(true)
	baeloc:setMoveLocked(true)
	for _, brother in ipairs({ nictros, baeloc }) do
		run:setDamageImmune(brother, true)
		brother:registerEvent("GraveDangerBrothersHealth")
		brother:registerEvent("GraveDangerBrothersDeath")
	end
	run:after(6000, function(active)
		active.phase = "nictros"
		releaseBrother(active, active.nictros, nictrosFight.x, nictrosFight.y, nictrosFight.z)
	end)
	return true
end

local function capDamage(primary, primaryType, secondary, secondaryType, amount)
	local damage = GraveDanger.hitDamage(primary, primaryType, secondary, secondaryType)
	if damage <= amount then
		return primary, primaryType, secondary, secondaryType
	end
	local factor = math.max(0, amount) / damage
	return math.ceil(primary * factor), primaryType, math.ceil(secondary * factor), secondaryType
end

local healthEvent = CreatureEvent("GraveDangerBrothersHealth")
function healthEvent.onHealthChange(creature, attacker, primary, primaryType, secondary, secondaryType)
	local run = GraveDanger.room(name, creature)
	if not run or primaryType == COMBAT_HEALING then
		return primary, primaryType, secondary, secondaryType
	end

	local nictros = creature:getId() == run.nictros
	local role = nictros and "nictros" or "baeloc"
	if run.phase ~= role and run.phase ~= "both" then
		return 0, primaryType, 0, secondaryType
	end

	local damage = GraveDanger.hitDamage(primary, primaryType, secondary, secondaryType)
	local healthAfterHit = creature:getHealth() - damage
	if run.phase == role and healthAfterHit <= creature:getMaxHealth() * healthThreshold then
		primary, primaryType, secondary, secondaryType = capDamage(primary, primaryType, secondary, secondaryType, creature:getHealth() - math.ceil(creature:getMaxHealth() * healthThreshold))
		run.phase = nictros and "baeloc" or "both"
		if nictros then
			creature:teleportTo(nictrosHome)
			creature:setMoveLocked(true)
			run:setDamageImmune(creature, true)
			releaseBrother(run, run.baeloc, baelocFight.x, baelocFight.y, baelocFight.z)
		else
			releaseBrother(run, run.nictros, nictrosFight.x, nictrosFight.y, nictrosFight.z)
		end
	elseif run.phase == "both" then
		local brother = run:monster(nictros and run.baeloc or run.nictros)
		if brother and brother:getHealth() / brother:getMaxHealth() - healthAfterHit / creature:getMaxHealth() >= 0.10 then
			local now = os.time()
			if now >= (run.nextHeal or 0) then
				run.nextHeal = now + 5
				creature:say("Lend me your strength, brother!", TALKTYPE_MONSTER_SAY)
				creature:addHealth(18000)
			end
		end
	end
	return primary, primaryType, secondary, secondaryType
end
healthEvent:register()

local deathEvent = CreatureEvent("GraveDangerBrothersDeath")
function deathEvent.onDeath(creature)
	local run = GraveDanger.room(name, creature)
	if not run or run.phase ~= "both" then
		return true
	end

	onDeathForDamagingPlayers(creature, function(_, player)
		run.participants[player:getId()] = player:getGuid()
	end)
	run:forget(creature:getId())
	if creature:getId() == run.nictros then
		run.nictros = nil
	elseif creature:getId() == run.baeloc then
		run.baeloc = nil
	end
	if run.nictros or run.baeloc then
		return true
	end

	for _, player in ipairs(run.zone:getPlayers()) do
		if run.participants[player:getId()] == player:getGuid() then
			player:setStorageValue(storage.Bosses.BaelocNictros.Killed, 1)
			GraveDanger.completeGrave(player, storage.Graves.Darashia)
		end
	end
	GraveDanger.finishRoom(run, "Sir Nictros and Sir Baeloc have been defeated.")
	return true
end
deathEvent:register()
