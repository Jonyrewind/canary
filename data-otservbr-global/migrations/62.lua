function onUpdateDatabase()
	logger.info("Updating database to version 62 (Gnomission permanent warzone permissions)")
	-- Before this migration only paid hand-ins wrote 1. New boss kills use 1 for pending hand-ins.
	assert(db.query("UPDATE `player_storage` SET `value` = 2 WHERE `key` IN (43890, 43891, 43892) AND `value` = 1"))
	return true
end
