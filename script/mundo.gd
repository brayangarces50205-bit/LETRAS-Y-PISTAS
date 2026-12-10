@tool
extends Node2D

signal cubo_encontrado(indice: int)

const SUELO := 423.0
const VELOCIDAD := 235.0
const GRAVEDAD := 1080.0
const IMPULSO := 490.0
const PLATAFORMAS := [
	[Rect2(244, 357, 120, 15), Rect2(414, 324, 120, 15), Rect2(590, 362, 112, 15)],
	[Rect2(232, 350, 124, 15), Rect2(411, 316, 125, 15), Rect2(604, 357, 112, 15)],
]
const CUBOS := [
	[Vector2(144, 402), Vector2(302, 336), Vector2(474, 303), Vector2(648, 341), Vector2(813, 402)],
	[Vector2(149, 402), Vector2(295, 329), Vector2(473, 295), Vector2(658, 336), Vector2(816, 402)],
]

var nivel := -1
var objetivo := 0
var activo := false
var solicitar_salto := false
var tiempo := 0.0

@onready var robot: CharacterBody2D = $Robot
@onready var figura: AnimatedSprite2D = $Robot/Figura
@onready var plataformas: Node2D = $Plataformas
@onready var relato: Label = $Relato


func explorar(nuevo_nivel: int, cubo: int) -> void:
	if nivel != nuevo_nivel:
		nivel = nuevo_nivel
		for cuerpo in plataformas.get_children():
			plataformas.remove_child(cuerpo)
			cuerpo.queue_free()
		for rect: Rect2 in PLATAFORMAS[nivel]:
			crear_plataforma(rect)
		crear_plataforma(Rect2(0, SUELO, 920, 46))
		robot.position = Vector2(55, SUELO - 25)
	objetivo = cubo
	activo = true
	solicitar_salto = false
	robot.velocity = Vector2.ZERO
	var lugar := "Bosque de palabras" if nivel == 0 else "Estación espacial"
	var mision := "El robot busca palabras para completar su bitácora." if nivel == 0 else "La bitácora guía al robot hasta una estación llena de pistas."
	relato.text = "%s · Cubo %d de 5\n%s" % [lugar, objetivo + 1, mision]
	show()
	queue_redraw()


func crear_plataforma(rect: Rect2) -> void:
	var cuerpo := StaticBody2D.new()
	var forma := CollisionShape2D.new()
	var caja := RectangleShape2D.new()
	caja.size = rect.size
	forma.shape = caja
	forma.one_way_collision = true
	cuerpo.position = rect.get_center()
	cuerpo.add_child(forma)
	plataformas.add_child(cuerpo)


func detener() -> void:
	activo = false
	solicitar_salto = false
	hide()


func reiniciar() -> void:
	detener()
	nivel = -1


func _input(event: InputEvent) -> void:
	if activo and event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode in [KEY_SPACE, KEY_W, KEY_UP] or event.keycode == KEY_SPACE:
			solicitar_salto = true
			get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if not activo:
		return
	var izquierda := Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
	var derecha := Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
	var direccion := int(derecha) - int(izquierda)
	robot.velocity.x = direccion * VELOCIDAD
	if direccion != 0:
		figura.flip_h = direccion > 0
	if not robot.is_on_floor():
		robot.velocity.y += GRAVEDAD * delta
	elif solicitar_salto:
		robot.velocity.y = -IMPULSO
	solicitar_salto = false
	robot.move_and_slide()
	var animacion := &"saltar" if not robot.is_on_floor() else (&"caminar" if direccion != 0 else &"espera")
	if figura.animation != animacion:
		figura.play(animacion)
	robot.position.x = clampf(robot.position.x, 19.0, 901.0)
	if robot.position.y > 460.0:
		robot.position = Vector2(55, SUELO - 25)
		robot.velocity = Vector2.ZERO
	verificar_cubo()
	tiempo += delta
	queue_redraw()


func verificar_cubo() -> void:
	var centro: Vector2 = CUBOS[nivel][objetivo]
	if Rect2(centro - Vector2(34, 31), Vector2(68, 62)).has_point(robot.position):
		detener()
		cubo_encontrado.emit(objetivo)


func _draw() -> void:
	var nivel_vista := 0 if Engine.is_editor_hint() else nivel
	if nivel_vista < 0:
		return
	var espacio := nivel_vista == 1
	var cielo := Color("#29234b") if espacio else Color("#cee9df")
	var tierra := Color("#29253d") if espacio else Color("#355c56")
	var borde := Color("#88acc6") if espacio else Color("#a5d678")
	draw_rect(Rect2(0, 0, 920, 468), cielo)
	if espacio:
		draw_circle(Vector2(734, 164), 65, Color("#696395"), true, -1.0, true)
		draw_arc(Vector2(734, 164), 82, 0.16, PI - 0.20, 40, Color("#bca4dc"), 4.0, true)
		for i in 42:
			draw_circle(Vector2(32 + (i * 103) % 861, 105 + (i * 47) % 259), 1.2 + float(i % 3) * 0.5, Color("#e8ddff"))
	else:
		draw_circle(Vector2(764, 156), 52, Color("#fff1b8"), true, -1.0, true)
		var colinas := PackedVector2Array([Vector2(0, SUELO)])
		for x in range(0, 921, 4):
			var y := 313.0 + 23.0 * sin(x * 0.012) + 10.0 * cos(x * 0.029)
			colinas.append(Vector2(x, y))
		colinas.append(Vector2(920, SUELO))
		draw_colored_polygon(colinas, Color("#97c9ba"))
		for i in 8:
			var x := 30.0 + i * 122.0
			draw_rect(Rect2(x - 5, 345, 10, 78), Color("#518879"))
			draw_circle(Vector2(x, 337), 25, Color("#6eaa87"), true, -1.0, true)
	draw_rect(Rect2(0, SUELO, 920, 45), tierra)
	draw_rect(Rect2(0, SUELO, 920, 7), borde)
	for rect: Rect2 in PLATAFORMAS[nivel_vista]:
		draw_rect(rect, tierra)
		draw_rect(Rect2(rect.position, Vector2(rect.size.x, 4)), borde)
	for i in CUBOS[nivel_vista].size():
		var centro: Vector2 = CUBOS[nivel_vista][i]
		var color := Color("#d9cbe9") if i < objetivo else Color("#f0cf78") if i == objetivo else Color("#a99fbd")
		if i == objetivo:
			draw_circle(centro, 29.0 + sin(tiempo * 4.0) * 2.0, Color("#f6dd9a88"), true, -1.0, true)
		var caja := Rect2(centro - Vector2(19, 19), Vector2(38, 38))
		draw_rect(caja, color)
		draw_rect(caja, Color("#4b385d"), false, 2.0)
		var marca := "✓" if i < objetivo else str(i + 1)
		draw_string(ThemeDB.fallback_font, centro + Vector2(-18, 8), marca, HORIZONTAL_ALIGNMENT_CENTER, 36, 21, Color("#382943"))
