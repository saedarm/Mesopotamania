extends Level
## Level 2. Find out where Voss sends the crates.

const UP1 := 380.0       # second floor
const UP2 := 200.0       # third floor
const KITCHEN := 9000.0
const SUITE := 11000.0      # Voss's room

var nell: Person
var salma: Person
var voss: Person
var reyes: Person
var yusuf: Person
var basim: Person
var colin: Person
var ines: Person
var bo: Person
var hana: Person
var gus: Person
var generator: Node2D
var gate: StaticBody2D
var dark := ColorRect.new()


func _build() -> void:
	width = 7300
	song = "hotel"
	sky_top = Color("7f8fb0")
	nell = person("Nell", 1090, GROUND, {"shirt": Color("8c4f4a"), "skin": Color("e6b794"), "hair": "bun", "hair_color": Color("a4502a"), "face": "glasses",
		"mirror": "Do I really stand like that?"})
	clickable(nell, _talk_nell)
	salma = person("Salma", 1500, UP1, {"shirt": Color("7a5c86"), "trousers": Color("5a4564"), "hair": "scarf", "hair_color": Color("3f7a78"),
		"mirror": "That one needs ironing. So do you."})
	clickable(salma, _talk_salma)
	voss = person("Voss", 1960, UP2, {"outfit": "polo", "trousers": Color("c9b48a"), "skin": Color("e3b291"), "hair": "part", "hair_color": Color("c9a45a"), "face": "aviators",
		"mirror": "Handsome fellow. Do you invoice?"})
	clickable(voss, _talk_voss)
	reyes = person("Cpl. Reyes", 2520, GROUND, {"shirt": Color("b8a878"), "trousers": Color("93865f"), "skin": Color("a87148"), "outfit": "armor", "hat": "goggles", "facing": -1.0,
		"mirror": "If you're Reyes, then I'm off duty."})
	clickable(reyes, _talk_reyes)
	yusuf = person("Yusuf", 5150, GROUND, {"shirt": Color("f2ede0"), "trousers": Color("4f6a86"), "hair": "curly", "face": "stubble"})
	clickable(yusuf, _talk_yusuf, func(): return has("fight0") and not has("hurt"))
	colin = person("Colin", 1760, GROUND, {"shirt": Color("c9b48a"), "skin": Color("f0c8a4"), "hair_color": Color("8f8c86"), "wander": 80.0, "mirror": "I say. Snap."})
	clickable(colin, _talk_colin)
	bo = person("Bo", 2080, UP1, {"shirt": Color("3f4a5f"), "hat": "bandana", "skin": Color("74492c"), "face": "stubble", "mirror": "You're blocking my own light."})
	clickable(bo, _talk_bo)
	ines = person("Ines", 1380, UP2, {"shirt": Color("d9a13b"), "trousers": Color("3f3a34"), "skin": Color("c08a5e"), "hair": "bun", "wander": 60.0, "mirror": "Keep it. It's from the airport."})
	clickable(ines, _talk_ines)
	if not Game.story.get("karim_hurt", false):
		extra("Karim", 1000, GROUND, {"shirt": Color("f2ede0"), "trousers": Color("7a6a55"), "face": "beard", "mirror": "Then you carry the bread."}, "The soldier who waits! I bring bread here on Tuesdays.", [
			["Is it safe out back?", [["", "Three guards. One of them is my wife's cousin. I told him about you. Tonight he has a headache."], ["", "So. Two guards."]]],
			["How are you?", [["", "Alive. It is a good start to a Tuesday."]]],
		])
	else:
		extra("Rana", 1000, GROUND, {"shirt": Color("5f6a7a"), "trousers": Color("3f4a5f"), "hair": "scarf", "hair_color": Color("4a4a50"), "copyable": false}, "My brother Karim brings the bread. Today I bring the bread. Do you know why?", [
			["I'm sorry.", [["", "He will keep the leg. He asked me not to be angry. I am doing it for both of us.", "angry"]]],
			["Is it safe out back?", [["", "There are three guards. I hope they see you coming."]]],
		])
	# Outside
	generator = object("Generator", 690, GROUND, 96, 74, Color("b3703a"), _use_generator, func(): return not has("power"))
	ledge(330, 380, 190, Color("a98f5e"))
	ledge(110, 200, 200, Color("a98f5e"))
	pickup("fuel", 170, 200, "Fuel. Somebody carried it up here to hide it. I respect the effort.")
	card(0, 40, GROUND, "Comb, bone. Two teeth missing. Still better than mine.")
	animals("cat", 500, GROUND)
	animals("pigeon", 250, 200, 2)
	# The hotel floors, with a rope down the empty elevator shaft
	ledge(860, UP1, 1520, Color("8f5b48"))
	ledge(860, UP2, 1520, Color("8f5b48"))
	add_rope(1250, UP2 - 12, GROUND)
	card(1, 2330, UP1, "Dog, bronze. Good dog.")
	card(2, 900, UP2, "Letter, clay. A complaint about bad copper. No reply on file.")
	prop("Notice board", 1795, 520, 190, 90, ["\"Today's briefing: everything is fine.\" Yesterday's is underneath. It's the same page.", "Somebody wrote \"define fine\" in pencil."])
	prop("Reception bell", 1265, 492, 60, 30, ["Ding. Nobody comes. Three reporters write it down."])
	prop("Washing machine", 1407, UP1, 74, 74, ["It's from 1974. It has seen everything and washed most of it."])
	door("Kitchen", 2200, GROUND, Vector2(KITCHEN + 190, GROUND), Color("8e8a7c"))
	# The kitchen
	room(KITCHEN, 1280)
	door("Lobby", KITCHEN + 90, GROUND, Vector2(2200, GROUND), Color("8e8a7c"))
	basim = person("Basim", KITCHEN + 640, GROUND, {"shirt": Color("fffdf8"), "trousers": Color("3f3a34"), "hat": "paper", "face": "mustache",
		"mirror": "Two of me. Finally, a full kitchen."})
	clickable(basim, _talk_basim)
	hana = person("Hana", KITCHEN + 980, GROUND, {"shirt": Color("8fb0b5"), "trousers": Color("4a4a50"), "hair": "scarf", "hair_color": Color("b23a2a"), "wander": 80.0, "mirror": "Then you peel the onions."})
	clickable(hana, _talk_hana)
	prop("Pot", KITCHEN + 800, 470, 80, 60, ["It's soup. I asked what kind. They said \"today\"."])
	prop("Fridge", KITCHEN + 1160, GROUND, 100, 190, ["Without power it's a cupboard with a grudge."])
	# Voss's room, off the third floor
	door("Room 301", 2330, UP2, Vector2(SUITE + 190, GROUND), Color("5a3626"), func(): return dressed_as("Voss"), "The floor waiter looks up. \"That is Mr. Voss's room. You are not Mr. Voss.\"")
	room(SUITE, 1280)
	door("Hallway", SUITE + 90, GROUND, Vector2(2330, UP2), Color("5a3626"))
	if not has("done_salma"):
		pickup("watch", SUITE + 1010, GROUND - 50, "An old man's watch, in a drawer full of other people's watches.")
	prop("Golf clubs", SUITE + 700, GROUND, 70, 130, ["There is no golf course. There is a driving range. It's the street."])
	prop("Invoice wall", SUITE + 480, 330, 200, 160, ["He frames them.", "One is for \"consulting on the invoice\"."])
	prop("Bed", SUITE + 880, GROUND, 180, 80, ["Real sheets. Salma's sheets. She'd want to know."])
	# The alley: sneak past the guards
	gate = barrier(2600)
	sneak_from = Vector2(2690, GROUND)
	for x in [2960, 3300, 3640]:
		add_hideout(x)
	add_guard(3010, 3250)
	add_guard(3420, 3800)
	if Game.story.get("karim_hurt", false):
		add_guard(3150, 3560)
	pickup("onion", 3560, GROUND, "A sack of onions, stamped \"rocks\".")
	# The loading yard, then Gus
	for x in [4310, 4630, 4950, 5270]:
		cover(x, 58, 68, Color("9a8a6a"))
	add_fight(4160, 4060, 5520, [[5040, 5360], [4720]], yusuf)
	add_fight(5640, 5560, 6640, [], null, func():
		var b := Forklift.new()
		b.target = player
		b.left = 5700.0
		b.right = 6540.0
		b.position = Vector2(6480, GROUND)
		return b)
	ledge(5960, 425, 170, Color("a47c58"))
	ledge(6260, 425, 170, Color("a47c58"))
	gus = person("Gus", 6560, GROUND, {"outfit": "polo", "trousers": Color("6a675c"), "skin": Color("c08a5e"), "hair": "buzz", "face": "mustache", "visible": false, "mirror": "You want the shift too?"})
	clickable(gus, _talk_gus, func(): return has("fight1"))
	object("Clipboard", 6800, GROUND, 50, 74, Color("f3ead2"), _read_manifest, func(): return has("fight1"))
	for spot in [Rect2(844, 40, 1552, GROUND - 40), Rect2(KITCHEN, 0, 1280, GROUND), Rect2(SUITE, 0, 1280, GROUND)]:
		var shade := dark if spot.position.x < 2000 else ColorRect.new()
		shade.color = Color(0.05, 0.07, 0.16, 0.5)
		shade.position = spot.position
		shade.size = spot.size
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shade.z_index = 5
		add_child(shade)
		shade.add_to_group("dark")
	talk([
		[player, "The Press Hotel. Every reporter in the city is here, because this is where the other reporters are."],
		[player, "Voss is in there somewhere. Someone must know him."],
	])


