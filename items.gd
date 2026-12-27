class_name Items
## Every item that can go in the bag: name, what the player sees when looking at it, and its picture.

const ALL := {
	"photo": ["Photo of the seal", "A lion chasing a goat, or being chased by one. It's been rolling the same scene for four thousand years."],
	"form": ["Movement form", "Blank. The army's most valuable resource."],
	"seal": ["Cylinder seal", "The size of your thumb. Roll it on clay and it signs your name."],
	"tea": ["Glass of tea", "Too hot to hold and too good to put down."],
	"fuel": ["Fuel can", "Somebody carried this up three floors to hide it."],
	"tray": ["Tray of drinks", "Five glasses. All of them are Mr. Voss's."],
	"note": ["Delivery note", "\"Next truck to the pallace.\" Signed W. Voss, with a big loop."],
	"badge": ["Contractor badge", "The photo is just a thumb."],
	"knives": ["Abbas's knives", "Rolled in leather. Every handle is worn to the same hand."],
	"blank": ["Release form", "Lets forty crates leave the building. Needs the signature of W. Voss."],
	"release": ["Signed release form", "The loop is a little too neat. Nobody has ever checked a loop."],
	"shard": ["Tablet piece", "The eighth piece. It was labeled \"doorstop\"."],
	"stamped": ["Stamped form", "Private Ochoa stamped it twice, to be safe."],
	"vase": ["Vase", "Faris wrapped it in his good jacket."],
	"forms": ["Stack of forms", "Two hundred movement forms. One would make somebody's week."],
	"tape": ["Bo's tape", "Forty minutes of trucks. Every night, number 17 goes out low on its springs and comes back high."],
	"watch": ["Old watch", "Stopped at ten past four. On the back: \"For Jamil, who is never late.\""],
	"onion": ["Sack of onions", "Four hundred reporters are about to be very happy."],
	"stick": ["USB stick", "A sticker on it says \"ROCKS final FINAL v9\"."],
	"clipboard": ["Clipboard", "The most powerful weapon in the army."],
	"cigar": ["Good cigar", "It says \"Property of the palace\". So did everything."],
}


static func picture(c: CanvasItem, id: String, at: Vector2) -> void:
	var ink := Game.INK
	var b := func(x: float, y: float, w: float, h: float, color: Color, r := 5):
		c.draw_style_box(Game.box(color, r, 3), Rect2(at.x + x, at.y + y, w, h))
	match id:
		"photo":
			b.call(-30, -34, 60, 68, Color("fffdf8"), 2)
			b.call(-23, -27, 46, 42, Color("9a8a6a"), 2)
			c.draw_circle(at + Vector2(-6, -6), 8, Color("d6c090"))
			c.draw_circle(at + Vector2(9, -3), 6, Color("d6c090"))
		"form", "note", "blank", "release", "stamped", "forms", "clipboard":
			b.call(-26, -34, 52, 68, Color("fffdf8"), 2)
			for i in 4:
				c.draw_line(at + Vector2(-17, -20 + i * 10), at + Vector2(17 - i * 4, -20 + i * 10), Color("a9a490"), 3)
			if id == "stamped":
				c.draw_arc(at + Vector2(6, 14), 11, 0, TAU, 20, Game.RED, 4)
			if id == "clipboard":
				b.call(-13, -41, 26, 13, Color("8e8a7c"), 3)
			if id in ["note", "release"]:
				c.draw_arc(at + Vector2(-4, 22), 7, 0, 5, 12, Color("2f5d93"), 3)
				c.draw_line(at + Vector2(2, 24), at + Vector2(18, 18), Color("2f5d93"), 3)
		"seal":
			b.call(-15, -32, 30, 64, Color("4a6f8f"), 9)
			for i in 3:
				c.draw_line(at + Vector2(-9, -16 + i * 16), at + Vector2(9, -10 + i * 16), Color("a9c3d6"), 3)
		"tea":
			b.call(-26, 22, 52, 9, Color("d9ae3f"), 4)
			b.call(-15, -24, 30, 46, Color("b3602a"), 7)
			c.draw_arc(at + Vector2(-4, -34), 6, 0, 3, 10, Color("fffdf8"), 3)
		"fuel":
			b.call(-26, -22, 52, 54, Color("b23a2a"))
			b.call(-6, -36, 24, 14, Color("7d2a1f"), 3)
			c.draw_line(at + Vector2(-16, -10), at + Vector2(16, 22), Color("7d2a1f"), 4)
			c.draw_line(at + Vector2(16, -10), at + Vector2(-16, 22), Color("7d2a1f"), 4)
		"tray":
			for i in 3:
				b.call(-28 + i * 20, -22, 15, 34, [Color("d98a3a"), Color("8fb0b5"), Color("b23a2a")][i], 3)
			b.call(-38, 12, 76, 10, Color("c9c4b4"), 4)
		"badge":
			c.draw_line(at + Vector2(-14, -36), at + Vector2(0, -14), Color("d9a13b"), 5)
			c.draw_line(at + Vector2(14, -36), at + Vector2(0, -14), Color("d9a13b"), 5)
			b.call(-22, -16, 44, 50, Color("fffdf8"))
			b.call(-7, -8, 14, 26, Color("dca77c"), 7)
		"knives":
			b.call(-36, -14, 72, 34, Color("7a4b34"), 8)
			for i in 4:
				b.call(-28 + i * 16, -30, 9, 24, Color("3f3a34"), 3)
		"cigar":
			b.call(-34, -7, 68, 15, Color("6b4326"), 7)
			b.call(-6, -7, 13, 15, Color("d9ae3f"), 1)
		"shard":
			c.draw_colored_polygon(PackedVector2Array([at + Vector2(-26, -24), at + Vector2(20, -30), at + Vector2(28, 22), at + Vector2(-16, 28)]), ink)
			c.draw_colored_polygon(PackedVector2Array([at + Vector2(-22, -20), at + Vector2(17, -26), at + Vector2(24, 19), at + Vector2(-13, 24)]), Color("c9a06c"))
		"vase":
			b.call(-10, -38, 20, 16, Color("b3602a"), 3)
			b.call(-23, -24, 46, 54, Color("b3602a"), 20)
			c.draw_line(at + Vector2(-18, 0), at + Vector2(18, 0), Game.PAPER, 4)
		"tape":
			b.call(-34, -22, 68, 44, Color("3a3a40"), 4)
			for x in [-15, 15]:
				c.draw_circle(at + Vector2(x, 0), 9, Color("d9d3c0"))
		"watch":
			b.call(-8, -38, 16, 76, Color("6b4326"), 3)
			c.draw_circle(at, 21, ink)
			c.draw_circle(at, 17, Color("fffdf8"))
			c.draw_line(at, at + Vector2(9, 5), ink, 3)
			c.draw_line(at, at + Vector2(0, -12), ink, 3)
		"onion":
			for p in [Vector2(-14, 10), Vector2(14, 10), Vector2(0, -12)]:
				c.draw_circle(at + p, 17, ink)
				c.draw_circle(at + p, 13, Color("c98a6a"))
		"stick":
			b.call(-26, -10, 38, 22, Color("3f688f"), 4)
			b.call(12, -6, 16, 14, Color("c9c4b4"), 1)
		_:
			c.draw_circle(at, 20, ink)
