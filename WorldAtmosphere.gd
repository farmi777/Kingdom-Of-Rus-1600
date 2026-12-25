gdscript
extends Node2D

func _ready() -> void:
	var buildings := [
		Rect2(55, 460, 145, 180),
		Rect2(240, 500, 180, 140),
		Rect2(520, 410, 130, 230),
		Rect2(760, 480, 190, 160),
		Rect2(1060, 440, 160, 200)
	]
	for b in buildings:
		var wall := ColorRect.new()
		wall.position = b.position
		wall.size = b.size
		wall.color = Color(0.08, 0.1, 0.14, 1)
		add_child(wall)
		move_child(wall, 2)

		var snow_roof := ColorRect.new()
		snow_roof.position = Vector2(b.position.x - 10, b.position.y - 12)
		snow_roof.size = Vector2(b.size.x + 20, 14)
		snow_roof.color = Color(0.5, 0.6, 0.7, 0.55)
		add_child(snow_roof)
		move_child(snow_roof, 3)

	# Купол храма на фоне
	var dome := ColorRect.new()
	dome.position = Vector2(555, 355)
	dome.size = Vector2(60, 55)
	dome.color = Color(0.11, 0.14, 0.19, 1)
	add_child(dome)
	move_child(dome, 2)