func _apply() -> void:
	if has("fight1"):
		gus.visible = true
	if has("gate"):
		open_wall(gate)
	if has("power"):
		for shade in get_tree().get_nodes_in_group("dark"):
			create_tween().tween_property(shade, "color:a", 0.0, 0.8)


func _paint_back(c: Node2D) -> void:
	road(c, Color("9a876b"))
	house(c, 60, 520, 470, Color("c8a57a"))
	for x in [118, 300, 338, 510]:
		c.draw_line(Vector2(x, GROUND), Vector2(x, 208 if x < 310 else 388), Game.INK, 6)
	c.draw_line(Vector2(118, GROUND), Vector2(300, 208), Color("6a5a3c"), 4)
	palm(c, 610, GROUND, 210)
	# Hotel, cut open so you can see the floors
	block(c, 840, 30, 1560, GROUND - 26, Color("b99b86"))
	block(c, 820, 10, 1600, 28, Color("8f5b48"))
	block(c, 1390, -62, 460, 72, Color("8f5b48"))
	words(c, 1424, -12, "PRESS HOTEL", 58, Game.PAPER)
	c.draw_rect(Rect2(844, 40, 1552, 160), Color("a8685c"))
	c.draw_rect(Rect2(844, 214, 1552, 166), Color("c9b48f"))
	c.draw_rect(Rect2(844, 394, 1552, 166), Color("c98f63"))
	block(c, 1206, 40, 88, 520, Color("4a3f3a"))
	for i in 7:
		if i not in [1, 5]:
			window(c, 920 + i * 220, 98, 46, 60, Color("394b66"))
			window(c, 960 + i * 220, 280, 40, 50, Color("56708a"))
	block(c, 1310, 492, 150, 68, Color("7a4b34"))
	words(c, 1320, 532, "RECEPTION", 22, Game.PAPER)
	block(c, 1700, 430, 190, 90, Color("f3ead2"))
	words(c, 1714, 462, "TODAY'S BRIEFING", 18)
	words(c, 1714, 490, "Everything is fine", 17, Game.RED)
	palm(c, 1560, GROUND, 88)
	for i in 5:
		block(c, 1610 + i * 62, 274, 42, 56, [Color("fffdf8"), Color("8fb0b5"), Color("fffdf8"), Color("d9b0a0"), Color("fffdf8")][i], 4)
	c.draw_line(Vector2(1590, 272), Vector2(1930, 272), Game.INK, 3)
	block(c, 1370, 306, 74, 74, Color("e9e6dc"), 6)
	c.draw_circle(Vector2(1407, 346), 24, Game.INK)
	c.draw_circle(Vector2(1407, 346), 18, Color("8fb0b5"))
	block(c, 2030, 136, 200, 64, Color("5a3626"))
	words(c, 2090, 178, "BAR", 30, Game.PAPER)
	for i in 7:
		block(c, 2044 + i * 26, 72, 14, 34, [Color("6b8f5a"), Color("b3703a"), Color("8fb0b5")][i % 3], 4)
	c.draw_line(Vector2(2034, 108), Vector2(2234, 108), Game.INK, 5)
	# The alley
	block(c, 2660, 90, 1330, GROUND - 86, Color("6f6a72"))
	block(c, 2644, 74, 1362, 24, Color("565260"))
	for i in 6:
		window(c, 2730 + i * 215, 210, 46, 54, Color("3f4458") if i % 3 else Color("e8c878"))
	for x in [3130, 3470]:
		block(c, x - 44, 470, 88, 90, Color("4f6a5a"), 5)
		block(c, x - 50, 458, 100, 16, Color("405849"), 3)
	c.draw_line(Vector2(2660, 330), Vector2(3990, 330), Color("4a4652"), 8)
	words(c, 3690, 420, "NO LOITERING", 24, Color("b8b4c0"))
	house(c, 4040, 420, 400, Color("b99f74"))
	house(c, 4500, 460, 440, Color("a98d68"))
	house(c, 5000, 480, 300, Color("c4a478"))
	# The warehouse where Gus works
	block(c, 5570, 130, 1070, GROUND - 126, Color("8f8a78"))
	block(c, 5556, 114, 1098, 24, Color("6a675c"))
	words(c, 5760, 210, "DRAY LOGISTICS: HEAVY ROCKS", 40, Color("5a5748"))
	for i in 4:
		block(c, 5620 + i * 265, 270, 190, 120, Color("7d7866"), 2)
		for k in 5:
			c.draw_line(Vector2(5620 + i * 265, 290 + k * 20), Vector2(5810 + i * 265, 290 + k * 20), Color("6a675c"), 3)
	truck(c, 6860, Color("4f6f7a"))
	_paint_suite(c)
	# Kitchen
	c.draw_rect(Rect2(KITCHEN - 700, -400, 2700, 1300), Color("4a3f3a"))
	c.draw_rect(Rect2(KITCHEN, 0, 1280, GROUND), Color("d8d3c2"))
	for i in 32:
		c.draw_line(Vector2(KITCHEN + i * 40, 250), Vector2(KITCHEN + i * 40, GROUND), Color("bdb8a6"), 2)
	for i in 8:
		c.draw_line(Vector2(KITCHEN, 250 + i * 40), Vector2(KITCHEN + 1280, 250 + i * 40), Color("bdb8a6"), 2)
	c.draw_rect(Rect2(KITCHEN, GROUND, 1280, 300), Color("8a7a68"))
	c.draw_line(Vector2(KITCHEN, GROUND), Vector2(KITCHEN + 1280, GROUND), Game.INK, 3)
	for i in 6:
		c.draw_line(Vector2(KITCHEN + 320 + i * 60, 180), Vector2(KITCHEN + 320 + i * 60, 210), Game.INK, 3)
		c.draw_circle(Vector2(KITCHEN + 320 + i * 60, 230), 23, Game.INK)
		c.draw_circle(Vector2(KITCHEN + 320 + i * 60, 230), 19, Color("b3703a") if i % 2 else Color("8e8a7c"))
	c.draw_line(Vector2(KITCHEN + 290, 180), Vector2(KITCHEN + 650, 180), Game.INK, 6)
	block(c, KITCHEN + 700, 470, 200, 90, Color("6a675c"))
	block(c, KITCHEN + 765, 416, 70, 54, Color("8e8a7c"), 8)
	block(c, KITCHEN + 1110, 370, 100, 190, Color("e9e6dc"), 6)
	c.draw_line(Vector2(KITCHEN + 1110, 440), Vector2(KITCHEN + 1210, 440), Game.INK, 3)


