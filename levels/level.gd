class_name Level
extends Scenery
## The rules every level shares: people, rooms, clicking, talking, the bag, sneaking and saving.
## Fights are in fights.gd, and everything on screen over the level is in hud.gd.
## A level fills in the functions in the first section. Story progress lives in "marks", so it saves itself.

var song := "street"


# --- Each level fills these in -------------------------------------------------

func _build() -> void: pass                       # place people, walls and items
func _paint_back(_c: Node2D) -> void: pass        # draw the scenery
func _apply() -> void: pass                       # make the world match the marks. Runs after every change
func goal() -> String: return ""                  # the line at the top left. Keep it vague
func hint() -> String: return ""                  # exactly what to do next, for the Hint button
func remember() -> void: pass                     # what later levels should know. Runs at the end
func give(_item: String, _who: Node2D) -> bool: return false   # true if they took it
func fight_won(_index: int) -> void: pass
func ending() -> String: return ""


# --- Shared state --------------------------------------------------------------

var marks := {}                          # story progress: "met_nell" -> true
var bag: Array = []                      # item names, see items.gd
var things: Array[Dictionary] = []       # people and objects you can click
var pickups: Array[Dictionary] = []      # picked up by touching them
var rooms: Array[Dictionary] = []        # left and right edges. Room 0 is outdoors
var ropes: Array[Dictionary] = []
var waters: Array[Rect2] = []
var bouncers: Array[Dictionary] = []     # mattresses
var guards: Array[Guard] = []            # people to sneak past
var hideouts: Array[Rect2] = []
var sneak_from := Vector2.ZERO           # where you go back to when caught
var noticed := 0.0
var talk_queue: Array = []
var talk_done := Callable()
var chat_act := Callable()               # reopens the current conversation
var chat_again := false
var greeted := []                        # people who have already waved
var asked := {}                          # questions already asked, shown fainter
var click_target := {}
var pointer_screen := Vector2(640, 360)
var sparks: Array[Dictionary] = []       # dust, hits and flashes
var flying := {}                         # an item on its way from one hand to another
var ended := false
var new_cards := 0

var player := Player.new()
var fights := Fights.new(self)
var hud := Hud.new(self)
var camera := Camera2D.new()
var back := Node2D.new()
var fx := Node2D.new()
var _speaker: Person
var _step := 0.0
var _mouse_down := -1.0                  # how long the button has been held, or -1


func _ready() -> void:
	far.draw.connect(_paint_far)
	add_child(far)
	back.draw.connect(_paint_back.bind(back))
	add_child(back)
	wall(-60)
	_solid(-400, GROUND, 14000, 400)
	rooms.append({"left": 0.0, "right": 0.0})
	add_child(hud)
	player.position = Vector2(220, GROUND)
	player.title = Game.look.name
	_build()
	rooms[0].right = width
	_make_sky()
	wall(width)
	add_child(player)
	player.landed.connect(func(): burst(player.position, Color("d9c8a0"), 6))
	_restore()
	camera.limit_bottom = 720
	camera.position = Vector2(0, -200)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6
	player.add_child(camera)
	add_child(fights)
	fx.z_index = 20
	fx.draw.connect(_draw_fx)
	add_child(fx)
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	_limit_camera()
	_apply()
	refresh()
	Game.music(song)


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# --- Story progress, the bag and saving ----------------------------------------

func has(what: String) -> bool:
	return marks.has(what)


func mark(what: String) -> void:
	marks[what] = true
	_apply()
	refresh()
	store()


## Someone wants something small. It shows in the bag until it's done.
func favor(key: String, what: String) -> void:
	if not has("favor_" + key) and not has("done_" + key):
		marks["favor_" + key] = what
		say("New favor, listed in your bag: " + what, 5)
		store()


func favor_done(key: String) -> void:
	marks.erase("favor_" + key)
	Game.story["favor_" + key] = true
	mark("done_" + key)
	Game.play("win")
	say("Favor done. People will remember that.", 4)


func dressed_as(title: String) -> bool:
	return player.wearing == title


func get_item(id: String) -> void:
	bag.append(id)
	Game.play("pickup")
	say("In your bag: " + Items.ALL[id][0] + ".", 4)
	refresh()
	store()


