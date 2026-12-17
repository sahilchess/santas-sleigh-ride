extends Node2D

const PIPE_SCENE = preload("res://scenes/pipe.tscn")

const PIPE_SPACING = 320.0
#horizontal distance between pipes. smaller = harder
#maybe ill add difficulty as an update

const FIRST_PIPE_DISTANCE = 500.0

const SPAWN_AHEAD = 900.0

const DESPAWN_BEHIND = 600.0

const GAP_CENTER_MIN = 200.0
const GAP_CENTER_MAX = 440.0
#the middle of each gap is picked randomly between these two y values (the screen is 640 tall)

const BG_PARALLAX = 0.5

@onready var player = $CharacterBody2D
@onready var bg: Sprite2D = $bg
@onready var score_label: Label = $Score

var score = 0
var next_pipe_x = 0.0
var can_restart = false


func _ready() -> void:
	randomize()
	player.died.connect(_on_player_died)

	# w claude for this canvas layer +canvas item part
	var hud := CanvasLayer.new()
	add_child(hud)
	score_label.reparent(hud)
	_update_score()

	bg.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	bg.region_enabled = true
	bg.region_rect = Rect2(0, 0, bg.texture.get_width() * 3, bg.texture.get_height())

	next_pipe_x = player.global_position.x + FIRST_PIPE_DISTANCE
	for p in get_tree().get_nodes_in_group("pipes"):
		next_pipe_x = maxf(next_pipe_x, p.global_position.x + PIPE_SPACING)


func _process(_delta: float) -> void:
	var px: float = player.global_position.x

	while next_pipe_x < px + SPAWN_AHEAD:
		_spawn_pipe(next_pipe_x)
		next_pipe_x += PIPE_SPACING

	for p in get_tree().get_nodes_in_group("pipes"):
		#santa got past this pipe = 1 point
		if player.alive and not p.scored and px > p.global_position.x:
			p.scored = true
			score += 1
			_update_score()
		if p.global_position.x < px - DESPAWN_BEHIND:
			p.queue_free()

	var tile_width := bg.texture.get_width() * bg.scale.x
	bg.position.x = px - 400.0 - fposmod(px * BG_PARALLAX, tile_width)


func _spawn_pipe(x: float) -> void:
	var p: Node2D = PIPE_SCENE.instantiate()
	p.position = Vector2(x, randf_range(GAP_CENTER_MIN, GAP_CENTER_MAX))
	add_child(p)
	move_child(p, player.get_index())


func _update_score() -> void:
	score_label.text = "Score: %d" % score


func _on_player_died() -> void:
	score_label.text = "Score: %d\nGame over!" % score
	await get_tree().create_timer(0.6).timeout
	can_restart = true


func _unhandled_input(event: InputEvent) -> void:
	if can_restart and event.is_action_pressed("jump"):
		get_tree().reload_current_scene()
