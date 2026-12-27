extends Control
## Title, level select, soldier screen and options. Each page is a function that fills the screen.

var page: Control
var model := Player.new()
var stage := Node2D.new()
var look_labels := {}
var showing := ""                # the page that is open


func _ready() -> void:
	theme = Game.theme
	set_anchors_preset(PRESET_FULL_RECT)
	stage.add_child(model)
	add_child(stage)
	model.set_physics_process(false)   # after it is in the tree, or Godot turns it back on
	open(Game.menu_page)
	Game.music("street")


func _draw() -> void:
	for i in 24:
		draw_rect(Rect2(0, i * 30, 1280, 31), Color("e08a4f").lerp(Color("f6dda6"), i / 19.0))
	draw_circle(Vector2(960, 400), 120, Color("fbeec4"))
	Level.paint_skyline(self, 1500, Color("c98a5c"))
	draw_rect(Rect2(0, 560, 1280, 160), Color("7c5b41"))
	draw_line(Vector2(0, 560), Vector2(1280, 560), Game.INK, 3)


func open(which: String) -> void:
	if page:
		page.queue_free()
	page = Control.new()
	page.set_anchors_preset(PRESET_FULL_RECT)
	page.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(page)
	showing = which
	stage.position = Vector2(960, 640)
	stage.scale = Vector2.ONE * (0.7 if which == "levels" else 3.6)
	stage.visible = which not in ["opening", "after"]
	move_child(stage, -1 if which == "levels" else 0)
	match which:
		"levels": _levels()
		"opening": _opening()
		"after": _after()
		"soldier": _soldier()
		"options": _options()
		_: _title()


## A sheet of paper with a heading. Returns the column to put things in.
func _sheet(x: float, y: float, w: float, title: String, size := 48) -> VBoxContainer:
	var paper := PanelContainer.new()
	paper.position = Vector2(x, y)
	paper.custom_minimum_size.x = w
	paper.add_theme_stylebox_override("panel", Game.box(Game.PAPER, 4, 0, Game.INK, 28))
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 12)
	if title:
		rows.add_child(Game.text(title, size, true))
	paper.add_child(rows)
	page.add_child(paper)
	return rows


func _title() -> void:
	var rows := _sheet(60, 60, 600, "")
	rows.add_child(Game.text("Mesopotamania", 72, true))
	rows.add_child(Game.text(Game.CHAPTER, 24, true, Game.RED))
	rows.add_child(Game.text("Baghdad, April 2003. Everything here is made up except the war.", 17))
	var next := Game.next_level()
	var started: bool = Game.done[0] or Game.done[Game.CAMP] or not Game.progress.is_empty()
	if next < 0:
		rows.add_child(Game.button("What happened after", open.bind("after")))
	elif started:
		var to := next if Game.done[Game.CAMP] or Game.done[0] or Game.progress.has("0") else Game.CAMP
		rows.add_child(Game.button("Continue: " + Game.LEVELS[to].title, Game.start_level.bind(to)))
	else:
		rows.add_child(Game.button("Start", open.bind("opening")))
	rows.add_child(Game.button("City map", open.bind("levels")))
	rows.add_child(Game.button("Your soldier", open.bind("soldier")))
	rows.add_child(Game.button("Options", open.bind("options")))
	if not OS.has_feature("web"):
		rows.add_child(Game.button("Quit", get_tree().quit))


const PINS := [Vector2(250, 205), Vector2(505, 330), Vector2(330, 495), Vector2(610, 540)]

var chosen := 0
var walker := Vector2.ZERO       # where your soldier stands on the map


## The city map. Click a place to go there.
func _levels() -> void:
	chosen = maxi(Game.next_level(), 0)
	walker = PINS[chosen]
	_map_page()


