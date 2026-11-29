class_name TowerData
extends Resource


@export_group("Tower Basics")
@export var tower_name: String
@export var tower_scene: PackedScene
@export var projectile_scene: PackedScene
@export var icon: Texture2D
@export var full_detail: Texture2D
@export_multiline var description: String


@export_group("Tower's Price")
@export var cost: int
@export var shop_price: int


@export_group("Tower Stats")
@export var attack_range: float
@export var damage: float
@export var fire_rate: float


@export_group("Leveling")
@export var max_level: int = 4

@export var level_damage_increase: float = 1.0
@export var level_range_increase: float = 10.0
@export var level_fire_rate_decrease: float = 0.025


@export_group("Tower Upgrades")
@export var upgrades: Array[TowerUpgrade] = []
