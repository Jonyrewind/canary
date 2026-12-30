function onUpdateDatabase()
	local file = assert(io.open("data/migrations/social_relationships.sql", "r"))
	local sql = file:read("*a")
	file:close()
	assert(db.query(sql), "Could not create the Social relationship table")
end
