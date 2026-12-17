-- The XML wandType parser only accepts elements. Both Crypt casters deal physical damage.
for _, entry in ipairs({
	{ id = 52336, vocation = "Sorcerer", promotion = "Master Sorcerer" },
	{ id = 52337, vocation = "Druid", promotion = "Elder Druid" },
}) do
	local weapon = Weapon(WEAPON_WAND)
	weapon:id(entry.id)
	weapon:level(450)
	weapon:vocation(entry.vocation, true)
	weapon:vocation(entry.promotion)
	weapon:mana(21)
	weapon:damage(85, 135)
	weapon:element(COMBAT_PHYSICALDAMAGE)
	weapon:register()
end
