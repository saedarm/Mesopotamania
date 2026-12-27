extends Mini
## Carry a tray through a crowded hotel. Move the mouse to the side that is dropping.

const LENGTH := 15.0
const NEEDED := 3

var time := 0.0
var tilt := 0.0
var turning := 0.0
var steer := 0.0
var glasses := 5
var spill := 0.0
var falling: Array[Dictionary] = []


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		steer = clampf((event.position.x - 400) / 260, -1, 1)


func _process(delta: float) -> void:
	for g in falling:
		g.speed += 1100 * delta
		g.at += Vector2(g.side * 90, g.speed) * delta
	queue_redraw()
	if done:
		return
	time += delta
	var shove := sin(time * 1.3) * 0.9 + sin(time * 2.9 + 1) * 0.7
	if fmod(time, 3.0) < 0.18 and time > 2:
		shove += 5.0 * (1 if int(time / 3) % 2 else -1)   # someone bumps you
	turning += (tilt * 2.4 + shove - steer * 4.6) * delta
	turning *= pow(0.25, delta)
	tilt = clampf(tilt + turning * delta, -0.7, 0.7)
	spill = spill + delta if absf(tilt) > 0.36 else 0.0
	if spill > 0.35 and glasses > 0:
		spill = 0
		glasses -= 1
		falling.append({"at": Vector2(400 + signf(tilt) * 120, 170), "speed": 0.0, "side": signf(tilt)})
		Game.play("hit")
		if glasses < NEEDED:
			end(false)
	if time >= LENGTH:
		end(true)


func _draw() -> void:
	block(0, 0, 800, 400, Color("a8685c"), 2)
	for i in 9:     # the crowd goes past
		var x := fposmod(i * 130.0 - time * 150, 1170) - 180
		block(x, 210 + (i * 37) % 50, 70, 220, [Color("6f7a55"), Color("4f6a86"), Color("8c4f4a")][i % 3], 12)
		block(x + 14, 160 + (i * 37) % 50, 42, 46, [Color("dca77c"), Color("99663f"), Color("f0c8a4")][i % 3], 10)
	draw_line(Vector2(400, 400), Vector2(400, 196), Game.INK, 30)
	draw_line(Vector2(400, 400), Vector2(400, 196), Color("f7f3ea"), 23)
	draw_set_transform(Vector2(400, 190), tilt)
	block(-170, -8, 340, 16, Color("c9c4b4"), 6)
	for i in glasses:
		block(-130 + i * 58 + tilt * 40, -64, 28, 56, [Color("d98a3a"), Color("8fb0b5"), Color("b23a2a")][i % 3], 4)
	draw_set_transform(Vector2.ZERO)
	for g in falling:
		block(g.at.x, g.at.y, 28, 50, Color("8fb0b5"), 4)
	draw_rect(Rect2(20, 20, 760 * time / LENGTH, 12), Game.PAPER)
	words(24, 62, "Glasses: %d. Keep at least %d." % [glasses, NEEDED], 22, Game.PAPER)
