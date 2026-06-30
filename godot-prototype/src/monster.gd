## Monster Class — stores stats and handles state
class_name Monster
extends Resource

@export var id: String = "m001"
@export var name: String = "Monster"
@export var max_hp: int = 40
@export var attack: int = 12
@export var defense: int = 10
@export var speed: int = 8
@export var abilities: Array[String] = ["a_vine_slap"]

var current_hp: int
var is_player_monster: bool = false

func _init(p_id: String = "", p_name: String = "", p_max_hp: int = 40, p_attack: int = 12, p_defense: int = 10, p_speed: int = 8):
	id = p_id
	name = p_name
	max_hp = p_max_hp
	current_hp = p_max_hp
	attack = p_attack
	defense = p_defense
	speed = p_speed

func take_damage(damage: int) -> int:
	var actual_damage = max(1, damage - defense / 2)
	current_hp = max(0, current_hp - actual_damage)
	return actual_damage

func is_fainted() -> bool:
	return current_hp <= 0

func heal(amount: int):
	current_hp = min(max_hp, current_hp + amount)

func reset():
	current_hp = max_hp
