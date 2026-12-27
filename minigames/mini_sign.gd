extends Mini
## Trace a signature with the mouse.

var target := PackedVector2Array()
var drawn: Array[PackedVector2Array] = []
var message := "Hold the mouse and trace the faint line."


func _ready() -> void:
	# A big V, a loop for the o, two s waves and a tail
	var guide := [Vector2(130, 120), Vector2(185, 290), Vector2(260, 95), Vector2(300, 230), Vector2(350, 285), Vector2(400, 235),
		Vector2(355, 195), Vector2(320, 245), Vector2(400, 260), Vector2(455, 190), Vector2(475, 280), Vector2(530, 195),
		Vector2(552, 280), Vector2(620, 240), Vector2(690, 150)]
	var curve := Curve2D.new()
	for i in guide.size():
		var before: Vector2 = guide[maxi(i - 1, 0)]
		var after: Vector2 = guide[mini(i + 1, guide.size() - 1)]
		curve.add_point(guide[i], (before - after) / 6, (after - before) / 6)
	target = curve.tessellate_even_length(5, 8)


func _gui_input(event: InputEvent) -> void:
	if done:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			drawn.append(PackedVector2Array([event.position]))
		elif drawn:
			_check()
	elif event is InputEventMouseMotion and event.button_mask & 1 and drawn:
		if drawn[-1][-1].distance_to(event.position) > 4:
			drawn[-1].append(event.position)
	queue_redraw()


func clear() -> void:
	drawn.clear()
	message = "Hold the mouse and trace the faint line."
	queue_redraw()


## How much of the line is covered, and how much of the ink is close to the line.
func _score() -> Vector2:
	var ink := PackedVector2Array()
	for line in drawn:
		for i in line.size():
			ink.append(line[i])
			if i > 0 and line[i].distance_to(line[i - 1]) > 12:
				for k in range(1, 6): ink.append(line[i - 1].lerp(line[i], k / 6.0))
	var covered := 0
	for t in target:
		for p in ink:
			if t.distance_to(p) < 17:
				covered += 1
				break
	var close := 0
	for p in ink:
		for t in target:
			if t.distance_to(p) < 21:
				close += 1
				break
	return Vector2(float(covered) / target.size(), float(close) / maxi(ink.size(), 1))


func _check() -> void:
	var s := _score()
	if s.y < 0.7:
		message = "Too messy. Even for him. Press Start over."
	elif s.x > 0.88:
		message = "That's a Voss."
		end(true)
	else:
		message = "%d%% there. Keep going." % (s.x * 100)


func _draw() -> void:
	block(0, 0, 800, 400, Color("fffdf8"), 2)
	draw_line(Vector2(90, 320), Vector2(710, 320), Game.INK, 2)
	words(90, 350, "W. Voss, Dray Logistics", 20, Color("8a8570"))
	draw_polyline(target, Color("c9d6e4"), 22)
	draw_circle(target[0], 13, Color("8fb0d0"))
	for line in drawn:
		if line.size() > 1:
			draw_polyline(line, Color("2f4d8f"), 6)
	words(24, 40, message, 22, Game.RED)