func _paint_suite(c: Node2D) -> void:
	c.draw_rect(Rect2(SUITE - 700, -400, 2700, 1300), Color("3a2a28"))
	c.draw_rect(Rect2(SUITE, 0, 1280, GROUND), Color("7d3f45"))
	for i in 16:
		c.draw_rect(Rect2(SUITE + i * 80, 0, 36, GROUND), Color("8a484e"))
	c.draw_rect(Rect2(SUITE, GROUND, 1280, 300), Color("5a3626"))
	c.draw_line(Vector2(SUITE, GROUND), Vector2(SUITE + 1280, GROUND), Game.INK, 3)
	for i in 6:
		block(c, SUITE + 390 + (i % 3) * 66, 180 + i / 3 * 76, 52, 62, Color("d9ae3f"), 2)
		block(c, SUITE + 397 + (i % 3) * 66, 187 + i / 3 * 76, 38, 48, Color("fffdf8"), 1)
	block(c, SUITE + 670, 470, 40, 90, Color("3f5f4a"), 8)
	for i in 3:
		c.draw_line(Vector2(SUITE + 680 + i * 10, 470), Vector2(SUITE + 670 + i * 18, 420), Game.INK, 4)
	block(c, SUITE + 780, 500, 190, 60, Color("fffdf8"), 8)
	block(c, SUITE + 780, 440, 26, 120, Color("5a3626"), 5)
	block(c, SUITE + 806, 484, 50, 26, Color("e9e2cf"), 8)
	block(c, SUITE + 985, 482, 60, 78, Color("5a3626"), 3)
	window(c, SUITE + 1120, 160, 80, 120, Color("394b66"))


