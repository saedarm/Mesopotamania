class_name Guard
extends Person
## Walks back and forth with a flashlight. The level checks sees() every frame.

const SIGHT := 290.0

var from_x := 0.0
var to_x := 0.0
var _way := 1.0
var _rest := 0.0


func _process(delta: float) -> void:
	super(delta)
	if talking:
		velocity.x = 0
		return
	_rest -= delta
	if _rest > 0:
		velocity.x = 0
		if _rest < 0.35:
			facing = _way
		return
	velocity.x = _way * 80
	position.x += velocity.x * delta
	facing = _way
	if (_way > 0 and position.x >= to_x) or (_way < 0 and position.x <= from_x):
		_way = -_way
		_rest = 1.3


func sees(who: Player) -> bool:
	var ahead := (who.position.x - position.x) * facing
	return ahead > -10 and ahead < SIGHT and absf(who.position.y - position.y) < 120
