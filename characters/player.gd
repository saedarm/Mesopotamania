class_name Player
extends Person

signal landed

# Change these to change how the game feels.
const RUN_SPEED := 390.0
const RUN_ARMOR := 310.0
const JUMP_LIGHT := 250.0    # highest jump, in pixels
const JUMP_ARMOR := 150.0    # too low for upper floors, on purpose
const FIGHT_SPEED := 265.0
const FIGHT_JUMP := 130.0
const RELOAD := 0.26

var fighting := false
var frozen := false          # true while someone is talking
var held := false            # mouse button is down while exploring
var walk_to := INF           # set when you click a person or object
var pointer := Vector2.ZERO  # mouse position in the world, set by the level
var hits := 0
var safe_time := 0.0         # no damage for a moment after a hit
var wardrobe := {}           # clothes copied from other people: name -> clothes
var wearing := "Armor"
var rope := {}               # the rope within reach, set by the level
var climbing := false
var swimming := false        # set by the level
var zip := {}                # the zipline being ridden
var _wet := 0.0
var spring := 0.0            # height of the mattress underfoot, if any
var _reload := 0.0
var _drop := 0.0


func _ready() -> void:
	super()
	collision_layer = 4
	title = Game.look.name
	apply_look()
	wear("Armor")


func apply_look() -> void:
	skin = Color(Game.choice("skin"))
	hair = Game.choice("hair")
	hair_color = Color(Game.choice("hair_color"))
	face = Game.choice("face")


## Put on "Armor", "No armor" or anything in the wardrobe.
func wear(what: String) -> void:
	wearing = what
	shirt = Color(Game.choice("uniform"))
	trousers = shirt.darkened(0.2)
	face = Game.choice("face")
	outfit = ""
	hat = Game.choice("cap")
	if what == "Armor":
		outfit = "armor"
		hat = Game.choice("helmet")
	elif what in wardrobe:
		var c: Dictionary = wardrobe[what]
		outfit = c.outfit
		shirt = Color(c.shirt)
		trousers = Color(c.trousers)
		hat = c.hat
		if outfit == "polo": face = "aviators"


func pose() -> String:
	if not zip.is_empty(): return "zip"
	if swimming: return "swim"
	if climbing: return "climb"
	if not is_on_floor() and is_inside_tree() and is_physics_processing():
		return "jump" if velocity.y < 0 else "fall"
	return super()


func heavy() -> bool:
	return outfit == "armor"


func jump_height() -> float:
	return JUMP_ARMOR if heavy() else JUMP_LIGHT


func hop(height: float) -> void:
	velocity.y = -sqrt(2 * GRAVITY * maxf(height, spring))
	Game.play("bounce" if spring > height else "jump")


func drop() -> void:
	_drop = 0.2


func can_fire() -> bool:
	return fighting and not crouched and _reload <= 0


func fired() -> void:
	act("fire")
	_gesture_left = 0.12
	_reload = RELOAD


func _physics_process(delta: float) -> void:
	_reload -= delta
	_drop -= delta
	safe_time -= delta
	collision_mask = 1 if _drop > 0 else 3
	if not swimming:
		velocity.y += GRAVITY * delta
	_wet -= delta
	if not zip.is_empty():
		_ride(delta)
		return
	if frozen:
		velocity.x = 0
		if climbing: velocity.y = 0
	elif fighting:
		_fight_controls()
	else:
		_explore_controls()
	var falling := velocity.y > 300 and not is_on_floor()
	move_and_slide()
	if falling and is_on_floor():
		_land = 0.16
		landed.emit()


## Hold the mouse to run toward it. Point high to jump, point low to drop off a ledge.
func _explore_controls() -> void:
	set_crouch(false)
	if swimming:
		_swim()
		return
	if _climb():
		return
	var top_speed := RUN_ARMOR if heavy() else RUN_SPEED
	var gap := 0.0
	if walk_to != INF:
		gap = walk_to - global_position.x
	elif held:
		gap = pointer.x - global_position.x
	velocity.x = clampf(gap * 5, -top_speed, top_speed) if absf(gap) > 14 else 0.0
	if absf(gap) > 14:
		facing = signf(gap)
	if not is_on_floor():
		if _wet > 0 and held and global_position.y - pointer.y > 110:
			_wet = 0
			hop(170)   # climb out of the water
		return
	if absf(gap) > 14 and is_on_wall():
		hop(95)   # over sandbags and crates
	elif held and walk_to == INF:
		var height := global_position.y - pointer.y
		if height > 170:
			hop(clampf(height, 0, jump_height()))
		elif height < -50:
			drop()


## Hold the mouse above or below you to climb. Point to the side to let go.
func _climb() -> bool:
	if rope.is_empty() or heavy():
		climbing = false
		return false
	var up := pointer.y - (global_position.y - 60)
	var to_side := absf(pointer.x - rope.x) > 75
	if held and to_side:
		climbing = false
		return false
	if held and absf(up) > 50 and not (up > 0 and is_on_floor() and global_position.y > rope.bottom - 20):
		climbing = true
	if not climbing:
		return false
	velocity = Vector2((rope.x - global_position.x) * 9, clampf(up * 4, -250, 250) if held and absf(up) > 20 else 0.0)
	if global_position.y <= rope.top and velocity.y < 0:
		velocity.y = 0
	if velocity.y > 0:
		_drop = 0.1
		if global_position.y >= rope.bottom - 6:
			climbing = false
	return true


func _swim() -> void:
	_wet = 0.25
	climbing = false
	var want := Vector2(0, 45)
	if walk_to != INF:
		want = Vector2(clampf((walk_to - global_position.x) * 4, -230, 230), 0)
	elif held:
		var way := pointer - (global_position + Vector2(0, -55))
		want = way.limit_length(80) * 3.0
	velocity = velocity.lerp(want, 0.12)
	if absf(want.x) > 20:
		facing = signf(want.x)


func _ride(delta: float) -> void:
	zip.t += delta * 620 / zip.a.distance_to(zip.b)
	global_position = zip.a.lerp(zip.b, minf(zip.t, 1.0)) + Vector2(0, 118)
	velocity = Vector2.ZERO
	facing = signf(zip.b.x - zip.a.x)
	if zip.t >= 1:
		zip = {}


## A/D or arrows move, W or Space jumps, S ducks, the mouse aims.
func _fight_controls() -> void:
	var left := Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
	var right := Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
	var jump := Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_UP)
	var duck := Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)
	set_crouch(duck and is_on_floor())
	velocity.x = 0.0 if crouched else (float(right) - float(left)) * FIGHT_SPEED
	if jump and is_on_floor() and not crouched:
		hop(FIGHT_JUMP)
	aim = (pointer - (global_position + Vector2(0, -80))).normalized()
	facing = 1.0 if aim.x >= 0 else -1.0