func _map_page() -> void:
	for old in page.get_children():
		old.queue_free()
	var map := Control.new()
	map.position = Vector2(40, 30)
	map.size = Vector2(760, 610)
	map.clip_contents = true
	map.draw.connect(_draw_map.bind(map))
	page.add_child(map)
	for i in PINS.size():
		var pin := Button.new()
		pin.flat = true
		pin.position = map.position + PINS[i] - Vector2(60, 70)
		pin.size = Vector2(120, 110)
		pin.tooltip_text = Game.LEVELS[i].title
		pin.set_meta("pin", i)
		pin.pressed.connect(func():
			Game.play("click")
			chosen = i
			_map_page()
			create_tween().tween_property(self, "walker", PINS[i], 0.5))
		page.add_child(pin)
	var info: Dictionary = Game.LEVELS[chosen]
	var rows := _sheet(830, 60, 400, "", 34)
	var picture := Control.new()
	picture.custom_minimum_size = Vector2(330, 150)
	picture.clip_contents = true
	picture.draw.connect(_picture.bind(picture, chosen))
	rows.add_child(picture)
	rows.add_child(Game.text(info.title, 34, true))
	var about := Game.text(info.about, 18)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about.custom_minimum_size = Vector2(330, 56)
	rows.add_child(about)
	var saved: bool = Game.progress.has(str(chosen))
	rows.add_child(Game.text(("Filed." if Game.done[chosen] else ("Half done." if saved else "Not filed.")) + ("" if chosen == Game.CAMP else "   Cards: %d of 3" % Game.cards_in(chosen)), 18, true, Game.RED))
	if Game.is_open(chosen):
		rows.add_child(Game.button("Carry on" if saved else "Go here", Game.start_level.bind(chosen)))
		if saved:
			rows.add_child(Game.button("Start it over", func():
				Game.progress.erase(str(chosen))
				Game.start_level(chosen)))
	else:
		var locked := Game.button("Finish %s first" % Game.LEVELS[chosen - 1].title, func(): pass)
		locked.disabled = true
		rows.add_child(locked)
	rows.add_child(Game.button("Back", open.bind("title")))


func _process(_delta: float) -> void:
	if page and showing == "levels":
		page.get_child(0).queue_redraw()


func _draw_map(c: Control) -> void:
	c.draw_style_box(Game.box(Color("e9d9b0"), 4, 3), Rect2(0, 0, 760, 610))
	for i in 9:    # folds in the paper
		c.draw_line(Vector2(i * 95, 3), Vector2(i * 95, 607), Color("dfcda0"), 2)
	for i in 30:   # blocks of houses
		var at := Vector2(30 + (i % 6) * 122 + (i * 29) % 30, 30 + i / 6 * 116 + (i * 17) % 24)
		c.draw_rect(Rect2(at, Vector2(52 + (i * 13) % 30, 34 + (i * 7) % 22)), Color("d6c090"))
	var river := PackedVector2Array([Vector2(90, -4), Vector2(150, 110), Vector2(380, 160), Vector2(420, 260), Vector2(240, 330), Vector2(230, 420), Vector2(430, 440), Vector2(620, 400), Vector2(690, 500), Vector2(660, 614)])
	var curve := Curve2D.new()
	for i in river.size():
		var before := river[maxi(i - 1, 0)]
		var after := river[mini(i + 1, river.size() - 1)]
		curve.add_point(river[i], (before - after) / 5, (after - before) / 5)
	var line := curve.tessellate_even_length(5, 10)
	c.draw_polyline(line, Game.INK, 48)
	c.draw_polyline(line, Color("7fb0b8"), 42)
	c.draw_string(Game.stencil, Vector2(516, 446), "TIGRIS", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("3f6f7a"))
	c.draw_dashed_line(PINS[0], PINS[1], Game.RED, 5, 14)
	c.draw_dashed_line(PINS[1], PINS[2], Game.RED, 5, 14)
	c.draw_string(Game.stencil, Vector2(470, 56), "BAGHDAD", HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Game.INK)
	c.draw_string(ThemeDB.fallback_font, Vector2(474, 82), "Not to scale. Not to anything.", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Game.INK)
	for i in PINS.size():
		var p: Vector2 = PINS[i]
		var color := Game.RED if Game.is_open(i) else Color("9a937c")
		c.draw_colored_polygon(PackedVector2Array([p, p + Vector2(-17, -34), p + Vector2(17, -34)]), Game.INK)
		c.draw_circle(p + Vector2(0, -42), 25, Game.INK)
		c.draw_circle(p + Vector2(0, -42), 21, color)
		c.draw_string(Game.stencil, p + Vector2(-20, -33), "OK" if Game.done[i] else ("?" if i == Game.CAMP else str(i + 1)), HORIZONTAL_ALIGNMENT_CENTER, 40, 26, Game.PAPER)
		c.draw_string_outline(Game.stencil, p + Vector2(-100, 28), Game.LEVELS[i].title, HORIZONTAL_ALIGNMENT_CENTER, 200, 22, 8, Game.PAPER)
		c.draw_string(Game.stencil, p + Vector2(-100, 28), Game.LEVELS[i].title, HORIZONTAL_ALIGNMENT_CENTER, 200, 22, Game.INK)
	stage.position = c.position + walker + Vector2(46, 6)


