extends Level
## Level 1. Get the seal back.

const HALL := 7000.0      # inside the museum
const HALL_WIDTH := 2100.0
const STORE := 9800.0     # the storage room
const GALLERY := 260.0

var hadi: Person
var amal: Person
var sami: Person
var boyle: Person
var ochoa: Person
var layla: Person
var karim: Person
var nabil: Person
var faris: Person
var zaki: Person
var curtis: Person
var gate: StaticBody2D


func _build() -> void:
	width = 6150
	hadi = person("Hadi", 860, GROUND, {"shirt": Color("4f6a86"), "hair_color": Color("8f8c86"), "face": "mustache", "trousers": Color("4a4a50"),
		"mirror": "I have never looked so well rested."})
	clickable(hadi, _talk_hadi)
	layla = extra("Um Layla", 1230, GROUND, {"shirt": Color("7d4f6a"), "trousers": Color("5a3a4e"), "hair": "scarf", "hair_color": Color("2f4d5f"),
		"mirror": "Good. Now you can carry the kettle."}, "Tea? The war is free. The tea is not.", [])
	things[-1].act = _talk_layla
	ochoa = person("Pvt. Ochoa", 2060, GROUND, {"shirt": Color("b8a878"), "trousers": Color("93865f"), "skin": Color("b57d52"), "outfit": "armor", "hat": "helmet",
		"mirror": "Whoa. Am I on break?"})
	clickable(ochoa, _talk_ochoa)
	boyle = person("Sgt. Boyle", 2350, GROUND, {"shirt": Color("b8a878"), "trousers": Color("93865f"), "skin": Color("e0a988"), "outfit": "armor", "hat": "helmet", "face": "mustache", "facing": -1.0,
		"mirror": "Take off my rank before I salute it."})
	clickable(boyle, _talk_boyle)
	karim = person("Karim", 3800, GROUND, {"shirt": Color("f2ede0"), "trousers": Color("7a6a55"), "face": "beard"})
	clickable(karim, _talk_karim, func(): return has("fight0") and not has("hurt"))
	nabil = person("Nabil", 1890, GROUND, {"shirt": Color("a8814f"), "hair": "curly", "wander": 40.0, "mirror": "Then who is going to wait in my line?"})
	clickable(nabil, _talk_nabil)
	# The climb
	ledge(1330, 370, 210, Color("5d8a78"))
	ledge(1580, 190, 230)
	ledge(1330, 10, 480)
	zipline(Vector2(1790, -108), Vector2(2010, 442))
	pickup("form", 1420, 10, "Movement form, blank. The army's most valuable resource.")
	card(0, 1600, 10, "Bird, copper. Found on the roof. We do not know how either.")
	# The road
	for i in 3:
		cover(2140 + i * 46, 46, 30, Color("c4b283"))
	gate = barrier(2420)
	for x in [2830, 3170, 3510, 3850, 4120]:
		cover(x)
	add_fight(2640, 2440, 4320, [[3600, 3940], [4210]], karim)
	var colors := {"red": Color("a8483a"), "blue": Color("3f688f"), "green": Color("5f7f4e")}
	# Curtis upstairs, then the crates
	add_fight(4470, 4390, 5440, [], null, func():
		var b := Thrower.new()
		b.windows = [Vector2(4700, 262), Vector2(4940, 262), Vector2(5180, 262)]
		b.target = player
		return b)
	cover(4600, 50, 60)
	cover(5060, 50, 60)
	curtis = person("Curtis", 5250, GROUND, {"outfit": "polo", "trousers": Color("6a675c"), "skin": Color("f0c8a4"), "hat": "bandana", "visible": false, "mirror": "Don't take my badge. I need it for parking."})
	clickable(curtis, _talk_curtis, func(): return has("fight1"))
	var x := 5640
	for key in colors:
		object(key.capitalize() + " crate", x, GROUND, 82, 66, colors[key], _open_crate.bind(key), func(): return has("fight1") and not has("crate_" + key))
		x += 150
	animals("pigeon", 1130, GROUND, 3)
	animals("pigeon", 1700, 10, 2)
	animals("cat", 560, GROUND)
	prop("Palm", 338, GROUND, 60, 240, ["It's the only thing on this street that isn't my responsibility.", "Still a palm."])
	prop("Sign", 2275, 484, 130, 76, ["\"Forms ready.\" They are not."])
	door("Museum", 740, GROUND, Vector2(HALL + 190, GROUND), Color("4f3a2a"), func(): return has("met_hadi"), "Locked. The guard outside has the key.")

	# Inside the museum
	room(HALL, HALL_WIDTH)
	door("Outside", HALL + 90, GROUND, Vector2(740, GROUND), Color("4f3a2a"))
	amal = person("Dr. Amal", HALL + 620, GROUND, {"shirt": Color("f2ede0"), "trousers": Color("4a4a50"), "hair": "bun", "hair_color": Color("4a3a34"), "face": "glasses",
		"mirror": "If you are me, you can finish the inventory."})
	clickable(amal, _talk_amal)
	sami = person("Sami", HALL + 1280, GROUND, {"shirt": Color("b23a2a"), "trousers": Color("3f4a5f"), "hair": "curly", "mirror": "You can't be me. I'm winning."})
	clickable(sami, _talk_sami)
	faris = person("Faris", HALL + 960, GROUND, {"shirt": Color("5f7a5a"), "face": "stubble", "wander": 70.0, "mirror": "Please do not confess to anything in that shirt."})
	clickable(faris, _talk_faris)
	zaki = person("Zaki", HALL + 1790, GROUND, {"shirt": Color("6f6a62"), "hair": "none", "face": "beard", "hair_color": Color("dfdcd2"), "sitting": true, "mirror": "I know that voice. Is it me?"})
	clickable(zaki, _talk_zaki)
	door("Storage", HALL + 1980, GROUND, Vector2(STORE + 190, GROUND), Color("5a4a3a"), func(): return has("storage"), "\"Staff only,\" says the old man, looking slightly to your left.")
	_build_store()
	ledge(HALL + 1020, GALLERY, 640, Color("8a6d4b"))
	add_rope(HALL + 1110, GALLERY - 12, GROUND)
	card(1, HALL + 1590, GALLERY, "Bowl, clay. Chipped before we got it. Please stop asking.")
	prop("Empty case", HALL + 400, GROUND, 120, 110, ["The label says \"Lion hunt, ivory\". The glass says \"brick\".", "Whoever did this left the donation box. It was already empty."])
	prop("Stone king", HALL + 1520, GROUND, 110, 210, ["Too heavy to steal. They tried. You can see where they gave up."])
	prop("Gift shop", HALL + 1330, GALLERY, 160, 110, ["They took the postcards. They left the cash register. It had a sign that said \"Out of order\"."])

	talk([
		[player, "Specialist %s, supply. I trained for eight weeks on forms. They gave me a museum." % Game.look.name],
		[player, "It's been open to the public since Thursday. Nobody asked the museum."],
	])


