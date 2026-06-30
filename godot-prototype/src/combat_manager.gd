## Combat Manager — handles turn-based combat logic
class_name CombatManager
extends Node

var player_monster: Monster
var enemy_monster: Monster
var turn_count: int = 0
var is_combat_active: bool = false

signal turn_ended(message: String)
signal combat_ended(winner: String)
signal hp_updated

func _ready():
	pass

func start_combat(p_player: Monster, p_enemy: Monster):
	player_monster = p_player
	enemy_monster = p_enemy
	player_monster.is_player_monster = true
	turn_count = 0
	is_combat_active = true
	print("Combat started: %s vs %s" % [player_monster.name, enemy_monster.name])

func player_use_ability(ability: Ability):
	"""Player uses an ability."""
	if not is_combat_active:
		return
	
	# Player attacks
	var result = ability.execute(player_monster, enemy_monster)
	var message = "%s used %s! Dealt %d damage!" % [player_monster.name, ability.name, result["damage"]]
	print(message)
	turn_ended.emit(message)
	hp_updated.emit()
	
	if enemy_monster.is_fainted():
		end_combat("Player")
		return
	
	# Enemy turn (simple AI: use first ability)
	await get_tree().create_timer(1.0).timeout
	enemy_turn()

func enemy_turn():
	"""Enemy AI turn — use first ability."""
	if enemy_monster.abilities.is_empty():
		print("Enemy has no abilities!")
		return
	
	# Simplified: create a basic ability
	var enemy_ability = Ability.new()
	enemy_ability.name = "Attack"
	enemy_ability.power = 10
	
	var result = enemy_ability.execute(enemy_monster, player_monster)
	var message = "%s used %s! Dealt %d damage!" % [enemy_monster.name, enemy_ability.name, result["damage"]]
	print(message)
	turn_ended.emit(message)
	hp_updated.emit()
	
	if player_monster.is_fainted():
		end_combat("Enemy")
		return
	
	turn_count += 1

func end_combat(winner: String):
	is_combat_active = false
	var message = "%s wins the battle!" % winner
	print(message)
	combat_ended.emit(winner)
