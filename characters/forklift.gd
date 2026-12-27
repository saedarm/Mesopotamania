class_name Forklift
extends Boss
## Gus and his forklift. The crate on the front stops bullets, so get behind him.

var left := 0.0
var right := 0.0
var way := -1.0
var _turning := 0.0
var _ping := 0.0


func _init() -> void:
	full = 12
	size = Vector2(150, 111)


func act(delta: float) -> void:
	_ping -= delta
	if _turning > 0:
		_turning -= delta
		if _turning <= 0:
			way = -way
	elif (target.position.x - position.x) * way < -50 or (way < 0 and position.x <= left) or (way > 0 and position.x >= right):
		_turning = 0.95 if angry() else 1.25
		Game.play("cart")
	else:
		position.x = clampf(position.x + way * (250.0 if angry() else 190.0) * delta, left, right)


func blocked() -> bool:
	var in_front := (target.position.x - position.x) * way > 0
	if in_front:
		_ping = 0.12
	return in_front


func touches(player: Player) -> bool:
	return absf(player.position.x - position.x) < 80 and player.position.y > position.y - 70


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(way, 1))
	var ink := Game.INK
	var body := Color.WHITE if _flash > 0 else Color("d98a3a")
	draw_line(Vector2(-46, -140), Vector2(-46, -60), ink, 6)
	draw_line(Vector2(30, -140), Vector2(34, -60), ink, 6)
	draw_style_box(Game.box(Color("6a675c"), 4, 3), Rect2(-56, -148, 98, 12))
	draw_style_box(Game.box(Color("2f5d73"), 7, 3), Rect2(-26, -96, 36, 42))
	draw_style_box(Game.box(Color("c08a5e"), 9, 3), Rect2(-24, -130, 34, 36))
	draw_circle(Vector2(-2, -114), 2.6, ink)
	draw_circle(Vector2(6, -114), 2.6, ink)
	draw_style_box(Game.box(body, 10, 3), Rect2(-76, -66, 122, 48))
	for x in [-50, 24]:
		draw_circle(Vector2(x, -16), 18, ink)
		draw_circle(Vector2(x, -16), 8, Color("a9a490"))
	draw_line(Vector2(54, -150), Vector2(54, -10), ink, 9)
	draw_line(Vector2(54, -12), Vector2(112, -12), ink, 8)
	draw_style_box(Game.box(Color("fff3b0") if _ping > 0 else Color("a47c58"), 3, 3), Rect2(60, -108, 56, 94))
	draw_line(Vector2(64, -104), Vector2(112, -18), ink, 3)
	if _turning > 0:
		draw_circle(Vector2(-8, -160), 9, Color("f7a93b") if fmod(_turning, 0.24) > 0.12 else ink)
	if stopped:
		for i in 3:
			draw_circle(Vector2(-60 - i * 8, -76 - i * 22), 10 + i * 4, Color(0.3, 0.3, 0.3, 0.4))