func _build_store() -> void:
	room(STORE, 1300)
	door("Hall", STORE + 90, GROUND, Vector2(HALL + 1980, GROUND), Color("5a4a3a"))
	ledge(STORE + 330, 385, 200)
	ledge(STORE + 620, 215, 260)
	ledge(STORE + 980, 385, 200)
	pickup("shard", STORE + 800, 215, "A piece of tablet, labeled \"doorstop\". It has been holding a door for forty years.")
	prop("Crate of masks", STORE + 560, GROUND, 120, 90, ["They're all looking at me.", "One of them looks like Boyle."])
	prop("Broom", STORE + 1100, GROUND, 40, 130, ["Tagged, numbered and photographed. Item 9,003. It's just a broom."])
	animals("cat", STORE + 1000, 385)


func _apply() -> void:
	if has("gate"):
		open_wall(gate)
	if has("fight1"):
		curtis.visible = true


func _paint_back(c: Node2D) -> void:
	road(c)
	block(c, 420, 200, 640, GROUND - 196, Color("d6c090"))
	for i in 6:
		block(c, 452 + i * 110, 206, 36, GROUND - 206, Color("ecdcb4"))
		block(c, 444 + i * 110, 200, 52, 16, Color("e2cd9f"))
	block(c, 690, 380, 100, GROUND - 380, Color("4f3a2a"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(388, 202), Vector2(740, 78), Vector2(1092, 202)]), Game.INK)
	c.draw_colored_polygon(PackedVector2Array([Vector2(406, 197), Vector2(740, 84), Vector2(1074, 197)]), Color("e2cd9f"))
	words(c, 598, 180, "NATIONAL MUSEUM", 34)
	palm(c, 330, GROUND, 230)
	# Tea cart
	block(c, 1262, 486, 74, 60, Color("b23a2a"))
	block(c, 1246, 408, 106, 18, Color("f3ead2"))
	c.draw_line(Vector2(1266, 426), Vector2(1266, 486), Game.INK, 4)
	c.draw_line(Vector2(1332, 426), Vector2(1332, 486), Game.INK, 4)
	block(c, 1284, 456, 30, 30, Color("d9ae3f"), 9)
	c.draw_circle(Vector2(1300, 546), 14, Game.INK)
	house(c, 1360, 450, 540, Color("c9a877"))
	house(c, 1880, 220, 250, Color("dcbf8c"))
	block(c, 2210, 410, 130, 74, Color("f3ead2"))
	c.draw_line(Vector2(2225, 484), Vector2(2225, GROUND), Game.INK, 5)
	c.draw_line(Vector2(2325, 484), Vector2(2325, GROUND), Game.INK, 5)
	words(c, 2222, 440, "CHECKPOINT", 20)
	words(c, 2222, 468, "FORMS READY", 17, Game.RED)
	house(c, 2560, 330, 380, Color("cbb184"))
	house(c, 2960, 420, 300, Color("d9b98a"))
	house(c, 3440, 300, 430, Color("bfa276"))
	house(c, 3800, 480, 330, Color("d3b384"))
	# Curtis's building: three open windows upstairs
	block(c, 4560, 60, 760, GROUND - 56, Color("c4a478"))
	block(c, 4546, 44, 788, 24, Color("a47c58"))
	words(c, 4590, 130, "DRAY LOGISTICS. WE MOVE THINGS.", 30, Color("7a4b34"))
	for x in [4700, 4940, 5180]:
		block(c, x - 42, 164, 84, 100, Color("3a3a40"))
		block(c, x - 52, 262, 104, 14, Color("a47c58"))
	for x in [4640, 4860, 5120]:
		block(c, x, 400, 70, 160, Color("6b4a34"))
	house(c, 5470, 340, 320, Color("cbb184"))
	truck(c, 5870, Color("5d7a6a"))
	_paint_hall(c)
	_paint_store(c)


