class_name Hud
extends CanvasLayer
## Everything drawn over a level: the goal, buttons, speech bubble, choices, sheets and the cursor.

var level: Level
var player: Player
var overlay: Control                     # the sheet that is open, if any
var overlay_can_close := true            # minigames can't be closed with Esc
var paused := false
var root := Control.new()
var goal_label: Label
var help_label: Label
var hits_label: Label
var toast: Label
var buttons := HBoxContainer.new()
var choices := VBoxContainer.new()
var fade := ColorRect.new()
var bubble := PanelContainer.new()
var bubble_name: Label
var bubble_text: Label
var cursor := Node2D.new()
var _toast_time := 0.0


func _init(owner_level: Level) -> void:
	level = owner_level
	player = level.player


func _ready() -> void:
	root.theme = Game.theme
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var slip := PanelContainer.new()
	slip.position = Vector2(16, 14)
	slip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slip.add_theme_stylebox_override("panel", Game.box(Color(0.95, 0.92, 0.82, 0.94), 4, 0, Game.INK, 10))
	var rows := VBoxContainer.new()
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	goal_label = Game.text("", 21, true)
	hits_label = Game.text("", 19, true, Game.RED)
	for label in [goal_label, hits_label]:
		rows.add_child(label)
	slip.add_child(rows)
	root.add_child(slip)
	help_label = Game.text("", 17, false, Game.PAPER)
	help_label.position = Vector2(20, 686)
	help_label.add_theme_color_override("font_outline_color", Game.INK)
	help_label.add_theme_constant_override("outline_size", 7)
	root.add_child(help_label)
	toast = Game.text("", 19, false, Game.INK)
	toast.add_theme_stylebox_override("normal", Game.box(Game.PAPER, 4, 2, Game.INK, 12))
	toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.position = Vector2(340, 604)
	toast.size = Vector2(600, 0)
	toast.visible = false
	root.add_child(toast)
	buttons.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	buttons.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	buttons.offset_left = -16
	buttons.offset_right = -16
	buttons.offset_top = 14
	buttons.add_theme_constant_override("separation", 6)
	root.add_child(buttons)
	choices.position = Vector2(856, 300)
	choices.size = Vector2(408, 0)
	choices.add_theme_constant_override("separation", 5)
	choices.visible = false
	root.add_child(choices)
	fade.color = Color(0.08, 0.07, 0.05, 0)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(fade)
	var look := VBoxContainer.new()
	look.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble_name = Game.text("", 17, true, Game.RED)
	bubble_text = Game.text("", 20)
	bubble_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble_text.custom_minimum_size.x = 340
	look.add_child(bubble_name)
	look.add_child(bubble_text)
	bubble.add_child(look)
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.visible = false
	root.add_child(bubble)
	root.add_child(cursor)
	cursor.z_index = 50
	cursor.draw.connect(_draw_cursor)


func _process(delta: float) -> void:
	cursor.queue_redraw()
	_toast_time -= delta
	toast.visible = _toast_time > 0 and overlay == null and not choices.visible
	choices.position.y = 676 - choices.size.y
	if bubble.visible:
		var spot: Vector2 = level.get_canvas_transform() * (level.talk_queue[0][0].global_position + Vector2(0, -136))
		bubble.position = Vector2(clampf(spot.x - bubble.size.x / 2, 12, 1268 - bubble.size.x), clampf(spot.y - bubble.size.y, 112, 560))


func say(words: String, seconds := 3.0) -> void:
	toast.text = words
	_toast_time = seconds


## A quick fade from black, for doors.
func blink() -> void:
	fade.color.a = 1
	create_tween().tween_property(fade, "color:a", 0.0, 0.4)


## line is [who, words, mood], or empty to hide the bubble.
func show_line(line: Array) -> void:
	bubble.visible = not line.is_empty()
	if bubble.visible:
		bubble_name.text = line[0].title
		bubble_text.text = line[1]
		bubble.reset_size()


func refresh() -> void:
	goal_label.text = level.goal()
	hits_label.visible = player.fighting
	var fights := level.fights
	hits_label.text = "Hits left: %d" % maxi(0, fights.allowed() - player.hits)
	if fights.boss and not fights.boss.stopped:
		hits_label.text += "    Boss: %d" % fights.boss.health
	help_label.text = "A/D move    W jump    S duck    mouse aims    click fires    Esc pauses" if player.fighting \
		else "Hold the mouse to run. Point high to jump, low to drop. Click people, doors and anything odd. Esc pauses."
	_refresh_buttons()


