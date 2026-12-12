class_name Args
## Reads user command-line arguments passed after "--", e.g. `-- --replay=res://x.json --quit-at=120`.


static func get_value(key: String, default_value: String = "") -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--" + key:
			return "true"
		if arg.begins_with("--" + key + "="):
			return arg.substr(key.length() + 3)
	return default_value


static func has(key: String) -> bool:
	return get_value(key) != ""
