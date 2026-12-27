extends Mini
## Standing on the back of a truck. Jump what's low, duck what's high.

const LENGTH := 32.0
const ME := 330.0

var time := 0.0
var lives := 3
var rough := false           # no driver to help you, so things come faster
var height := 0.0
var speed := 0.0
var ducking := false
var safe := 0.0
var next := 2.0
var things: Array[Dictionary] = []     # x, high, hit
var rider := Player.new()


func _ready() -> void:
	lives = 5 if Game.easy else 3
	add_child(rider)
	rider.set_physics_process(false)
	rider.collision_layer = 0
	rider.wear("Armor")
	rider.z_index = 1


func _process(delta: float) -> void:
	queue_redraw()
	var jump := Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_UP)
	ducking = (Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) and height <= 0
	speed -= 2000 * delta
	height = maxf(0, height + speed * delta)
	if height <= 0:
		speed = 0
		if jump and not ducking and not done:
			speed = 625
			Game.play("jump")
	rider.set_crouch(ducking)
	rider.position = Vector2(ME, 262 - height + sin(time * 17) * 1.5)
	if done:
		return
	time += delta
	safe -= delta
	next -= delta
	if next <= 0 and time < LENGTH - 2.5:
		next = randf_range(1.2, 1.7) * (0.88 if rough else 1.0) * lerpf(1.0, 0.9, time / LENGTH)   # always time to land
		things.append({"x": 880.0, "high": randf() < 0.5, "hit": false})
	for t in things:
		t.x -= (400 + time * 5) * delta
		if not t.hit and absf(t.x - ME) < 24 and safe <= 0 and (not ducking if t.high else height < 34):
			t.hit = true
			safe = 0.9
			lives -= 1
			rider.act("hurt")
			rider.flash = 0.2
			Game.play("crash")
			if lives <= 0:
				end(false)
				return
	things = things.filter(func(t): return t.x > -90)
	if time >= LENGTH:
		end(true)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 800, 400), Color("e0a070"))
	draw_circle(Vector2(620, 130), 60, Color("fbe3b0"))
	for i in 9:
		var w := 90.0 + (i * 37) % 60
		var h := 90.0 + (i * 53) % 110
		var x := fposmod(i * 140.0 - time * 60, 1260) - 180
		draw_rect(Rect2(x, 320 - h, w, h), Color("c98a5c"))
	for i in 8:
		var h := 70.0 + (i * 41) % 70
		var x := fposmod(i * 170.0 - time * 190, 1360) - 200
		block(x, 330 - h, 120, h + 6, Color("b99f74"), 2)
	draw_rect(Rect2(0, 330, 800, 80), Color("7d6a50"))
	for i in 9:
		draw_rect(Rect2(fposmod(i * 120.0 - time * 460, 1080) - 120, 366, 60, 6), Color("cbb184"))
	# truck
	block(190, 262, 240, 58, Color("4f6f7a"), 5)
	block(432, 218, 96, 100, Color("456470"), 10)
	block(478, 230, 40, 34, Color("8fb0b5"), 4)
	for x in [236, 380, 484]:
		draw_circle(Vector2(x, 324), 24, Game.INK)
		draw_circle(Vector2(x, 324), 10, Color("a9a490"))
	block(196, 224, 46, 38, Color("a47c58"), 3)
	# the jeep behind
	var jeep := 40 + sin(time * 1.3) * 16
	block(jeep - 70, 268, 130, 48, Color("6f6a4a"), 8)
	block(jeep - 30, 236, 60, 36, Color("6f6a4a"), 6)
	draw_circle(Vector2(jeep - 40, 322), 19, Game.INK)
	draw_circle(Vector2(jeep + 34, 322), 19, Game.INK)
	for t in things:
		if t.high:      # a sign hanging over the street
			draw_line(Vector2(t.x, 0), Vector2(t.x, 120), Game.INK, 5)
			block(t.x - 44, 116, 88, 66, Game.RED, 4)
			words(t.x - 34, 157, "DUCK", 26, Game.PAPER)
		else:           # something low, about to sweep the truck bed
			draw_line(Vector2(t.x, 400), Vector2(t.x, 250), Game.INK, 6)
			block(t.x - 26, 218, 52, 42, Color("d9ae3f"), 3)
			words(t.x - 26, 212, "JUMP", 20)
	draw_rect(Rect2(20, 20, 760 * minf(time / LENGTH, 1), 12), Game.PAPER)
	words(24, 62, "Hits left: %d" % lives, 22, Game.PAPER)
