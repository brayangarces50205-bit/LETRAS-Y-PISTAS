extends Control

var tiempo := 0.0
@onready var robot: AnimatedSprite2D = $Robot
@onready var empezar: Button = $Empezar


func mostrar() -> void:
	show()
	empezar.grab_focus()
	robot.play("espera")


func ocultar() -> void:
	empezar.release_focus()
	robot.pause()
	hide()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	tiempo += delta
	robot.position.y = 323.0 + sin(tiempo * 2.1) * 12.0
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#1d1730"))
	var centro := Vector2(725, 319)
	draw_circle(centro, 206.0, Color("#302344"), true, -1.0, true)
	draw_circle(centro, 176.0, Color("#44345b"), true, -1.0, true)
	draw_arc(centro, 188.0, -PI, PI, 80, Color("#776397"), 1.0, true)
	draw_arc(centro, 222.0, -2.5, 0.50, 48, Color("#48385d"), 2.0, true)
	draw_set_transform(Vector2(725, 488), 0, Vector2(1.0, 0.18))
	draw_circle(Vector2.ZERO, 91.0 + sin(tiempo * 2.1) * 7.0, Color("#231a38"), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	for i in 22:
		var x := 502.0 + (i * 91) % 456
		var y := 90.0 + (i * 59) % 460 + sin(tiempo * 0.9 + i) * 8.0
		var intensidad := 0.48 + 0.20 * sin(tiempo * 1.3 + i)
		draw_circle(Vector2(x, y), 1.3 + float(i % 3), Color(0.76, 0.87, 0.83, intensidad), true, -1.0, true)