func goal() -> String:
	if player.fighting: return "The crate stops bullets. Find another angle." if facing_boss() else "Clear the yard. Don't hit the driver in white."
	if has("fight1"): return "Find out where the trucks go."
	if has("fight0"): return "Follow the trucks."
	if has("gate"): return "Get down the alley without being seen."
	if has("served"): return "Get out through the loading dock."
	if has("met_nell"): return "Get Voss to talk."
	return "Find Voss."


func hint() -> String:
	if has("fight1"): return "Read the clipboard by the truck, past the warehouse."
	if has("fight0"): return "Keep going right."
	if has("gate"): return "Stand still in a dark doorway and they can't see you. When a guard stops right next to you, slip past him to the next doorway."
	if has("served"):
		if "note" in bag: return "Give Cpl. Reyes the note. Wear your armor."
		if not has("saw_tape"): return "Reyes needs a truck number. Bo films the trucks every night. Ines keeps his tapes, and she owes Colin a favor."
		return "Look at the tape in your bag, then tell Reyes the number."
	if "tray" in bag: return "Dressed as the waiter, use the tray on Voss in the bar upstairs."
	if "Waiter" in player.wardrobe: return "Put on the waiter's jacket and ask Basim in the kitchen for the drinks."
	if has("power"): return "Salma's machine is running again. Go and see her on the second floor."
	if "fuel" in bag: return "Use the fuel on the generator outside."
	if has("knows_jacket"): return "Look up, outside. The boys hid the fuel on the scaffolding."
	if has("met_nell"): return "The laundry is on the second floor. Climb the rope in the elevator shaft."
	return "Ask Nell, the reporter with the red hair, in the lobby."