func _paint_store(c: Node2D) -> void:
	c.draw_rect(Rect2(STORE - 600, -400, 2600, 1300), Color("3f342a"))
	c.draw_rect(Rect2(STORE, 0, 1300, GROUND), Color("8a7558"))
	c.draw_rect(Rect2(STORE, GROUND, 1300, 300), Color("5a4636"))
	c.draw_line(Vector2(STORE, GROUND), Vector2(STORE + 1300, GROUND), Game.INK, 3)
	c.draw_circle(Vector2(STORE + 650, 60), 26, Color("fff0b0"))
	for i in 11:
		var h := 40.0 + (i * 29) % 60
		block(c, STORE + 230 + i * 92, GROUND - h, 78, h, [Color("a47c58"), Color("8f6a48"), Color("b08a55")][i % 3], 2)
	for spot in [Vector2(350, 385), Vector2(440, 385), Vector2(650, 215), Vector2(1000, 385), Vector2(1100, 385)]:
		var h := 34.0 + int(spot.x) % 23
		block(c, STORE + spot.x, spot.y - h, 40, h, [Color("b3602a"), Color("3f688f"), Color("d6c090")][int(spot.x) % 3], 10)
	words(c, STORE + 240, 150, "PUT THINGS BACK", 40, Color("6b5638"))


