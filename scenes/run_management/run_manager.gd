extends Node

var run_seed: int

var inventory: TowerInventory
var item_inventory: ItemInventory

var active_expeditions: Array[ExpeditionTrip] = []
var seen_events: Array[EventData] = []

var shop_rng_state: int
var enemy_rng_state: int
var loot_rng_state: int
var encounter_rng_state: int
var event_rng_state: int
var result_rng_state: int

signal day_changed(new_amount: int)

var current_day: int
var total_days: int
var current_act: int

const RNG_MODULUS: int = 2147483647

func _ready() -> void:
	inventory = TowerInventory.new()
	item_inventory = ItemInventory.new()


func start_new_run(new_seed: int = -1) -> void:
	active_expeditions.clear()
	seen_events.clear()
	
	if new_seed == -1:
		run_seed = randi()
	else:
		run_seed = new_seed
		
	_reset_run_stats()
	_reset_inventories()
	_initialize_random_streams()

	print("RUN SEED: ", run_seed)

func set_seed(seed) -> void:
	run_seed = seed

func _reset_run_stats() -> void:
	current_day = 0
	total_days = 40
	current_act = 1
	
func _reset_inventories() -> void:
	inventory = TowerInventory.new()
	item_inventory = ItemInventory.new()

func _initialize_random_streams() -> void:
	shop_rng_state = _initialize_rng(run_seed, 1)
	enemy_rng_state = _initialize_rng(run_seed, 2)
	loot_rng_state = _initialize_rng(run_seed, 3)
	encounter_rng_state = _initialize_rng(run_seed, 4)
	event_rng_state = _initialize_rng(run_seed, 5)
	result_rng_state = _initialize_rng(run_seed, 6)

func _initialize_rng(seed_value: int, stream_id: int) -> int:
	var state: int = absi(seed_value % RNG_MODULUS)
	state = (state + stream_id * 104729) % RNG_MODULUS

	if state == 0:
		state = 1

	return state


func _next_random_int(state: int) -> int:
	return int((48271 * state) % RNG_MODULUS)


func _next_random_float(stream: String) -> float:
	match stream:
		"shop":
			shop_rng_state = _next_random_int(shop_rng_state)
			return float(shop_rng_state) / RNG_MODULUS

		"enemy":
			enemy_rng_state = _next_random_int(enemy_rng_state)
			return float(enemy_rng_state) / RNG_MODULUS

		"loot":
			loot_rng_state = _next_random_int(loot_rng_state)
			return float(loot_rng_state) / RNG_MODULUS

		"encounter":
			encounter_rng_state = _next_random_int(encounter_rng_state)
			return float(encounter_rng_state) / RNG_MODULUS
		
		"event":
			event_rng_state = _next_random_int(event_rng_state)
			return float(event_rng_state) / RNG_MODULUS
			
		"result":
			result_rng_state = _next_random_int(result_rng_state)
			return float(result_rng_state) / RNG_MODULUS

	return 0.0


func _next_random_range(
	stream: String,
	min_value: int,
	max_value: int
) -> int:
	assert(min_value <= max_value)

	var value: float = _next_random_float(stream)
	var count: int = max_value - min_value + 1

	return min_value + int(value * count)


func shop_random_float() -> float:
	return _next_random_float("shop")

func shop_random_range(min_value: int, max_value: int) -> int:
	return _next_random_range("shop", min_value, max_value)

func enemy_random_float() -> float:
	return _next_random_float("enemy")

func enemy_random_range(min_value: int, max_value: int) -> int:
	return _next_random_range("enemy", min_value, max_value)

func loot_random_float() -> float:
	return _next_random_float("loot")
	
func event_random_float() -> float:
	return _next_random_float("event")
	
func event_random_range(min_value: int, max_value: int) -> int:
	return _next_random_range("event", min_value, max_value)
	
func result_random_float() -> float:
	return _next_random_float("result")
	
func result_random_range(min_value: int, max_value: int) -> int:
	return _next_random_range("result", min_value, max_value)

func shop_price_multiplier() -> float:
	return 0.8 + shop_random_float() * 0.4

func loot_random_range(min_value: int, max_value: int) -> int:
	return _next_random_range("loot", min_value, max_value)
	
	
func encounter_random_float() -> float:
	return _next_random_float("encounter")

func encounter_random_range(
	min_value: int,
	max_value: int
) -> int:
	return _next_random_range("encounter", min_value, max_value)
	
func next_day() -> void:
	current_day += 1
	day_changed.emit(current_day)

func update_act() -> void:
	current_act = clampi(int((current_day - 1) / 10) + 1, 1, 4)
	
func win_run() -> void:
	get_tree().change_scene_to_file("res://UI/win_screen.tscn")
	
	
#-------------------------------------------------------
#EXPEDITION FUNCTION
#-------------------------------------------------------

func send_on_expedition(
	tower: TowerProgress,
	days: int,
	gold: int,
	exp: int = 0,
	upgrade: bool = false
) -> bool:

	if not inventory.has_tower(tower):
		return false

	inventory.remove_tower(tower)

	var expedition := ExpeditionTrip.new(
		tower,
		days,
		gold,
		exp,
		upgrade
	)

	active_expeditions.append(expedition)

	return true
	
func process_expeditions() -> void:
	for expedition in active_expeditions.duplicate():

		if current_day < expedition.return_day:
			continue

		var tower: TowerProgress = expedition.tower

		if not inventory.has_space():
			continue
		if not inventory.add_tower(tower):
			continue

		GoldManager.add_gold(expedition.gold_reward)

		if expedition.exp_reward > 0:
			tower.gain_exp(expedition.exp_reward)
		if expedition.grants_upgrade:
			grant_random_upgrade(tower)

		active_expeditions.erase(expedition)
		
func grant_random_upgrade(tower: TowerProgress) -> void:
	if tower.selected_upgrade != null:
		return

	var upgrades := tower.tower_data.upgrades

	if upgrades.is_empty():
		return

	var available_upgrades: Array[TowerUpgrade] = []

	for upgrade in upgrades:
		if upgrade != null:
			available_upgrades.append(upgrade)

	if available_upgrades.is_empty():
		return

	var index := randi_range(
		0,
		available_upgrades.size() - 1
	)

	tower.selected_upgrade = available_upgrades[index]
