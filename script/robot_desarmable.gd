extends Node2D

signal desarmado

const PIEZAS := [
	[preload("res://imagenes/robot/piezas/pie_izquierdo.png"), Vector2(-26.0, 68.5)],
	[preload("res://imagenes/robot/piezas/pie_derecho.png"), Vector2(26.5, 70.0)],
	[preload("res://imagenes/robot/piezas/brazo_izquierdo.png"), Vector2(-49.0, 19.0)],
	[preload("res://imagenes/robot/piezas/brazo_derecho.png"), Vector2(54.0, 15.0)],
	[preload("res://imagenes/robot/piezas/torso.png"), Vector2(0.5, 24.5)],
	[preload("res://imagenes/robot/piezas/cabeza.png"), Vector2(-0.5, -54.0)],
]
const POSICIONES_PISO := [-118.0, -83.0, -49.0, -13.0, 38.0, 98.0]
const PISO := 199.0
const TAMANO_PISO := 0.67

var piezas: Array[Sprite2D] = []
var caidas: Array[Tween] = []


func _ready() -> void:
	for datos in PIEZAS:
		var pieza := Sprite2D.new()
		pieza.texture = datos[0]
		pieza.position = datos[1]
		add_child(pieza)
		piezas.append(pieza)
	hide()


func reiniciar() -> void:
	for caida in caidas:
		if caida.is_running():
			caida.kill()
	caidas.clear()
	for i in piezas.size():
		piezas[i].position = PIEZAS[i][1]
		piezas[i].scale = Vector2.ONE
		piezas[i].rotation = 0.0
	hide()


func soltar(indice: int) -> void:
	show()
	var pieza := piezas[indice]
	var duracion := 0.48 if indice < piezas.size() - 1 else 0.65
	var suelo := Vector2(POSICIONES_PISO[indice], PISO - pieza.texture.get_height() * TAMANO_PISO * 0.5)
	var caida := create_tween().set_parallel(true)
	caidas.append(caida)
	caida.tween_property(pieza, "position", suelo, duracion).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	caida.tween_property(pieza, "scale", Vector2.ONE * TAMANO_PISO, duracion).set_ease(Tween.EASE_OUT)
	if indice == piezas.size() - 1:
		caida.chain().tween_callback(func(): desarmado.emit())


func _draw() -> void:
	draw_line(Vector2(-137, PISO + 1.0), Vector2(137, PISO + 1.0), Color("#8a77ac"), 2.0, true)
