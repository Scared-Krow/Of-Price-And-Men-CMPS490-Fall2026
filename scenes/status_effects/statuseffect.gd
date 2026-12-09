class_name StatusEffect
extends Resource

enum EffectType {
	DAMAGE = 1,
	SLOW = 2,
	RESISTANCE = 4,
	EXECUTE = 8,
	FEAR = 16
}

@export_flags("Damage", "Slow", "Resistance", "Execute", "Fear")
var effect_type: int = EffectType.DAMAGE

@export var effect_name: String = ""
@export var duration: float = 3.0
@export var tick_interval: float = 1.0


@export_category("Damage")
@export var flat_damage: float = 0.0
@export_range(0.0, 100.0, 0.1, "suffix:%")
var percent_damage: float = 0.0
@export var damage_type: Data.DamageType = Data.DamageType.MYSTIC
@export_range(0.0, 1.0)
var resistance_penetration: float = 1.0


@export_category("Slow")
@export_range(0.0, 1.0)
var slow_amount: float = 0.0


@export_category("Resistance")

@export_range(-1.0, 1.0)
var physical_resistance_modifier: float = 0.0
@export_range(-1.0, 1.0)
var mystic_resistance_modifier: float = 0.0


@export_category("Execute")

@export_range(0.0, 1.0)
var execute_threshold: float = 0.25

@export_category("Fear")

@export_range(0.0, 1.0)
var scare_speed: float = 0.5


@export_category("Stacking")
@export var max_stacks: int = 1


func has_damage() -> bool:
	return (effect_type & EffectType.DAMAGE) != 0
func has_slow() -> bool:
	return (effect_type & EffectType.SLOW) != 0
func has_resistance() -> bool:
	return (effect_type & EffectType.RESISTANCE) != 0
func has_execute() -> bool:
	return (effect_type & EffectType.EXECUTE) != 0
func has_fear() -> bool:
	return (effect_type & EffectType.FEAR) != 0
