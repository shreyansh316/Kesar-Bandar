extends Node3D

const Area1District = preload("res://scripts/world/area1_district.gd")

@onready var area1: Area1District = $Area1District

var _frames: int = 0


func _ready() -> void:
	print("[PHASE 05 TEST] Checking Area 1 district...")


func _physics_process(_delta: float) -> void:
	_frames += 1
	if _frames < 4:
		return

	var all_ok: bool = true
	var markers: Dictionary = area1.get_district_markers()
	var expected: Array[String] = ["chawl_lane", "market_gali", "seafront", "station_road", "rajhans_talkies"]
	var markers_ok: bool = true
	for key: String in expected:
		if not markers.has(key):
			markers_ok = false
	if not markers_ok:
		all_ok = false
	print("[PHASE 05 TEST] 5 District Landmarks: %s (%d found)" % ["PASS" if markers_ok else "FAIL", markers.size()])

	# Verify NavMesh baked with polygons
	var nav_mesh: NavigationMesh = area1.nav_region.navigation_mesh
	var poly_count: int = nav_mesh.get_polygon_count() if nav_mesh != null else 0
	var nav_ok: bool = poly_count > 0
	if not nav_ok:
		all_ok = false
	print("[PHASE 05 TEST] NavMesh Baked: %s (polygons=%d)" % ["PASS" if nav_ok else "FAIL", poly_count])

	# Verify ground raycast across all 5 districts (no holes)
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var holes: int = 0
	for key: String in markers:
		var pos: Vector3 = markers[key] as Vector3
		var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(pos + Vector3(0, 5, 0), pos + Vector3(0, -5, 0), 1)
		var hit: Dictionary = space_state.intersect_ray(q)
		if hit.is_empty():
			holes += 1
	var ground_ok: bool = holes == 0
	if not ground_ok:
		all_ok = false
	print("[PHASE 05 TEST] Ground Collision (No Holes): %s (holes=%d)" % ["PASS" if ground_ok else "FAIL", holes])

	# Verify chunk culling
	var dummy_focus: Node3D = Node3D.new()
	add_child(dummy_focus)
	dummy_focus.global_position = markers["seafront"] as Vector3
	area1.set_focus_target(dummy_focus)
	area1._process(0.5)
	var cull_ok: bool = area1.get_node("ZoneSeafront").visible and (not area1.get_node("ZoneMarket").visible)
	if not cull_ok:
		all_ok = false
	print("[PHASE 05 TEST] Distance Chunk Culling: %s" % ("PASS" if cull_ok else "FAIL"))

	print("[PHASE 05 TEST] RESULT: %s" % ("ALL PASSED" if all_ok else "FAILED"))
	get_tree().quit(0 if all_ok else 1)
