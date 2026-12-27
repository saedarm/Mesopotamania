extends Level
## Level 3. Open the vault, then stop Voss.

const BALCONY := 380.0
const CODE := [4, 3, 6]          # lions, lamps, palms. The hall below really has this many.
const CELLAR := 7000.0
const VAULT := 9500.0
const LEDGE := 200.0             # the dry ledge in the cellar

var dobbs: Person
var tanner: Person
var abbas: Person
var clerk: Person
var kyle: Person
var voss: Person
var desk: Node2D
var gate: StaticBody2D
var digits := [0, 0, 0]


func _build() -> void:
	width = 5400
	sky_top = Color("5c5f8f")
	sky_low = Color("f0b083")
	haze = Color("b98a7c")
	# Outside
	dobbs = person("Dobbs", 960, GROUND, {"outfit": "polo", "trousers": Color("c9b48a"), "skin": Color("e6b794"), "hair": "buzz", "hair_color": Color("8a5a34"), "face": "stubble", "facing": -1.0,
		"mirror": "Hey. Nice shirt."})
	clickable(dobbs, _talk_dobbs)
	tanner = person("Tanner", 250, GROUND, {"outfit": "polo", "trousers": Color("8f7f5a"), "skin": Color("f0c8a4"), "hair": "short", "hair_color": Color("c9a45a"), "asleep": true, "sitting": true,
		"mirror": "Zzz. Tell them I'm in the meeting. Zzz."})
	clickable(tanner, _talk_tanner)
	if Game.story.get("yusuf_hurt", false):
		extra("Farid", 90, GROUND, {"shirt": Color("6a5a4a"), "face": "stubble"}, "You came in my brother Yusuf's truck. He did not lend it to you.", [
			["Is he all right?", [["", "He is in a bed next to a man with your army's boot on his foot. They have the same doctor. They play cards.", "angry"]]],
			["I could use some help.", [["", "Yes. I imagine you could."]]],
		])
	else:
		extra("Yusuf", 90, GROUND, {"shirt": Color("f2ede0"), "trousers": Color("4f6a86"), "hair": "curly", "face": "stubble", "mirror": "I look like a man with a good truck."}, "I know two of the men in the yard. I am going to tell them their cars are being towed.", [
			["Will that work?", [["", "They parked on the pool. Of course it will work.", "happy"]]],
			["Thank you.", [["", "You waited for me to get down. Not everyone waits."]]],
		])
	mattress(420, GROUND, 400)
	ledge(520, 220, 250, Color("d9c39a"))
	pickup("badge", 690, 220, "A contractor's badge. The photo is just a thumb.")
	card(0, 750, 220, "Lion, stone. The other four are downstairs.")
	animals("pigeon", 560, 220, 2)
	gate = barrier(1050)
	# The hall
	abbas = person("Abbas", 1400, GROUND, {"shirt": Color("fffdf8"), "trousers": Color("4a4a50"), "hair_color": Color("8f8c86"), "face": "beard",
		"mirror": "Now you must learn to cook."})
	clickable(abbas, _talk_abbas)
	kyle = person("Kyle", 1960, GROUND, {"outfit": "polo", "trousers": Color("6a675c"), "skin": Color("dca77c"), "hair": "curly", "hair_color": Color("5b3a24"), "mirror": "Bro. Twins."})
	clickable(kyle, _talk_kyle)
	ledge(1760, BALCONY, 420, Color("d9ae3f"))
	add_rope(1800, BALCONY - 12, GROUND)
	card(1, 2130, BALCONY, "Lute, gold. Has never been in tune.")
	prop("Portrait", 2100, 330, 110, 130, ["The old owner. Someone's drawn sunglasses on him. They suit him."])
	prop("Gold tap", 1590, GROUND, 40, 50, ["It's a gold tap. In the hall. There's no sink."])
	door("Cellar", 2040, GROUND, Vector2(CELLAR + 150, LEDGE), Color("5a4a3a"), func(): return has("cellar"), "\"Kitchen staff only, bro. It's an insurance thing.\"")
	wall(2740)
	door("Vault", 2690, GROUND, Vector2(VAULT + 190, GROUND), Color("8e8a7c"), func(): return has("vault"), "Locked. There's a keypad next to it.")
	var pad := object("Keypad", 2590, GROUND - 60, 36, 48, Color("3f423a"), _use_keypad, func(): return not has("vault"))
	things[-1].size = Vector2(60, 90)
	things[-1].floor = GROUND
	pad.z_index = 1
	_build_cellar()
	_build_vault()
	# Fight one: the storeroom yard
	for x in [3060, 3390, 3720]:
		cover(x, 62, 68, Color("b08a55"))
	# If Yusuf is around, he gets rid of the second wave
	add_fight(2900, 2770, 4010, [[3480, 3810], [3480, 3810]] if Game.story.get("yusuf_hurt", false) else [[3480, 3810]])
	# Fight two: the cart
	add_fight(4100, 4030, 5330, [], null, func():
		var b := Cart.new()
		b.left = 4240.0
		b.right = 5180.0
		b.position = Vector2(5180, GROUND)
		return b)
	ledge(4560, 410, 260, Color("d9ae3f"))
	voss = person("Voss", 4600, GROUND, {"outfit": "polo", "trousers": Color("c9b48a"), "skin": Color("e3b291"), "hair": "part", "hair_color": Color("c9a45a"), "face": "aviators", "visible": false})
	clickable(voss, _talk_voss, func(): return has("fight1"))
	talk([
		[player, "The palace. Eleven pages of stolen things and one man who signed for them."],
		[player, "First I need to look like I'm being paid too much."],
	])


