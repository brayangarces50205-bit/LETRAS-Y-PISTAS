extends Control

const Banco = preload("res://script/palabras.gd")
const MAX_ERRORES := 6
const CUBOS_POR_NIVEL := 5
const ALFABETO := "QWERTYUIOPASDFGHJKLÑZXCVBNM"

var nivel := 0
var ronda := 0
var errores := 0
var usadas: Array[String] = []
var rescate_usado := false
var fase := "inicio"
var ficha: Array = []
var bolsa: Array = []
var resueltas: Array[String] = []
var teclas := {}
var salto: Tween
var robot_desarmable := preload("res://script/robot_desarmable.gd").new()

@onready var teclado: GridContainer = $Tablero/Teclado
@onready var nivel_texto: Label = $Tablero/Nivel
@onready var pista: Label = $Tablero/Pista
@onready var palabra: Label = $Tablero/Palabra
@onready var estado: Label = $Tablero/Estado
@onready var intentos: Label = $Tarjeta/Intentos
@onready var robot: AnimatedSprite2D = $Tarjeta/Robot
@onready var imagen: TextureRect = $Tarjeta/Imagen
@onready var rescate: Button = $Tablero/Rescate
@onready var avanzar: Button = $Tablero/Avanzar
var menu: Button
var mundo := preload("res://scenas/mundo.tscn").instantiate()
var portada := preload("res://scenas/portada.tscn").instantiate()
var historieta := preload("res://scenas/historieta.tscn").instantiate()
var victoria := preload("res://scenas/victoria.tscn").instantiate()


func _ready() -> void:
	robot_desarmable.position = robot.position
	$Tarjeta.add_child(robot_desarmable)
	robot_desarmable.desarmado.connect(mostrar_derrota)
	for letra in ALFABETO:
		var boton := Button.new()
		boton.text = letra
		boton.custom_minimum_size = Vector2(44, 41)
		boton.disabled = true
		boton.pressed.connect(elegir_letra.bind(letra))
		teclado.add_child(boton)
		teclas[letra] = boton
	rescate.pressed.connect(usar_rescate)
	avanzar.pressed.connect(siguiente)
	mundo.position = Vector2(40, 130)
	mundo.hide()
	add_child(mundo)
	mundo.cubo_encontrado.connect(abrir_cubo)
	menu = Button.new()
	menu.text = "Menú principal"
	menu.position = Vector2(730, 48)
	menu.size = Vector2(230, 50)
	menu.hide()
	add_child(menu)
	menu.pressed.connect(mostrar_inicio)
	avanzar.text = "Jugar"
	add_child(portada)
	$Tarjeta.hide()
	$Tablero.hide()
	portada.empezar.pressed.connect(siguiente)
	historieta.hide()
	add_child(historieta)
	historieta.get_node("Continuar").pressed.connect(siguiente)
	historieta.get_node("Volver").pressed.connect(mostrar_inicio)
	victoria.hide()
	add_child(victoria)
	victoria.get_node("Repetir").pressed.connect(siguiente)
	victoria.get_node("Volver").pressed.connect(mostrar_inicio)
	portada.mostrar()


func siguiente() -> void:
	$Boton.play()
	match fase:
		"inicio", "final":
			victoria.hide()
			nivel = 0
			ronda = 0
			bolsa.clear()
			resueltas.clear()
			ficha = []
			mundo.reiniciar()
			if not $FondoMusical.playing:
				$FondoMusical.play()
			fase = "historieta"
			portada.ocultar()
			$Tarjeta.hide()
			$Tablero.hide()
			menu.hide()
			historieta.show()
			historieta.get_node("Continuar").grab_focus()
			return
		"historieta":
			historieta.hide()
		"acierto":
			ronda += 1
			if ronda == CUBOS_POR_NIVEL:
				nivel += 1
				ronda = 0
				bolsa.clear()
				resueltas.clear()
		"derrota":
			cargar_palabra()
			return
		_:
			return
	mostrar_mundo()


func mostrar_mundo() -> void:
	portada.ocultar()
	fase = "explorar"
	$Tarjeta.hide()
	$Tablero.hide()
	menu.show()
	menu.release_focus()
	mundo.explorar(nivel, ronda)


func abrir_cubo(indice: int) -> void:
	if fase == "explorar" and indice == ronda:
		$Boton.play()
		cargar_palabra()


func mostrar_inicio() -> void:
	$Boton.play()
	$FondoMusical.stop()
	$Acierto.stop()
	fase = "inicio"
	victoria.hide()
	historieta.hide()
	mundo.reiniciar()
	$Tarjeta.hide()
	$Tablero.hide()
	nivel = 0
	ronda = 0
	errores = 0
	usadas.clear()
	rescate_usado = false
	ficha = []
	reiniciar_robot()
	nivel_texto.text = "2 niveles · 5 palabras por nivel"
	pista.text = "Explora con el robot y toca los cubos para descubrir las palabras de su bitácora."
	palabra.text = ""
	estado.text = ""
	intentos.text = "%d de %d intentos" % [MAX_ERRORES, MAX_ERRORES]
	teclado.hide()
	rescate.hide()
	menu.hide()
	avanzar.text = "Jugar"
	portada.mostrar()


func reiniciar_robot() -> void:
	robot_desarmable.reiniciar()
	if salto and salto.is_running():
		salto.kill()
	robot.position = Vector2(150, 223)
	robot.scale = Vector2.ONE
	robot.show()
	robot.play("espera")
	imagen.hide()
	imagen.texture = null


