extends CharacterBody3D

signal gunfire_fired(origin: Vector3)
signal health_changed(current: float, max_val: float)
signal weapon_changed(weapon_name: String, ammo: int, is_gun: bool)
signal died

const WeaponData = preload("res://scripts/combat/weapon_data.gd")

@export var walk_speed: float = 4.6
@export var sprint_speed: float = 7.6
@export var acceleration: float = 22.0
@export var deceleration: float = 26.0
@export var air_control: float = 0.45
@export var turn_speed: float = 12.0
@export var jump_velocity: float = 6.2
@export var gravity_scale: float = 1.6
@export var max_health: float = 100.0
@export var auto_aim_assist: bool = true
@export var auto_aim_cone_deg: float = 60.0

@onready var visual_root: Node3D = $VisualRoot
@onready var left_leg: Node3D = $VisualRoot/LeftLeg
@onready var right_leg: Node3D = $VisualRoot/RightLeg
@onready var left_arm: Node3D = $VisualRoot/LeftArm
@onready var right_arm: Node3D = $VisualRoot/RightArm
@onready var gun_player: AudioStreamPlayer3D = $Audio/GunPlayer
@onready var melee_player: AudioStreamPlayer3D = $Audio/MeleePlayer

var health: float = 100.0
var is_dead: bool = false
var _anim_time: float = 0.0

var _weapons: Array[WeaponData] = []
var _ammo_by_weapon: Dictionary = {}
var _weapon_idx: int = 0
var _attack_cooldown: float = 0.0

var _touch_move: Vector2 = Vector2.ZERO
var _is_sprinting: bool = false
var _jump_queued: bool = false
var _camera_yaw: float = 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity") as float


func _ready() -> void:
	add_to_group("player")
	_weapons = [
		load("res://data/weapons/fists.tres") as WeaponData,
		load("res://data/weapons/cricket_bat.tres") as WeaponData,
		load("res://data/weapons/country_pistol.tres") as WeaponData,
		load("res://data/weapons/sawed_shotgun.tres") as WeaponData,
	]
	for w: WeaponData in _weapons:
		_ammo_by_weapon[w.weapon_name] = w.max_ammo
	health = max_health
	_emit_status()


func set_move_input(direction: Vector2) -> void:
	_touch_move = direction


func set_sprint(active: bool) -> void:
	_is_sprinting = active


func request_jump() -> void:
	_jump_queued = true


func set_camera_yaw(yaw: float) -> void:
	_camera_yaw = yaw


func trigger_action() -> void:
	_pulse_visual(1.08)


func cycle_weapon() -> void:
	if _weapons.is_empty():
		return
	_weapon_idx = (_weapon_idx + 1) % _weapons.size()
	_emit_status()


func get_current_weapon() -> WeaponData:
	return _weapons[_weapon_idx]


func get_current_ammo() -> int:
	var w: WeaponData = get_current_weapon()
	return int(_ammo_by_weapon.get(w.weapon_name, 0))


func trigger_attack() -> bool:
	if is_dead or _attack_cooldown > 0.0:
		return false
	var w: WeaponData = get_current_weapon()
	if w.is_gun:
		var ammo: int = get_current_ammo()
		if ammo <= 0:
			return false
		_ammo_by_weapon[w.weapon_name] = ammo - 1
		if gun_player.stream != null:
			gun_player.play()
		gunfire_fired.emit(global_position)
	else:
		if melee_player.stream != null:
			melee_player.play()

	_attack_cooldown = w.cooldown
	_pulse_visual(1.16)

	var target: Node3D = _find_auto_aim_target(w.attack_range)
	if target != null and target.has_method("take_damage"):
		var to_t: Vector3 = target.global_position - global_position
		to_t.y = 0.0
		if to_t.length_squared() > 0.01:
			visual_root.rotation.y = atan2(-to_t.x, -to_t.z)
		target.call("take_damage", w.damage)

	_emit_status()
	return true


func take_damage(amount: float) -> void:
	if is_dead:
		return
	health = maxf(0.0, health - amount)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		is_dead = true
		visual_root.rotation.x = deg_to_rad(88.0)
		died.emit()


func heal(amount: float) -> void:
	if is_dead:
		return
	health = minf(max_health, health + amount)
	health_changed.emit(health, max_health)


func respawn(pos: Vector3) -> void:
	is_dead = false
	health = max_health
	velocity = Vector3.ZERO
	visual_root.rotation = Vector3.ZERO
	global_position = pos
	_emit_status()