func _build_cellar() -> void:
	room(CELLAR, 1500)
	_solid(CELLAR, LEDGE, 260, 500).add_child(_panel_node(0, 0, 260, 500, Color("6f6a62")))
	door("Upstairs", CELLAR + 70, LEDGE, Vector2(2040, GROUND), Color("5a4a3a"))
	add_water(Rect2(CELLAR + 260, 262, 1240, 300))
	# Two walls to swim around: over the first, under the second
	_solid(CELLAR + 560, 380, 44, 180).add_child(_panel_node(0, 0, 44, 180, Color("6f6a62")))
	_solid(CELLAR + 900, 0, 44, 370).add_child(_panel_node(0, 0, 44, 370, Color("6f6a62")))
	pickup("knives", CELLAR + 1340, GROUND, "Kitchen knives, rolled in leather. Every handle is worn to the same hand.")
	pickup("stick", CELLAR + 480, GROUND, "A USB stick. Waterproof, unlike the slides.")
	card(2, CELLAR + 740, GROUND, "Fish hook. Four thousand years old. Still works. Ask my thumb.")
	prop("Wine rack", CELLAR + 1180, GROUND, 160, 130, ["Empty bottles, sorted by year. Somebody was very organized about it."])


func _build_vault() -> void:
	room(VAULT, 1400)
	door("Hall", VAULT + 90, GROUND, Vector2(2690, GROUND), Color("8e8a7c"))
	clerk = person("Pemberton", VAULT + 700, GROUND, {"shirt": Color("dfe6e6"), "trousers": Color("4a4a50"), "skin": Color("f0c8a4"), "hair": "none", "face": "glasses",
		"mirror": "Oh, thank goodness. Can you do Tuesdays?"})
	clickable(clerk, _talk_clerk)
	desk = Node2D.new()
	desk.position = Vector2(VAULT + 420, GROUND)
	add_child(desk)
	clickable(desk, _use_desk, Callable(), Vector2(150, 90), "Voss's desk")
	prop("Shelves", VAULT + 1000, GROUND, 260, 300, ["Lion hunt, ivory. Copper bird. Gold lute. Every page of Hadi's list, with price stickers.", "One of the stickers says \"rock, fancy\"."])
	door("Loading yard", VAULT + 1290, GROUND, Vector2(2850, GROUND), Color("7a4b34"), func(): return has("released"), "Pemberton clears his throat. \"Release form, please.\"")


func _apply() -> void:
	if has("done_tanner"):
		tanner.asleep = false
		tanner.sitting = false
	if has("gate"):
		open_wall(gate)
	if has("fight1"):
		voss.visible = true


