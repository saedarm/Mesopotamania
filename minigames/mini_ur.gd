extends Mini
## The Royal Game of Ur, a board game from about 2600 BC. Three pieces each, to keep it short.
## A piece starts at 0 (off the board), walks squares 1 to 14, and is home at 15.
## Squares 5 to 12 are shared. Rosettes (4, 8, 14) give another turn. Square 8 is safe.

const SIZE := 78.0
const CORNER := Vector2(88, 84)
const ROSETTES := [4, 8, 14]

var mine := [0, 0, 0]
var theirs := [0, 0, 0]
var my_turn := true
var roll := -1                 # -1 means not rolled yet
var note := "Your turn. Roll the dice."
var rival := "Sami"
var dice := Button.new()
var _clock := 0.0


func _ready() -> void:
	dice = Game.button("Roll", _roll_mine, 130)
	dice.position = Vector2(88, 324)
	add_child(dice)


func _throw() -> int:
	Game.play("click")
	return randi() % 2 + randi() % 2 + randi() % 2 + randi() % 2


func _roll_mine() -> void:
	if done or not my_turn or roll >= 0:
		return
	roll = _throw()
	if _moves(mine, theirs).is_empty():
		note = "You rolled %d. No move." % roll
		_pass(1.1)
	else:
		note = "You rolled %d. Click a glowing piece." % roll
	queue_redraw()


## Which pieces can move the current roll.
func _moves(who: Array, other: Array) -> Array:
	var list := []
	if roll <= 0:
		return list
	for i in who.size():
		var to: int = who[i] + roll
		if to > 15 or who[i] == 15 or (to < 15 and to in who):
			continue
		if to == 8 and 8 in other:
			continue
		if i > 0 and who[i] == 0 and who.slice(0, i).has(0):
			continue   # pieces waiting to start are all the same
		list.append(i)
	return list


func _move(who: Array, other: Array, i: int) -> void:
	who[i] += roll
	var at: int = who[i]
	Game.play("stamp" if at < 15 else "pickup")
	note = ""
	if at >= 5 and at <= 12 and at in other:
		other[other.find(at)] = 0
		note = "Sent back to the start! "
		Game.play("hit")
	if who.all(func(p): return p == 15):
		note = "You win!" if my_turn else "%s wins." % rival
		roll = -1
		end(my_turn)
	elif at in ROSETTES:
		roll = -1
		note += "A rosette. Roll again." if my_turn else "%s gets another turn." % rival
		_clock = 0.9
	else:
		_pass(0.7)
	queue_redraw()


func _pass(wait: float) -> void:
	roll = -2
	_clock = wait


func _process(delta: float) -> void:
	dice.disabled = not my_turn or roll != -1 or done
	if done:
		return
	_clock -= delta
	if _clock > 0:
		return
	if roll == -2:
		my_turn = not my_turn
		roll = -1
		_clock = 0.7
		note = "Your turn. Roll the dice." if my_turn else "%s is rolling." % rival
		queue_redraw()
	elif not my_turn and roll == -1:
		roll = _throw()
		note = "%s rolled %d." % [rival, roll]
		_clock = 0.9
		if _moves(theirs, mine).is_empty():
			_pass(1.0)
		queue_redraw()
	elif not my_turn:
		var best := -1
		var best_score := -1.0
		for i in _moves(theirs, mine):
			var to: int = theirs[i] + roll
			var score := to * 0.1 + randf() * 1.5
			if to >= 5 and to <= 12 and to in mine: score += 3
			if to in ROSETTES: score += 2
			if score > best_score:
				best_score = score
				best = i
		_move(theirs, mine, best)


func _gui_input(event: InputEvent) -> void:
	if my_turn and roll > 0 and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for i in _moves(mine, theirs):
			if spot(mine[i], true, i).distance_to(event.position) < 36:
				_move(mine, theirs, i)
				return


## Where a square is on screen. Your row is at the bottom.
func spot(square: int, is_mine: bool, index := 0) -> Vector2:
	var row := 2 if is_mine else 0
	var column := 0
	if square == 0:
		return Vector2(CORNER.x + 4.0 * SIZE + 30 + index * 34, CORNER.y + (3.35 if is_mine else -0.42) * SIZE)
	if square == 15:
		return Vector2(CORNER.x + 7.0 * SIZE + index * 26, CORNER.y + (3.35 if is_mine else -0.42) * SIZE)
	if square <= 4: column = 4 - square
	elif square <= 12:
		column = square - 5
		row = 1
	else: column = 20 - square
	return CORNER + (Vector2(column, row) + Vector2(0.5, 0.5)) * SIZE


func _draw() -> void:
	block(0, 0, 800, 400, Color("a47c58"), 2)
	for who in [true, false]:
		for square in range(1, 15):
			if square >= 5 and square <= 12 and not who:
				continue
			var p := spot(square, who)
			block(p.x - 37, p.y - 37, 74, 74, Color("e9d7b4") if square % 2 else Color("cfe0dc"), 6)
			if square in ROSETTES:
				for k in 8:
					draw_circle(p + Vector2.from_angle(k * TAU / 8) * 18, 8, Color("b23a2a") if k % 2 else Color("3f688f"))
				draw_circle(p, 9, Game.PAPER)
			else:
				for k in 4:
					draw_circle(p + Vector2(-15 + 30 * (k % 2), -15 + 30 * (k / 2)), 4, Color("8a7a5e"))
	var open := _moves(mine, theirs) if my_turn else []
	for i in 3:
		_piece(spot(theirs[i], false, i), Color("3a3a40"))
	for i in 3:
		var p := spot(mine[i], true, i)
		if i in open:
			draw_circle(p, 29, Color("f7d774"))
		_piece(p, Color("fffdf8"))
	words(20, 32, note, 22, Game.PAPER)
	words(232, 390, "Get all three pieces around the board first.", 17, Game.PAPER)


func _piece(p: Vector2, color: Color) -> void:
	draw_circle(p, 21, Game.INK)
	draw_circle(p, 18, color)
	draw_circle(p, 6, Color("b23a2a"))
