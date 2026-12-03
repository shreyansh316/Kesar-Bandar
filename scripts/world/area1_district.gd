class_name Area1District
extends Node3D

@export var chunk_active_radius: float = 360.0
@export var detail_cull_distance: float = 180.0

@onready var nav_region: NavigationRegion3D = $NavigationRegion3D
@onready var train_mesh: Node3D = $ZoneStation/LocalTrain
@onready var chunks: Array[Node3D] = [
	$ZoneChawl,
	$ZoneMarket,
	$ZoneSeafront,
	$ZoneStation,
	$ZoneCinema
]

var _train_time: float = 0.0
var _cull_timer: float = 0.0
var _focus_target: Node3D = null


func _ready() -> void:
	_build_district_geometry()
	_bake_navmesh_if_needed()


func set_focus_target(target: Node3D) -> void:
	_focus_target = target


func get_district_markers() -> Dictionary:
	return {
		"chawl_lane": $ZoneChawl/Marker.global_position,
		"market_gali": $ZoneMarket/Marker.global_position,
		"seafront": $ZoneSeafront/Marker.global_position,
		"station_road": $ZoneStation/Marker.global_position,
		"rajhans_talkies": $ZoneCinema/Marker.global_position,
	}


func get_spawn_point() -> Vector3:
	return $ZoneChawl/SpawnPoint.global_position


func _process(delta: float) -> void:
	# Animated local train passing Station Road
	_train_time += delta
	if train_mesh != null:
		var track_x: float = fmod(_train_time * 22.0 + 300.0, 600.0) - 300.0
		train_mesh.position.x = track_x

	# Distance-based chunk streaming / culling for mobile 30+ FPS
	_cull_timer += delta
	if _cull_timer >= 0.35 and _focus_target != null:
		_cull_timer = 0.0
		var p: Vector3 = _focus_target.global_position
		for chunk: Node3D in chunks:
			var marker: Node3D = chunk.get_node_or_null("Marker") as Node3D
			var ref_pos: Vector3 = marker.global_position if marker != null else chunk.global_position
			chunk.visible = p.distance_to(ref_pos) <= chunk_active_radius