func _find_auto_aim_target(max_range: float) -> Node3D:
	var candidates: Array[Node] = []
	candidates.append_array(get_tree().get_nodes_in_group("pedestrians"))
	candidates.append_array(get_tree().get_nodes_in_group("police"))

	var forward: Vector3 = Vector3(0, 0, -1).rotated(Vector3.UP, _camera_yaw if auto_aim_assist else visual_root.rotation.y)
	var min_dot: float = cos(deg_to_rad(auto_aim_cone_deg if auto_aim_assist else 25.0))
	var best: Node3D = null
	var best_dist: float = max_range

	for node: Node in candidates:
		if node is Node3D:
			var n3: Node3D = node
			if not n3.visible:
				continue
			if "state" in n3 and int(n3.get("state")) == 6: # DEAD
				continue
			var diff: Vector3 = n3.global_position - global_position
			diff.y = 0.0
			var dist: float = diff.length()
			if dist <= best_dist and dist > 0.05:
				var dot_val: float = forward.dot(diff / dist)
				if dot_val >= min_dot:
					best_dist = dist
					best = n3
	return best


func _emit_status() -> void:
	health_changed.emit(health, max_health)
	var w: WeaponData = get_current_weapon()
	weapon_changed.emit(w.weapon_name, get_current_ammo(), w.is_gun)


func _physics_process(delta: float) -> void:
	if _attack_cooldown > 0.0:
		_attack_cooldown -= delta
	if is_dead:
		return

	if not is_on_floor():
		velocity.y -= _gravity * gravity_scale * delta
	elif _jump_queued:
		velocity.y = jump_velocity
	_jump_queued = false

	var move_2d: Vector2 = _get_combined_move_input()
	var sprinting: bool = _is_sprinting or Input.is_key_pressed(KEY_SHIFT)
	var target_speed: float = sprint_speed if sprinting else walk_speed

	var move_dir: Vector3 = Vector3.ZERO
	if move_2d.length_squared() > 0.001:
		var local_dir: Vector3 = Vector3(move_2d.x, 0.0, move_2d.y)
		move_dir = local_dir.rotated(Vector3.UP, _camera_yaw).normalized()

	var control_factor: float = 1.0 if is_on_floor() else air_control
	var target_vx: float = move_dir.x * target_speed * move_2d.length()
	var target_vz: float = move_dir.z * target_speed * move_2d.length()
	var rate: float = (acceleration if move_dir != Vector3.ZERO else deceleration) * control_factor

	velocity.x = move_toward(velocity.x, target_vx, rate * delta)
	velocity.z = move_toward(velocity.z, target_vz, rate * delta)

	if move_dir.length_squared() > 0.01:
		var target_yaw: float = atan2(-move_dir.x, -move_dir.z)
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, target_yaw, clampf(turn_speed * delta, 0.0, 1.0))

	move_and_slide()
	_update_limb_animation(delta)


func _update_limb_animation(delta: float) -> void:
	var horiz_spd: float = Vector2(velocity.x, velocity.z).length()
	if horiz_spd > 0.3:
		_anim_time += delta * (horiz_spd * 2.2)
		var swing: float = sin(_anim_time) * clampf(horiz_spd / sprint_speed, 0.25, 1.0) * 0.65
		left_leg.rotation.x = swing
		right_leg.rotation.x = -swing
		left_arm.rotation.x = -swing * 0.8
		right_arm.rotation.x = swing * 0.8
	else:
		_anim_time += delta * 2.0
		left_leg.rotation.x = lerpf(left_leg.rotation.x, 0.0, 0.2)
		right_leg.rotation.x = lerpf(right_leg.rotation.x, 0.0, 0.2)
		left_arm.rotation.x = lerpf(left_arm.rotation.x, sin(_anim_time) * 0.04, 0.2)
		right_arm.rotation.x = lerpf(right_arm.rotation.x, -sin(_anim_time) * 0.04, 0.2)


func _get_combined_move_input() -> Vector2:
	if _touch_move.length_squared() > 0.0001:
		return _touch_move.limit_length(1.0)

	var kb: Vector2 = Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		kb.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		kb.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		kb.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		kb.y += 1.0
	if Input.is_key_pressed(KEY_SPACE) and is_on_floor():
		_jump_queued = true
	return kb.limit_length(1.0)


func _pulse_visual(scale_peak: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(visual_root, "scale", Vector3.ONE * scale_peak, 0.08)
	tween.tween_property(visual_root, "scale", Vector3.ONE, 0.12)
