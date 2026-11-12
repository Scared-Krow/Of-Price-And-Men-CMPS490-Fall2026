extends Node

var run_seed: int

var inventory: TowerInventory
var item_inventory: ItemInventory

var shop_rng_state: int
var enemy_rng_state: int
var loot_rng_state: int
var encounter_rng_state: int

const RNG_MODULUS: int = 2147483647

func _ready() -> void:
	inventory = TowerInventory.new()
	item_inventory = ItemInventory.new()


func start_new_run(new_seed: int = -1) -> void:
	if new_seed == -1:
		run_seed = randi()
	else:
		run_seed = new_seed

	shop_rng_state = _initialize_rng(run_seed, 1)
	enemy_rng_state = _initialize_rng(run_seed, 2)
	loot_rng_state = _initialize_rng(run_seed, 3)
	encounter_rng_state = _initialize_rng(run_seed, 4)

	print("RUN SEED: ", run_seed)

func set_seed(seed) -> void:
	run_seed = seed

# Initialize a stream using the run seed and a stream identifier
func _initialize_rng(seed_value: int, stream_id: int) -> int:
	var state: int = absi(seed_value % RNG_MODULUS)
	state = (state + stream_id * 104729) % RNG_MODULUS

	if state == 0:
		state = 1

	return state


# Advance an RNG stream using an LCG
func _next_random_int(state: int) -> int:
	return int((48271 * state) % RNG_MODULUS)


# Generate a float between 0.0 and 1.0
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

	return 0.0


# Generate an integer within an inclusive range
func _next_random_range(
	stream: String,
	min_value: int,
	max_value: int
) -> int:
	assert(min_value <= max_value)

	var value: float = _next_random_float(stream)
	var count: int = max_value - min_value + 1

	return min_value + int(value * count)


# Shop RNG functions
func shop_random_float() -> float:
	return _next_random_float("shop")


func shop_random_range(min_value: int, max_value: int) -> int:
	return _next_random_range("shop", min_value, max_value)


# Enemy RNG functions
func enemy_random_float() -> float:
	return _next_random_float("enemy")


func enemy_random_range(min_value: int, max_value: int) -> int:
	return _next_random_range("enemy", min_value, max_value)


# Loot RNG functions
func loot_random_float() -> float:
	return _next_random_float("loot")


func loot_random_range(min_value: int, max_value: int) -> int:
	return _next_random_range("loot", min_value, max_value)
	
	
func encounter_random_float() -> float:
	return _next_random_float("encounter")

func encounter_random_range(
	min_value: int,
	max_value: int
) -> int:
	return _next_random_range("encounter", min_value, max_value)
