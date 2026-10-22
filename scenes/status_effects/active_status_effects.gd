class_name ActiveStatusEffect
extends RefCounted

var effect: StatusEffect
var remaining_duration: float
var tick_timer: float
var stacks: int = 1


func _init(new_effect: StatusEffect) -> void:
	effect = new_effect
	remaining_duration = effect.duration
	tick_timer = effect.tick_interval
