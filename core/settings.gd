class_name CoreSettings
extends RefCounted
## Чтение и запись user://settings.cfg. Секреты живут только там.
static var path := "user://settings.cfg"

static func read(section: String, key: String) -> String:
	var cfg := ConfigFile.new()
	cfg.load(path)
	return str(cfg.get_value(section, key, ""))

static func save(channel: String, api_key: String) -> Error:
	var cfg := ConfigFile.new()
	var err := cfg.load(path)
	if err != OK and err != ERR_FILE_NOT_FOUND:
		return err
	cfg.set_value("twitch", "channel", channel.strip_edges().to_lower())
	cfg.set_value("donations", "api_key", api_key.strip_edges())
	return cfg.save(path)