func _picture(c: Control, index: int) -> void:
	var skies := [[Color("8fb7c4"), Color("d9c49a")], [Color("7f8fb0"), Color("b99b86")], [Color("5c5f8f"), Color("d98a6a")], [Color("9cc0c8"), Color("8a8a5e")]]
	c.draw_rect(Rect2(0, 0, 330, 150), skies[index][0])
	c.draw_rect(Rect2(0, 118, 330, 32), Color("8a6d4b"))
	var wall: Color = skies[index][1]
	match index:
		0:
			c.draw_colored_polygon(PackedVector2Array([Vector2(50, 58), Vector2(157, 18), Vector2(264, 58)]), Game.INK)
			for i in 5:
				c.draw_style_box(Game.box(wall, 1, 3), Rect2(62 + i * 42, 58, 22, 62))
		1:
			c.draw_style_box(Game.box(wall, 1, 3), Rect2(60, 20, 200, 100))
			for i in 12:
				c.draw_rect(Rect2(78 + (i % 4) * 46, 32 + i / 4 * 28, 24, 16), Color("fff0b0") if i in [2, 5, 9] else Game.INK)
		2:
			c.draw_style_box(Game.box(wall, 1, 3), Rect2(50, 64, 220, 56))
			c.draw_circle(Vector2(160, 64), 34, Game.INK)
			c.draw_circle(Vector2(160, 64), 30, Color("d9ae3f"))
			c.draw_rect(Rect2(142, 84, 36, 36), Game.INK)
		3:
			for x in [20, 130, 230]:
				c.draw_colored_polygon(PackedVector2Array([Vector2(x - 6, 120), Vector2(x + 45, 40), Vector2(x + 96, 120)]), Game.INK)
				c.draw_colored_polygon(PackedVector2Array([Vector2(x, 117), Vector2(x + 45, 46), Vector2(x + 90, 117)]), wall)


func _soldier() -> void:
	var rows := _sheet(60, 16, 640, "Your soldier", 34)
	rows.add_theme_constant_override("separation", 5)
	var name_row := HBoxContainer.new()
	var label := Game.text("Last name", 20)
	label.custom_minimum_size.x = 190
	name_row.add_child(label)
	var edit := LineEdit.new()
	edit.text = Game.look.name
	edit.max_length = 12
	edit.custom_minimum_size = Vector2(330, 46)
	edit.text_changed.connect(func(words):
		Game.look.name = words.strip_edges() if words.strip_edges() else "Pruitt"
		Game.save())
	name_row.add_child(edit)
	rows.add_child(name_row)
	var names := {"skin": "Skin", "hair": "Hair", "hair_color": "Hair color", "face": "Face", "cap": "Hat, armor off", "helmet": "Helmet, armor on", "uniform": "Uniform"}
	for part in names:
		var row := HBoxContainer.new()
		var title := Game.text(names[part], 20)
		title.custom_minimum_size.x = 190
		row.add_child(title)
		var prev := Game.button("<", _step.bind(part, -1), 48)
		var next := Game.button(">", _step.bind(part, 1), 48)
		prev.custom_minimum_size.y = 42
		next.custom_minimum_size.y = 42
		row.add_child(prev)
		var value := Game.text("", 20)
		value.custom_minimum_size.x = 226
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		look_labels[part] = value
		row.add_child(value)
		row.add_child(next)
		rows.add_child(row)
	var found := Game.text("Catalog cards: %d of 9. " % Game.cards.size() + ("You found them all." if Game.cards.size() == 9 else "Find more in the levels to unlock clothes."), 17, false, Game.RED)
	rows.add_child(found)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	buttons.add_child(Game.button("Done", open.bind("title"), 130))
	buttons.add_child(Game.button("Surprise me", _random, 190))
	buttons.add_child(Game.button("Armor on/off", _swap, 200))
	rows.add_child(buttons)
	_show_look()


## Moves to the next choice that is unlocked.
func _step(part: String, by: int) -> void:
	var options: Array = Game.CHOICES[part]
	var i: int = Game.look[part]
	while true:
		i = posmod(i + by, options.size())
		if options[i][2] <= Game.cards.size():
			break
	Game.look[part] = i
	if part == "cap": model.wear("No armor")
	if part == "helmet": model.wear("Armor")
	if part in ["hair", "hair_color"] and model.wearing == "Armor": model.wear("No armor")
	_show_look()


