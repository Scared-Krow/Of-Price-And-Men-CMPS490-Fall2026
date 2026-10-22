extends Node

var run_seed: int

var level_rng: RandomNumberGenerator
var shop_rng: RandomNumberGenerator
var enemy_rng: RandomNumberGenerator
var loot_rng: RandomNumberGenerator
var event_rng: RandomNumberGenerator

var inventory: TowerInventory
var item_inventory: ItemInventory

func _ready():
	start_new_run()
	inventory = TowerInventory.new()
	item_inventory = ItemInventory.new()

func start_new_run(new_seed: int = -1):
	
	if new_seed == -1:
		run_seed = randi()
	else:
		run_seed = new_seed

	level_rng = RandomNumberGenerator.new()
	shop_rng = RandomNumberGenerator.new()
	enemy_rng = RandomNumberGenerator.new()
	loot_rng = RandomNumberGenerator.new()
	event_rng = RandomNumberGenerator.new()

	level_rng.seed = run_seed + 1
	shop_rng.seed = run_seed + 2
	enemy_rng.seed = run_seed + 3
	loot_rng.seed = run_seed + 4
	event_rng.seed = run_seed + 5

	print("RUN SEED: ", run_seed)