func _build_district_geometry() -> void:
	var mat_ochre: StandardMaterial3D = _make_textured_mat("res://assets/textures/chawl_plaster.png", Color(0.95, 0.85, 0.72, 1.0), Vector3(3.0, 2.0, 1.0))
	var mat_teal: StandardMaterial3D = _make_textured_mat("res://assets/textures/chawl_plaster.png", Color(0.55, 0.85, 0.85, 1.0), Vector3(3.0, 2.0, 1.0))
	var mat_terra: StandardMaterial3D = _make_textured_mat("res://assets/textures/chawl_plaster.png", Color(0.92, 0.56, 0.45, 1.0), Vector3(3.0, 2.0, 1.0))
	var mat_cream: StandardMaterial3D = _make_mat(Color(0.9, 0.85, 0.72, 1.0))
	var mat_road: StandardMaterial3D = _make_mat(Color(0.19, 0.2, 0.22, 1.0))
	var mat_sidewalk: StandardMaterial3D = _make_mat(Color(0.54, 0.51, 0.46, 1.0))
	var mat_gold: StandardMaterial3D = _make_mat(Color(0.95, 0.72, 0.16, 1.0))
	var mat_cloth_red: StandardMaterial3D = _make_mat(Color(0.84, 0.24, 0.22, 1.0))
	var mat_cloth_cyan: StandardMaterial3D = _make_mat(Color(0.18, 0.68, 0.72, 1.0))
	var mat_hoarding: StandardMaterial3D = _make_textured_mat("res://assets/textures/film_hoarding.png", Color.WHITE, Vector3(1.0, 1.0, 1.0))
	var mat_tank: StandardMaterial3D = _make_mat(Color(0.08, 0.12, 0.18, 1.0))
	var mat_wire: StandardMaterial3D = _make_mat(Color(0.08, 0.08, 0.09, 1.0))
	var mat_puddle: StandardMaterial3D = _make_puddle_mat()

	# Main arterial roads & junctions (visual strips on top of continuous ground)
	var roads_node: Node3D = $Roads
	_add_box_visual(roads_node, Vector3(0, 0.02, 0), Vector3(14, 0.04, 1300), mat_road)
	_add_box_visual(roads_node, Vector3(0, 0.02, 0), Vector3(1300, 0.04, 14), mat_road)
	_add_box_visual(roads_node, Vector3(160, 0.02, -100), Vector3(12, 0.04, 420), mat_road)
	_add_box_visual(roads_node, Vector3(0, 0.02, -240), Vector3(520, 0.04, 14), mat_road)
	_add_box_visual(roads_node, Vector3(-220, 0.02, 0), Vector3(14, 0.04, 640), mat_road)

	# Chawl Lane buildings & sidewalks
	var chawl: Node3D = $ZoneChawl
	_add_static_box(chawl, Vector3(-9, 0.1, 0), Vector3(5, 0.2, 110), mat_sidewalk)
	_add_static_box(chawl, Vector3(9, 0.1, 0), Vector3(5, 0.2, 110), mat_sidewalk)
	for z_off: float in [-38.0, -10.0, 18.0, 46.0]:
		_add_static_box(chawl, Vector3(-18, 5, z_off), Vector3(12, 10, 22), mat_ochre)
		_add_static_box(chawl, Vector3(18, 5, z_off), Vector3(12, 10, 22), mat_teal)
		# Balconies, shop awnings, rooftop water tanks, clotheslines, overhead wires, street lamps
		_add_box_visual(chawl, Vector3(-11.4, 5.2, z_off), Vector3(1.4, 0.25, 18.0), mat_sidewalk)
		_add_box_visual(chawl, Vector3(11.4, 5.2, z_off), Vector3(1.4, 0.25, 18.0), mat_sidewalk)
		_add_box_visual(chawl, Vector3(-11.2, 3.0, z_off + 4.0), Vector3(1.8, 0.2, 6.0), mat_gold)
		_add_box_visual(chawl, Vector3(-16, 10.7, z_off), Vector3(1.8, 1.4, 1.8), mat_tank)
		_add_box_visual(chawl, Vector3(16, 10.7, z_off), Vector3(1.8, 1.4, 1.8), mat_tank)
		_add_box_visual(chawl, Vector3(0, 6.2, z_off), Vector3(24, 0.05, 0.05), mat_wire)
		_add_box_visual(chawl, Vector3(-3, 5.7, z_off), Vector3(1.1, 0.9, 0.08), mat_gold)
		_add_box_visual(chawl, Vector3(2, 5.7, z_off), Vector3(1.1, 0.9, 0.08), mat_cloth_red)
		_add_box_visual(chawl, Vector3(4.2, 5.7, z_off), Vector3(0.9, 0.8, 0.08), mat_cloth_cyan)
		_add_box_visual(chawl, Vector3(-6.8, 2.8, z_off + 8.0), Vector3(0.22, 5.6, 0.22), mat_wire)
		_add_box_visual(chawl, Vector3(-6.2, 5.5, z_off + 8.0), Vector3(1.2, 0.22, 0.4), mat_gold)
	_add_signboard(chawl, Vector3(-11.8, 3.2, 18.0), "RAMESH CHAI", 90.0)
	_add_box_visual(chawl, Vector3(1.5, 0.03, 12.0), Vector3(4.5, 0.02, 4.5), mat_puddle)

	# Market Gali (dense bazaar stalls + buildings)
	var market: Node3D = $ZoneMarket
	for i: int in range(6):
		var z_pos: float = -120.0 + float(i) * 32.0
		_add_static_box(market, Vector3(144, 3.5, z_pos), Vector3(10, 7, 18), mat_terra)
		_add_static_box(market, Vector3(176, 3.5, z_pos), Vector3(10, 7, 18), mat_ochre)
		_add_static_box(market, Vector3(152, 1.1, z_pos + 6), Vector3(3.2, 2.2, 4.5), mat_gold)
		_add_box_visual(market, Vector3(160, 5.8, z_pos), Vector3(22, 0.05, 0.05), mat_wire)
	_add_signboard(market, Vector3(149.2, 3.4, -36.0), "MEENA VIDEO", 90.0)
	_add_signboard(market, Vector3(170.8, 3.4, -60.0), "KESAR PROVISION", -90.0)
	_add_box_visual(market, Vector3(160.0, 0.03, -45.0), Vector3(5.0, 0.02, 5.0), mat_puddle)

	# Seafront (promenade wall, hoarding wall, stunt ramp, palm trunks/canopies)
	var seafront: Node3D = $ZoneSeafront
	_add_static_box(seafront, Vector3(-240, 0.6, 0), Vector3(3, 1.2, 640), mat_sidewalk)
	_add_static_box(seafront, Vector3(-206, 4.0, -40), Vector3(1.5, 8.0, 28), mat_hoarding) # Film hoarding wall
	_add_signboard(seafront, Vector3(-205.0, 5.0, -40.0), "RAJHANS: DHOOP CHAON", 90.0)
	_add_ramp(seafront, Vector3(-220, 0.7, 50), Vector3(6, 0.4, 9), -15.0, mat_cloth_red)
	for pz: float in [-80.0, -30.0, 20.0, 70.0]:
		_add_box_visual(seafront, Vector3(-234, 3.0, pz), Vector3(0.45, 6.0, 0.45), mat_tank)
		_add_box_visual(seafront, Vector3(-234, 6.2, pz), Vector3(3.2, 0.9, 3.2), mat_cloth_cyan)

	# Station Road (platform & station hall)
	var station: Node3D = $ZoneStation
	_add_static_box(station, Vector3(0, 0.6, -272), Vector3(120, 1.2, 12), mat_sidewalk)
	_add_static_box(station, Vector3(0, 5.0, -286), Vector3(70, 10, 14), mat_cream)
	_add_signboard(station, Vector3(0.0, 7.5, -278.5), "KESAR BANDAR JN", 0.0)

	# Rajhans Talkies (cinema hall + glowing marquee)
	var cinema: Node3D = $ZoneCinema
	_add_static_box(cinema, Vector3(185, 6.5, -210), Vector3(28, 13, 24), mat_terra)
	_add_static_box(cinema, Vector3(170, 4.5, -210), Vector3(4, 1.8, 14), mat_gold)
	_add_signboard(cinema, Vector3(167.8, 4.8, -210.0), "RAJHANS TALKIES", -90.0)
	var marquee_light: OmniLight3D = OmniLight3D.new()
	marquee_light.position = Vector3(165.0, 5.5, -210.0)
	marquee_light.light_color = Color(1.0, 0.78, 0.35)
	marquee_light.light_energy = 3.5
	marquee_light.omni_range = 24.0
	cinema.add_child(marquee_light)