func _paint_back(c: Node2D) -> void:
	road(c, Color("a3856a"))
	palm(c, 130, GROUND, 250)
	palm(c, 300, GROUND, 190)
	block(c, 520, 234, 560, GROUND - 230, Color("d9b98a"))
	for i in 7:
		block(c, 516 + i * 82, 204 if i > 2 else 234, 44, 34, Color("d9b98a"))
	words(c, 800, 380, "DRAY LOGISTICS", 26)
	words(c, 800, 408, "Staff only. You know who you are.", 17, Game.RED)
	# Hall
	block(c, 1110, -40, 1700, GROUND + 44, Color("e9d7b4"))
	block(c, 1090, -70, 1740, 34, Color("d9ae3f"))
	c.draw_rect(Rect2(1114, 500, 1692, 60), Color("a8685c"))
	for i in 9:
		block(c, 1150 + i * 190, -34, 34, 594, Color("f6ead0"))
		block(c, 1142 + i * 190, -34, 50, 16, Color("d9ae3f"))
	for x in [1300, 1680, 2440]:
		_lamp(c, x)
	for x in [1540, 1720, 2260, 2480]:
		_lion(c, x)
	for x in [1230, 1480, 1630, 1940, 2370, 2560]:
		palm(c, x, GROUND, 96)
		block(c, x - 20, GROUND - 30, 42, 30, Color("3f688f"), 4)
	# Yard
	block(c, 2830, 210, 1190, GROUND - 206, Color("c4a078"))
	block(c, 2810, 194, 1230, 24, Color("a47c58"))
	for i in 5:
		window(c, 2920 + i * 230, 300, 50, 56, Color("5a4a5f"))
	words(c, 3220, 268, "ASSORTED ROCKS", 40, Color("7a4b34"))
	# Drive
	for i in 6:
		palm(c, 4180 + i * 210, GROUND, 210)
	block(c, 4480, 478, 420, 82, Color("e9e2cf"), 10)
	c.draw_rect(Rect2(4492, 490, 396, 20), Color("6fb0b8"))
	words(c, 4610, 545, "NO DIVING", 24, Game.RED)
	# Hall details
	block(c, 2050, 200, 100, 126, Color("d9ae3f"))
	block(c, 2060, 210, 80, 106, Color("7d8f8a"))
	block(c, 2078, 236, 44, 44, Color("c08a5e"), 9)
	block(c, 2080, 248, 18, 12, Game.INK, 3)
	block(c, 2102, 248, 18, 12, Game.INK, 3)
	block(c, 2070, 282, 60, 34, Color("5d6142"))
	c.draw_polyline(PackedVector2Array([Vector2(1582, 560), Vector2(1582, 524), Vector2(1604, 524), Vector2(1604, 536)]), Game.INK, 12)
	c.draw_polyline(PackedVector2Array([Vector2(1582, 560), Vector2(1582, 524), Vector2(1604, 524), Vector2(1604, 536)]), Color("d9ae3f"), 7)
	_paint_cellar(c)
	_paint_vault(c)


func _paint_cellar(c: Node2D) -> void:
	c.draw_rect(Rect2(CELLAR - 700, -400, 2900, 1300), Color("3a3834"))
	c.draw_rect(Rect2(CELLAR, 0, 1500, GROUND), Color("8a8578"))
	for r in 9:
		for i in 13:
			c.draw_rect(Rect2(CELLAR + i * 120 + (r % 2) * 60, r * 62, 112, 55), Color("7f7a6d") if (r + i) % 3 else Color("959081"))
	c.draw_rect(Rect2(CELLAR, GROUND, 1500, 300), Color("4f4b44"))
	c.draw_line(Vector2(CELLAR, GROUND), Vector2(CELLAR + 1500, GROUND), Game.INK, 3)
	block(c, CELLAR + 1100, 430, 160, 130, Color("6b4a34"))
	for i in 12:
		c.draw_circle(Vector2(CELLAR + 1122 + (i % 4) * 38, 455 + i / 4 * 38), 12, Color("3f5f4a"))
	c.draw_line(Vector2(CELLAR + 260, 90), Vector2(CELLAR + 1500, 90), Game.INK, 24)
	c.draw_line(Vector2(CELLAR + 260, 90), Vector2(CELLAR + 1500, 90), Color("b3703a"), 17)
	for i in 5:
		c.draw_line(Vector2(CELLAR + 690 + i * 7, 100), Vector2(CELLAR + 670 + i * 16, 262), Color("9fc4c9"), 4)
	for i in 3:
		c.draw_circle(Vector2(CELLAR + 380 + i * 430, 40), 20, Color("fff6c2"))