func sacar_palabra() -> Array:
	if bolsa.is_empty():
		var anterior: String = ficha[0] if not ficha.is_empty() else ""
		for candidata: Array in Banco.NIVELES[nivel].palabras:
			if candidata[0] != anterior and not resueltas.has(candidata[0]):
				bolsa.append(candidata)
		bolsa.shuffle()
	return bolsa.pop_back()


func cargar_palabra() -> void:
	mundo.detener()
	$Tarjeta.show()
	$Tablero.show()
	ficha = sacar_palabra()
	fase = "jugando"
	errores = 0
	usadas.clear()
	rescate_usado = false
	reiniciar_robot()
	menu.show()
	nivel_texto.text = "Nivel %d de 2 · %s   |   Palabra %d de 5" % [nivel + 1, Banco.NIVELES[nivel].tema, ronda + 1]
	pista.text = ficha[2]
	estado.text = ""
	avanzar.hide()
	teclado.show()
	rescate.show()
	for boton in teclas.values():
		boton.disabled = false
	actualizar_tablero()


func _unhandled_key_input(event: InputEvent) -> void:
	if fase != "jugando" or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.unicode == 0 or event.ctrl_pressed or event.alt_pressed or event.meta_pressed:
		return
	var letra := letra_base(String.chr(event.unicode).to_upper())
	if teclas.has(letra):
		elegir_letra(letra)
		get_viewport().set_input_as_handled()


func letra_base(texto: String) -> String:
	return texto.replace("Á", "A").replace("É", "E").replace("Í", "I").replace("Ó", "O").replace("Ú", "U").replace("Ü", "U")


func elegir_letra(letra: String) -> void:
	if fase != "jugando" or usadas.has(letra):
		return
	$Boton.play()
	marcar_letra(letra)
	var correcta := letra_base(ficha[0]).contains(letra)
	if not correcta:
		errores += 1
		robot.hide()
		robot_desarmable.soltar(errores - 1)
	estado.text = "¡Esa letra sí está!" if correcta else "La %s no está en la palabra." % letra
	actualizar_tablero()


func marcar_letra(letra: String) -> void:
	usadas.append(letra)
	teclas[letra].disabled = true


func usar_rescate() -> void:
	if fase != "jugando" or errores < 2 or rescate_usado:
		return
	$Boton.play()
	rescate_usado = true
	for letra in ficha[0]:
		var base := letra_base(letra)
		if not usadas.has(base):
			marcar_letra(base)
			estado.text = "La pista de rescate reveló la %s." % letra
			break
	actualizar_tablero()


func actualizar_tablero() -> void:
	var letras: PackedStringArray = []
	var completa := true
	for letra in ficha[0]:
		var visible_letra := usadas.has(letra_base(letra))
		letras.append(letra if visible_letra else "_")
		completa = completa and visible_letra
	palabra.text = " ".join(letras)
	intentos.text = "%d de %d intentos" % [MAX_ERRORES - errores, MAX_ERRORES]
	rescate.disabled = errores < 2 or rescate_usado
	rescate.text = "Rescate usado" if rescate_usado else "Pista de rescate" if errores >= 2 else "Rescate tras 2 errores"
	if completa:
		ganar_palabra()
	elif errores == MAX_ERRORES:
		fase = "perdiendo"
		teclado.hide()
		rescate.hide()


func mostrar_derrota() -> void:
	if fase != "perdiendo":
		return
	fase = "derrota"
	nivel_texto.text = "¡Perdiste! · Nivel %d" % (nivel + 1)
	palabra.text = ficha[0]
	estado.text = "La palabra era %s. Puedes intentar con una nueva." % ficha[0]
	finalizar_turno("Intentar de nuevo")


func ganar_palabra() -> void:
	robot_desarmable.reiniciar()
	robot.show()
	fase = "acierto"
	resueltas.append(ficha[0])
	$Acierto.play()
	estado.text = "¿Sabías que…? " + ficha[3]
	imagen.texture = load("res://imagenes/fotos/%s.jpg" % ficha[1]) as Texture2D
	if ronda == CUBOS_POR_NIVEL - 1 and nivel == Banco.NIVELES.size() - 1:
		mostrar_victoria()
		return
	imagen.show()
	robot.position = Vector2(246, 389)
	robot.scale = Vector2(0.60, 0.60)
	robot.frame = 0
	robot.play("celebrar")
	salto = create_tween()
	salto.tween_property(robot, "position:y", 360.0, 0.27)
	salto.tween_property(robot, "position:y", 389.0, 0.40)
	var texto := "Seguir explorando"
	if ronda == CUBOS_POR_NIVEL - 1:
		nivel_texto.text = "¡Nivel 1 completado! · 5 de 5 palabras"
		texto = "Viajar al espacio"
	finalizar_turno(texto)


func mostrar_victoria() -> void:
	fase = "final"
	$Tarjeta.hide()
	$Tablero.hide()
	menu.hide()
	victoria.get_node("Palabra").text = String(ficha[0]).capitalize()
	victoria.get_node("Foto").texture = imagen.texture
	victoria.get_node("Dato").text = ficha[3]
	var mascota: AnimatedSprite2D = victoria.get_node("Robot")
	mascota.stop()
	victoria.show()
	mascota.play("celebrar")
	victoria.get_node("Repetir").grab_focus()


func finalizar_turno(texto: String) -> void:
	teclado.hide()
	rescate.hide()
	avanzar.text = texto
	avanzar.show()
	avanzar.grab_focus()