func _bake_navmesh_if_needed() -> void:
	$NavigationRegion3D/Ground.add_to_group("nav_source")
	for chunk: Node3D in chunks:
		chunk.add_to_group("nav_source")
	if nav_region.navigation_mesh == null:
		var mesh: NavigationMesh = NavigationMesh.new()
		mesh.cell_size = 1.0
		mesh.cell_height = 0.5
		mesh.agent_radius = 1.0
		mesh.agent_height = 2.0
		mesh.agent_max_climb = 0.5
		mesh.filter_baking_aabb = AABB(Vector3(-280.0, -2.0, -320.0), Vector3(520.0, 20.0, 440.0))
		mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
		mesh.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN
		mesh.geometry_source_group_name = &"nav_source"
		mesh.geometry_collision_mask = 1
		nav_region.navigation_mesh = mesh
	nav_region.bake_navigation_mesh(false)


func _make_mat(col: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = col
	return m


func _make_textured_mat(tex_path: String, tint: Color, uv_scale: Vector3) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = tint
	m.albedo_texture = load(tex_path) as Texture2D
	m.uv1_scale = uv_scale
	return m


func _make_puddle_mat() -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/textures/monsoon_puddle.png") as Texture2D
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.08
	m.metallic = 0.25
	return m


func _add_signboard(parent: Node3D, pos: Vector3, text_str: String, yaw_deg: float) -> void:
	var lbl: Label3D = Label3D.new()
	lbl.text = text_str
	lbl.position = pos
	lbl.rotation_degrees.y = yaw_deg
	lbl.pixel_size = 0.015
	lbl.modulate = Color(1.0, 0.9, 0.3, 1.0)
	lbl.outline_modulate = Color(0.15, 0.05, 0.02, 1.0)
	lbl.outline_size = 8
	parent.add_child(lbl)


func _add_box_visual(parent: Node3D, pos: Vector3, sz: Vector3, mat: Material) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)


func _add_static_box(parent: Node3D, pos: Vector3, sz: Vector3, mat: Material) -> void:
	var sb: StaticBody3D = StaticBody3D.new()
	sb.collision_layer = 1
	sb.position = pos
	var cs: CollisionShape3D = CollisionShape3D.new()
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	sb.add_child(cs)
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.visibility_range_end = detail_cull_distance
	sb.add_child(mi)
	parent.add_child(sb)


func _add_ramp(parent: Node3D, pos: Vector3, sz: Vector3, pitch_deg: float, mat: Material) -> void:
	var sb: StaticBody3D = StaticBody3D.new()
	sb.collision_layer = 1
	sb.position = pos
	sb.rotation_degrees.x = pitch_deg
	var cs: CollisionShape3D = CollisionShape3D.new()
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	sb.add_child(cs)
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	sb.add_child(mi)
	parent.add_child(sb)
