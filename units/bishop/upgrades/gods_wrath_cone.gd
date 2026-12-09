extends ConeTarget

var damage_type := Data.DamageType.MYSTIC

var resistance_penetration: float = 1.0

@export var arc_offset: float = 0.0
@export var bullet_trail: PackedScene

func _ready() -> void:
	area_entered.connect(_on_area_entered)

	super._ready()
	if bullet_trail != null:
		var visual = bullet_trail.instantiate()

		get_tree().current_scene.add_child(visual)
		
		visual.setup(
			global_position - Vector2.RIGHT.rotated(global_rotation) * arc_offset,
			Vector2.RIGHT.rotated(global_rotation),
			attack_range * 20
		)


func _on_area_entered(area: Area2D) -> void:
	if area.get("flying") == true:
		return
	if not area.has_method("take_damage"):
		return

	area.take_damage(
		damage,
		damage_type,
		resistance_penetration,
	)
