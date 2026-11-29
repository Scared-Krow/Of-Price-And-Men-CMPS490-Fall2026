extends AreaTarget

var damage_type := Data.DamageType.MYSTIC

@export var bullet_trail: PackedScene
@export var status_effects: Array[StatusEffect] = []

var affected_enemies: Array[Area2D] = []

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	super._ready()
	
	var visual = bullet_trail.instantiate()
	get_tree().current_scene.add_child(visual)
	visual.setup(global_position, attack_range)


func _on_area_entered(area: Area2D) -> void:
	if area in affected_enemies:
		return
	if area.get("flying") == true:
		return
	if not area.has_method("take_damage"):
		return

	affected_enemies.append(area)

	area.take_damage(damage, damage_type)

	for status_effect in status_effects:
		if status_effect != null and area.has_method("apply_status_effect"):
			area.apply_status_effect(status_effect)
