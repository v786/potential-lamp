extends Control

@onready var save_manager = load("res://src/save_manager.gd").new()
@onready var start_button = $VBoxContainer/StartButton
@onready var resume_button = $VBoxContainer/ResumeButton
@onready var quit_button = $VBoxContainer/QuitButton

func _ready():
	resume_button.disabled = not save_manager.has_save()
	var start_callable = Callable(self, "_on_StartButton_pressed")
	var resume_callable = Callable(self, "_on_ResumeButton_pressed")
	var quit_callable = Callable(self, "_on_QuitButton_pressed")

	if not start_button.is_connected("pressed", start_callable):
		start_button.connect("pressed", start_callable)
	if not resume_button.is_connected("pressed", resume_callable):
		resume_button.connect("pressed", resume_callable)
	if not quit_button.is_connected("pressed", quit_callable):
		quit_button.connect("pressed", quit_callable)

func _on_StartButton_pressed():
	print("New Game button pressed")
	save_manager.clear_save()
	get_tree().root.set_meta("resume_save", false)
	var err = get_tree().change_scene_to_file("res://scenes/dungeon_exploration.tscn")
	print("Change scene result:", err)

func _on_ResumeButton_pressed():
	print("Resume Game button pressed")
	if save_manager.has_save():
		get_tree().root.set_meta("resume_save", true)
		var err = get_tree().change_scene_to_file("res://scenes/dungeon_exploration.tscn")
		print("Change scene result:", err)

func _on_QuitButton_pressed():
	get_tree().quit()
