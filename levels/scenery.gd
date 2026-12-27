class_name Scenery
extends Node2D
## Drawing helpers for backgrounds: sky, skyline, road, houses, palms and trucks. No game rules here.

const GROUND := 560.0

var width := 5000.0
var sky_top := Color("8fb7c4")
var sky_low := Color("f0dcb0")
var haze := Color("d9c49a")
var far := Node2D.new()                  # the skyline, which moves slower than the street


func _make_sky() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -10
	add_child(layer)
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([sky_top, sky_low])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_to = Vector2(0, 1)
	var rect := TextureRect.new()
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(rect)


## The hazy skyline. It moves slower than the street.
func _paint_far() -> void:
	paint_skyline(far, width, haze)


static func paint_skyline(c: CanvasItem, length: float, color: Color) -> void:
	var x := -100.0
	var i := 0
	while x < length:
		var w := 120.0 + (i * 67) % 130
		var h := 150.0 + (i * 97) % 190
		var shade := color.darkened(0.03 * (i % 3))
		c.draw_rect(Rect2(x, GROUND - h, w, h), shade)
		if i % 5 == 2:      # dome
			c.draw_circle(Vector2(x + w / 2, GROUND - h), w * 0.32, shade)
			c.draw_line(Vector2(x + w / 2, GROUND - h - w * 0.32), Vector2(x + w / 2, GROUND - h - w * 0.32 - 22), shade, 4)
		elif i % 5 == 4:    # minaret
			c.draw_rect(Rect2(x + w + 6, GROUND - h - 130, 22, h + 130), shade)
			c.draw_rect(Rect2(x + w, GROUND - h - 96, 34, 9), shade)
			c.draw_colored_polygon(PackedVector2Array([Vector2(x + w + 4, GROUND - h - 130), Vector2(x + w + 17, GROUND - h - 172), Vector2(x + w + 30, GROUND - h - 130)]), shade)
		elif i % 5 == 1:    # rooftop water tank
			c.draw_rect(Rect2(x + 22, GROUND - h - 26, 34, 20), shade)
		x += w + 14 + (i * 31) % 50
		i += 1


func road(c: Node2D, color := Color("a08b68")) -> void:
	c.draw_rect(Rect2(-400, GROUND, width + 900, 300), color)
	c.draw_rect(Rect2(-400, GROUND, width + 900, 10), color.lightened(0.16))
	c.draw_line(Vector2(-400, GROUND), Vector2(width + 900, GROUND), Game.INK, 3)
	for i in int(width / 90):
		var x := i * 90.0 + (i * 37) % 50
		c.draw_rect(Rect2(x, GROUND + 30 + (i * 53) % 90, 22 + (i * 11) % 30, 5), color.darkened(0.1))


func block(c: Node2D, x: float, y: float, w: float, h: float, color: Color, radius := 2) -> void:
	c.draw_style_box(Game.box(color, radius, 3), Rect2(x, y, w, h))


func window(c: Node2D, x: float, y: float, w: float, h: float, glass := Color("4d5f66")) -> void:
	c.draw_circle(Vector2(x + w / 2, y), w / 2 + 3, Game.INK)
	c.draw_rect(Rect2(x - 3, y, w + 6, h + 3), Game.INK)
	c.draw_circle(Vector2(x + w / 2, y), w / 2, glass)
	c.draw_rect(Rect2(x, y, w, h), glass)
	c.draw_line(Vector2(x + w / 2, y - w / 2), Vector2(x + w / 2, y + h), Game.INK, 2)
	c.draw_rect(Rect2(x - 8, y + h, w + 16, 7), Game.INK)


## A house with a parapet and rows of arched windows.
func house(c: Node2D, x: float, w: float, h: float, color: Color) -> void:
	block(c, x, GROUND - h, w, h + 4, color)
	block(c, x - 8, GROUND - h - 10, w + 16, 18, color.darkened(0.14))
	var across := int(w / 95)
	for row in int((h - 60) / 130):
		for i in across:
			if (i * 3 + row * 5 + int(x)) % 7 != 0:
				window(c, x + (i + 0.5) * w / across - 20, GROUND - h + 62 + row * 130, 40, 46)
	c.draw_line(Vector2(x + w * 0.7, GROUND - h + 20), Vector2(x + w * 0.66, GROUND - h + 80), color.darkened(0.25), 2)


func palm(c: Node2D, x: float, y: float, h: float) -> void:
	c.draw_line(Vector2(x, y), Vector2(x + 8, y - h), Game.INK, 17)
	c.draw_line(Vector2(x, y), Vector2(x + 8, y - h), Color("8a6a45"), 12)
	for i in 8:
		var a := -PI * (i + 0.5) / 8
		var tip := Vector2(x + 8, y - h) + Vector2(cos(a) * 78, sin(a) * 42 + 22)
		var mid := Vector2(x + 8, y - h) + Vector2(cos(a) * 46, sin(a) * 50 - 8)
		c.draw_polyline(PackedVector2Array([Vector2(x + 8, y - h), mid, tip]), Game.INK, 13)
		c.draw_polyline(PackedVector2Array([Vector2(x + 8, y - h), mid, tip]), Color("5f7a45"), 8)


func words(c: Node2D, x: float, y: float, what: String, size := 26, color := Game.INK) -> void:
	c.draw_string(Game.stencil, Vector2(x, y), what, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func truck(c: Node2D, x: float, color: Color) -> void:
	block(c, x, GROUND - 130, 190, 100, color, 6)
	block(c, x + 194, GROUND - 98, 76, 68, color.darkened(0.12), 8)
	block(c, x + 222, GROUND - 88, 36, 28, Color("8fb0b5"), 4)
	for wheel in [45, 145, 232]:
		c.draw_circle(Vector2(x + wheel, GROUND - 22), 24, Game.INK)
		c.draw_circle(Vector2(x + wheel, GROUND - 22), 10, Color("a9a490"))
