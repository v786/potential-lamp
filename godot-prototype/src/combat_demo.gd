## Combat Demo UI Controller
extends Control

@onready var combat_manager = $CombatManager
@onready var player_hp_bar = $PlayerContainer/PlayerHPBar
@onready var player_hp_label = $PlayerContainer/PlayerHP
@onready var player_name_label = $PlayerContainer/PlayerName
@onready var enemy_hp_bar = $EnemyContainer/EnemyHPBar
@onready var enemy_hp_label = $EnemyContainer/EnemyHP
@onready var enemy_name_label = $EnemyContainer/EnemyName
@onready var battle_log = $BattleLog
@onready var ability_btn_1 = $ActionContainer/AbilityButton1
@onready var ability_btn_2 = $ActionContainer/AbilityButton2

var player_monster: Monster
var enemy_monster: Monster
var defeated_monster_id: String = ""
var defeated_monster_position: Vector2 = Vector2.ZERO

func _get_root_meta(key: String, default_value = null):
	var root = get_tree().root
	if root.has_meta(key):
		return root.get_meta(key)
	return default_value

func _ready():
	# Try to load from global meta (from exploration scene)
	if get_tree().root.has_meta("player_monster"):
		player_monster = _get_root_meta("player_monster")
		enemy_monster = _get_root_meta("enemy_monster")
		defeated_monster_id = _get_root_meta("defeated_monster_id", "")
		defeated_monster_position = _get_root_meta("defeated_monster_position", Vector2.ZERO)
	else:
		# Create test monsters for demo
		player_monster = Monster.new("m001", "Bramblepup", 40, 12, 10, 8)
		enemy_monster = Monster.new("m002", "Cinderwisp", 30, 16, 8, 12)
	
	player_name_label.text = player_monster.name
	enemy_name_label.text = enemy_monster.name
	
	# Start combat
	combat_manager.start_combat(player_monster, enemy_monster)
	update_ui()

func _on_ability_button_1_pressed():
	if not combat_manager.is_combat_active:
		return
	
	ability_btn_1.disabled = true
	ability_btn_2.disabled = true
	
	var ability = Ability.new()
	ability.name = "Vine Slap"
	ability.power = 12
	ability.ability_type = "Physical"
	
	combat_manager.player_use_ability(ability)

func _on_ability_button_2_pressed():
	if not combat_manager.is_combat_active:
		return
	
	ability_btn_1.disabled = true
	ability_btn_2.disabled = true
	
	var ability = Ability.new()
	ability.name = "Basic Attack"
	ability.power = 8
	ability.ability_type = "Physical"
	
	combat_manager.player_use_ability(ability)

func _on_reset_button_pressed():
	player_monster.reset()
	enemy_monster.reset()
	battle_log.clear()
	battle_log.text = "Battle started!\nChoose an ability to attack.\n"
	combat_manager.start_combat(player_monster, enemy_monster)
	update_ui()

func _on_turn_ended(message: String):
	battle_log.text += message + "\n"
	update_ui()
	
	# Re-enable buttons after enemy turn completes
	await get_tree().create_timer(1.5).timeout
	if combat_manager.is_combat_active:
		ability_btn_1.disabled = false
		ability_btn_2.disabled = false

func _on_combat_ended(winner: String):
	battle_log.text += "\n=== %s WINS! ===" % winner + "\n"
	ability_btn_1.disabled = true
	ability_btn_2.disabled = true

	if winner == "Player":
		var encounter_position = get_tree().root.get_meta("encounter_monster_position")
		get_tree().root.set_meta("defeated_monster_id", enemy_monster.id)
		get_tree().root.set_meta("defeated_monster_position", encounter_position)
	else:
		get_tree().root.set_meta("defeated_monster_id", null)
		get_tree().root.set_meta("defeated_monster_position", null)

	get_tree().root.set_meta("encounter_monster_id", null)
	get_tree().root.set_meta("encounter_monster_position", null)

	# Return to the dungeon and reload saved exploration state
	get_tree().root.set_meta("resume_save", true)
	await get_tree().create_timer(2.0).timeout
	get_tree().change_scene_to_file("res://scenes/dungeon_exploration.tscn")

func _on_hp_updated():
	update_ui()

func update_ui():
	# Update player monster HP
	player_hp_bar.max_value = player_monster.max_hp
	player_hp_bar.value = player_monster.current_hp
	player_hp_label.text = "HP: %d/%d" % [player_monster.current_hp, player_monster.max_hp]
	
	# Update enemy monster HP
	enemy_hp_bar.max_value = enemy_monster.max_hp
	enemy_hp_bar.value = enemy_monster.current_hp
	enemy_hp_label.text = "HP: %d/%d" % [enemy_monster.current_hp, enemy_monster.max_hp]
	
	# Disable buttons if combat is over
	if not combat_manager.is_combat_active:
		ability_btn_1.disabled = true
		ability_btn_2.disabled = true
