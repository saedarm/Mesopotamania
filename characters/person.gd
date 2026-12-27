class_name Person
extends CharacterBody2D
## Anyone in the game. The origin is at the feet. Everyone is drawn in code from a few settings.

const STAND_H := 110.0
const CROUCH_H := 56.0
const GRAVITY := 1900.0

var title := ""              # name shown on the speech bubble
var outfit := ""             # "" (shirt), "armor", "waiter" or "polo"
var shirt := Color("8a8f98")
var trousers := Color("5a5f68")
var skin := Color("c08a5e")
var hair := "short"
var hair_color := Color("2a211d")
var face := "none"
var hat := ""
var rifle := false
var facing := 1.0
var aim := Vector2.RIGHT
var crouched := false
var down := false
var flash := 0.0
var talking := false
var mood := ""               # "happy", "angry" or ""
var mirror := ""             # what they say if you turn up wearing their clothes
var wander := 0.0            # how far they stroll from where they started
var asleep := false
var home_x := 0.0
var sitting := false
var copyable := true
var gesture := ""
var _gesture_left := 0.0
var _land := 0.0             # counts down after landing, for a small squash
var _stride := 0.0
var _life := randf() * 9     # runs the blinking and strolling
var _shape := RectangleShape2D.new()
var _collider := CollisionShape2D.new()
static var _styles := {}


func _ready() -> void:
	_collider.shape = _shape
	add_child(_collider)
	_resize()
	home_x = position.x


## The clothes this person is wearing, ready for someone else to put on.
func clothes() -> Dictionary:
	return {"outfit": outfit, "shirt": shirt.to_html(false), "trousers": trousers.to_html(false), "hat": hat}


func set_crouch(value: bool) -> void:
	if value != crouched:
		crouched = value
		_resize()


func _resize() -> void:
	var h := CROUCH_H if crouched else STAND_H
	_shape.size = Vector2(34, h)
	_collider.position = Vector2(0, -h / 2)


func muzzle() -> Vector2:
	return global_position + Vector2(0, -80) + aim * 40


func fall_down() -> void:
	down = true
	_collider.set_deferred("disabled", true)


func _process(delta: float) -> void:
	_stride += absf(velocity.x) * delta * 0.045
	flash = maxf(0, flash - delta)
	_gesture_left = maxf(0, _gesture_left - delta)
	_land = maxf(0, _land - delta)
	_life += delta
	if wander > 0:
		var going := sin(_life * 0.5)
		velocity.x = signf(going) * 60 if absf(going) > 0.45 and not talking else 0.0
		if absf(position.x + velocity.x * delta - home_x) < wander:
			position.x += velocity.x * delta
		else:
			velocity.x = 0
		if velocity.x != 0:
			facing = signf(velocity.x)
	queue_redraw()


## A rounded block with a dark outline. The whole look of the game is this shape.
func _block(x: float, y: float, w: float, h: float, color: Color, radius := 5, outline := 2) -> void:
	var key := [color, radius, outline]
	if not _styles.has(key):
		_styles[key] = Game.box(color, radius, outline, Color("2b2a22"), 0)
	draw_style_box(_styles[key], Rect2(x, y, w, h))


## An arm or leg with a bend in the middle. side picks which way it bends.
func _limb(from: Vector2, to: Vector2, length: float, side: float, color: Color, width: float) -> void:
	var way := to - from
	var gap := way.length()
	var out := sqrt(maxf(0.0, length * length - gap * gap)) / 2
	var middle := (from + to) / 2 + way.normalized().orthogonal() * out * side
	for pass_ in 2:
		var w := width + 4 if pass_ == 0 else width
		var c := Color("2b2a22") if pass_ == 0 else color
		draw_line(from, middle, c, w)
		draw_line(middle, to, c, w)
		draw_circle(middle, w / 2, c)
		draw_circle(to, w / 2, c)


## What the body is doing. Player adds more poses.
func pose() -> String:
	if crouched: return "duck"
	if sitting: return "sit"
	return "run" if absf(velocity.x) > 20 else "stand"


