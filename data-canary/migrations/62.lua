local migrate = dofile("data/migrations/forge_dust_limits.lua")

function onUpdateDatabase()
	return migrate(62)
end