func _paint_hall(c: Node2D) -> void:
	c.draw_rect(Rect2(HALL - 700, -400, 3300, 1300), Color("5a4636"))
	c.draw_rect(Rect2(HALL, 0, HALL_WIDTH, GROUND), Color("cdb68a"))
	c.draw_rect(Rect2(HALL, 420, HALL_WIDTH, 140), Color("a98d63"))
	block(c, HALL + 1766, 530, 60, 30, Color("7a4b34"))
	for i in 8:
		block(c, HALL + 190 + i * 240, -20, 40, 580, Color("e6d5ac"))
	c.draw_rect(Rect2(HALL, GROUND, HALL_WIDTH, 300), Color("7d6248"))
	c.draw_line(Vector2(HALL, GROUND), Vector2(HALL + HALL_WIDTH, GROUND), Game.INK, 3)
	for i in 22:
		c.draw_line(Vector2(HALL + i * 100, GROUND), Vector2(HALL + i * 100 - 60, 720), Color("6d5440"), 3)
	for i in 3:     # high windows with light coming in
		window(c, HALL + 290 + i * 480, 90, 70, 90, Color("f7e9bd"))
		c.draw_colored_polygon(PackedVector2Array([Vector2(HALL + 290 + i * 480, 180), Vector2(HALL + 360 + i * 480, 180), Vector2(HALL + 480 + i * 480, 560), Vector2(HALL + 300 + i * 480, 560)]), Color(1, 0.95, 0.75, 0.16))
	for x in [400, 760]:   # broken cases
		block(c, HALL + x - 55, 500, 110, 60, Color("6b4a34"))
		block(c, HALL + x - 50, 440, 100, 60, Color(0.75, 0.88, 0.88, 0.45), 2)
		c.draw_polyline(PackedVector2Array([Vector2(HALL + x - 40, 440), Vector2(HALL + x - 8, 474), Vector2(HALL + x + 20, 452), Vector2(HALL + x + 44, 498)]), Game.INK, 2)
	# Amal's desk
	block(c, HALL + 660, 508, 130, 52, Color("7a4b34"))
	block(c, HALL + 680, 494, 54, 14, Color("fffdf8"), 1)
	# Sami's board
	block(c, HALL + 1310, 520, 100, 40, Color("7a4b34"))
	block(c, HALL + 1322, 506, 76, 14, Color("3f688f"), 2)
	# Stone king
	block(c, HALL + 1470, 510, 100, 50, Color("8a7a62"))
	block(c, HALL + 1486, 390, 68, 122, Color("b8a78a"), 10)
	block(c, HALL + 1492, 334, 56, 60, Color("b8a78a"), 10)
	block(c, HALL + 1496, 372, 48, 50, Color("a5947a"), 8)
	block(c, HALL + 1486, 318, 68, 22, Color("a5947a"), 5)
	c.draw_circle(Vector2(HALL + 1510, 358), 3, Game.INK)
	c.draw_circle(Vector2(HALL + 1532, 358), 3, Game.INK)
	block(c, HALL + 1260, 190, 140, 70, Color("7a4b34"))
	words(c, HALL + 1276, 232, "GIFT SHOP", 24, Game.PAPER)


func goal() -> String:
	if player.fighting: return "Someone upstairs is throwing furniture." if facing_boss() else "Clear the street. Don't hit the man in white."
	if "seal" in bag: return "Take the seal back."
	if has("fight0"): return "Find the crate."
	if has("gate"): return "Follow the truck."
	if has("tablet"): return "Get past the checkpoint."
	if has("met_hadi"): return "Find out what the seal looks like."
	return "Find out what was taken."


func hint() -> String:
	if "seal" in bag: return "You have it. Nothing left to do here."
	if has("fight1"): return "Karim told you which crate. Look for the blue one." if has("karim_told") else "Three crates. One of them has it."
	if has("fight0"): return "Keep going right. Someone in white might know which crate, if he's still talking to you."
	if has("gate"): return "Walk past the barrier. Wear armor."
	if not has("met_hadi"): return "Take your armor off, then talk to Hadi outside the museum."
	if not has("tablet"):
		if "shard" in bag: return "Give the tablet piece to Dr. Amal."
		if has("storage"): return "The missing piece is on a high shelf in the storage room."
		if has("need_shard"): return "The old man by the storage door only lets Hadi in. He can't see very well."
		return "Go into the museum and ask Dr. Amal for a picture."
	if not has("reason"): return "Use your bag to show Sgt. Boyle the photo."
	if "stamped" in bag: return "Give Boyle the stamped form while wearing armor. Your own armor."
	if "form" in bag: return "Private Ochoa only stamps for Sgt. Boyle. So be Sgt. Boyle."
	return "The forms blew onto the tall building's roof. You can't climb in armor."


