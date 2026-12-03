class_name NamedCharacter
extends Node3D

@export var character_name: String = "Salim"
@export var outfit_color: Color = Color(0.2, 0.58, 0.72, 1.0)
@export var accent_color: Color = Color(0.95, 0.75, 0.2, 1.0)

@onready var torso: MeshInstance3D = $Visual/Torso
@onready var head: Node3D = $Visual/Head
@onready var scarf: MeshInstance3D = $Visual/Scarf

var is_talking: bool = false
var _talk_timer: float = 0.0
var _idle_time: float = 0.0


func _ready() -> void:
	var mat_outfit: StandardMaterial3D = StandardMaterial3D.new()
	mat_outfit.albedo_color = outfit_color
	torso.set_surface_override_material(0, mat_outfit)

	var mat_accent: StandardMaterial3D = StandardMaterial3D.new()
	mat_accent.albedo_color = accent_color
	scarf.set_surface_override_material(0, mat_accent)


func play_talk(duration: float) -> void:
	is_talking = true
	_talk_timer = duration


func _process(delta: float) -> void:
	_idle_time += delta
	torso.position.y = 1.06 + sin(_idle_time * 2.2) * 0.015
	if is_talking:
		_talk_timer -= delta
		head.rotation.x = sin(_idle_time * 18.0) * 0.14
		if _talk_timer <= 0.0:
			is_talking = false
			head.rotation.x = 0.0