func lose_item(id: String) -> void:
	bag.erase(id)
	refresh()
	store()


func change_clothes(what: String) -> void:
	if talk_queue.is_empty() and not player.fighting and not ended:
		player.wear(what)
		Game.play("flap")
		refresh()
		store()


## Saves the half-finished level, so leaving is safe.
func store() -> void:
	if ended or player.fighting or not is_inside_tree():
		return
	Game.progress[str(Game.level)] = {"marks": marks, "bag": bag, "wardrobe": player.wardrobe,
		"wearing": player.wearing, "x": player.position.x, "y": player.position.y}
	Game.save()


func _restore() -> void:
	var saved = Game.progress.get(str(Game.level))
	if not saved is Dictionary:
		return
	marks = saved.marks
	bag = saved.bag
	player.wardrobe = saved.wardrobe
	player.wear(saved.wearing)
	player.position = Vector2(saved.x, saved.y - 2)
	talk_queue.clear()
	_show_line()
	fights.restore()
	for p in pickups.duplicate():
		if p.id and has("took_" + p.id):
			p.node.queue_free()
			pickups.erase(p)


func finish() -> void:
	ended = true
	Game.progress.erase(str(Game.level))
	Game.done[Game.level] = true
	remember()
	Game.save()
	Game.play("stamp")
	hud.show_ending(Game.unlocked_since(Game.cards.size() - new_cards))


# --- Building blocks for levels ------------------------------------------------

func _solid(x: float, top: float, w: float, h: float, one_way := false) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = Vector2(x, top)
	body.collision_layer = 2 if one_way else 1
	var collider := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(w, h)
	collider.shape = rect
	collider.position = Vector2(w, h) / 2
	collider.one_way_collision = one_way
	body.add_child(collider)
	add_child(body)
	return body


func _panel_node(x: float, y: float, w: float, h: float, color: Color, radius := 4) -> Panel:
	var p := Panel.new()
	p.position = Vector2(x, y)
	p.size = Vector2(w, h)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", Game.box(color, radius, 2))
	return p


## A ledge you can jump up through and drop down from.
func ledge(x: float, top: float, w: float, color := Color("8a6d4b")) -> void:
	_solid(x, top, w, 14, true).add_child(_panel_node(0, 0, w, 14, color, 3))


## Something solid to duck behind or hop over.
func cover(x: float, w := 58.0, h := 68.0, color := Color("a89a7c")) -> void:
	_solid(x, GROUND - h, w, h).add_child(_panel_node(0, 0, w, h, color))


## An invisible wall as tall as the level. Move it far away to open it.
func wall(x: float) -> StaticBody2D:
	return _solid(x, GROUND - 1400, 60 if x < 0 else 24, 1400)


func open_wall(body: StaticBody2D) -> void:
	body.position.y = -9000


func close_wall(body: StaticBody2D) -> void:
	body.position.y = GROUND - 1400


## A checkpoint barrier: a wall with a red arm drawn on it.
func barrier(x: float) -> StaticBody2D:
	var w := wall(x)
	w.add_child(_panel_node(-2, 1290, 24, 110, Color("6a675c")))
	w.add_child(_panel_node(-80, 1306, 170, 16, Game.RED))
	return w


## settings can hold any Person variable, such as shirt, hair, face or hat.
func person(title: String, x: float, y: float, settings := {}) -> Person:
	var p := Person.new()
	p.title = title
	p.position = Vector2(x, y)
	p.collision_layer = 0
	for key in settings:
		p.set(key, settings[key])
	add_child(p)
	return p


func clickable(who: Node2D, act: Callable, only_if := Callable(), size := Vector2(84, 140), label := "") -> void:
	things.append({"who": who, "act": act, "only_if": only_if, "size": size, "label": who.title if who is Person else label})


## Someone who is just there. topics is a list of [question, answers], see chat().
func extra(title: String, x: float, y: float, settings: Dictionary, hello: String, topics := []) -> Person:
	var p := person(title, x, y, settings)
	for topic in topics:
		for line in topic[1]:
			if line[0] is String: line[0] = p   # "" means this person is speaking
	clickable(p, func(): chat(p, hello, topics))
	return p


