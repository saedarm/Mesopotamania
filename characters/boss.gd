class_name Boss
extends CharacterBody2D
## What every boss shares: health, a hit box and a flash when hit.
## Each boss fills in act(), blocked() and touches(), and draws itself.

var full := 12

var health := 0
var size := Vector2(140, 100)            # the box bullets hit, standing on the origin
var target: Player
var stopped := false                     # true when beaten
var _flash := 0.0


func act(_delta: float) -> void: pass                      # move and attack
func blocked() -> bool: return false                       # true while bullets bounce off
func touches(_player: Player) -> bool: return false        # true if this just hurt the player


func _ready() -> void:
	health = full
	collision_layer = 8
	collision_mask = 0
	var shape := RectangleShape2D.new()
	shape.size = size
	var collider := CollisionShape2D.new()
	collider.shape = shape
	collider.position = Vector2(0, -size.y / 2)
	add_child(collider)


func _physics_process(delta: float) -> void:
	_flash -= delta
	queue_redraw()
	if not stopped:
		act(delta)


## Bosses speed up once they're below half health.
func angry() -> bool:
	return health <= full / 2.0


func take_hit() -> void:
	if stopped:
		return
	if blocked():
		Game.play("click")
		return
	health -= 1
	_flash = 0.1
	Game.play("hit")
	stopped = health <= 0
