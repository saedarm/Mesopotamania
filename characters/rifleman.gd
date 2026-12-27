class_name Rifleman
extends Person
## Hides behind cover, stands up, shows a red line, fires, hides again.

signal shoot(from: Vector2, direction: Vector2)

const SIGHT := 840.0
const AIM_TIME := 0.85
const LOCK_TIME := 0.3       # the aim stops following you this long before the shot

var target: Player
var health := 2
var aiming := false
var _timer := 1.2


func _ready() -> void:
	super()
	collision_layer = 8
	collision_mask = 1
	shirt = Color("6f5a4a")
	trousers = Color("4a4038")
	hat = "mask"
	title = "Gunman"
	rifle = true
	facing = -1
	aim = Vector2.LEFT
	set_crouch(true)
	_timer = randf_range(0.6, 1.6)


func _physics_process(delta: float) -> void:
	if down:
		return
	velocity.y += GRAVITY * delta
	move_and_slide()
	_timer -= delta
	if crouched:
		if _timer <= 0 and absf(target.global_position.x - global_position.x) < SIGHT:
			set_crouch(false)
			aiming = true
			_timer = AIM_TIME
	elif aiming:
		if _timer > LOCK_TIME:
			var chest := target.global_position + Vector2(0, -28 if target.crouched else -70)
			aim = (chest - (global_position + Vector2(0, -80))).normalized()
			facing = 1.0 if aim.x > 0 else -1.0
		elif _timer <= 0:
			shoot.emit(muzzle(), aim)
			Game.play("enemy_shot")
			aiming = false
			_timer = 0.55
	elif _timer <= 0:
		set_crouch(true)
		_timer = randf_range(0.9, 1.8)


func take_hit() -> void:
	health -= 1
	Game.play("hit")
	flash = 0.12
	if health <= 0:
		aiming = false
		fall_down()
