class_name ExpeditionTrip
extends RefCounted

var tower: TowerProgress

var return_day: int
var gold_reward: int
var exp_reward: int
var grants_upgrade: bool


func _init(
	tower_progress: TowerProgress,
	days: int,
	gold: int,
	exp: int = 0,
	upgrade: bool = false
) -> void:
	tower = tower_progress
	return_day = RunManager.current_day + days
	gold_reward = gold
	exp_reward = exp
	grants_upgrade = upgrade