# --- People ------------------------------------------------------------------

func _talk_nell() -> void:
	chat(nell, "Nell. Radio. You're either lost or a story.", [
		["Where can I find Voss?", [
			[nell, "Third floor bar. He's been there since the bar was a crater."],
			[nell, "He won't talk to a soldier. He won't talk to me. But he talks in front of waiters. He thinks they're furniture."],
			[nell, "The laundry's on the second floor. The elevator's a rope now. Leave the armor."],
		], func(): mark("met_nell")],
		["What does he do?", [[nell, "Logistics. It's from the Greek. It means \"nobody checks\"."]]],
		["Can I be a story?", [[nell, "\"Soldier Asks Question.\" I'll pitch it. Don't wait up.", "happy"]]],
	])


func _talk_salma() -> void:
	var topics := [["How long have you worked here?", [
		[salma, "Since the carpets were new. I have washed for ministers, inspectors and a very sad magician."],
		[salma, "My husband Jamil carried trays. His watch went missing the week the contractors came."],
	], func():
		if not "watch" in bag: favor("salma", "Salma's husband's watch went missing when the contractors moved in.")]]
	if has("done_salma"):
		topics = [["What time is it?", [[salma, "Ten past four. It is always ten past four. I like it that way.", "happy"]]]]
	if "Waiter" in player.wardrobe:
		topics.append(["Thank you for the jacket.", [[salma, "Do not spill on it. It has outlived three governments."]]])
	elif has("power"):
		topics.push_front(["The lights are back.", [
			[salma, "You did that? Here. It was Jamil's. He carried trays here for thirty years.", "happy"],
			[salma, "Stand up straight. Say \"sir\" as if it costs you nothing."],
		], func():
			player.wardrobe["Waiter"] = {"outfit": "waiter", "shirt": "fffdf8", "trousers": "2f2c2a", "hat": ""}
			player.wear("Waiter")
			mark("jacket")
			say("The waiter's jacket is under Clothes.", 5)])
	else:
		topics.push_front(["Could I borrow a waiter's jacket?", [
			[salma, "It is in the machine. The machine is locked until it finishes. It cannot finish without power."],
			[salma, "The generator is outside. The boys took the fuel so nobody would steal it. Now nobody can find it either."],
		], func(): mark("knows_jacket")])
	chat(salma, "No power, no washing. If you are a guest, I am sorry." if not has("power") else "Listen to that. A machine that works.", topics)


