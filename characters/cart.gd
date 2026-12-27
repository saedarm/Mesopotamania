class_name Cart
extends Boss
## Voss in a gold golf cart. He flashes the lights, then charges.
## Bullets bounce off while he is moving. Shoot when he stops.

var left := 0.0
var right := 0.0
var going := -1.0
var charging := false
var _wait := 1.8


func _init() -> void:
	full = 16
	size = Vector2(140, 100)


func act(delta: float) -> void:
	if charging:
		position.x += going * (700.0 if angry() else 560.0) * delta
		if (going < 0 and position.x <= left) or (going > 0 and position.x >= right):
			charging = false
			going = -going
			_wait = 1.1 if angry() else 1.5
	else:
		_wait -= delta
		if _wait <= 0:
			charging = true
			Game.play("cart")


func blocked() -> bool:
	return charging


func touches(player: Player) -> bool:
	return absf(player.position.x - position.x) < 78 and player.position.y > position.y - 74


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(going, 1))
	var ink := Color("2b2a22")
	var gold := Color.WHITE if _flash > 0 else Color("d9ae3f")
	draw_style_box(Game.box(Color("f3ead2"), 6, 3, ink), Rect2(-62, -124, 112, 14))
	draw_line(Vector2(-50, -112), Vector2(-50, -56), ink, 5)
	draw_line(Vector2(40, -112), Vector2(46, -56), ink, 5)
	if not stopped:
		draw_style_box(Game.box(Color("e9e2cf"), 5, 2, ink), Rect2(-24, -80, 34, 36))
		draw_style_box(Game.box(Color("e3b291"), 8, 2, ink), Rect2(-22, -110, 32, 32))
		draw_style_box(Game.box(Color("40352a"), 3, 1, ink), Rect2(-6, -100, 20, 9))
	draw_style_box(Game.box(gold, 10, 3, ink), Rect2(-72, -60, 144, 42))
	draw_style_box(Game.box(gold.darkened(0.2), 4, 2, ink), Rect2(-72, -34, 144, 12))
	for x in [-44, 44]:
		draw_circle(Vector2(x, -16), 17, ink)
		draw_circle(Vector2(x, -16), 7, gold)
	var lit := not charging and not stopped and _wait < 0.7 and fmod(_wait, 0.2) > 0.1
	draw_circle(Vector2(68, -46), 11 if lit or charging else 7, Color("fff6c2") if lit or charging else Color("a08a4a"))
	if stopped:
		for i in 3:
			draw_circle(Vector2(50 + i * 8, -72 - i * 20), 10 + i * 4, Color(0.3, 0.3, 0.3, 0.35))
