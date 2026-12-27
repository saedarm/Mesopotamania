extends Mini
## Drag the broken pieces of a clay tablet back into place.

const COLS := 4
const ROWS := 2
const HOME := Vector2(250, 60)
const CELL := Vector2(75, 140)

var pieces: Array[Dictionary] = []   # points (around the middle), home, at, placed, marks
var holding := {}
var grab := Vector2.ZERO


func _ready() -> void:
	var corners := []
	for r in ROWS + 1:
		for c in COLS + 1:
			var p := HOME + Vector2(c, r) * CELL
			if r > 0 and r < ROWS: p.y += [0, 24, -20, 18, -8][c]
			if c > 0 and c < COLS: p.x += randf_range(-20, 20)
			corners.append(p)
	for r in ROWS:
		for c in COLS:
			var i := r * (COLS + 1) + c
			var points := [corners[i], corners[i + 1], corners[i + COLS + 2], corners[i + COLS + 1]]
			var middle: Vector2 = (points[0] + points[1] + points[2] + points[3]) / 4
			var shape := PackedVector2Array()
			for p in points:
				shape.append(p - middle)
			var marks := []
			for k in 5:
				marks.append([Vector2(randf_range(-24, 24), randf_range(-48, 48)), k % 2 == 0])
			pieces.append({"shape": shape, "home": middle, "at": middle, "placed": false, "marks": marks})
	var spots := [Vector2(70, 90), Vector2(170, 90), Vector2(70, 290), Vector2(170, 290), Vector2(630, 90), Vector2(735, 90), Vector2(630, 290), Vector2(735, 290)]
	spots.shuffle()
	for i in pieces.size():
		pieces[i].at = spots[i]


func _gui_input(event: InputEvent) -> void:
	if done:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			for i in range(pieces.size() - 1, -1, -1):
				var p := pieces[i]
				if not p.placed and Geometry2D.is_point_in_polygon(event.position - p.at, p.shape):
					holding = p
					grab = p.at - event.position
					pieces.erase(p)
					pieces.append(p)
					break
		elif holding:
			if holding.at.distance_to(holding.home) < 34:
				holding.at = holding.home
				holding.placed = true
				pieces.erase(holding)
				pieces.push_front(holding)
				Game.play("stamp")
				if pieces.all(func(p): return p.placed):
					end(true)
			holding = {}
	elif event is InputEventMouseMotion and holding:
		holding.at = event.position + grab
	queue_redraw()


func _draw() -> void:
	block(0, 0, 800, 400, Color("7a5a40"), 2)
	block(HOME.x - 12, HOME.y - 12, CELL.x * COLS + 24, CELL.y * ROWS + 24, Color("5a4030"), 12)
	for p in pieces:
		var moved := PackedVector2Array()
		for v in p.shape:
			moved.append(v + p.at)
		draw_colored_polygon(moved, Color("d6b483") if p.placed else Color("c9a06c"))
		moved.append(moved[0])
		draw_polyline(moved, Game.INK, 3)
		for mark in p.marks:
			var m: Vector2 = p.at + mark[0]
			draw_colored_polygon(PackedVector2Array([m + Vector2(-5, -5), m + Vector2(5, -5), m + Vector2(0, 5)]), Color("7a5a40"))
			draw_line(m, m + (Vector2(0, 15) if mark[1] else Vector2(15, 0)), Color("7a5a40"), 3)