func _talk_colin() -> void:
	chat(colin, "Are you a source?", [
		["No.", [[colin, "Marvelous. \"A source denied being a source.\" That's page three."]]],
		["What are you working on?", [[colin, "Eight hundred words on the mood of the city."], [colin, "I'm hoping to go outside at some point."]]],
		["Do people do you favors?", [[colin, "Ines owes me one. I lent her a battery in Kosovo. She said, \"Colin, anything in my bag is yours.\" I've never asked."]]],
	])


func _talk_bo() -> void:
	chat(bo, "Don't walk in front of the camera. It's not on. It's a principle.", [
		["Did you film any trucks?", [[bo, "Every night, out back. Forty minutes of trucks. They said it needed a person crying in it."], [bo, "Ines has the tape. She's got all the tapes. She only gives them to people she owes."]]],
		["What's through the back?", [[bo, "An alley with two or three guys with flashlights. Doorways, though. Nobody ever checks a doorway."]]],
	])


func _talk_ines() -> void:
	if dressed_as("Colin"):
		chat(ines, "Colin. You look younger. Did you go outside?", [
			["About that battery...", [
				[ines, "Finally! Six years you've held that over me. What do you want?"],
				[player, "Bo's tape. The trucks."],
				[ines, "That's it? It's forty minutes of trucks. Take it. We're even."],
			], func():
				if not "tape" in bag: get_item("tape")],
		])
		return
	chat(ines, "If the lights come back, I'm filing in four minutes." if not has("power") else "Lights! Four minutes. Go away.", [
		["Do you know Voss?", [[ines, "He told me he was in rocks. I said geology? He said no, just rocks."]]],
		["Can I see Bo's tape?", [[ines, "I don't lend tapes. I repay debts. Do I owe you anything?"], [player, "No."], [ines, "Then no."]]],
	])


