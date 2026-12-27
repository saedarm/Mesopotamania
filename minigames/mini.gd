class_name Mini
extends Control
## Base for minigames shown on a sheet of paper. Send finished(true) or finished(false).

signal finished(won: bool)

var done := false


func _init() -> void:
	custom_minimum_size = Vector2(800, 400)
	clip_contents = true


func end(won: bool) -> void:
	if not done:
		done = true
		Game.play("win" if won else "lose")
		await get_tree().create_timer(0.7).timeout
		finished.emit(won)


func block(x: float, y: float, w: float, h: float, color: Color, r := 5) -> void:
	draw_style_box(Game.box(color, r, 3), Rect2(x, y, w, h))


func words(x: float, y: float, what: String, size := 20, color := Game.INK) -> void:
	draw_string(Game.stencil, Vector2(x, y), what, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
