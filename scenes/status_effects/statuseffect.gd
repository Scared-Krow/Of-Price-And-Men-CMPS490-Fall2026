class_name StatusEffect
extends Resource

enum EffectType {
	DAMAGE,
	SLOW
}

@export var effect_name: String = ""
@export var effect_type: EffectType = EffectType.DAMAGE

@export var duration: float = 3.0
@export var tick_interval: float = 1.0

@export_category("Damage")
@export var damage: int = 1
@export var damage_type: Data.DamageType = Data.DamageType.MYSTIC

@export_range(0.0, 1.0)
var resistance_penetration: float = 1.0

@export_category("Slow")
@export_range(0.0, 1.0)
var slow_amount: float = 0.0

@export_category("Stacking")
@export var max_stacks: int = 1
