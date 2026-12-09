class_name Raider
extends Enemy

var enraged: bool = false

func take_damage(
	amount: float,
	damage_type: int,
	resistance_penetration: float = 0.0,
	source: Node = null
) -> void:
	super.take_damage(amount, damage_type, resistance_penetration)
	if health <= (max_health/2) and enraged == false:
		enrage()

func enrage() -> void:
	enraged = true
	physical_resistance = Resistance.MEDIUM
	speed = 250
		