## Part of the scenery you can click. Each click gives the next remark.
func prop(label: String, x: float, y: float, w: float, h: float, remarks: Array) -> void:
	var node := Node2D.new()
	node.position = Vector2(x, y)
	add_child(node)
	clickable(node, func():
		talk([[player, remarks[0]]])
		remarks.append(remarks.pop_front()), Callable(), Vector2(w, h), label)


## An object with a picture you can click. Returns the node.
func object(label: String, x: float, y: float, w: float, h: float, color: Color, act: Callable, only_if := Callable()) -> Node2D:
	var node := Node2D.new()
	node.position = Vector2(x, y)
	node.add_child(_panel_node(-w / 2, -h, w, h, color))
	add_child(node)
	clickable(node, act, only_if, Vector2(w + 16, h + 16), label)
	return node


func animals(kind: String, x: float, y: float, count := 1) -> void:
	for i in count:
		var c := Critter.new()
		c.kind = kind
		c.player = player
		c.position = Vector2(x + i * 34, y)
		add_child(c)
		if kind == "cat":
			var pet := func():
				Game.play("meow")
				say("The cat is not on anybody's side.")
			clickable(c, pet, Callable(), Vector2(80, 60), "Cat")


## An item lying around. It goes in the bag when touched, and the player remarks on it.
func pickup(id: String, x: float, y: float, remark: String) -> void:
	var node := Node2D.new()
	node.position = Vector2(x, y)
	node.draw.connect(func(): Items.picture(node, id, Vector2(0, -34)))
	node.scale = Vector2(0.8, 0.8)
	add_child(node)
	pickups.append({"node": node, "id": id, "act": func():
		marks["took_" + id] = true
		get_item(id)
		_apply()
		talk([[player, remark]])})


## Catalog cards from the museum. Finding them unlocks clothes.
func card(number: int, x: float, y: float, words: String) -> void:
	var id := "%d-%d" % [Game.level, number]
	if id in Game.cards:
		return
	var node := Node2D.new()
	node.position = Vector2(x, y)
	node.add_child(_panel_node(-13, -27, 26, 18, Color("fffdf8")))
	add_child(node)
	pickups.append({"node": node, "id": "", "act": win_card.bind(number, words)})


func win_card(number: int, words: String) -> void:
	var id := "%d-%d" % [Game.level, number]
	if id in Game.cards:
		return
	Game.cards.append(id)
	Game.save()
	new_cards += 1
	Game.play("pickup")
	say("Catalog card %d of 3. \"%s\"" % [Game.cards_in(Game.level), words], 6)


## An indoor place, built far to the right of the street. Must be at least 1280 wide.
func room(left: float, w: float) -> void:
	rooms.append({"left": left, "right": left + w})
	wall(left - 24)
	wall(left + w)


## A door that takes you somewhere else. While open_if says no, it shows the locked text instead.
func door(label: String, x: float, y: float, to: Vector2, color := Color("6b4a34"), open_if := Callable(), locked := "") -> void:
	var node := Node2D.new()
	node.position = Vector2(x, y)
	node.add_child(_panel_node(-42, -138, 84, 138, color))
	node.add_child(_panel_node(20, -72, 10, 10, Color("d9ae3f"), 5))
	add_child(node)
	var enter := func():
		if open_if.is_valid() and not open_if.call():
			say(locked)
		else:
			go(to)
	clickable(node, enter, Callable(), Vector2(100, 150), label)


## A mattress that throws you upward.
func mattress(x: float, y: float, height: float) -> void:
	add_child(_panel_node(x - 55, y - 18, 110, 18, Color("d8cdb6"), 8))
	bouncers.append({"pos": Vector2(x, y), "height": height})


func add_rope(x: float, top: float, bottom: float) -> void:
	ropes.append({"x": x, "top": top, "bottom": bottom})
	for pair in [[11, Game.INK], [6, Color("c9a868")]]:
		var line := Line2D.new()
		line.points = PackedVector2Array([Vector2(x, top - 100), Vector2(x, bottom - 6)])
		line.width = pair[0]
		line.default_color = pair[1]
		add_child(line)


func add_water(area: Rect2) -> void:
	waters.append(area)
	var node := ColorRect.new()
	node.position = area.position
	node.size = area.size
	node.color = Color(0.15, 0.42, 0.5, 0.5)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.z_index = 6
	add_child(node)