# --- People ------------------------------------------------------------------

func _talk_hadi() -> void:
	if player.heavy():
		chat(hadi, "The last man in armor told me the museum was not on his list. Take it off. Then we talk.", [])
		return
	chat(hadi, "Hadi. I am the night guard. Also the day guard, now.", [
		["Can I borrow your shirt?", [[hadi, "It is the only one that fits. You may copy it. Everyone here knows this shirt better than my face."]]],
		["What was taken?", [
			[hadi, "Eleven pages of things. But first, a cylinder seal. Four thousand years old, the size of your thumb."],
			[hadi, "Dr. Amal is inside. She will know the number. Go in, the door is open to you now."],
		], func(): mark("met_hadi")],
		["Who took it?", [
			[hadi, "Two men with a crate. They drove through your checkpoint."],
			[player, "And we let them through?"],
			[hadi, "They had a form.", "angry"],
		]],
		["Did you stay here the whole time?", [
			[hadi, "I sat on the steps with a stick. I told them there were forty of us inside."],
			[player, "Were there?"],
			[hadi, "There was a cat."],
		]],
	])


func _talk_layla() -> void:
	var topics := [["How's business?", [[layla, "Looters tip better than soldiers. Write that down."]]]]
	if not "tea" in bag and not has("tea_given"):
		topics.push_front(["One tea, please.", [[layla, "For you, or for the boy at the barrier who looks like a wet towel?"], [layla, "Take it. Pay me when there is money again."]], func(): get_item("tea")])
	chat(layla, "Tea? The war is free. The tea is not.", topics)


func _talk_ochoa() -> void:
	if dressed_as("Sgt. Boyle"):
		chat(ochoa, "Sergeant! Yes, Sergeant! I was not sitting, Sergeant!", [
			["As you were.", [[ochoa, "I don't know how I was, Sergeant."]]],
			["Where's the stamp?", [[ochoa, "Right here, Sergeant! Hand me anything, Sergeant! I'll stamp it!"]]],
		])
		return
	var topics := [["Can you stamp a form?", [[ochoa, "I've got the stamp, but I only stamp for Sergeant Boyle. He was very clear. There was yelling."]]],
		["Where can I get a movement form?", [[ochoa, "Wind took the whole stack. One's on that roof back there."], [ochoa, "Lose the armor first. I tried it in armor. That dent's me."]]]]
	if has("tea_given"):
		topics.append(["Any other advice?", [[ochoa, "There's a wire from that roof down to here. Somebody ran it for a radio. Now it's for fun.", "happy"]]])
	chat(ochoa, "I'd kill for something to drink. Not kill. You know what I mean." if not has("tea_given") else "Best tea of my life. Second best. Hi, Grandma.", topics)


func _talk_boyle() -> void:
	if has("gate"):
		chat(boyle, "You're cleared. Don't make me do it twice, I've only got the one pen.", [])
		return
	chat(boyle, "Road's closed, %s." % Game.look.name, [
		["What do I need to get through?", [
			[boyle, "A reason, and a stamped form."],
			[player, "Who stamps the forms?"],
			[boyle, "Ochoa. On my say-so. And I'm not saying so, because I'm on break until there's a reason."],
		]],
		["Did a truck come through here?", [
			[boyle, "Lots of trucks. One had \"assorted rocks\". Very polite. Great paperwork."],
			[player, "Sergeant, that was the museum."],
			[boyle, "It didn't say museum. It said rocks.", "angry"],
		]],
	])


func _talk_amal() -> void:
	var topics := [
		["What is a cylinder seal for?", [[amal, "You roll it on wet clay and it signs your name. Four thousand years ago you could not move a goat without one."], [player, "So it's a form."], [amal, "It is the first form. You should be very moved.", "happy"]]],
	]
	if has("tablet"):
		topics.append(["How bad is it?", [[amal, "I stopped counting at the third room. I will start again tomorrow. That is the job."]]])
	else:
		topics.push_front(["Have you got a picture of it?", [
			[amal, "In the files, by number. The number was on this tablet. Somebody stood on it."],
			[amal, "I have seven pieces. The eighth was in storage. It has been a doorstop since before I was born."],
			[player, "I'll go and get it."],
			[amal, "Zaki keeps that door. He lets in Hadi and nobody else. He is loyal, and nearly blind."],
		], func(): mark("need_shard")])
	chat(amal, "Do not touch anything. Everything has been touched enough.", topics)


