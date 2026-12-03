extends Node3D

@onready var area1: Node3D = $Area1District


func _ready() -> void:
	print("[PHASE 13 TEST] Auditing textures & Indian art pass...")
	var all_ok: bool = true

	# 1. Texture size budget check (<= 512x512)
	var textures: Array[String] = [
		"res://assets/textures/icon.png",
		"res://assets/textures/chawl_plaster.png",
		"res://assets/textures/truck_art.png",
		"res://assets/textures/film_hoarding.png",
		"res://assets/textures/monsoon_puddle.png",
	]
	var tex_ok: bool = true
	for path: String in textures:
		var tex: Texture2D = load(path) as Texture2D
		if tex == null or tex.get_width() > 512 or tex.get_height() > 512:
			tex_ok = false
	if not tex_ok:
		all_ok = false
	print("[PHASE 13 TEST] Texture Budget (<=512px): %s (%d checked)" % ["PASS" if tex_ok else "FAIL", textures.size()])

	# 2. Verify signboards & art props exist in Area1
	var sign_count: int = 0
	for child: Node in area1.get_node("ZoneChawl").get_children() + area1.get_node("ZoneMarket").get_children() + area1.get_node("ZoneSeafront").get_children() + area1.get_node("ZoneStation").get_children() + area1.get_node("ZoneCinema").get_children():
		if child is Label3D:
			sign_count += 1
	var art_ok: bool = sign_count >= 5
	if not art_ok:
		all_ok = false
	print("[PHASE 13 TEST] Fictional Signboards & Props: %s (signs=%d)" % ["PASS" if art_ok else "FAIL", sign_count])
	print("[PHASE 13 TEST] RESULT: %s" % ("ALL PASSED" if all_ok else "FAILED"))
	get_tree().quit(0 if all_ok else 1)
