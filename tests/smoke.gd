extends Node
var _zones := {}
var _failed: Array[String] = []

func _ready() -> void:
	CoreSettings.path = "user://smoke_settings.cfg"
	EventBus.world_ready.connect(func(z: Dictionary) -> void: _zones = z)
	var main: Node = load("res://main.tscn").instantiate()
	add_child(main)
	for i in 120:
		if not _zones.is_empty():
			break
		await get_tree().physics_frame
	_check(not _zones.is_empty(), "world_ready")
	var names := main.get_children().map(func(n: Node) -> String: return n.name)
	_check(names == ["SettingsScreen", "Storage", "Characters", "World", "Twitch", "Donations"], "порядок")
	var map: RID = main.get_node("World").get_world_3d().navigation_map
	for id: String in _zones:
		var zone: Dictionary = _zones[id]
		_check(zone.spawn_points.size() == 200, id + ": 200 точек")
		for p: Vector3 in zone.spawn_points:
			var hit := NavigationServer3D.map_get_closest_point(map, p)
			if not zone.bounds.has_point(p) or Vector2(hit.x - p.x, hit.z - p.z).length() > 0.5:
				_check(false, id + ": точка вне зоны или навигации")
				break
	if not _zones.is_empty():
		var to: Vector3 = _zones.vip.spawn_points[-1]
		var path := NavigationServer3D.map_get_path(map, _zones.normal.spawn_points[0], to, true)
		_check(path.size() > 1 and Vector2(path[-1].x - to.x, path[-1].z - to.z).length() < 0.5, "путь в VIP")
	_check(CoreSettings.save(" Chan ", "test") == OK and CoreSettings.read("twitch", "channel") == "chan", "настройки")
	DirAccess.remove_absolute(CoreSettings.path)
	print("SMOKE OK" if _failed.is_empty() else "SMOKE FAIL " + str(_failed))
	get_tree().quit(0 if _failed.is_empty() else 1)

func _check(ok: bool, what: String) -> void:
	if not ok:
		_failed.append(what)
