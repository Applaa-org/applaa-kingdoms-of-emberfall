extends Area2D
class_name EnemyProjectile

var direction: Vector2
var speed: float = 300.0
var damage: int = 10
var lifetime: float = 3.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready():
	body_entered.connect(_on_body_entered)
	
	# Auto-destroy after lifetime
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func setup(dir: Vector2, dmg: int):
	direction = dir.normalized()
	damage = dmg
	
	# Rotate sprite to face direction
	sprite.rotation = direction.angle()

func _physics_process(delta):
	position += direction * speed * delta

func _on_body_entered(body):
	if body is Player:
		body.take_damage(damage)
		queue_free()
	elif body.is_in_group("platform"):
		queue_free()