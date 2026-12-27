class_name Critter
extends Node2D
## A pigeon or a cat. They only exist to make the street feel alive.

var kind := "pigeon"
var player: Node2D
var home := Vector2.ZERO
var _speed := Vector2.ZERO
var _time := randf() * 5
var _away := 0.0


func _ready() -> void:
	home = position


func _process(delta: float) -> void:
	_time += delta
	if kind == "pigeon":
		if _away > 0:
			_away -= delta
			position += _speed * delta
			if _away <= 0:
				position = home
		elif player and player.position.distance_to(position) < 120:
			_away = 9.0
			_speed = Vector2(signf(position.x - player.position.x) * randf_range(160, 300), randf_range(-330, -220))
			Game.play("flap")
	else:
		var going := sin(_time * 0.35)
		_speed.x = signf(going) * 55 if absf(going) > 0.4 else 0.0
		position.x = clampf(position.x + _speed.x * delta, home.x - 150, home.x + 150)
	queue_redraw()


func _draw() -> void:
	var f := -1.0 if _speed.x < 0 else 1.0
	draw_set_transform(Vector2.ZERO, 0, Vector2(f, 1))
	var ink := Game.INK
	if kind == "pigeon":
		var peck := 5.0 if _away <= 0 and fmod(_time, 2.0) < 0.35 else 0.0
		draw_circle(Vector2(0, -10), 9, ink)
		draw_circle(Vector2(0, -10), 7, Color("8f97a5"))
		draw_circle(Vector2(8, -19 + peck), 6, ink)
		draw_circle(Vector2(8, -19 + peck), 4, Color("5f7a7a"))
		if _away > 0:
			var wing := sin(_time * 30) * 14
			draw_line(Vector2(-2, -12), Vector2(-10, -14 - wing), ink, 6)
		else:
			draw_line(Vector2(0, -3), Vector2(0, 0), Color("b3602a"), 2)
	else:
		var step := sin(_time * 14) * 4 if _speed.x != 0 else 0.0
		for x in [-14, -6, 8, 15]:
			draw_line(Vector2(x, -14), Vector2(x + step * (1 if x in [-14, 8] else -1), 0), ink, 5)
		draw_line(Vector2(-18, -22), Vector2(-30, -38 + sin(_time * 3) * 5), ink, 6)
		draw_style_box(Game.box(Color("c98a4a"), 9, 2), Rect2(-20, -28, 40, 17))
		draw_style_box(Game.box(Color("c98a4a"), 8, 2), Rect2(12, -42, 23, 20))
		draw_colored_polygon(PackedVector2Array([Vector2(14, -39), Vector2(17, -49), Vector2(22, -40)]), ink)
		draw_colored_polygon(PackedVector2Array([Vector2(25, -40), Vector2(31, -49), Vector2(33, -39)]), ink)
		draw_circle(Vector2(22, -32), 2, ink)
		draw_circle(Vector2(30, -32), 2, ink)
