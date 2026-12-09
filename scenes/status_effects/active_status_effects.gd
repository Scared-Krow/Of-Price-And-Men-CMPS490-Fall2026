class_name ActiveStatusEffect
extends RefCounted

var effect: StatusEffect
var remaining_duration: float
var tick_timer: float
var stacks: int = 1
var source: Node

func _init(new_effect: StatusEffect, new_source: Node = null) -> void:
	effect = new_effect
	source = new_source
	remaining_duration = effect.duration
	tick_timer = effect.tick_interval