func _talk_nabil() -> void:
	if has("done_nabil"):
		chat(nabil, "Look at them all. I am the line now.", [])
		return
	chat(nabil, "Is this the line?", [
		["What line?", [
			[nabil, "The line for the form that lets you ask about the other form. I need one movement form, to see my sister in Mosul."],
			[nabil, "I have been here four days. I am second."],
		], func(): favor("nabil", "Nabil needs a movement form to see his sister.")],
		["Seen a truck?", [[nabil, "Two men, one crate, no manners. They showed your sergeant a paper and he waved."]]],
	])


func _talk_faris() -> void:
	if "vase" in bag or has("done_faris"):
		chat(faris, "I feel lighter. It was a heavy vase." if has("done_faris") else "Say it was found. Say a wind brought it.", [])
		return
	chat(faris, "I am here to return a vase. I have been here to return it since nine.", [
		["You took it?", [[faris, "To keep it safe. Then my mother saw it on the table. She has not spoken since. She has only pointed."]]],
		["Why not just give it back?", [
			[faris, "Dr. Amal taught my school class. She will use my full name."],
			[faris, "Would you give it to her? Please?"],
		], func():
			get_item("vase")
			favor("faris", "Give Dr. Amal the vase for Faris.")],
		["Who else came in here?", [[faris, "Everybody. But the two with the crate had a list. The rest of us just had hands."]]],
	])


func _talk_zaki() -> void:
	if dressed_as("Hadi") or has("storage"):
		chat(zaki, "Hadi. Your cough is better. Go in, go in." if not has("storage") else "Close the door after you, Hadi.", [
			["How long have you been here?", [[zaki, "Forty years. I have never been robbed. I have been walked past."]]],
		])
		if not has("storage"): mark("storage")
	else:
		chat(zaki, "Staff only. I know everyone who works here by their shirt.", [
			["I'm with the army.", [[zaki, "Which one? No, don't tell me. Staff only."]]],
			["Who's allowed in?", [[zaki, "Hadi. Blue shirt, good man, bad cough."]]],
		])


func _talk_curtis() -> void:
	chat(curtis, "Okay! Okay! I'm hourly!", [
		["Who do you work for?", [[curtis, "Dray Logistics. Mr. Voss. He said guard the crates. He didn't say from who. I panicked."]]],
		["You threw a filing cabinet at me.", [[curtis, "It was empty, man. It was a warning cabinet."]]],
	])


func _tablet_done(_won: bool) -> void:
	marks["tablet"] = true
	get_item("photo")
	mark("tablet")
	talk([
		[amal, "Number 4471. Here is the photograph. Now you know what you are looking for.", "happy"],
		[amal, "Show it to whoever is in your way. People are kinder to a picture."],
	])


func _talk_sami() -> void:
	chat(sami, "This is the Royal Game of Ur. It's older than your country. It's older than most countries.", [
		["Teach me.", [[sami, "Three pieces. Get them all the way round. Land on me in the middle row and I go back. Flowers mean roll again. That's it. That's 4,600 years of rules."]]],
		["Let's play.", [[sami, "You're going to be so sad."]], _play_ur],
		["Should you be playing with that?", [[sami, "It's a copy from the gift shop. The real one's in London. Ask them why."]]],
	])


func _play_ur() -> void:
	play_mini(preload("res://minigames/mini_ur.gd"), "The Royal Game of Ur", "Roll, then click a piece. Yours are white. The middle row is shared. Flowers give another turn.", func(won):
		if won and not "0-2" in Game.cards:
			talk([[sami, "Fine. Take this card. It was in the box. I was going to give it back anyway.", "angry"]], win_card.bind(2, "Receipt for sheep, stone. The sheep were never delivered."))
		elif won: talk([[sami, "You practiced."]])
		else: talk([[sami, "Told you. Again?", "happy"]]))


func _talk_karim() -> void:
	chat(karim, "You waited until I was down. Thank you.", [
		["Did you see the truck?", [
			[karim, "It died here. They left three crates and argued about which one."],
			[karim, "It was the blue one."],
		], func(): mark("karim_told")],
		["Are you all right?", [[karim, "I went out for bread. Tomorrow I will have rice."]]],
	])


