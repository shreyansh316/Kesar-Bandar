extends Node3D

@export var rotation_speed: float = 0.8

@onready var cube: MeshInstance3D = $Cube
@onready var status_label: Label = $HUD/StatusLabel


func _ready() -> void:
	status_label.text = "Kesar Bandar — M0 Boot OK (%s)" % RenderingServer.get_video_adapter_name()


func _process(delta: float) -> void:
	cube.rotate_y(rotation_speed * delta)
