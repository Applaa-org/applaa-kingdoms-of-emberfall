extends CanvasLayer

@onready var health_bar: ProgressBar = $GameUI/TopBar/HealthBar
@onready var mana_bar: ProgressBar = $GameUI/TopBar/ManaBar
@onready var experience_bar: ProgressBar = $GameUI/TopBar/ExperienceBar
@onready var level_label: Label = $GameUI/TopBar/LevelLabel
@onready var score_label: Label = $GameUI/TopBar/ScoreLabel
@onready var abilities_container: HBoxContainer = $GameUI/BottomBar/AbilitiesContainer
@onready var dialogue_box: Control = $DialogueBox
@onready var quest_log: Control = $QuestLog
@onready var inventory: Control = $Inventory

var player: Player
var game_manager: GameManager

func _ready():
	# Hide UI elements initially
	dialogue_box.visible = false
	quest_log.visible = false
	inventory.visible = false

func setup(player_ref: Player, game_manager_ref: GameManager):
	player = player_ref
	game_manager = game_manager_ref
	
	# Connect player signals
	if player:
		player.health_changed.connect(_on_health_changed)
		player.level_up.connect(_on_level_up)
		player.ability_unlocked.connect(_on_ability_unlocked)
	
	# Connect game manager signals
	if game_manager:
		game_manager.faction_reputation_changed.connect(_on_faction_reputation_changed)
		game_manager.story_progress_updated.connect(_on_story_progress_updated)

func _on_health_changed(new_health: int):
	if player and health_bar:
		var health_percent = float(new_health) / float(player.max_health) * 100
		health_bar.value = health_percent

func _on_level_up(new_level: int):
	if level_label:
		level_label.text = "Lv. " + str(new_level)
	
	# Show level up notification
	show_notification("Level Up! You are now level " + str(new_level))

func _on_ability_unlocked(ability_name: String):
	# Add ability button to UI
	var ability_button = Button.new()
	ability_button.text = ability_name.replace("_", " ").capitalize()
	ability_button.pressed.connect(_on_ability_pressed.bind(ability_name))
	abilities_container.add_child(ability_button)
	
	show_notification("New ability unlocked: " + ability_name.replace("_", " ").capitalize())

func _on_ability_pressed(ability_name: String):
	if player:
		match ability_name:
			"ember_strike":
				player.perform_special_ability()
			"shadow_dash":
				perform_shadow_dash()
			"ember_blessing":
				perform_ember_blessing()

func perform_shadow_dash():
	# Implement shadow dash ability
	if player:
		var dash_direction = Vector2.ZERO
		if Input.is_key_pressed(KEY_A):
			dash_direction.x = -1
		elif Input.is_key_pressed(KEY_D):
			dash_direction.x = 1
		
		if dash_direction != Vector2.ZERO:
			player.global_position += dash_direction * 200
			show_notification("Shadow Dash!")

func perform_ember_blessing():
	# Implement ember blessing ability
	if player:
		player.heal(30)
		show_notification("Ember Blessing! +30 HP")

func _on_faction_reputation_changed(faction: String, reputation: int):
	var reputation_text = faction.replace("_", " ") + ": " + str(reputation)
	show_notification(reputation_text)

func _on_story_progress_updated(chapter: int, scene: int):
	show_notification("Chapter " + str(chapter) + ", Scene " + str(scene))

func show_notification(text: String):
	var notification = Label.new()
	notification.text = text
	notification.position = Vector2(400, 100)
	notification.add_theme_font_size_override("font_size", 24)
	notification.add_theme_color_override("font_color", Color.WHITE)
	add_child(notification)
	
	# Animate and remove
	var tween = create_tween()
	tween.tween_property(notification, "position:y", 50, 1.0)
	tween.tween_callback(notification.queue_free)

func show_dialogue(speaker: String, text: String):
	dialogue_box.visible = true
	# Update dialogue box content
	pass

func hide_dialogue():
	dialogue_box.visible = false

func toggle_quest_log():
	quest_log.visible = not quest_log.visible

func toggle_inventory():
	inventory.visible = not inventory.visible

func update_score(new_score: int):
	if score_label:
		score_label.text = "Score: " + str(new_score)