func _talk_hana() -> void:
	if has("done_hana"):
		chat(hana, "Onion soup. Onion eggs. Onion bread. They are weeping with joy. Or onions.", [])
		return
	chat(hana, "Four hundred reporters. One onion.", [
		["What do they eat?", [[hana, "Complaints. And eggs."]]],
		["Can I help?", [[hana, "Our onions came on Monday. The men out back took them. They were marked \"rocks\" by lunchtime."]], func(): favor("hana", "The guards in the alley took Hana's onions.")],
	])


func _talk_gus() -> void:
	chat(gus, "You shot my forklift. I named that forklift.", [
		["What was it called?", [[gus, "Forklift."]]],
		["Where do the crates go?", [[gus, "It's on the clipboard. Everything's on the clipboard. Mr. Voss loves a clipboard."]]],
	])


func _use_generator() -> void:
	chat(generator, "Empty. The sign says \"Do not remove fuel\". So that's what happened.", [])


func _talk_basim() -> void:
	var topics := [["What's good here?", [[basim, "Leaving."]]]]
	if player.outfit == "waiter" and not "tray" in bag and not has("served"):
		topics.push_front(["Drinks for Mr. Voss.", [
			[basim, "You are new. Good. The last one cried."],
			[basim, "Five glasses. He counts them. Bring back the tray."],
		], func(): get_item("tray")])
	elif player.outfit != "waiter":
		topics.push_front(["Could I take Mr. Voss his drinks?", [[basim, "In that? He would think it was a raid. Waiters only."]]])
	chat(basim, "If this is about the eggs, they were eggs when they left here.", topics)


func _talk_voss() -> void:
	if has("served"):
		chat(voss, "You're still here. Is there an olive problem?", [])
	elif player.outfit != "waiter":
		chat(voss, "I don't do interviews, inspections or eye contact. Send a waiter up, would you?", [
			["I have some questions about a museum.", [[voss, "Lovely places. Very poor locks."]]],
			["Which room is yours?", [[voss, "301. The staff know me by the shirt. Nobody looks at a face anymore. It's wonderful."]]],
		])
	else:
		chat(voss, "Finally. Where's my tray?", [
			["Right away, sir.", [[voss, "Kitchen's downstairs. I'm told the kitchen's always downstairs."]]],
		])


func _served(won: bool) -> void:
	if not won:
		talk([[voss, "I ordered drinks, not weather."], [player, "I'll try that again, sir."]])
		return
	lose_item("tray")
	marks["served"] = true
	get_item("note")
	mark("served")
	talk([
		[voss, "So I told them, it's not stealing if there's an invoice."],
		[voss, "You. Take this note to the loading dock. The next truck goes to the palace, same as the others."],
		[player, "The palace, sir?"],
		[voss, "Great storage. Great pool. Go on, chop chop."],
	])


func _talk_reyes() -> void:
	if has("gate"):
		chat(reyes, "Dock's all yours. I'm on break until somebody writes down when it ends.", [])
		return
	if has("note_ok"):
		var wrong := func(): talk([[reyes, "There's no such truck. Or there is and it's in Kuwait. Try again."]], _chat_on)
		var topics := []
		for number in ["7", "11", "17", "71"]:
			topics.append(["Truck %s." % number, [[player, "Truck %s." % number]], _right_truck if number == "17" else wrong])
		chat(reyes, "Note says \"the next truck\". Which one is that? I need a number for the box.", topics)
		return
	chat(reyes, "Dock's closed unless you've got a delivery note.", [
		["Who made that rule?", [[reyes, "I don't know. I've been looking for him."]]],
		["What's out there?", [[reyes, "An alley with some private security. Then a yard with worse. And a driver in a white shirt who can't leave. Mind him."]]],
	])