## Click the red handle at the high end to ride down.
func zipline(from: Vector2, to: Vector2) -> void:
	var line := Line2D.new()
	line.points = PackedVector2Array([from, to])
	line.width = 4
	line.default_color = Game.INK
	add_child(line)
	var node := Node2D.new()
	node.position = from + Vector2(0, 118)
	node.add_child(_panel_node(-14, -124, 28, 14, Game.RED, 4))
	add_child(node)
	var ride := func():
		Game.play("zip")
		player.zip = {"a": from, "b": to, "t": 0.0}
	clickable(node, ride, Callable(), Vector2(90, 140), "Zipline")


## See Fights.add() for what these mean.
func add_fight(start: float, left: float, right: float, waves: Array, civilian: Person = null, make_boss := Callable()) -> void:
	fights.add(start, left, right, waves, civilian, make_boss)


func facing_boss() -> bool:
	return player.fighting and fights.current.boss.is_valid()


func say(words: String, seconds := 3.0) -> void:
	hud.say(words, seconds)


# --- Shortcuts to the screen ---------------------------------------------------

func refresh() -> void:
	hud.refresh()


## Opens a minigame. then gets true or false.
func play_mini(script: Script, title: String, help: String, then: Callable) -> Mini:
	return hud.play_mini(script, title, help, then)


func toggle_pause() -> void:
	hud.toggle_pause()


# --- Rooms ---------------------------------------------------------------------

func go(to: Vector2) -> void:
	Game.play("door")
	hud.blink()
	player.position = to
	player.velocity = Vector2.ZERO
	_limit_camera()
	store()


func room_index() -> int:
	for i in range(1, rooms.size()):
		if player.position.x > rooms[i].left - 20 and player.position.x < rooms[i].right + 20:
			return i
	return 0


func _limit_camera() -> void:
	var i := room_index()
	camera.limit_left = int(rooms[i].left)
	camera.limit_right = int(rooms[i].right)
	camera.limit_top = 0 if i > 0 else -100000
	camera.reset_smoothing()


# --- Sneaking ------------------------------------------------------------------

## Guards walk between two points. Dark doorways hide you while you stand still.
func add_guard(from_x: float, to_x: float) -> void:
	var g := Guard.new()
	g.title = "Guard"
	g.position = Vector2(from_x, GROUND)
	g.from_x = from_x
	g.to_x = to_x
	g.collision_layer = 0
	g.outfit = "polo"
	g.trousers = Color("4a4a50")
	g.hat = "cap"
	add_child(g)
	guards.append(g)


func add_hideout(x: float) -> void:
	hideouts.append(Rect2(x - 46, GROUND - 160, 92, 160))
	var node := _panel_node(x - 46, GROUND - 156, 92, 156, Color("2b2a30"), 3)
	add_child(node)


func hidden() -> bool:
	return absf(player.velocity.x) < 20 and hideouts.any(func(h): return h.has_point(player.position + Vector2(0, -40)))


func _sneak(delta: float) -> void:
	var seen := false
	if talk_queue.is_empty() and hud.overlay == null and not hidden() and player.position.x > sneak_from.x - 10:
		for g in guards:
			if g.sees(player):
				seen = true
	noticed = clampf(noticed + (delta if seen else -delta * 2), 0, 0.55)
	player.modulate = Color(0.45, 0.45, 0.6) if hidden() else Color.WHITE
	if noticed >= 0.55:
		noticed = 0
		Game.play("alert")
		go(sneak_from)
		say("Spotted. Hide in a doorway, let them come close, then slip past before they turn.", 4)


# --- Input ---------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		pointer_screen = event.position
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		player.held = false
		_mouse_down = -1.0


func _unhandled_input(event: InputEvent) -> void:
	if ended or not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if hud.choices.visible or not player.zip.is_empty():
		return
	if not talk_queue.is_empty():
		_next_line()
	elif player.fighting:
		fights.fire()
	else:
		click_target = thing_at(pointer())
		player.held = click_target.is_empty()
		player.walk_to = INF
		_mouse_down = 0.0


func pointer() -> Vector2:
	return get_canvas_transform().affine_inverse() * pointer_screen