func _refresh_buttons() -> void:
	for old in buttons.get_children():
		old.queue_free()
	var list := []
	if not player.fighting:
		list = [["Armor", level.change_clothes.bind("Armor")], ["No armor", level.change_clothes.bind("No armor")]]
		if player.wardrobe:
			list.append(["Clothes (%d)" % player.wardrobe.size(), open_clothes])
		list.append(["Bag (%d)" % level.bag.size(), open_bag])
		list.append(["Hint", func(): say(level.hint(), 6)])
	list.append(["Menu", toggle_pause])
	for entry in list:
		var b := Game.button(entry[0], entry[1])
		b.add_theme_font_size_override("font_size", 18)
		b.focus_mode = Control.FOCUS_NONE
		b.disabled = entry[0] == player.wearing
		buttons.add_child(b)


func add_choice(words: String, act: Callable) -> Button:
	var b := Game.button(words, act, 400)
	b.custom_minimum_size.y = 40
	b.add_theme_font_override("font", ThemeDB.fallback_font)
	b.add_theme_font_size_override("font_size", 18)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_NONE
	choices.add_child(b)
	return b


func clear_choices() -> void:
	for old in choices.get_children():
		old.queue_free()


# --- Sheets ------------------------------------------------------------------

## A sheet of paper over the game. Returns the column to put things in.
func sheet(title: String) -> VBoxContainer:
	var shade := ColorRect.new()
	shade.color = Color(0.1, 0.09, 0.07, 0.55)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	var paper := PanelContainer.new()
	paper.add_theme_stylebox_override("panel", Game.box(Game.PAPER, 4, 0, Game.INK, 32))
	center.add_child(paper)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 12)
	rows.add_child(Game.text(title, 44, true))
	paper.add_child(rows)
	overlay = shade
	overlay_can_close = true
	Game.play("click")
	cursor.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	return rows


func close_sheet() -> void:
	if overlay:
		overlay.queue_free()
		overlay = null
	overlay_can_close = true
	cursor.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	refresh()


func toggle_pause() -> void:
	if level.ended:
		return
	if overlay and not paused:
		if overlay_can_close:
			close_sheet()
		return
	if paused:
		paused = false
		get_tree().paused = false
		close_sheet()
		return
	player.held = false
	level.store()
	get_tree().paused = true
	var rows := sheet("Paused")
	paused = true
	rows.add_child(Game.button("Keep playing", toggle_pause, 320))
	rows.add_child(Game.options_rows())
	rows.add_child(Game.button("Restart level", Game.restart_level, 320))
	if Game.level == Game.CAMP:
		rows.add_child(Game.button("Skip training", Game.start_level.bind(0), 320))
	rows.add_child(Game.button("Save and quit", Game.open_menu.bind("levels"), 320))


## The end of a level. unlocked is a list of new clothes.
func show_ending(unlocked: Array) -> void:
	var rows := sheet("Filed: " + Game.LEVELS[Game.level].title)
	var story := Game.text(level.ending(), 20)
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story.custom_minimum_size.x = 620
	rows.add_child(story)
	if Game.level != Game.CAMP:
		var kind := level.marks.keys().filter(func(k): return k.begins_with("done_")).size()
		rows.add_child(Game.text("Catalog cards: %d of 3     Favors done: %d" % [Game.cards_in(Game.level), kind], 20, true, Game.RED))
	if unlocked:
		rows.add_child(Game.text("New for your soldier: " + ", ".join(unlocked), 20))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	if Game.level == Game.CAMP - 1:
		row.add_child(Game.button("What happened after", Game.open_menu.bind("after"), 300))
	else:
		row.add_child(Game.button("Next level", Game.start_level.bind(0 if Game.level == Game.CAMP else Game.level + 1), 200))
	row.add_child(Game.button("Map", Game.open_menu.bind("levels"), 160))
	row.add_child(Game.button("Soldier", Game.open_menu.bind("soldier"), 160))
	rows.add_child(row)


