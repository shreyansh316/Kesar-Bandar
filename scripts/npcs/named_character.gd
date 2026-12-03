class_name NamedCharacter
extends Node3D

@export var character_name: String = "Salim"
@export var outfit_color: Color = Color(0.2, 0.58, 0.72, 1.0)
@export var accent_color: Color = Color(0.95, 0.75, 0.2, 1.0)

@onready var torso: MeshInstance3D = $Visual/Torso
@onready var head: Node3D = $Visual/Head
@onready var scarf: MeshInstance3D = $Visual/Scarf

const CHARACTER_PRESETS: Dictionary = {
	"Salim": [Color(0.20, 0.58, 0.72, 1.0), Color(0.95, 0.75, 0.20, 1.0)],
	"Meena": [Color(0.78, 0.22, 0.46, 1.0), Color(0.96, 0.82, 0.28, 1.0)],
	"Pandit": [Color(0.92, 0.88, 0.78, 1.0), Color(0.86, 0.42, 0.14, 1.0)],
	"Dattu": [Color(0.18, 0.18, 0.22, 1.0), Color(0.82, 0.16, 0.18, 1.0)],
	"Inspector Sawant": [Color(0.62, 0.52, 0.34, 1.0), Color(0.16, 0.26, 0.56, 1.0)]
}

var is_talking: bool = false
var emotion: String = "neutral"
var _talk_timer: float = 0.0
var _idle_time: float = 0.0


func _ready() -> void:
	if CHARACTER_PRESETS.has(character_name):
		var preset: Array = CHARACTER_PRESETS[character_name]
		outfit_color = preset[0]
		accent_color = preset[1]

	var mat_outfit: StandardMaterial3D = StandardMaterial3D.new()
	mat_outfit.albedo_color = outfit_color
	torso.set_surface_override_material(0, mat_outfit)

	var mat_accent: StandardMaterial3D = StandardMaterial3D.new()
	mat_accent.albedo_color = accent_color
	scarf.set_surface_override_material(0, mat_accent)


func set_emotion(new_emotion: String) -> void:
	emotion = new_emotion


func play_talk(duration: float, talk_emotion: String = "") -> void:
	if not talk_emotion.is_empty():
		emotion = talk_emotion
	is_talking = true
	_talk_timer = duration


func _process(delta: float) -> void:
	_idle_time += delta
	var bob_speed: float = 3.2 if (emotion == "urgent" or emotion == "excited") else 2.2
	torso.position.y = 1.06 + sin(_idle_time * bob_speed) * 0.015
	if is_talking:
		_talk_timer -= delta
		var nod_speed: float = 24.0 if (emotion == "urgent" or emotion == "angry") else 16.0
		head.rotation.x = sin(_idle_time * nod_speed) * 0.16
		if _talk_timer <= 0.0:
			is_talking = false
			head.rotation.x = 0.22 if (emotion == "reflective" or emotion == "sad") else 0.0
	else:
		head.rotation.x = 0.22 if (emotion == "reflective" or emotion == "sad") else 0.0
