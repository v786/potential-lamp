## Ability Class — represents a single ability
class_name Ability
extends Resource

@export var id: String = "a_vine_slap"
@export var name: String = "Vine Slap"
@export var power: int = 12
@export var cost: int = 5
@export var ability_type: String = "Physical"

func execute(attacker: Monster, defender: Monster) -> Dictionary:
	"""Execute ability and return result dict with damage dealt."""
	var damage = attacker.attack + power - (defender.defense / 2)
	damage = max(1, damage)
	var actual_damage = defender.take_damage(damage)
	
	return {
		"ability_name": name,
		"damage": actual_damage,
		"defender_hp": defender.current_hp
	}