func _paint_vault(c: Node2D) -> void:
	c.draw_rect(Rect2(VAULT - 700, -400, 2800, 1300), Color("3f423a"))
	c.draw_rect(Rect2(VAULT, 0, 1400, GROUND), Color("a9a490"))
	for i in 8:
		c.draw_line(Vector2(VAULT + i * 200, 0), Vector2(VAULT + i * 200, GROUND), Color("8e8a7c"), 5)
	c.draw_rect(Rect2(VAULT, GROUND, 1400, 300), Color("6a675c"))
	c.draw_line(Vector2(VAULT, GROUND), Vector2(VAULT + 1400, GROUND), Game.INK, 3)
	block(c, VAULT + 340, 494, 160, 66, Color("7a4b34"))
	block(c, VAULT + 368, 482, 60, 12, Color("fffdf8"), 1)
	block(c, VAULT + 448, 452, 26, 42, Color("d9ae3f"), 6)
	for r in 4:
		block(c, VAULT + 860, 250 + r * 82, 330, 14, Color("6b4a34"), 2)
		for i in 5:
			var color: Color = [Color("d9ae3f"), Color("b3703a"), Color("3f688f"), Color("d6c090"), Color("8a6a5a")][(i * 2 + r) % 5]
			var h := 34.0 + (i * 13 + r * 7) % 22
			block(c, VAULT + 876 + i * 62, 250 + r * 82 - h, 40, h, color, [4, 14, 8][(i + r) % 3])
	for i in 3:
		block(c, VAULT + 560 + i * 24, 500 - i * 0, 20, 60, Color("b08a55"), 2)
	words(c, VAULT + 880, 190, "ROCKS A TO Z", 36, Game.PAPER)


func _lamp(c: Node2D, x: float) -> void:
	c.draw_line(Vector2(x, -36), Vector2(x, 210), Game.INK, 4)
	c.draw_arc(Vector2(x, 190), 52, 0, PI, 20, Game.INK, 12)
	c.draw_arc(Vector2(x, 190), 52, 0, PI, 20, Color("d9ae3f"), 7)
	for i in 5:
		c.draw_circle(Vector2(x - 52 + i * 26, 184), 10, Game.INK)
		c.draw_circle(Vector2(x - 52 + i * 26, 184), 8, Color("fff6c2"))


func _lion(c: Node2D, x: float) -> void:
	var stone := Color("c9b48f")
	block(c, x - 42, GROUND - 34, 84, 34, Color("a8685c"))
	block(c, x - 34, GROUND - 78, 56, 46, stone, 12)
	c.draw_line(Vector2(x - 32, GROUND - 44), Vector2(x - 48, GROUND - 78), Game.INK, 6)
	c.draw_circle(Vector2(x + 18, GROUND - 88), 27, Game.INK)
	c.draw_circle(Vector2(x + 18, GROUND - 88), 24, stone.darkened(0.2))
	c.draw_circle(Vector2(x + 21, GROUND - 87), 15, stone)
	c.draw_circle(Vector2(x + 17, GROUND - 90), 2.5, Game.INK)
	c.draw_circle(Vector2(x + 27, GROUND - 90), 2.5, Game.INK)
	c.draw_line(Vector2(x + 18, GROUND - 81), Vector2(x + 27, GROUND - 81), Game.INK, 2)


func goal() -> String:
	if player.fighting: return "Stop Voss." if facing_boss() else "Clear the yard."
	if has("fight1"): return "Talk to Voss."
	if has("fight0"): return "Go after Voss."
	if has("released"): return "Get the crates out."
	if has("vault"): return "Get the crates released."
	if has("gate"): return "Get into the vault."
	return "Get into the palace."


func hint() -> String:
	if facing_boss(): return "Jump the cart when it charges. Bullets only hurt it when it stops."
	if has("fight0"): return "Keep going right."
	if has("released"): return "Go out through the door at the back of the vault."
	if "release" in bag: return "Give Pemberton the signed form."
	if "blank" in bag: return "The form needs Voss's signature. His desk is covered in them."
	if has("vault"): return "Talk to Pemberton, the clerk in the vault."
	if has("order"): return "Count the hall between the gate and the vault: lions, then lamps, then palms. Use the keypad."
	if "knives" in bag: return "Give Abbas his knives."
	if has("cellar"): return "The knives are at the far end of the flooded cellar. Swim over the first wall and under the second."
	if has("met_abbas"): return "Kyle only lets kitchen staff into the cellar. Who dresses like kitchen staff?"
	if has("gate"): return "Talk to Abbas, the old cook."
	if "badge" in bag: return "Copy a contractor's clothes, then show Dobbs the badge."
	return "You need a contractor's shirt and a badge. Tanner has one and talks in his sleep about the other."


# --- People ------------------------------------------------------------------

