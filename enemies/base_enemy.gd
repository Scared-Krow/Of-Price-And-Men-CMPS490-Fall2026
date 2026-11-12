class_name Enemy
extends Area2D


enum Resistance {
	NONE,
	LIGHT,
	MEDIUM,
	HEAVY
}

@export_category("Enemy Stats")
@export var max_health: int = 10
@export var speed: float = 100.0


@export_category("Gold")
@export var gold_reward: int = 10
@export var gold_penalty: int = 10

@export_category("Resistances")
@export var physical_resistance: Resistance = Resistance.NONE
@export var mystic_resistance: Resistance = Resistance.NONE

@export_category("Attributes")
@export var flying: bool = false

var health: int
var current_speed: float 
var path_follow: PathFollow2D

var active_status_effects: Array[ActiveStatusEffect] = []

#sets initial health to its max
func _ready() -> void:
	health = max_health
	current_speed = speed

func setup(new_path_follow: PathFollow2D) -> void:
	path_follow = new_path_follow
	

#removes the enemy once it reaches the end
func _process(delta: float) -> void:
	update_status_effects(delta)

	if path_follow == null:
		return

	path_follow.progress += current_speed * delta

	if path_follow.progress_ratio >= 0.99:
		reach_end()

func take_damage(
	amount: int,
	damage_type: int,
	resistance_penetration: float = 0.0
) -> void:

	var resistance := 0.0

	match damage_type:
		Data.DamageType.PHYSICAL:
			resistance = get_resistance_value(physical_resistance)
			resistance += get_resistance_modifier(
				Data.DamageType.PHYSICAL
			)

		Data.DamageType.MYSTIC:
			resistance = get_resistance_value(mystic_resistance)
			resistance += get_resistance_modifier(
				Data.DamageType.MYSTIC
			)

	resistance *= 1.0 - resistance_penetration
	resistance = clampf(resistance, 0.0, 0.90)

	var final_damage := roundi(
		amount * (1.0 - resistance)
	)

	health -= final_damage

	print(
		"Enemy took ",
		final_damage,
		" damage. Health: ",
		health
	)

	if health <= 0:
		die()

func get_resistance_value(resistance: Resistance) -> float:
	match resistance:
		Resistance.LIGHT:
			return 0.25
		Resistance.MEDIUM:
			return 0.50
		Resistance.HEAVY:
			return 0.75
		_:
			return 0.0

func get_resistance_modifier(damage_type: int) -> float:
	var modifier := 0.0

	for active_effect in active_status_effects:
		if active_effect.effect.has_resistance():
			if damage_type == Data.DamageType.PHYSICAL:
				modifier += (
					active_effect.effect.physical_resistance_modifier
					* active_effect.stacks
				)

			elif damage_type == Data.DamageType.MYSTIC:
				modifier += (
					active_effect.effect.mystic_resistance_modifier
					* active_effect.stacks
				)

	return modifier
			
func apply_status_effect(effect: StatusEffect) -> void:
	for active_effect in active_status_effects:
		if active_effect.effect.effect_name == effect.effect_name:
			active_effect.remaining_duration = effect.duration

			active_effect.stacks = min(
				active_effect.stacks + 1,
				effect.max_stacks
			)

			return

	var new_effect := ActiveStatusEffect.new(effect)
	active_status_effects.append(new_effect)
	
func update_status_effects(delta: float) -> void:
	for active_effect in active_status_effects.duplicate():
		active_effect.remaining_duration -= delta
		active_effect.tick_timer -= delta

		if active_effect.effect.has_damage():
			if active_effect.tick_timer <= 0.0:
				active_effect.tick_timer += active_effect.effect.tick_interval

				var damage: int = (
					active_effect.effect.damage *
					active_effect.stacks
				)

				take_damage(
					damage,
					active_effect.effect.damage_type,
					active_effect.effect.resistance_penetration
				)

		if active_effect.remaining_duration <= 0.0:
			active_status_effects.erase(active_effect)

	# Original slow calculation
	var speed_multiplier: float = 1.0

	for active_effect in active_status_effects:
		if active_effect.effect.has_slow():
			speed_multiplier *= (
				1.0 - active_effect.effect.slow_amount
			)

	current_speed = speed * speed_multiplier

#enemies dying adds gold
func die() -> void:
	reward_gold()
	path_follow.queue_free()

func reward_gold() -> void:
	GoldManager.add_gold(gold_reward)

#enemies getting to the end removes gold
func reach_end() -> void:
	if gold_penalty > 0:
		GoldManager.remove_gold(gold_penalty)

	path_follow.queue_free()