## With someone to give to, clicking an item hands it over. Without, it just describes it.
func open_bag(who: Node2D = null) -> void:
	var rows := sheet("Your bag" if who == null else "Use what?")
	if level.bag.is_empty():
		rows.add_child(Game.text("Nothing in it yet.", 20))
	var about := Game.text("Click something to look at it. To use it, click a person or thing first." if who == null else "", 19)
	var grid := HBoxContainer.new()
	grid.add_theme_constant_override("separation", 12)
	for id in level.bag:
		var b := Button.new()
		b.custom_minimum_size = Vector2(130, 140)
		b.text = ""
		b.tooltip_text = Items.ALL[id][0]
		b.set_meta("item", id)
		_tile(b)
		b.draw.connect(func(): Items.picture(b, id, Vector2(65, 68)))
		b.pressed.connect(func():
			Game.play("click")
			if who == null:
				about.text = Items.ALL[id][0] + ". " + Items.ALL[id][1]
			else:
				close_sheet()
				level.try_give(id, who))
		grid.add_child(b)
	rows.add_child(grid)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about.custom_minimum_size.x = 560
	rows.add_child(about)
	var wanted := level.marks.keys().filter(func(k): return k.begins_with("favor_"))
	if who == null and wanted:
		rows.add_child(Game.text("Favors", 26, true))
		for key in wanted:
			rows.add_child(Game.text(level.marks[key], 18))
	rows.add_child(Game.button("Close", close_sheet, 200))


func open_clothes() -> void:
	var rows := sheet("Copied clothes")
	rows.add_child(Game.text("Click anyone and choose \"Copy these clothes\" to add more.", 18))
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for title in player.wardrobe:
		var b := Game.button("", func():
			close_sheet()
			level.change_clothes(title))
		b.set_meta("clothes", title)
		b.custom_minimum_size = Vector2(120, 180)
		_tile(b)
		var model := Player.new()
		model.wardrobe = player.wardrobe
		b.add_child(model)
		model.set_physics_process(false)
		model.collision_layer = 0
		model.wear(title)
		model.position = Vector2(60, 142)
		var label := Game.text(title, 16)
		label.position = Vector2(8, 150)
		b.add_child(label)
		grid.add_child(b)
	rows.add_child(grid)
	rows.add_child(Game.button("Close", close_sheet, 200))


func _tile(b: Button) -> void:
	for state in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(state, Game.box(Color("e6d9b8") if state == "normal" else Color("f7e9bd"), 6, 2))


## Opens a minigame on a sheet. then gets true or false.
func play_mini(script: Script, title: String, help: String, then: Callable) -> Mini:
	var rows := sheet(title)
	overlay_can_close = false
	rows.add_child(Game.text(help, 19))
	var game: Mini = script.new()
	rows.add_child(game)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	if game.has_method("clear"):
		buttons.add_child(Game.button("Start over", game.clear, 180))
	buttons.add_child(Game.button("Give up for now", close_sheet, 220))
	rows.add_child(buttons)
	game.finished.connect(func(won):
		if overlay:
			close_sheet()
			then.call(won))
	return game


func _draw_cursor() -> void:
	var p := level.pointer_screen
	if choices.visible:
		cursor.draw_circle(p, 9, Game.PAPER)
		cursor.draw_arc(p, 9, 0, TAU, 24, Game.INK, 3)
		return
	if level.talk_queue.is_empty() and not player.fighting:
		var thing := level.thing_at(level.pointer())
		if thing and thing.label:
			var at := p + Vector2(20, -14)
			cursor.draw_string_outline(Game.stencil, at, thing.label, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 9, Game.INK)
			cursor.draw_string(Game.stencil, at, thing.label, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Game.PAPER)
	if player.fighting:
		cursor.draw_arc(p, 14, 0, TAU, 24, Game.PAPER, 6)
		cursor.draw_arc(p, 14, 0, TAU, 24, Game.RED, 3)
		cursor.draw_circle(p, 3, Game.RED)
	elif not level.talk_queue.is_empty() or not level.thing_at(level.pointer()).is_empty():
		cursor.draw_circle(p, 12, Game.PAPER)
		cursor.draw_arc(p, 12, 0, TAU, 24, Game.RED, 4)
	else:
		var way := (level.pointer() - (player.global_position + Vector2(0, -60))).normalized()
		var side := way.orthogonal()
		cursor.draw_colored_polygon(PackedVector2Array([p + way * 20, p - way * 12 + side * 14, p - way * 12 - side * 14]), Game.INK)
		cursor.draw_colored_polygon(PackedVector2Array([p + way * 14, p - way * 8 + side * 9, p - way * 8 - side * 9]), Game.PAPER)
