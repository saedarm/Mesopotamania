extends Level
## Training. Each sign teaches one thing, and each gate needs it.

var dunn: Person
var ramos: Person
var pike: Person
var ames: Person
var ply: Person
var gate_a: StaticBody2D
var gate_b: StaticBody2D


func _build() -> void:
	width = 4700
	sky_top = Color("9cc0c8")
	dunn = person("Sgt. Dunn", 1120, GROUND, {"shirt": Color("b8a878"), "trousers": Color("93865f"), "skin": Color("74492c"), "hair": "bun", "hat": "cap", "mirror": "Do I look like I need two of me?"})
	clickable(dunn, _talk_dunn)
	ramos = extra("Ramos", 2060, GROUND, {"shirt": Color("fffdf8"), "trousers": Color("5a5f68"), "skin": Color("b57d52"), "hat": "paper", "face": "mustache", "mirror": "Great, you're on dishes."}, "Private Ramos, cook. Nobody ever stops the cook.", [
		["Why not?", [["", "Would you stop the cook? Go on, copy the outfit. Everybody does. It's in the choices right here."]]],
		["What's for lunch?", [["", "It's brown. Yesterday's was also brown, but this is a different brown."]]],
	])
	pike = person("Pvt. Pike", 2370, GROUND, {"shirt": Color("b8a878"), "trousers": Color("93865f"), "outfit": "armor", "hat": "helmet", "facing": -1.0, "mirror": "Nice helmet."})
	clickable(pike, _talk_pike)
	ames = person("Capt. Ames", 4420, GROUND, {"shirt": Color("b8a878"), "trousers": Color("93865f"), "skin": Color("f0c8a4"), "hat": "cap", "hair_color": Color("8f8c86"), "facing": -1.0, "mirror": "At ease, me."})
	clickable(ames, _talk_ames)
	ply = person("Plywood man", 3860, GROUND, {"shirt": Color("fffdf8"), "trousers": Color("a47c58"), "skin": Color("d6b483"), "hair": "none"})
	cover(820, 46, 40, Color("c4b283"))
	ledge(1400, 385, 200, Color("8a6d4b"))
	ledge(1620, 205, 190, Color("8a6d4b"))
	pickup("clipboard", 1740, 205, "Sergeant Dunn's clipboard. It was filed under \"up\".")
	gate_a = barrier(1920)
	gate_b = barrier(2450)
	_solid(2800, 280, 60, 280).add_child(_panel_node(0, 0, 60, 280, Color("a99a72")))
	ledge(2700, 268, 200, Color("8a6d4b"))
	add_rope(2735, 256, GROUND)
	for x in [3330, 3640]:
		cover(x)
	add_fight(3180, 3080, 4250, [[3730], [3730, 4050]], ply)
	animals("cat", 600, GROUND)
	animals("pigeon", 1480, 385, 2)
	talk([
		[player, "Specialist %s, supply. I signed up to count things." % Game.look.name],
		[player, "Click to keep talking. I'm not going anywhere until you do."],
	])


func _apply() -> void:
	if has("gate_a"): open_wall(gate_a)
	if has("gate_b"): open_wall(gate_b)


func _board(c: Node2D, x: float, title: String, line: String) -> void:
	c.draw_line(Vector2(x + 30, 470), Vector2(x + 30, GROUND), Game.INK, 7)
	c.draw_line(Vector2(x + 250, 470), Vector2(x + 250, GROUND), Game.INK, 7)
	block(c, x, 390, 280, 92, Game.PAPER, 4)
	words(c, x + 14, 426, title, 24, Game.RED)
	c.draw_string(ThemeDB.fallback_font, Vector2(x + 14, 460), line, HORIZONTAL_ALIGNMENT_LEFT, 256, 17, Game.INK)


