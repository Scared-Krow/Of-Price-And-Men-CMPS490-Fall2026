class_name EnemySpawnInfo
extends Resource

@export var enemy_scenes: Array[PackedScene] = []
@export var enemy_amounts: Array[int] = []

@export var initial_spawn_delay: float = 0.0
@export var spawn_interval: float = 0.5
@export var spawn_simultaneously: bool = false