func thing_at(point: Vector2) -> Dictionary:
	for thing in things:
		if thing.only_if.is_valid() and not thing.only_if.call():
			continue
		var size: Vector2 = thing.size
		if Rect2(thing.who.position - Vector2(size.x / 2, size.y - 8), size).has_point(point):
			return thing
	return {}


# --- Each frame ----------------------------------------------------------------

func _physics_process(delta: float) -> void:
	player.pointer = pointer()
	player.frozen = not talk_queue.is_empty() or ended or fights.restart_clock > 0 or hud.choices.visible or hud.overlay != null
	_find_ropes_and_water()
	if _mouse_down >= 0:
		_mouse_down += delta
		if _mouse_down > 0.3 and not click_target.is_empty():
			stop_walking()         # a click uses things, holding always runs
			player.held = true
	if not click_target.is_empty():
		_walk_to_target()
	_check_pickups()
	player.spring = 0.0
	for b in bouncers:
		if absf(player.position.x - b.pos.x) < 55 and absf(player.position.y - b.pos.y) < 8:
			player.spring = b.height * (0.5 if player.heavy() else 1.0)
	if guards and room_index() == 0:
		_sneak(delta)
	fights.update(delta)


func _check_pickups() -> void:
	for p in pickups.duplicate():
		var gap: Vector2 = player.position - p.node.position
		if absf(gap.x) < 46 and absf(gap.y) < 60 and talk_queue.is_empty():
			pickups.erase(p)
			p.node.queue_free()
			p.act.call()
			store()
			refresh()


func _find_ropes_and_water() -> void:
	player.rope = {}
	for r in ropes:
		if absf(player.position.x - r.x) < 26 and player.position.y > r.top - 8 and player.position.y < r.bottom + 8:
			player.rope = r
	var was := player.swimming
	player.swimming = waters.any(func(w): return w.has_point(player.position + Vector2(0, -50)))
	if player.swimming and not was:
		Game.play("splash")


## Walks to whatever was clicked, climbing or dropping between floors on the way.
func _walk_to_target() -> void:
	var spot: Vector2 = click_target.who.position
	var side := signf(player.position.x - spot.x)
	player.walk_to = spot.x + (side if side != 0 else -1.0) * 66
	if absf(player.position.x - player.walk_to) > 16 or not (player.is_on_floor() or player.swimming):
		return
	var climb: float = player.position.y - click_target.get("floor", spot.y)
	if climb > 40:
		if player.jump_height() < minf(climb, 180):
			say("You can't get up there in armor.")
			stop_walking()
		else:
			player.hop(minf(climb + 30, player.jump_height()))
	elif climb < -100:   # less than that is just a crate or a sandbag
		player.drop()
	else:
		var act: Callable = click_target.act
		player.facing = signf(spot.x - player.position.x)
		if click_target.who is Person:
			click_target.who.facing = -player.facing
		stop_walking()
		chat_act = act
		act.call()
		refresh()


func stop_walking() -> void:
	click_target = {}
	player.walk_to = INF


func _process(delta: float) -> void:
	fx.queue_redraw()
	for s in sparks:
		s.at += s.speed * delta
		s.speed.y += 500 * delta
		s.life -= delta
	sparks = sparks.filter(func(s): return s.life > 0)
	if flying:
		flying.t += delta * 2.2
		if flying.t >= 1: flying = {}
	if absf(player.velocity.x) > 200 and player.is_on_floor():
		_step += delta
		if _step > 0.27:
			_step = 0
			Game.play("step")
			burst(player.position, Color("d9c8a0"), 2)
	far.position.x = (camera.get_screen_center_position().x - 640) * 0.6


# --- Talking -------------------------------------------------------------------

## lines is a list of [who, what they say, mood]. Mood is optional. A click moves to the next one.
func talk(lines: Array, done := Callable()) -> void:
	talk_queue = lines
	talk_done = done
	player.held = false
	_show_line()


func _show_line() -> void:
	if _speaker and is_instance_valid(_speaker):
		_speaker.talking = false
	_speaker = null
	hud.show_line([] if talk_queue.is_empty() else talk_queue[0])
	if not talk_queue.is_empty():
		_speaker = talk_queue[0][0]
		_speaker.talking = true
		_speaker.mood = talk_queue[0][2] if talk_queue[0].size() > 2 else ""
		Game.play("talk")