func _paint_back(c: Node2D) -> void:
	road(c, Color("b8a072"))
	for x in [120, 940, 1980, 4260]:      # tents
		c.draw_colored_polygon(PackedVector2Array([Vector2(x - 20, GROUND), Vector2(x + 160, 330), Vector2(x + 340, GROUND)]), Game.INK)
		c.draw_colored_polygon(PackedVector2Array([Vector2(x - 12, GROUND - 3), Vector2(x + 160, 337), Vector2(x + 332, GROUND - 3)]), Color("8a8a5e"))
		c.draw_colored_polygon(PackedVector2Array([Vector2(x + 110, GROUND - 3), Vector2(x + 160, 400), Vector2(x + 210, GROUND - 3)]), Color("4a4a34"))
	block(c, 1390, 200, 430, 360, Color("c9b98a"))      # storage racks
	for y in [270, 340, 450, 510]:
		for i in 5:
			block(c, 1412 + i * 80, y, 58, 40, [Color("a47c58"), Color("7a7d55"), Color("8f8a78")][(i + int(y)) % 3], 3)
	_board(c, 470, "RUN", "Hold the mouse to one side.")
	_board(c, 1180, "TALK", "Click someone. Pick a question.")
	_board(c, 1600, "CLIMB", "No armor. Point high to jump.")
	_board(c, 2140, "COPY CLOTHES", "Click someone, take their look.")
	_board(c, 2500, "ROPES", "Hold the mouse above you.")
	_board(c, 2900, "NEXT: PAINTBALL", "A/D moves. S ducks. Click fires.")
	words(c, 3500, 380, "SAFE LANE", 40, Color("a08a5a"))
	truck(c, 3980, Color("7a7d55"))


func goal() -> String:
	if player.fighting: return "Paintball. Duck when you see the red line. Leave the plywood man alone."
	if has("fight0"): return "Report to Capt. Ames."
	if has("gate_b"): return "Climb the rope over the wall."
	if has("gate_a"): return "Get past Private Pike."
	if "clipboard" in bag: return "Give Sgt. Dunn her clipboard."
	if has("met_dunn"): return "Get the clipboard off the top shelf."
	return "Hold the mouse to run. Click Sgt. Dunn."


func hint() -> String:
	if has("fight0"): return "Captain Ames is at the end of the road, to the right."
	if has("gate_b"): return "Take your armor off. Stand by the rope, then hold the mouse above your head."
	if has("gate_a"): return "Pike never stops the cook. Click Ramos and choose \"Copy these clothes\", then talk to Pike."
	if "clipboard" in bag: return "Click Dunn, choose \"Use something from your bag\", then pick the clipboard."
	if has("met_dunn"): return "Click \"No armor\" at the top. Then hold the mouse above the shelves to jump up them."
	return "Hold the mouse button down to the right of your soldier. Then click on Sgt. Dunn."


func _talk_dunn() -> void:
	if has("gate_a"):
		chat(dunn, "You're cleared. Go see the cook.", [])
		return
	chat(dunn, "You're the new supply clerk. I'm Dunn. Pick a question. You can ask them all, I'm not busy.", [
		["What do I do?", [
			[dunn, "Get my clipboard. It's on the top shelf over there."],
			[dunn, "You can't climb in armor. Buttons are at the top of the screen. Armor on, armor off."],
			[dunn, "Then come back, click me, and use it from your bag."],
		], func(): mark("met_dunn")],
		["What if I get stuck?", [[dunn, "There's a Hint button up there. There's no shame in it. There's a little shame in it."]]],
		["Is this dangerous?", [[dunn, "You're guarding a museum. What's going to happen, a vase looks at you?"]]],
	])


func _talk_pike() -> void:
	if has("gate_b"):
		chat(pike, "Keep moving, chef.", [])
	elif dressed_as("Ramos"):
		chat(pike, "Chef! Go right through. Is it brown again?", [
			["It's brown.", [[pike, "Yes!"]], func(): mark("gate_b")],
		])
	else:
		chat(pike, "Kitchen staff only past here. Don't ask me why there's a kitchen checkpoint.", [
			["How do you know who's kitchen staff?", [[pike, "The hat."]]],
		])


func _talk_ames() -> void:
	chat(ames, "Specialist. You shot four people with paint%s." % (" and one piece of plywood" if has("hurt") else ""), [
		["What are my orders?", [
			[ames, "The museum in Baghdad. Stand in front of it. Look like you mean it."],
			[player, "For how long, sir?"],
			[ames, "Until somebody remembers you're there."],
		], finish],
		["Who's been guarding it so far?", [[ames, "That's an excellent question and I'd like you to never ask it again."]]],
	])


func give(item: String, who: Node2D) -> bool:
	if who == dunn and item == "clipboard":
		lose_item("clipboard")
		talk([[dunn, "There she is. You climb like a clerk, but you climb.", "happy"], [dunn, "Next one's trickier. Pike won't let you by. Not looking like that."]], func(): mark("gate_a"))
		return true
	return false


func fight_won(_index: int) -> void:
	talk([[player, "I think I shot somebody in the clipboard."]])


func ending() -> String:
	var line := "You did not shoot the plywood man. That will matter more than it sounds."
	if has("hurt"):
		line = "You shot the plywood man. Out there the people in white shirts are real, and others will remember."
	return "You can run, climb, dress up as a cook and duck. In the supply corps that's called overqualified.\n\n%s" % line
