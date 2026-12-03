extends Node3D

@onready var ravi: CharacterBody3D = $Ravi
@onready var follow_camera: Node3D = $FollowCamera
@onready var mobile_hud: CanvasLayer = $MobileHUD
@onready var spawn_point: Marker3D = $ChawlLane/SpawnPoint


func _ready() -> void:
	ravi.global_position = spawn_point.global_position
	follow_camera.set_target(ravi)

	mobile_hud.move_input_changed.connect(ravi.set_move_input)
	mobile_hud.look_dragged.connect(follow_camera.apply_look_delta)
	mobile_hud.jump_pressed.connect(ravi.request_jump)
	mobile_hud.sprint_changed.connect(ravi.set_sprint)
	mobile_hud.action_pressed.connect(ravi.trigger_action)
	mobile_hud.attack_pressed.connect(ravi.trigger_attack)


func _physics_process(_delta: float) -> void:
	ravi.set_camera_yaw(follow_camera.get_yaw())
