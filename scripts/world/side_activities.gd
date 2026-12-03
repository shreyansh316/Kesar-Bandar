class_name SideActivities
extends Node3D

signal activity_rewarded(title: String, amount: int)

@export var food_stall_pos: Vector3 = Vector3(-9.0, 0.1, 18.0)
@export var stunt_ramp_pos: Vector3 = Vector3(-220.0, 0.7, 50.0)
@export var food_cost: int = 25
@export var food_heal: float = 40.0

var _stunt_cooldown: float = 0.0


func try_buy_food(player: Node3D) -> bool:
	if player == null or GameState.money < food_cost:
		return false
	if player.global_position.distance_to(food_stall_pos) > 5.0:
		return false
	GameState.apply_penalty(food_cost)
	if player.has_method("heal"):
		player.call("heal", food_heal)
	activity_rewarded.emit("Chai & Vada Pav (+%d HP)" % int(food_heal), 0)
	return true


func check_stunt_jump(vehicle: RigidBody3D, delta: float) -> bool:
	if _stunt_cooldown > 0.0:
		_stunt_cooldown -= delta
		return false
	if vehicle == null:
		return false
	if vehicle.global_position.distance_to(stunt_ramp_pos) < 16.0 and vehicle.global_position.y > 1.8 and vehicle.linear_velocity.length() > 12.0:
		_stunt_cooldown = 8.0
		GameState.add_money(150)
		activity_rewarded.emit("Stunt Jump!", 150)
		return true
	return false


func play_cricket_swing(timing_accuracy: float) -> int:
	if timing_accuracy >= 0.7:
		GameState.add_money(50)
		activity_rewarded.emit("Sixer! Cricket Bonus", 50)
		return 50
	return 0
