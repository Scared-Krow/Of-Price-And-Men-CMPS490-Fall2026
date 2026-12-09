class_name Shambler
extends Enemy

@export_category("Health Regeneration")
@export var regen_amount: float = 1
@export var regen_interval: float = 2.0

var regen_timer: float = 0.0


func _ready() -> void:
	super._ready()
	regen_timer = regen_interval


func _process(delta: float) -> void:
	super._process(delta)

	if health >= max_health:
		return

	regen_timer -= delta

	if regen_timer <= 0.0:
		health = min(health + regen_amount, max_health)
		regen_timer = regen_interval
