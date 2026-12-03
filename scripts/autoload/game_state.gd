extends Node

signal money_changed(new_amount: int)
signal wanted_changed(new_level: int)

var money: int = 500
var wanted_level: int = 0
var quality_level: int = 1 # 0=Low, 1=Medium, 2=High
var subtitles_enabled: bool = true


func add_money(amount: int) -> void:
	money = maxi(0, money + amount)
	money_changed.emit(money)


func apply_penalty(amount: int) -> int:
	var deducted: int = mini(money, maxi(0, amount))
	money -= deducted
	money_changed.emit(money)
	return deducted


func set_wanted(level: int) -> void:
	var clamped: int = clampi(level, 0, 3)
	if clamped != wanted_level:
		wanted_level = clamped
		wanted_changed.emit(wanted_level)