func _random() -> void:
	for part in Game.CHOICES:
		var open_now: Array = range(Game.CHOICES[part].size()).filter(func(i): return Game.CHOICES[part][i][2] <= Game.cards.size())
		Game.look[part] = open_now.pick_random()
	_show_look()


func _swap() -> void:
	model.wear("No armor" if model.wearing == "Armor" else "Armor")


func _show_look() -> void:
	Game.save()
	model.apply_look()
	model.wear(model.wearing)
	for part in look_labels:
		var locked: int = Game.CHOICES[part].filter(func(o): return o[2] > Game.cards.size()).size()
		look_labels[part].text = Game.CHOICES[part][Game.look[part]][0] + ("  (+%d locked)" % locked if locked else "")


func _options() -> void:
	var rows := _sheet(80, 80, 420, "Options")
	rows.add_child(Game.options_rows())
	if not OS.has_feature("mobile"):
		rows.add_child(Game.button("Full screen on/off", func():
			var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)))
	var erase := Button.new()
	erase.text = "Erase progress"
	erase.custom_minimum_size.y = 48
	erase.pressed.connect(func():
		if erase.text == "Erase progress":
			erase.text = "Sure? Click again"
		else:
			Game.erase()
			erase.text = "Erased")
	rows.add_child(erase)
	rows.add_child(Game.button("Back", open.bind("title")))


# --- Opening and ending ------------------------------------------------------

const OPENING := [
	"March 2003. The army is going to Baghdad. Everyone gets a job.",
	"Some people get tanks. Some people get maps.",
	"You get a clipboard.",
]


func _opening() -> void:
	for i in 3:
		var panel := Control.new()
		panel.position = Vector2(50 + i * 400, 90)
		panel.size = Vector2(380, 400)
		panel.clip_contents = true
		panel.modulate.a = 0
		panel.draw.connect(_draw_panel.bind(panel, i))
		page.add_child(panel)
		create_tween().tween_property(panel, "modulate:a", 1.0, 0.5).set_delay(i * 1.1)
		if i > 0:
			for k in (3 if i == 1 else 1):
				var p := Player.new()
				panel.add_child(p)
				p.set_physics_process(false)
				p.collision_layer = 0
				p.position = Vector2(80 + k * 110, 292) if i == 1 else Vector2(190, 296)
				p.scale = Vector2.ONE * (1.15 if i == 1 else 1.9)
				if i == 1:
					p.skin = Color(["f0c8a4", "74492c", "c08a5e"][k])
					p.hair = "buzz"
					p.face = ["mustache", "none", "aviators"][k]
				else:
					p.wear("No armor")
	var row := HBoxContainer.new()
	row.position = Vector2(50, 560)
	row.add_theme_constant_override("separation", 14)
	row.add_child(Game.button("Start training", Game.start_level.bind(Game.CAMP), 260))
	row.add_child(Game.button("Skip to Baghdad", Game.start_level.bind(0), 280))
	row.add_child(Game.button("Change your soldier first", open.bind("soldier"), 380))
	page.add_child(row)


func _draw_panel(c: Control, i: int) -> void:
	c.draw_style_box(Game.box(Game.PAPER, 4, 4), Rect2(0, 0, 380, 400))
	c.draw_rect(Rect2(14, 14, 352, 284), [Color("e0a070"), Color("9cc0c8"), Color("d9c49a")][i])
	if i == 0:
		c.draw_circle(Vector2(270, 110), 44, Color("fbeec4"))
		c.draw_rect(Rect2(14, 236, 352, 62), Color("a08b68"))
		for k in 5:
			var x := 40.0 + k * 66
			c.draw_style_box(Game.box(Color("7a7d55"), 4, 3), Rect2(x, 214 - k * 4, 46, 22))
			c.draw_circle(Vector2(x + 11, 238 - k * 4), 8, Game.INK)
			c.draw_circle(Vector2(x + 35, 238 - k * 4), 8, Game.INK)
	else:
		c.draw_rect(Rect2(14, 270, 352, 28), Color("a08b68"))
	if i == 2:
		c.draw_set_transform(Vector2(262, 176), 0, Vector2(1.3, 1.3))
		Items.picture(c, "clipboard", Vector2.ZERO)
		c.draw_set_transform(Vector2.ZERO)
	c.draw_multiline_string(ThemeDB.fallback_font, Vector2(20, 330), OPENING[i], HORIZONTAL_ALIGNMENT_LEFT, 340, 20, 3, Game.INK)


