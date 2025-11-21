extends CharacterBody2D
class_name Enemy

@export var max_health: int = 60
@export var speed: float = 100.0
@export var damage: int = 15
@export var behavior_type: String = "patrol"  # patrol, chase, shoot
@export var patrol_distance: float = 100.0
@export var detection_range: float = 200.0

var current_health: int
var patrol_start_position: Vector2
var patrol_direction: int = 1
var target_player: Node2D
var state: String = "patrol"
var can_attack: bool = true
var attack_cooldown: float = 1.5

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var health_bar: ProgressBar = $UI/HealthBar
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var detection_area: Area2D = $DetectionArea

signal enemy_died(enemy: Enemy)
signal damaged_player(damage: int)

func _ready():
	current_health = max_health
	patrol_start_position = global_position
	update_health_display()
	
	# Connect detection area
	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)

func _physics_process(delta):
	match state:
		"patrol":
			patrol_behavior(delta)
		"chase":
			chase_behavior(delta)
		"attack":
			attack_behavior(delta)
		"shoot":
			shoot_behavior(delta)

func patrol_behavior(delta):
	var patrol_end = patrol_start_position + Vector2(patrol_distance * patrol_direction, 0)
	
	# Move in patrol direction
	velocity.x = speed * patrol_direction
	
	# Check if reached patrol end
	if abs(global_position.x - patrol_end.x) < 5:
		patrol_direction *= -1
		if patrol_direction > 0:
			sprite.flip_h = false
		else:
			sprite.flip_h = true
	
	move_and_slide()

func chase_behavior(delta):
	if target_player:
		var direction = (target_player.global_position - global_position).normalized()
		velocity = direction * speed
		
		# Flip sprite based on direction
		if direction.x > 0:
			sprite.flip_h = false
		else:
			sprite.flip_h = true
		
		# Check if close enough to attack
		if global_position.distance_to(target_player.global_position) < 50:
			state = "attack"
	else:
		state = "patrol"
	
	move_and_slide()

func attack_behavior(delta):
	if can_attack and target_player:
		perform_attack()
		can_attack = false
		await get_tree().create_timer(attack_cooldown).timeout
		can_attack = true
		state = "chase"

func shoot_behavior(delta):
	if target_player and global_position.distance_to(target_player.global_position) < detection_range:
		# Face the player
		var direction = (target_player.global_position - global_position).normalized()
		if direction.x > 0:
			sprite.flip_h = false
		else:
			sprite.flip_h = true
		
		# Shoot projectile
		if can_attack:
			shoot_projectile()
			can_attack = false
			await get_tree().create_timer(2.0).timeout
			can_attack = true
	else:
		state = "patrol"

func perform_attack():
	animation_player.play("attack")
	if target_player and target_player.has_method("take_damage"):
		target_player.take_damage(damage)
		damaged_player.emit(damage)

func shoot_projectile():
	var projectile = preload("res://scenes/EnemyProjectile.tscn").instantiate()
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = global_position
	
	var direction = (target_player.global_position - global_position).normalized()
	projectile.setup(direction, damage)

func take_damage(damage: int):
	current_health -= damage
	update_health_display()
	
	if current_health <= 0:
		die()

func die():
	enemy_died.emit(self)
	queue_free()

func update_health_display():
	if health_bar:
		health_bar.value = float(current_health) / float(max_health) * 100

func _on_body_entered(body):
	if body is Player:
		target_player = body
		if behavior_type == "chase":
			state = "chase"
		elif behavior_type == "shoot":
			state = "shoot"

func _on_body_exited(body):
	if body == target_player:
		target_player = null
		state = "patrol"