class_name Fights
extends Node2D
## Runs the fights in a level: waves of riflemen, bosses, bullets and civilians in the way.

const BULLET_SPEED := 1100.0

var level: Level
var player: Player
var list: Array[Dictionary] = []
var current := {}
var riflemen: Array[Rifleman] = []
var boss: Boss
var bystander: Person                    # the civilian in the current fight
var bystander_hurt := false
var bullets: Array[Dictionary] = []
var beat := 0.0                          # the civilian ducks and stands to this
var restart_clock := 0.0                 # counts down after losing
var _tries := 0


func _init(owner_level: Level) -> void:
	level = owner_level
	player = level.player
	z_index = 20


## Once the player passes start, walls close at left and right.
## waves is a list of lists of x positions. The next wave comes when the last one is down.
## make_boss returns the boss, for fights that have one.
func add(start_x: float, left: float, right: float, waves: Array, civilian: Person, make_boss: Callable) -> void:
	var a := level.wall(left)
	level.open_wall(a)
	list.append({"start": start_x, "left": a, "right": level.wall(right), "waves": waves, "wave": 0,
		"civilian": civilian, "done": false, "boss": make_boss})


## Fights won before the level was saved stay won.
func restore() -> void:
	for i in list.size():
		if level.has("fight%d" % i):
			list[i].done = true
			level.open_wall(list[i].right)


## How many hits the player can take.
func allowed() -> int:
	return 5 if Game.easy else 3


func update(delta: float) -> void:
	if player.fighting:
		_run(delta)
	elif level.room_index() == 0 and player.is_on_floor() and level.talk_queue.is_empty():
		for f in list:
			if not f.done and player.position.x > f.start:
				start(f)
				break
	_move_bullets(delta)
	queue_redraw()


func fire() -> void:
	if restart_clock <= 0 and player.can_fire():
		player.fired()
		Game.play("shot")
		add_bullet(player.muzzle(), player.aim, true)


func start(f: Dictionary) -> void:
	current = f
	level.close_wall(f.left)
	player.wear("Armor")
	player.fighting = true
	player.rifle = true
	player.held = false
	level.stop_walking()
	level.camera.position = Vector2(190, -200)
	_tries = 0
	Game.music("fight")
	_reset()


func _reset() -> void:
	bullets.clear()
	for r in riflemen:
		r.queue_free()
	riflemen.clear()
	if boss:
		boss.queue_free()
		boss = null
	current.wave = 0
	bystander = current.civilian
	if bystander:
		bystander_hurt = false
		bystander.visible = true
		if not current.has("civilian_x"):
			current.civilian_x = bystander.position.x
		bystander.position.x = current.civilian_x
		bystander.velocity = Vector2.ZERO
		bystander.collision_layer = 16
	player.hits = 0
	player.position = Vector2(current.start + 20, Level.GROUND)
	player.velocity = Vector2.ZERO
	if current.waves:
		_send_wave()
	if current.boss.is_valid():
		boss = current.boss.call()
		add_child(boss)
	level.refresh()


func _send_wave() -> void:
	for x in current.waves[current.wave]:
		var r := Rifleman.new()
		r.position = Vector2(x, Level.GROUND)
		r.target = player
		r.shoot.connect(add_bullet.bind(false))
		add_child(r)
		riflemen.append(r)


func _run(delta: float) -> void:
	if restart_clock > 0:
		restart_clock -= delta
		if restart_clock <= 0:
			_reset()
			if _tries >= 3 and not Game.easy:
				level.say("Having trouble? The pause menu can give you 5 hits.", 6)
		return
	if bystander:
		_run_bystander(delta)
	if boss and not boss.stopped and player.safe_time <= 0 and boss.touches(player):
		hurt_player()
	if riflemen.all(func(r): return r.down) and (boss == null or boss.stopped):
		if current.wave + 1 < current.waves.size():
			current.wave += 1
			_send_wave()
		else:
			_win()


## Civilians duck and stand on a steady beat, so you can time your shots.
func _run_bystander(delta: float) -> void:
	beat += delta
	if bystander_hurt:
		bystander.position.x -= 420 * delta
		bystander.velocity.x = -420
		bystander.facing = -1
		bystander.visible = bystander.position.x > current.start - 200
	else:
		bystander.set_crouch(fmod(beat, 2.6) > 1.0)


func _win() -> void:
	current.done = true
	player.fighting = false
	player.rifle = false
	player.set_crouch(false)
	if bystander:
		bystander.velocity = Vector2.ZERO
		bystander.visible = not bystander_hurt
		bystander.collision_layer = 0
		bystander.set_crouch(false)
	bullets.clear()
	level.open_wall(current.left)
	level.open_wall(current.right)
	level.camera.position = Vector2(0, -200)
	Game.play("win")
	Game.music(level.song)
	if bystander_hurt:
		level.marks["hurt"] = true
	level.mark("fight%d" % list.find(current))
	level.fight_won(list.find(current))
	level.refresh()


func add_bullet(from: Vector2, direction: Vector2, mine: bool) -> void:
	level.burst(from, Color("ffd76a"), 4)
	bullets.append({"pos": from, "dir": direction, "mine": mine, "life": 1.3})


func _move_bullets(delta: float) -> void:
	var space := get_world_2d().direct_space_state
	for b in bullets.duplicate():
		var next: Vector2 = b.pos + b.dir * BULLET_SPEED * delta
		var query := PhysicsRayQueryParameters2D.create(b.pos, next, 1 | 8 | 16 if b.mine else 1 | 4)
		query.hit_from_inside = true
		var hit := space.intersect_ray(query)
		b.pos = next
		b.life -= delta
		if hit or b.life <= 0:
			bullets.erase(b)
		if hit:
			_bullet_hit(hit.collider)


func _bullet_hit(what: Object) -> void:
	if what.has_method("take_hit"):
		what.take_hit()
		level.burst(what.position + Vector2(0, -60), Game.PAPER, 6)
		if what is Person: what.act("hurt")
		level.refresh()
	elif bystander and what == bystander:
		bystander_hurt = true
		bystander.flash = 0.2
		bystander.collision_layer = 0
		bystander.set_crouch(false)
		Game.play("hit")
		level.say("You hit a civilian.")
	elif what == player:
		hurt_player()


func hurt_player() -> void:
	if restart_clock > 0 or player.safe_time > 0:
		return
	player.hits += 1
	player.flash = 0.25
	player.act("hurt")
	level.burst(player.position + Vector2(0, -60), Game.RED, 8)
	player.safe_time = 0.7
	Game.play("hit")
	if player.hits >= (allowed()):
		restart_clock = 1.5
		_tries += 1
		Game.play("lose")
		level.say("You're hit. Starting this fight over.", 1.5)
	level.refresh()


func _draw() -> void:
	for r in riflemen:
		if r.aiming:
			draw_line(r.muzzle(), r.muzzle() + r.aim * 900, Color(0.8, 0.1, 0.1, 0.5), 2)
	for b in bullets:
		draw_line(b.pos - b.dir * 26, b.pos, Color("fff3b0") if b.mine else Color("ff7a4d"), 5)