func _talk_tanner() -> void:
	if has("done_tanner"):
		chat(tanner, "I'm up! I'm up. I'm billing this as a meeting.", [])
	elif dressed_as("Dobbs"):
		chat(tanner, "Zzz... Dobbs? Oh no. Dobbs!", [
			["Rise and shine, Tanner.", [[tanner, "I wasn't sleeping! I was guarding with my ears!"], [tanner, "Don't tell Voss. My daughter's birthday is Friday. I need this shift to end."], [player, "Shift's over. Go home, Tanner."], [tanner, "Really? You're all right, Dobbs.", "happy"]], func():
				tanner.asleep = false
				tanner.sitting = false
				favor_done("tanner")],
		])
	else:
		chat(tanner, "Zzz. Billable. Zzz.", [
			["Excuse me?", [[tanner, "Zzz. Badge is on the wall. Zzz. Mattress is for the wall. Zzz."]]],
			["Wake up!", [[tanner, "Zzz. Only getting up for Dobbs. Zzz. Friday. Zzz."]], func(): favor("tanner", "Tanner will only wake up for Dobbs.")],
		])


func _talk_kyle() -> void:
	if dressed_as("Abbas"):
		chat(kyle, "Oh, hey, chef. You need the cellar?", [
			["Yes. For the... soup.", [[kyle, "Soup's in the cellar? That's so old school. Go ahead, chef. It's a little wet."]], func(): mark("cellar")],
		])
		return
	var topics := [
		["What are the rocks for?", [[kyle, "Import. Export. One of those. I do the slides."]]],
		["Is the cellar open?", [[kyle, "Technically it's a pool now. A pipe burst. It's a wellness amenity."], [kyle, "But it's kitchen staff only. White shirt, that whole vibe."]]],
	]
	if not has("done_kyle"):
		topics.append(["How are the slides going?", [[kyle, "Bro. I dropped the stick in the cellar. Nine versions. I present to Mr. Voss at five. I might cry."]], func(): favor("kyle", "Kyle dropped his slides in the cellar.")])
	chat(kyle, "Bro, are you in rocks too?" if not has("done_kyle") else "Version ten has a fade. You changed my life, bro.", topics)


func _talk_dobbs() -> void:
	if has("gate"):
		chat(dobbs, "Have a good one, Thumb.", [])
		return
	chat(dobbs, "Contractors only. This is a secure facility.", [
		["Secured from who?", [[dobbs, "Whoever's not a contractor. It's in the contract."]]],
		["What does a contractor look like?", [[dobbs, "Polo. Badge. Slight sunburn. Like Tanner over there, if Tanner was vertical."]]],
	])


func _talk_abbas() -> void:
	if has("order"):
		chat(abbas, "Lions, lamps, palms. He is a very proud man. He is not a careful one.", [
			["What will you cook first?", [[abbas, "Rice. Then an apology to the stove."]]],
		])
		return
	chat(abbas, "You are not a contractor. Your shoes are tied.", [
		["Can I borrow your whites?", [[abbas, "Copy them. In this palace nobody has ever stopped a man in a white shirt from going down to the cellar."]]],
		["Do you know how to open the vault?", [
			[abbas, "Yes. But I am holding a grudge, and it takes both hands."],
			[abbas, "They put my knives in the cellar with the junk. Then the pipe burst. I cannot swim, and that boy guards the door."],
			[abbas, "Bring them up and I will tell you anything."],
		], func(): mark("met_abbas")],
		["Did you work here before?", [
			[abbas, "I cooked here for thirty years. The new owners kept the kitchen and fired the cook."],
			[player, "Who's cooking now?"],
			[abbas, "Nobody. They eat from bags.", "angry"],
		]],
	])


func _talk_clerk() -> void:
	if has("released"):
		chat(clerk, "All in order. It's so rare that it's all in order.", [])
		return
	var topics := [["Do you know what's in these crates?", [[clerk, "Rocks. It says rocks. I did think the one with a face was unusual."]]]]
	if not "blank" in bag and not "release" in bag:
		topics.push_front(["I'm taking all of this.", [
			[clerk, "Certainly. I'll need a release form signed by Mr. Voss."],
			[player, "And if I just take it?"],
			[clerk, "Then I'd have to write a memo. Please don't make me write a memo."],
		], func(): get_item("blank")])
	chat(clerk, "Pemberton, inventory. Please don't touch the rocks.", topics)


