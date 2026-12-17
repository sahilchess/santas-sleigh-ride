extends CharacterBody2D

signal died

const SPEED = 250.0

const GRAVITY = 1500.0

const FLAP_STRENGTH = -500.0

const DEATH_BUMP = -350.0

const FALL_OFF_Y = 900.0

var started = false

var alive = true

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	sprite.play("default")


func _physics_process(delta: float) -> void:
	if not alive:
		
		velocity.y += GRAVITY * delta
		position += velocity * delta
		if position.y > FALL_OFF_Y:
			set_physics_process(false)
		return

	if Input.is_action_just_pressed("jump"):
		velocity.y = FLAP_STRENGTH
		started = true

	if not started:
		return

	velocity.x = SPEED
	velocity.y += GRAVITY * delta
	move_and_slide()

	
	sprite.rotation = clampf(velocity.y / 1000.0, -0.5, 0.8)

	if get_slide_collision_count() > 0:
		die()
		

func die() -> void:
	if not alive:
		return

	alive = false
	velocity = Vector2(0, DEATH_BUMP)

	sprite.stop()
	
	
	#tweens are hella cool
	var tween := create_tween()
	tween.tween_property(sprite, "rotation", PI / 2.0, 0.5) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)

	died.emit()