## What became of everyone, built from what the player did.
func _after() -> void:
	var s := Game.story
	var people := [
		["Karim", {"shirt": Color("f2ede0"), "face": "beard"}, "walks with a stick now. When he sees a uniform he crosses the street." if s.get("karim_hurt", false) else "still brings the bread on Tuesdays. He tells people a soldier waited for him. They think he is making it up."],
		["Yusuf", {"shirt": Color("f2ede0"), "hair": "curly", "face": "stubble"}, "sold what was left of his truck. The army sent a form. He did not fill it in." if s.get("yusuf_hurt", false) else "drives forty crates back to the museum, very slowly, with the radio on."],
		["Ochoa", {"shirt": Color("b8a878"), "outfit": "armor", "hat": "helmet"}, "learned how to make tea. It is not good. He makes it for everyone." if s.has("favor_ochoa") else "is still thirsty."],
		["Nabil", {"shirt": Color("a8814f"), "hair": "curly"}, "saw his sister. She asked what took so long. He told her about the line." if s.has("favor_nabil") else "is first in line now. The desk closed on Thursday."],
		["Faris", {"shirt": Color("5f7a5a"), "face": "stubble"}, "volunteers at the museum. Dr. Amal uses his full name, but she smiles." if s.has("favor_faris") else "still has a vase on his table. Nobody eats there."],
		["Salma", {"shirt": Color("7a5c86"), "hair": "scarf", "hair_color": Color("3f7a78")}, "wears the watch. It says ten past four. She has never been late." if s.has("favor_salma") else "keeps ironing. She looks at every wrist that goes by."],
		["Hana", {"shirt": Color("8fb0b5"), "hair": "scarf", "hair_color": Color("b23a2a")}, "named a soup after you. It is mostly onion." if s.has("favor_hana") else "made one onion last eleven days. It is still talked about."],
		["Kyle", {"outfit": "polo", "hair": "curly", "hair_color": Color("5b3a24")}, "gave the presentation. Nobody knows what it was about. He was promoted twice." if s.has("favor_kyle") else "presented nine blank slides. He was promoted once."],
		["Tanner", {"outfit": "polo", "hair_color": Color("c9a45a")}, "made it home for the birthday." if s.has("favor_tanner") else "is still asleep. He bills forty hours a week."],
	]
	var paper := _sheet(30, 14, 1220, "What happened after", 36)
	paper.add_theme_constant_override("separation", 8)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 8)
	for entry in people:
		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(378, 128)
		var frame := Control.new()
		frame.custom_minimum_size = Vector2(66, 128)
		var p := Person.new()
		for key in entry[1]:
			p.set(key, entry[1][key])
		p.collision_layer = 0
		p.position = Vector2(32, 122)
		frame.add_child(p)
		row.add_child(frame)
		var line := Game.text(entry[0] + " " + entry[2], 17)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.custom_minimum_size.x = 300
		line.size_flags_vertical = SIZE_EXPAND_FILL
		line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(line)
		grid.add_child(row)
	paper.add_child(grid)
	var hurt := int(s.get("karim_hurt", false)) + int(s.get("yusuf_hurt", false))
	var you := "Specialist %s goes home and gets a job counting things. " % Game.look.name
	if hurt == 0 and Game.favors() >= 6:
		you += "Every spring a parcel comes from Baghdad. It is always bread, and it is always stale, and it always gets eaten."
	elif hurt == 0:
		you += "Once, a postcard comes. It says \"Thank you for waiting.\""
	elif hurt == 1:
		you += "Some nights it is the seal you think about. Most nights it is the white shirt."
	else:
		you += "The medal is in a drawer. The report said \"no incidents\"."
	var last := Game.text(you, 19)
	last.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	last.custom_minimum_size.x = 1150
	paper.add_child(last)
	paper.add_child(Game.text("Favors: %d of 7     Catalog cards: %d of 9     Civilians hurt: %d" % [Game.favors(), Game.cards.size(), hurt], 20, true, Game.RED))
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	buttons.add_child(Game.button("Back to the map", open.bind("levels"), 260))
	buttons.add_child(Game.button("Title", open.bind("title"), 160))
	paper.add_child(buttons)