## A short movement of the arms: "give", "wave" or "shrug". "hurt" rocks the whole body.
func act(what: String) -> void:
	gesture = what
	_gesture_left = 0.35 if what == "hurt" else 0.9


func _draw() -> void:
	var f := facing
	var now := "down" if down else pose()
	var s := _stride
	var up := 0.0
	var turn := 0.0
	var squash := 1.0 - 0.14 * clampf(_land / 0.16, 0, 1)
	var feet := [Vector2(-8, -6), Vector2(8, -6)]
	var hands := [Vector2(-f * 13, -42), Vector2(f * 13, -42)]     # back, front
	var breath := sin(_life * 2.2) * 0.8
	match now:
		"run":
			for i in 2:
				var a := s + PI * i
				feet[i] = Vector2(sin(a) * 19, -6 - maxf(0, cos(a) * f) * 13)
				hands[i] = Vector2(f * 3 - sin(a) * 19, -52 + absf(sin(a)) * 3)
			up = -absf(cos(s)) * 4
			turn = f * 0.07
		"stand":
			up = breath
		"duck":
			up = 46.0
			feet = [Vector2(-14, -6), Vector2(12, -6)]
		"sit":
			up = 22.0
			feet = [Vector2(f * 26, -6), Vector2(f * 32, -6)]
			hands = [Vector2(f * 12, -32), Vector2(f * 17, -32)]
		"jump":
			feet = [Vector2(-f * 13, -12), Vector2(f * 11, -26)]
			hands = [Vector2(-f * 20, -84), Vector2(f * 20, -100)]
			turn = f * 0.05
		"fall":
			feet = [Vector2(-13, -4), Vector2(11, -12)]
			hands = [Vector2(-26, -92), Vector2(26, -92)]
		"climb":
			var c := sin(global_position.y * 0.09)
			feet = [Vector2(-7, -10 - c * 9), Vector2(7, -10 + c * 9)]
			hands = [Vector2(-3, -112 - c * 13), Vector2(3, -112 + c * 13)]
		"zip":
			feet = [Vector2(-f * 20, -10), Vector2(-f * 12, -4)]
			hands = [Vector2(-3, -124), Vector2(4, -124)]
			turn = -f * 0.12
		"swim":
			var moving := velocity.length() > 60
			turn = f * (1.05 if moving else 0.25)
			var k := _life * (11.0 if moving else 4.0)
			feet = [Vector2(-7 + sin(k) * 8, -6), Vector2(7 - sin(k) * 8, -6)]
			hands = [Vector2(f * 6 + cos(k * 0.6) * 18, -92 + sin(k * 0.6) * 24), Vector2(f * 6 - cos(k * 0.6) * 18, -92 - sin(k * 0.6) * 24)]
	if talking and now in ["stand", "sit"]:
		hands[1] = Vector2(f * 23, -62 + sin(_life * 9) * 6 + up)
	if _gesture_left > 0:
		var t := sin(PI * clampf(_gesture_left / 0.9, 0, 1))
		match gesture:
			"give": hands[1] = hands[1].lerp(Vector2(f * 36, -68 + up), minf(t * 1.6, 1))
			"wave": hands[1] = Vector2(f * 23 + sin(_life * 18) * 8, -118 + up)
			"shrug": hands = [Vector2(-25, -72 + up), Vector2(25, -72 + up)]
			"hurt": turn -= f * 0.3 * clampf(_gesture_left / 0.35, 0, 1)
	if down:
		draw_set_transform(Vector2(-50, -10), PI / 2)
	else:
		var middle := Vector2(0, -55)
		var pin := middle if now == "swim" else Vector2.ZERO
		draw_set_transform(pin - pin.rotated(turn), turn, Vector2(2.0 - squash, squash))
	var top := shirt
	match outfit:
		"waiter": top = Color("f7f3ea")
		"polo": top = Color("2f5d73")
	if flash > 0:
		top = Color.WHITE
	var shoulder := Vector2(0, -71 + up)
	var armed := rifle and not down
	if not armed:
		_limb(shoulder + Vector2(-f * 9, 0), hands[0], 31, f, top.darkened(0.25), 7)
	for i in 2:
		_limb(Vector2(-6 + i * 12, -44 + (0.0 if now == "stand" else up * 0.8)), feet[i], 38.5 if now == "stand" else 41.0, -f, trousers.darkened(0.1 * (1 - i)), 9)
		_block(feet[i].x - 7 + f * 2, feet[i].y - 4, 16, 10, Color("54452f"), 3)
	_block(-17, -80 + up, 34, 42, top)
	match outfit:
		"armor":
			_block(-21, -80 + up, 42, 34, Color("6e6d4a"))
			for i in 3:
				_block(-17 + i * 12, -60 + up, 10, 11, Color("565538"), 2, 1)
		"waiter":
			_block(-9, -80 + up, 18, 24, Color("fffdf8"), 2, 1)
			draw_colored_polygon(PackedVector2Array([Vector2(-8, -81 + up), Vector2(0, -76 + up), Vector2(-8, -71 + up)]), Color("2b2a22"))
			draw_colored_polygon(PackedVector2Array([Vector2(8, -81 + up), Vector2(0, -76 + up), Vector2(8, -71 + up)]), Color("2b2a22"))
		"polo":
			draw_line(Vector2(-9, -78 + up), Vector2(0, -58 + up), Color("d9a13b"), 2)
			draw_line(Vector2(9, -78 + up), Vector2(0, -58 + up), Color("d9a13b"), 2)
			_block(-6, -60 + up, 12, 15, Color("fffdf8"), 2, 1)
	_draw_head(f, up)
	if armed:
		var a := aim if not crouched else Vector2(f * 0.7, -0.7)
		var kick := -a * maxf(0, _gesture_left) * 8 if gesture == "fire" else Vector2.ZERO
		_limb(shoulder + Vector2(-f * 8, 0), shoulder + a * 12 + kick, 34, f, top.darkened(0.25), 7)
		draw_line(shoulder + a * 2 + kick, shoulder + a * 56 + kick, Color("2b2a22"), 7)
		draw_line(shoulder + a * 8 + kick, shoulder + a * 30 + kick, Color("6b5338"), 4)
		_limb(shoulder + Vector2(f * 8, 0), shoulder + a * 32 + kick, 34, f, top.darkened(0.12), 7)
	else:
		_limb(shoulder + Vector2(f * 9, 0), hands[1], 31, f, top.darkened(0.12), 7)


