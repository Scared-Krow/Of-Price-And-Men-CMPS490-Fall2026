extends ConeTarget

@export var damage: int = 12
var resistance_penetration: float = 0.25

var damage_type := Data.DamageType.PHYSICAL

@export var bullet_trail: PackedScene

func _ready() -> void:
	area_entered.connect(_on_area_entered)

	super._ready()


func _on_area_entered(area: Area2D) -> void:
	if area.get("flying") == true:
		return
	if not area.has_method("take_damage"):
		return

	area.take_damage(
		damage,
		damage_type,
		resistance_penetration
	)

	if bullet_trail != null:
		var visual = bullet_trail.instantiate()

		get_tree().current_scene.add_child(visual)

		visual.setup(
			global_position,
			area.global_position
		)
