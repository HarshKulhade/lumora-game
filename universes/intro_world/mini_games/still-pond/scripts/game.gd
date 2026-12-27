extends Node

const PATH := "user://save.json"
var data := {"light": 0, "streak": 0, "last_day": -1, "items": [], "quiet_elapsed": 0.0, "away_since": 0.0, "screen_off": false}


func _ready() -> void:
	if FileAccess.file_exists(PATH):
		var saved = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if saved is Dictionary:
			data.merge(saved, true)


func save() -> void:
	FileAccess.open(PATH, FileAccess.WRITE).store_string(JSON.stringify(data))


func finish_quiet_time() -> int:
	var day := int((Time.get_unix_time_from_system() + Time.get_time_zone_from_system().bias * 60) / 86400)
	if int(data.last_day) != day:
		data.streak = int(data.streak) + 1 if int(data.last_day) == day - 1 else 1
		data.last_day = day
	data.light = int(data.light) + 30
	if not data.items.has("moonlit_lotus"):
		data.items.append("moonlit_lotus")
	data.quiet_elapsed = 0.0
	data.away_since = 0.0
	save()
	return int(data.streak)