func _right_truck() -> void:
	if not "tape" in bag:
		talk([[reyes, "Lucky guess? I can't write \"lucky guess\". Show me something with that truck on it."]], _chat_on)
		return
	marks["saw_tape"] = true
	talk([
		[reyes, "Seventeen. That's the heavy one. You've done your homework."],
		[reyes, "Go ahead. Take it slow in the alley. Those guys don't work for us and they don't ask twice."],
	], func(): mark("gate"))


func _talk_yusuf() -> void:
	chat(yusuf, "I drive. I do not ask. Today I should have asked.", [
		["Where do the trucks go?", [[yusuf, "Six this week, all to the palace. The rocks were very heavy and very well wrapped."]]],
		["Can you get home?", [[yusuf, "It is four streets. Yesterday it took six hours."]]],
	])


func give(item: String, who: Node2D) -> bool:
	if who == salma and item == "watch":
		lose_item("watch")
		talk([[salma, "Where did you... no. I know where."], [salma, "Ten past four. That is when he always came home.", "happy"]], func(): favor_done("salma"))
		return true
	if who == hana and item == "onion":
		lose_item("onion")
		talk([[hana, "Basim! BASIM! ONIONS!", "happy"], [hana, "You will eat here free until you die. Of onions, probably."]], func(): favor_done("hana"))
		return true
	if who == reyes and item == "tape":
		marks["saw_tape"] = true
		talk([[reyes, "I'm not watching forty minutes of trucks. Just tell me the number."]], _chat_on)
		return true
	if who == generator and item == "fuel":
		lose_item("fuel")
		Game.play("stamp")
		mark("power")
		talk([[player, "Lights. Somewhere upstairs a hundred reporters just found an outlet.", "happy"]])
		return true
	if who == voss and item == "tray":
		if player.outfit != "waiter":
			talk([[voss, "Why is a soldier holding my drinks? No. Wrong. Again."]])
		else:
			play_mini(preload("res://minigames/mini_tray.gd"), "Cross the bar", "Move the mouse toward the side that's dropping to lift it. Keep three glasses.", _served)
		return true
	if who == reyes and item == "note":
		if not player.heavy():
			talk([[reyes, "Nice note. Come back in armor. Somebody out there's been shooting at the trucks."]], _chat_on)
		else:
			lose_item("note")
			mark("note_ok")
			talk([[reyes, "Signed by Voss. Huh. He spelled \"palace\" with two Ls. Okay, that's half of it."]], _chat_on)
		return true
	return false


func fight_won(index: int) -> void:
	if index == 1:
		gus.position.x = clampf(fights.boss.position.x + 120, 5700, 6600)


func _read_manifest() -> void:
	var lines := [
		[player, "\"Assorted rocks, forty crates. Deliver to the palace. Bill the army.\""],
		[player, "We've been paying him for the gas.", "angry"],
	]
	if has("hurt"):
		lines.append([player, "And here comes a jeep. No driver. I guess I'm driving and ducking."])
	else:
		lines.append([yusuf, "Soldier! Get on the back! They have a jeep!"])
	talk(lines, _chase)


func _chase() -> void:
	var game := play_mini(preload("res://minigames/mini_chase.gd"), "Truck 17", "W or Space jumps. S ducks. Hold on until the palace road." if not has("hurt") else "W or Space jumps. S ducks. Without Yusuf at the wheel it's a rough ride.", func(won):
		if won: finish()
		else: talk([[player, "Off the back of a truck. That's a form I don't want to fill in. Again."]]))
	game.rough = has("hurt")


func remember() -> void:
	Game.story["yusuf_hurt"] = has("hurt")


func ending() -> String:
	var line := "Yusuf draws you a map of the palace on the back of a parking ticket."
	if has("hurt"):
		line = "Yusuf was hit by your fire. You leave his truck by the road with the keys in it."
	return "You jump off truck 17 at the palace road. Nell runs the story. It is cut to one line, under the weather.\n\n%s\n\nSalma asks for the jacket back. She checks the sleeves, then tells you to keep it one more day." % line