func _next_line() -> void:
	talk_queue.pop_front()
	_show_line()
	if talk_queue.is_empty() and talk_done.is_valid():
		var done := talk_done
		talk_done = Callable()
		done.call()
	refresh()


## Shows hello and a list of questions. topics is a list of [question, lines, what happens after].
## Call it from the function that was given to clickable(). That function runs again after each answer.
func chat(who: Node2D, hello: String, topics: Array) -> void:
	if ended or player.fighting:
		return
	if not chat_again:
		var first := hello
		if who is Person and player.wearing == who.title and who.mirror:
			first = who.mirror
		talk_queue = [[who if who is Person else player, first]]
		talk_done = Callable()
		player.held = false
		if who is Person and not who.asleep and not who in greeted:
			greeted.append(who)
			who.act("wave")
		_show_line()
	hud.clear_choices()
	for topic in topics:
		var lines: Array = topic[1]
		var then: Callable = topic[2] if topic.size() > 2 else Callable()
		var b := hud.add_choice(topic[0], func():
			asked[topic[0]] = true
			_close_choices()
			talk(lines.duplicate(), func():
				if then.is_valid(): then.call()
				_chat_on()))
		if topic[0] in asked: b.modulate.a = 0.65
	if bag:
		hud.add_choice("Use something from your bag", func():
			_close_choices()
			hud.open_bag(who))
	if who is Person and who.copyable and player.wearing != who.title:
		hud.add_choice("Copy these clothes", func():
			_close_choices()
			copy_clothes(who))
	hud.add_choice("Never mind", _close_choices)
	hud.choices.visible = true


func _close_choices() -> void:
	hud.choices.visible = false
	talk_queue = []
	_show_line()


## Back to the list of questions, unless the answer led somewhere else.
func _chat_on() -> void:
	if chat_act.is_valid() and talk_queue.is_empty() and hud.overlay == null and not ended and not player.fighting:
		chat_again = true
		chat_act.call()
		chat_again = false


func try_give(id: String, who: Node2D) -> void:
	if give(id, who):
		player.act("give")
		if who is Person: who.act("give")
		if not id in bag:
			flying = {"id": id, "from": player.position + Vector2(0, -70), "to": who.position + Vector2(0, -70), "t": 0.0}
		refresh()
	elif who is Person:
		who.act("shrug")
		talk([[who, ["No, thank you.", "What would I do with that?", "That is yours. Keep it."].pick_random()]], _chat_on)
	else:
		talk([[player, "That doesn't do anything."]], _chat_on)


func copy_clothes(who: Person) -> void:
	player.wardrobe[who.title] = who.clothes()
	player.wear(who.title)
	Game.play("pickup")
	say("You're dressed as %s. Your own clothes are in the buttons at the top." % who.title, 4)
	refresh()
	store()


# --- Effects -------------------------------------------------------------------

## A little spray of dots, for dust and hits.
func burst(at: Vector2, color: Color, count: int) -> void:
	for i in count:
		sparks.append({"at": at, "speed": Vector2(randf_range(-120, 120), randf_range(-150, -20)), "life": randf_range(0.2, 0.45), "color": color})


func _draw_fx() -> void:
	for g in guards:
		if absf(g.position.x - player.position.x) < 1300 and room_index() == 0:
			var eye := g.position + Vector2(g.facing * 14, -88)
			var color := Color(0.95, 0.3, 0.15, 0.4) if noticed > 0.05 else Color(1, 0.93, 0.55, 0.28)
			fx.draw_colored_polygon(PackedVector2Array([eye, eye + Vector2(g.facing * Guard.SIGHT, -58), eye + Vector2(g.facing * Guard.SIGHT, 88)]), color)
	for s in sparks:
		fx.draw_circle(s.at, 5 * s.life / 0.45 + 1, s.color)
	if flying:
		var at: Vector2 = flying.from.lerp(flying.to, flying.t) + Vector2(0, -90 * sin(PI * flying.t))
		fx.draw_set_transform(at, 0, Vector2(0.7, 0.7))
		Items.picture(fx, flying.id, Vector2.ZERO)
		fx.draw_set_transform(Vector2.ZERO)
