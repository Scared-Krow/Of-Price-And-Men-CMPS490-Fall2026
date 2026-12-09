class_name Enemy
extends Area2D

enum Resistance {
	NONE,
	LIGHT,
	MEDIUM,
	HEAVY
}

enum Type {
	UNHOLY,
	HUMAN,
	ANIMAL
}

@export var enemy_name: String = ""
@export var type: Type = Type.HUMAN

@export_category("Enemy Stats")
@export var max_health: float = 10
@export var speed: float = 100.0


@export_category("Gold")
@export var gold_reward: int = 10
@export var gold_penalty: int = 10

@export_category("Resistances")
@export var physical_resistance: Resistance = Resistance.NONE
@export var mystic_resistance: Resistance = Resistance.NONE

@export_category("Attributes")
@export var flying: bool = false
@export var stealthed: bool = false

var health: float
var current_speed: float 
var path_follow: PathFollow2D
var removed_from_wave: bool = false
var active_status_effects: Array[ActiveStatusEffect] = []

#signals!
signal executed(enemy: Enemy)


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

	path_follow.progress = maxf(
	0.0,
	path_follow.progress + current_speed * delta
)

	if path_follow.progress_ratio >= 0.99:
		reach_end()

func take_damage(
	amount: float,
	damage_type: int,
	resistance_penetration: float = 0.0,
	source: Node = null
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
	resistance = clampf(resistance, -1.0, 0.90)

	var final_damage : float = (amount * (1.0 - resistance))

	health -= final_damage

	print("Damage taken. Health: ", health)

	if health <= 0:
		die(source)
		return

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
			
func apply_status_effect(effect: StatusEffect, source: Node = null) -> void:
	if effect.has_fear() and current_speed < 0.0:
		return
	
	for active_effect in active_status_effects:
		if active_effect.effect.effect_name == effect.effect_name:
			active_effect.remaining_duration = effect.duration

			active_effect.stacks = min(
				active_effect.stacks + 1,
				effect.max_stacks
			)
			active_effect.source = source
			return

	var new_effect := ActiveStatusEffect.new(effect, source)
	active_status_effects.append(new_effect)
	
func update_status_effects(delta: float) -> void:
	
	for active_effect in active_status_effects.duplicate():
		active_effect.remaining_duration -= delta
		active_effect.tick_timer -= delta

		#EXECUTION
		if active_effect.effect.has_execute() and active_effect.remaining_duration > 0.0:
			if health / max_health <= active_effect.effect.execute_threshold:
				die(active_effect.source)
				return

		if active_effect.effect.has_damage():
			if active_effect.tick_timer <= 0.0:
				active_effect.tick_timer += active_effect.effect.tick_interval

				var damage: float = (
				active_effect.effect.flat_damage +
				max_health * (active_effect.effect.percent_damage / 100.0)
				) * active_effect.stacks

				take_damage(
					damage,
					active_effect.effect.damage_type,
					active_effect.effect.resistance_penetration
				)

		if active_effect.remaining_duration <= 0.0:
			active_status_effects.erase(active_effect)

	#slow or fear that guy
	var speed_multiplier: float = 1.0
	var feared: bool = false

	for active_effect in active_status_effects:
		if active_effect.effect.has_slow():
			speed_multiplier *= (1.0 - active_effect.effect.slow_amount)

		if active_effect.effect.has_fear():
			feared = true

	var target_speed: float = speed * speed_multiplier

	if feared:
		target_speed *= -active_status_effects.reduce(
			func(multiplier: float, active_effect: ActiveStatusEffect) -> float:
				if active_effect.effect.has_fear():
					return multiplier * active_effect.effect.scare_speed
				return multiplier,
		1.0
	)

	if target_speed < 0.0:
		current_speed = target_speed
	elif current_speed < 0.0:
		current_speed = move_toward(
		current_speed,
		target_speed,
		speed * 20.0 * delta
	)
	else:
		current_speed = move_toward(
		current_speed,
		target_speed,
		speed * 20.0 * delta
	)

#enemies dying adds gold
func die(source: Node = null) -> void:
	if removed_from_wave:
		return

	removed_from_wave = true

	if is_instance_valid(source) and source.has_method("on_enemy_killed"):
		source.on_enemy_killed(self)

	reward_gold()

	var spawner := get_tree().get_first_node_in_group(
		"wave_spawner"
	) as WaveSpawner

	if spawner:
		spawner.remove_enemy(self)

	path_follow.queue_free()


func reach_end() -> void:
	if removed_from_wave:
		return

	removed_from_wave = true

	var spawner := get_tree().get_first_node_in_group(
		"wave_spawner"
	) as WaveSpawner

	if is_instance_valid(spawner):
		spawner.register_enemy_escape()
		spawner.remove_enemy(self)
	
	#moved gold penalty after a validity check
	if gold_penalty > 0:
		GoldManager.remove_gold(gold_penalty)

	if is_instance_valid(path_follow):
		path_follow.queue_free()

func reward_gold() -> void:
	GoldManager.add_gold(gold_reward)
