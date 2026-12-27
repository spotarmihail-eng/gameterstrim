extends Node3D
const CAPACITY := 200
const COLUMNS := 20
const AREAS := {"normal": Rect2(-26, -10, 24, 20), "vip": Rect2(2, -10, 24, 20)}
const COLORS := {"normal": Color(0.2, 0.35, 0.55), "vip": Color(0.6, 0.45, 0.1)}
const TITLES := {"normal": "Зрители", "vip": "VIP"}
@onready var region: NavigationRegion3D = $NavigationRegion3D

func _ready() -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(56, 1, 24)
	body.add_child(shape)
	body.position.y = -0.5
	region.add_child(body)
	_box(Vector3(56, 1, 24), Vector3(0, -0.5, 0), Color(0.25, 0.25, 0.3))
	for id: String in AREAS:
		var area: Rect2 = AREAS[id]
		var center := area.get_center()
		_box(Vector3(area.size.x, 0.02, area.size.y), Vector3(center.x, 0.02, center.y), COLORS[id])
		var label := Label3D.new()
		label.text = TITLES[id]
		label.font_size = 256
		label.position = Vector3(center.x, 1.5, area.position.y - 2)
		add_child(label)
	var nav := NavigationMesh.new()
	nav.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	region.navigation_mesh = nav
	region.bake_navigation_mesh(false)
	_announce()

func _announce() -> void:
	var zones := {}
	for id: String in AREAS:
		var area: Rect2 = AREAS[id]
		var points: Array[Vector3] = []
		var step := area.size / Vector2(COLUMNS, CAPACITY / COLUMNS)
		for i in CAPACITY:
			var p := area.position + step * (Vector2(i % COLUMNS, i / COLUMNS) + Vector2(0.5, 0.5))
			points.append(Vector3(p.x, 0, p.y))
		zones[id] = {"bounds": AABB(Vector3(area.position.x, 0, area.position.y),
			Vector3(area.size.x, 3, area.size.y)), "spawn_points": points}
	# Ждём, пока NavigationServer подхватит запечённую сетку
	var probe: Vector3 = zones.vip.spawn_points[-1]
	var map := get_world_3d().navigation_map
	while true:
		await get_tree().physics_frame
		if NavigationServer3D.map_get_iteration_id(map) > 0:
			var hit := NavigationServer3D.map_get_closest_point(map, probe)
			if Vector2(hit.x - probe.x, hit.z - probe.z).length() < 0.5:
				break
	EventBus.world_ready.emit(zones)

func _box(size: Vector3, at: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	mesh.mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material_override = material
	mesh.position = at
	add_child(mesh)
