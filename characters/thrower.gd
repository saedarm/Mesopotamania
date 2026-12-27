class_name Thrower
extends Boss
## Curtis from Dray Logistics, throwing office furniture out of upstairs windows.
## The shadow on the ground shows where each piece will land. Shoot him while he's leaning out.

var windows: Array = []                  # positions of the window sills
var out := false                         # leaning out, so he can be hit
var things: Array[Dictionary] = []       # furniture in the air
var ground := Scenery.GROUND
var _clock := 1.2
var _throws := 0


func _init() -> void:
	full = 18
	size = Vector2(60, 76)


func _ready() -> void:
	super()
	position = windows[1]


func act(delta: float) -> void:
	for t in things.duplicate():
		t.speed.y += 900 * delta
		t.at += t.speed * delta
		t.turn += delta * 5
		if t.at.y > ground - 20:
			things.erase(t)
			Game.play("crash")
	_clock -= delta
	if _clock > 0:
		return
	if not out:
		position = windows.pick_random()
		out = true
		_throws = 3 if angry() else 2
		_clock = 0.55
	elif _throws > 0:
		_throws -= 1
		_throw()
		_clock = 0.5
	else:
		out = false
		_clock = 0.6 if angry() else 0.9


func _throw() -> void:
	var from := position + Vector2(0, -50)
	var land := target.position.x + target.velocity.x * 0.35 + randf_range(-40, 40)
	var drop := ground - 20 - from.y
	var up := -260.0
	var time := (-up + sqrt(up * up + 2 * 900 * drop)) / 900
	things.append({"at": from, "speed": Vector2((land - from.x) / time, up), "land": land, "turn": 0.0, "kind": randi() % 3})
	Game.play("flap")


func blocked() -> bool:
	return not out


func take_hit() -> void:
	super()
	if stopped:
		things.clear()


func touches(player: Player) -> bool:
	for t in things:
		if t.at.distance_to(player.position + Vector2(0, -30 if player.crouched else -55)) < 42:
			things.erase(t)
			Game.play("crash")
			return true
	return false


func _draw() -> void:
	var ink := Game.INK
	if out or stopped:
		draw_style_box(Game.box(Color.WHITE if _flash > 0 else Color("2f5d73"), 8, 3), Rect2(-24, -42, 48, 42))
		draw_style_box(Game.box(Color("f0c8a4"), 9, 3), Rect2(-19, -80, 38, 40))
		draw_style_box(Game.box(Color("b23a2a"), 6, 3), Rect2(-22, -86, 44, 14))
		draw_circle(Vector2(-7, -60), 3, ink)
		draw_circle(Vector2(8, -60), 3, ink)
		for side in [-1, 1]:
			var hand := Vector2(side * 34, -96 if _throws > 0 and not stopped else -20)
			if stopped: hand = Vector2(side * 30, -104)
			draw_line(Vector2(side * 20, -34), hand, ink, 15)
			draw_line(Vector2(side * 20, -34), hand, Color("f0c8a4"), 10)
	else:
		draw_style_box(Game.box(Color("7a4b34"), 2, 3), Rect2(-36, -92, 35, 90))
		draw_style_box(Game.box(Color("7a4b34"), 2, 3), Rect2(1, -92, 35, 90))
	for t in things:
		var spot := Vector2(t.land, ground + 4) - position
		draw_set_transform(spot, 0, Vector2(1, 0.25))
		draw_circle(Vector2.ZERO, 40, Color(0.7, 0.15, 0.1, 0.45))
		draw_set_transform(t.at - position, t.turn)
		match t.kind:
			0:
				draw_style_box(Game.box(Color("8a6d4b"), 3, 3), Rect2(-20, -20, 40, 40))
			1:
				draw_style_box(Game.box(Color("3f4a5f"), 6, 3), Rect2(-18, -4, 36, 12))
				draw_style_box(Game.box(Color("3f4a5f"), 6, 3), Rect2(-18, -32, 10, 34))
				draw_line(Vector2(0, 8), Vector2(0, 24), ink, 5)
			2:
				draw_style_box(Game.box(Color("d9d3c0"), 3, 3), Rect2(-24, -16, 48, 32))
				draw_line(Vector2(-14, -4), Vector2(14, -4), ink, 3)
	draw_set_transform(Vector2.ZERO)
