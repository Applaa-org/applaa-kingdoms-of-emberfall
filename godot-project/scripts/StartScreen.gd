extends Control

@onready var start_button: Button = $VBoxContainer/StartButton
@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var instructions_label: Label = $VBoxContainer/InstructionsLabel
@onready var cinematic_player: VideoPlayer = $CinematicPlayer

func _ready():
	# Setup button connections
	start_button.pressed.connect(_on_start_pressed)
	
	# Animate title
	var tween = create_tween()
	tween.tween_property(title_label, "modulate:a", 1.0, 2.0)
	tween.from(0.0)

func _on_start_pressed():
	# Transition to main game
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _input(event):
	if event.is_action_pressed("ui_accept"):
		_on_start_pressed()