func _use_desk() -> void:
	if "blank" in bag:
		play_mini(preload("res://minigames/mini_sign.gd"), "Be Mr. Voss", "Trace his signature from the blue dot. You can lift the pen.", func(_won):
			lose_item("blank")
			get_item("release")
			talk([[player, "Honestly, mine's better."]]))
	else:
		talk([[player, "Forty invoices, all signed with the same big loop. You could trace it."]])


func give(item: String, who: Node2D) -> bool:
	if who == kyle and item == "stick":
		lose_item("stick")
		get_item("cigar")
		talk([[kyle, "BRO. It's wet but it's here.", "happy"], [kyle, "Take this. It's Mr. Voss's. He counts everything except these."]], func(): favor_done("kyle"))
		return true
	if who == clerk and item == "cigar":
		talk([[clerk, "Oh, I couldn't. Is there a form for it? No? Then I really couldn't."]], _chat_on)
		return true
	if who == abbas and item == "cigar":
		lose_item("cigar")
		talk([[abbas, "Thirty years I lit these for other people. Thank you. I will smoke it badly.", "happy"]], _chat_on)
		return true
	if who == dobbs and item == "badge":
		if player.outfit != "polo":
			talk([[dobbs, "That's a contractor's badge on a not-contractor. Where's your polo?"]], _chat_on)
		else:
			lose_item("badge")
			talk([
				[dobbs, "Didn't see you at the safety briefing."],
				[player, "I was billing."],
				[dobbs, "Ha! Good man. Go on in, Thumb.", "happy"],
			], func(): mark("gate"))
		return true
	if who == abbas and item == "knives":
		lose_item("knives")
		talk([
			[abbas, "My knives. My father's, before. Thank you.", "happy"],
			[abbas, "The number is what he counts when he walks in. First lions. Then lamps. Then palms."],
			[player, "He told you that?"],
			[abbas, "He told everyone. Count only this hall, from the gate to the vault."],
		], func(): mark("order"))
		return true
	if who == desk and item == "blank":
		_use_desk()
		return true
	if who == clerk and item == "blank":
		talk([[clerk, "This one's blank. I do notice blank."]], _chat_on)
		return true
	if who == clerk and item == "release":
		lose_item("release")
		talk([
			[clerk, "Lovely loop. All in order. The yard's through there.", "happy"],
			[player, "You're not going to ask why?"],
			[clerk, "There isn't a box for why."],
		], func(): mark("released"))
		return true
	return false


# --- The keypad --------------------------------------------------------------

func _use_keypad() -> void:
	var rows := hud.sheet("Vault")
	rows.add_child(Game.text("Three numbers." if not has("order") else "Lions, lamps, palms. Count the hall.", 20))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	rows.add_child(row)
	for i in 3:
		var column := VBoxContainer.new()
		var number := Game.text(str(digits[i]), 64, true)
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var turn := func(by: int):
			digits[i] = posmod(digits[i] + by, 10)
			number.text = str(digits[i])
		column.add_child(Game.button("+", turn.bind(1), 90))
		column.add_child(number)
		column.add_child(Game.button("-", turn.bind(-1), 90))
		row.add_child(column)
	rows.add_child(Game.button("Open", _try_code, 320))
	rows.add_child(Game.button("Leave it", hud.close_sheet, 320))


func _try_code() -> void:
	hud.close_sheet()
	if digits == CODE:
		Game.play("stamp")
		mark("vault")
		talk([[player, "Four, three, six. He really did tell everyone.", "happy"]])
	else:
		Game.play("lose")
		say("Wrong number.")


# --- After the fights --------------------------------------------------------

func fight_won(index: int) -> void:
	if index == 0:
		talk([[player, "Was that a golf cart?"]])
	else:
		voss.position.x = clampf(fights.boss.position.x - 130, 4240, 5200)
		voss.home_x = voss.position.x
		voss.facing = -1


func _talk_voss() -> void:
	talk([
		[voss, "Easy! Easy. I can explain. I have an invoice.", "angry"],
		[player, "You need a movement form to leave the palace, sir."],
		[voss, "Fine. Where do I get one?"],
		[player, "I had a stack. The wind took it."],
	], finish)


func ending() -> String:
	return "Forty crates go back to the museum. Hadi checks each one against the list, twice. It takes nine days and he does not sit down.\n\nAbbas cooks for the drivers.\n\nThe army thanks W. Voss for his cooperation and renews his contract until June. Your movement form is returned, unsigned, for missing a date."