func give(item: String, who: Node2D) -> bool:
	if who == amal and item == "shard":
		play_mini(preload("res://minigames/mini_tablet.gd"), "The broken tablet", "Drag the pieces into the frame. They snap in when they're close.", func(won):
			lose_item("shard")
			_tablet_done(won))
		return true
	if who == amal and item == "vase":
		lose_item("vase")
		talk([[amal, "Item 212. Who had it?"], [player, "A wind brought it."], [amal, "Tell Faris Abdul-Karim Hassan that the wind has very good handwriting on its apology.", "happy"]], func(): favor_done("faris"))
		return true
	if who == nabil and item == "forms":
		lose_item("forms")
		talk([[nabil, "All of these? For me?"], [player, "For the line."], [nabil, "There are thirty people behind me. Brother, you are about to be very popular in Mosul.", "happy"]], func(): favor_done("nabil"))
		return true
	if who == nabil and item in ["form", "stamped"]:
		talk([[nabil, "This is the one you need for yourself. I am patient. Bring me another if you find one."]], _chat_on)
		return true
	if who == ochoa and item == "form":
		if dressed_as("Sgt. Boyle"):
			lose_item("form")
			get_item("stamped")
			talk([[ochoa, "Stamped, Sergeant! Twice, Sergeant!", "happy"], [player, "Good man."], [ochoa, "You never say that, Sergeant."]])
		else:
			talk([[ochoa, "Nice try. I only stamp for the sergeant."]], _chat_on)
		return true
	if who == ochoa and item == "tea":
		lose_item("tea")
		mark("tea_given")
		favor_done("ochoa")
		talk([[ochoa, "Oh. Oh, that's real tea.", "happy"], [ochoa, "Okay, secret. There's a wire off that roof that lands right here. Look for the red handle."]], _chat_on)
		return true
	if who == boyle and item == "photo":
		mark("reason")
		talk([[boyle, "That's what was in the crate? It's tiny. All right, that's a reason."], [boyle, "Now the form."]], _chat_on)
		return true
	if who == boyle and item == "form":
		talk([[boyle, "No stamp. A form without a stamp is a napkin."]], _chat_on)
		return true
	if who == boyle and item == "stamped":
		if dressed_as("Sgt. Boyle"):
			talk([[boyle, "I'm not taking a form from myself. Change your clothes."]], _chat_on)
		elif not has("reason"):
			talk([[boyle, "That's a form with no reason. I've got a drawer full of those."]], _chat_on)
		elif not player.heavy():
			talk([[boyle, "Good form. Bad outfit. Nobody crosses without armor."]], _chat_on)
		else:
			lose_item("stamped")
			talk([
				[boyle, "This is stamped. Did I say so?"],
				[player, "Ochoa says you did, Sergeant."],
				[boyle, "Then I must have. Go. There's shooting past the barrier, so keep your head down."],
			], func(): mark("gate"))
		return true
	if who == hadi and item == "tea":
		talk([[hadi, "I have had nine today. She will not let me stop."]], _chat_on)
		return true
	return false


func _open_crate(key: String) -> void:
	mark("crate_" + key)
	match key:
		"red": talk([[player, "Printer toner. Two hundred cartridges. We've been out since Kuwait."]])
		"green":
			get_item("forms")
			talk([[player, "Movement forms. All of them. There's a man in a line who'd like one of these."]])
		"blue":
			get_item("seal")
			talk([
				[player, "There you are. Four thousand years old and somebody packed it in a sock.", "happy"],
				[player, "And here's their form. Signed W. Voss, Dray Logistics. He wrote \"assorted rocks\"."],
			], finish)


func remember() -> void:
	Game.story["karim_hurt"] = has("hurt")


func ending() -> String:
	var line := "Karim walks back with you. He knew Hadi's brother."
	if has("hurt"):
		line = "Karim was hit by your fire. He got away. Nobody on the street will tell you his full name."
	return "Dr. Amal signs for the seal in a school notebook, because it is the only paper left in the building.\n\n%s\n\nHadi has a list of what else is gone. It is eleven pages long. W. Voss signed for all of it." % line
