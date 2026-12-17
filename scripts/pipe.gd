extends Area2D

var scored = false
#set by main.gd once santa passes, so each pipe scores once


func _ready() -> void:
	add_to_group("pipes")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()
