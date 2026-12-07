local vocations = {
	[31203] = 4,
	[31204] = 3,
	[31205] = 2,
	[31206] = 1,
	[50311] = 9,
}

local darkRemains = Action()
function darkRemains.onUse(player, item, fromPosition, target)
	if player:getVocation():getBase():getId() ~= vocations[item:getId()] then
		return false
	end
	return GraveDanger.useDarkRemains(player, item, target)
end
for itemId in pairs(vocations) do
	darkRemains:id(itemId)
end
darkRemains:register()