func _draw_head(f: float, up: float) -> void:
	var y := -114 + up
	var covered := hat in ["helmet", "goggles", "card", "gold"]
	if hair == "bun" and not covered:
		draw_circle(Vector2(-f * 15, y + 3), 10, Color("2b2a22"))
		draw_circle(Vector2(-f * 15, y + 3), 8, hair_color)
	if hair == "scarf":
		_block(-21, y - 4, 42, 44, hair_color, 12)
	_block(-17, y, 34, 34, skin, 8)
	# eyes look where the person is facing
	if down or asleep or fmod(_life, 3.7) < 0.12:
		draw_line(Vector2(-6, y + 14), Vector2(-1, y + 14), Color("2b2a22"), 2)
		draw_line(Vector2(5, y + 14), Vector2(10, y + 14), Color("2b2a22"), 2)
	else:
		draw_circle(Vector2(f * 5 - 5, y + 15), 2.6, Color("2b2a22"))
		draw_circle(Vector2(f * 5 + 5, y + 15), 2.6, Color("2b2a22"))
	if mood == "angry":
		draw_line(Vector2(f * 5 - 9, y + 7), Vector2(f * 5 - 2, y + 11), Color("2b2a22"), 2.5)
		draw_line(Vector2(f * 5 + 9, y + 7), Vector2(f * 5 + 2, y + 11), Color("2b2a22"), 2.5)
	if talking and fmod(_life, 0.24) < 0.12:
		draw_circle(Vector2(f * 5, y + 26), 4, Color("5a2a22"))
	elif mood == "happy":
		draw_arc(Vector2(f * 5, y + 22), 6, 0.3, PI - 0.3, 8, Color("2b2a22"), 2)
	elif not down:
		draw_line(Vector2(f * 5 - 3, y + 26), Vector2(f * 5 + 3, y + 26), Color("2b2a22"), 2)
	match face:
		"glasses":
			draw_arc(Vector2(f * 5 - 6, y + 15), 6, 0, TAU, 16, Color("2b2a22"), 2)
			draw_arc(Vector2(f * 5 + 7, y + 15), 6, 0, TAU, 16, Color("2b2a22"), 2)
		"aviators":
			_block(f * 5 - 13, y + 10, 12, 10, Color("40352a"), 4, 1)
			_block(f * 5 + 1, y + 10, 12, 10, Color("40352a"), 4, 1)
		"mustache":
			_block(f * 5 - 8, y + 20, 16, 5, hair_color, 2, 1)
		"beard":
			_block(-17, y + 19, 34, 17, hair_color, 7)
			draw_line(Vector2(f * 5 - 4, y + 25), Vector2(f * 5 + 4, y + 25), skin, 3)
		"stubble":
			for i in 7:
				draw_circle(Vector2(-12 + i * 4, y + 29 + (i % 2) * 2 - 1), 1, hair_color)
		"freckles":
			for i in 3:
				draw_circle(Vector2(f * 5 - 9 + i * 3, y + 20 + i % 2 * 2), 1.1, skin.darkened(0.35))
				draw_circle(Vector2(f * 5 + 4 + i * 3, y + 20 + i % 2 * 2), 1.1, skin.darkened(0.35))
	if not covered:
		match hair:
			"buzz": _block(-17, y - 2, 34, 9, hair_color.lerp(skin, 0.3), 5)
			"short", "bun": _block(-19, y - 5, 38, 14, hair_color, 6)
			"part":
				_block(-19, y - 6, 38, 13, hair_color, 6)
				_block(-19 if f > 0 else 9, y - 4, 10, 20, hair_color, 4)
			"curly":
				for i in 5:
					draw_circle(Vector2(-16 + i * 8, y - 1 - (i % 2) * 4), 9, Color("2b2a22"))
				for i in 5:
					draw_circle(Vector2(-16 + i * 8, y - 1 - (i % 2) * 4), 7, hair_color)
	match hat:
		"helmet", "goggles", "card", "gold":
			var metal := Color("d9ae3f") if hat == "gold" else Color("7b7a53")
			_block(-22, y - 9, 44, 20, metal, 9)
			_block(-23, y + 5, 46, 6, metal.darkened(0.18), 3)
			if hat == "goggles":
				_block(-14 + f * 4, y - 5, 28, 10, Color("49636b"), 4)
			elif hat == "card":
				_block(f * 4 - 5, y - 9, 11, 14, Color("fffdf8"), 2, 1)
				draw_circle(Vector2(f * 4 + 0.5, y - 2), 2.5, Color("b23a2a"))
		"cap":
			_block(-19, y - 9, 38, 14, shirt.darkened(0.1), 5)
			_block(6 if f > 0 else -30, y, 24, 6, shirt.darkened(0.22), 3)
		"bandana":
			_block(-19, y - 6, 38, 13, Color("b23a2a"), 6)
			_block(-27 if f > 0 else 17, y, 10, 6, Color("b23a2a"), 2)
		"boonie":
			_block(-16, y - 13, 32, 16, shirt.darkened(0.1), 6)
			_block(-29, y - 1, 58, 7, shirt.darkened(0.2), 4)
		"paper":
			draw_colored_polygon(PackedVector2Array([Vector2(-23, y + 5), Vector2(0, y - 24), Vector2(23, y + 5)]), Color("2b2a22"))
			draw_colored_polygon(PackedVector2Array([Vector2(-18, y + 3), Vector2(0, y - 20), Vector2(18, y + 3)]), Color("fffdf8"))
			draw_line(Vector2(-8, y - 2), Vector2(8, y - 2), Color("b23a2a"), 2)
		"mask":
			_block(-19, y - 5, 38, 14, Color("7d3f35"), 6)
			_block(-18, y + 20, 36, 16, Color("7d3f35"), 5)
