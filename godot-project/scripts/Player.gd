extends CharacterBody2D
class_name Player

@export var max_health: int = 150
@export var speed: float = 200.0
@export var jump_velocity: float = -400.0
@export var attack_damage: int = 25
@export var special_ability_damage: int = 50

var current_health: int
var experience: int = 0
var level: int = 1
var faction_reputation: Dictionary = {}
var abilities_unlocked: Array[String] = []
var equipment: Dictionary = {}

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var health_bar: ProgressBar = $UI/HealthBar
@onready var level_label: Label = $UI/LevelLabel
@onready var animation_player: AnimationPlayer = $AnimationPlayer

signal health_changed(new_health: int)
signal level_up(new_level: int)
signal ability_unlocked(ability_name: String)

func _ready():
	current_health = max_health
	update_health_display()
	update_level_display()

func _physics_process(delta):
	# Handle gravity
	if not is_on_floor():
		velocity.y += get_gravity().y * delta

	# Handle jump
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity
		animation_player.play("jump")

	# Handle movement
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * speed
		if direction > 0:
			sprite.flip_h = false
		else:
			sprite.flip_h = true
		if is_on_floor():
			animation_player.play("run")
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		if is_on_floor():
			animation_player.play("idle")

	# Handle combat
	if Input.is_action_just_pressed("attack"):
		perform_basic_attack()
	elif Input.is_action_just_pressed("special_ability"):
		perform_special_ability()

	move_and_slide()

func perform_basic_attack():
	animation_player.play("attack")
	var overlapping_bodies = $AttackArea.get_overlapping_bodies()
	for body in overlapping_bodies:
		if body.has_method("take_damage"):
			body.take_damage(attack_damage)
			gain_experience(10)

func perform_special_ability():
	if "ember_strike" in abilities_unlocked:
		animation_player.play("ember_strike")
		var overlapping_bodies = $SpecialArea.get_overlapping_bodies()
		for body in overlapping_bodies:
			if body.has_method("take_damage"):
				body.take_damage(special_ability_damage)
				gain_experience(25)

func take_damage(damage: int):
	current_health -= damage
	health_changed.emit(current_health)
	update_health_display()
	
	if current_health <= 0:
		die()

func heal(amount: int):
	current_health = min(current_health + amount, max_health)
	health_changed.emit(current_health)
	update_health_display()

func gain_experience(amount: int):
	experience += amount
	var exp_needed = level * 100
	if experience >= exp_needed:
		level_up()

func level_up():
	level += 1
	experience = 0
	max_health += 20
	current_health = max_health
	attack_damage += 5
	level_up.emit(level)
	update_level_display()
	
	# Unlock abilities at certain levels
	if level == 3 and "ember_strike" not in abilities_unlocked:
		abilities_unlocked.append("ember_strike")
		ability_unlocked.emit("ember_strike")

func die():
	# Handle player death
	get_tree().change_scene_to_file("res://scenes/DefeatScreen.tscn")

func update_health_display():
	if health_bar:
		health_bar.value = float(current_health) / float(max_health) * 100

func update_level_display():
	if level_label:
		level_label.text = "Lv. " + str(level)

func add_faction_reputation(faction: String, amount: int):
	if faction in faction_reputation:
		faction_reputation[faction] += amount
	else:
		faction_reputation[faction] = amount