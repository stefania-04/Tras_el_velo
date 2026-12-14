extends Node2D
## ESCENA 3 – La persecución, la señorita del velo y el callejón.
## Tras la pelea, el detective se une a Mateo y siguen los lamentos de la Dama.
## En el camino una señorita hermosa (con velo) les señala el callejón más oscuro.
## Ahí duerme el tío Casimiro... y la señorita resulta ser la Dama Tapada.
## Termina cuando el detective le da la lanza de chonta a Mateo.

const Dialogo = preload("res://scripts/dialogo.gd")
const Obstaculo = preload("res://scripts/obstaculo.gd")

enum Estado { LIBRE, CINEMATICA }

const X_CHICA := 1850.0
const X_CALLEJON := 2230.0
const X_TIO := 2440.0
const OBSTACULOS := [
    ["cajon", 420.0, 300.0],
    ["barril", 620.0, 286.0],
    ["cajon", 830.0, 322.0],
    ["bote", 1010.0, 296.0],
    ["barril", 1210.0, 312.0],
    ["cajon", 1380.0, 282.0],
    ["bote", 1540.0, 326.0],
    ["barril", 1700.0, 296.0],
]

var estado: Estado = Estado.CINEMATICA
var etapa := 0              # 0 persecución · 1 hacia el callejón · 2 dentro · 3 tío encontrado
var t := 0.0
var detective_sigue := false
var reloj_lamento := 4.0
var tw_lamento: Tween
var tw_item: Tween
var llanto_apagado := false

var dlg
var fade: ColorRect
var lbl_obj: Label
var lbl_lamento: Label
var lbl_item: Label

@onready var jugador = $Jugador
@onready var detective = $Detective
@onready var chica = $Chica
@onready var dama = $Dama
@onready var fondo = $Fondo


func _ready() -> void:
    dlg = Dialogo.new()
    add_child(dlg)
    _crear_ui()
    _crear_audio()
    for d in OBSTACULOS:
        var o = Obstaculo.new()
        o.tipo = d[0]
        o.position = Vector2(d[1], d[2])
        add_child(o)
    jugador.puede_moverse = false
    detective.position = Vector2(-40.0, 306.0)
    await _inicio()


# ------------------------------------------------------------------ flujo
func _inicio() -> void:
    fade.color = Color.BLACK
    var tw := create_tween()
    tw.tween_property(fade, "color:a", 0.0, 1.2)
    await tw.finished
    # el detective llega corriendo
    detective.camina = true
    var tw2 := create_tween()
    tw2.tween_property(detective, "position", Vector2(70.0, 306.0), 1.6)
    await tw2.finished
    detective.camina = false
    await _hablar([
        ["Detective Salcedo", "¡Mateo! Lo vi todo desde la esquina... ¡un niño venciendo a la Dama Tapada!"],
        ["Detective Salcedo", "Ella castiga a los hombres mujeriegos, y tú eres un alma limpia. Por eso no pudo contigo."],
        ["Mateo", "Salió huyendo, pero..."],
    ])
    _iniciar_llanto()               # empieza a oírse el llanto a lo lejos
    await _hablar([
        ["Mateo", "¿Escucha eso? Está llorando."],
        ["Dama Tapada", "(a lo lejos) Aaaay... mi hijo... aaaaay..."],
        ["Detective Salcedo", "Sí, la oigo. Viene de más adelante. Si la seguimos, quizá nos lleve hasta tu tío."],
        ["Mateo", "¡No la perdamos!"],
    ])
    detective_sigue = true
    etapa = 0
    estado = Estado.LIBRE
    jugador.puede_moverse = true
    jugador.mult_velocidad = 1.5
    fondo.tension = 0.3
    lbl_obj.text = "¡Persigue los lamentos de la Dama!  →"


func _process(delta: float) -> void:
    t += delta
    queue_redraw()
    _seguir_detective(delta)
    _actualizar_llanto(delta)
    if estado != Estado.LIBRE:
        return
    if etapa == 0:
        _lamentos(delta)
    var x: float = jugador.position.x
    if etapa == 0 and x > X_CHICA - 110.0:
        etapa = 1
        _encuentro_chica()
    elif etapa == 1 and x > X_CALLEJON:
        etapa = 2
        chica.modulate.a = 0.0      # queda atrás, fuera de la cámara
        lbl_obj.text = "Busca a tu tío en el callejón  →"
    elif etapa == 2 and x > X_TIO:
        etapa = 3
        _encontrar_tio()


func _seguir_detective(delta: float) -> void:
    if not detective_sigue:
        return
    var objetivo: Vector2 = jugador.position + Vector2(-34.0, 6.0)
    var d: Vector2 = objetivo - detective.position
    detective.camina = d.length() > 5.0
    detective.position += d * minf(1.0, 5.0 * delta)


func _lamentos(delta: float) -> void:
    reloj_lamento -= delta
    if reloj_lamento > 0.0:
        return
    reloj_lamento = randf_range(5.0, 7.0)
    var frases := [
        "«Aaaay... mi niño... aaaay...»",
        "«¿Por qué me hacen esto?... aaaay...»",
        "«Nadie me ve el rostro... aaaay...»",
    ]
    lbl_lamento.text = frases[randi() % frases.size()]
    if tw_lamento:
        tw_lamento.kill()
    tw_lamento = create_tween()
    tw_lamento.tween_property(lbl_lamento, "modulate:a", 1.0, 0.4)
    tw_lamento.tween_interval(1.8)
    tw_lamento.tween_property(lbl_lamento, "modulate:a", 0.0, 0.6)


func _hablar(l: Array) -> void:
    estado = Estado.CINEMATICA
    jugador.puede_moverse = false
    await dlg.decir(l)


func _encuentro_chica() -> void:
    estado = Estado.CINEMATICA
    jugador.puede_moverse = false
    jugador.mult_velocidad = 1.0
    jugador.forzar_caminar = true
    var tw := create_tween()
    tw.tween_property(jugador, "position", Vector2(X_CHICA - 70.0, 304.0), 0.9)
    await tw.finished
    jugador.forzar_caminar = false
    fondo.tension = 0.0
    await _hablar([
        ["Mateo", "Señorita... ¿no escuchó un llanto de mujer por aquí?"],
        ["Detective Salcedo", "Disculpe la hora, señorita. Perseguimos esa voz. ¿La vio pasar?"],
        ["Señorita", "Qué caballeros tan valientes... Sí, la escuché. Lloraba muy cerca de aquí."],
        ["Señorita", "Vayan por aquel callejón, el más oscuro de la cuadra. Ahí encontrarán lo que buscan."],
        ["Detective Salcedo", "(en voz baja) Mírala, Mateo... con esa belleza, una dama así no puede mentir."],
        ["Mateo", "Muchas gracias, señorita."],
    ])
    jugador.puede_moverse = true
    estado = Estado.LIBRE
    lbl_obj.text = "Entra al callejón oscuro  →"


func _encontrar_tio() -> void:
    estado = Estado.CINEMATICA
    jugador.puede_moverse = false
    lbl_obj.text = ""
    await _hablar([
        ["Mateo", "¡Tío Casimiro!"],
        ["Detective Salcedo", "Está vivo. Solo duerme la mona... con su botella de caña bien agarrada."],
        ["Mateo", "¡Tío, despierte!"],
        ["Tío Casimiro", "Zzz... qué linda señorita... zzz..."],
    ])
    llanto_apagado = true           # el llanto se apaga de golpe
    await _hablar([
        ["Mateo", "¿Señorita...? Un momento. ¿Por qué ese llanto se apagó justo aquí?"],
    ])
    await _revelacion()


func _revelacion() -> void:
    # la señorita aparece a la entrada del callejón
    jugador.mirando = -1
    fondo.tension = 0.8
    dama.position = Vector2(2340.0, 302.0)
    dama.volteada = true
    Sonido.sfx("campana", -2.0)
    Sonido.bucle("latido", -12.0, 0.5, "SFX")
    var tw := create_tween()
    tw.tween_property(dama, "modulate:a", 1.0, 1.6)
    await tw.finished
    await _hablar([
        ["Dama Tapada", "Gracias por acompañarme hasta mi casa, caballeros."],
        ["Detective Salcedo", "¿Señorita...? ¡Esa voz!"],
        ["Dama Tapada", "¿Les gustó mi rostro? Así me ven los hombres... antes de verme como soy."],
    ])
    # se arranca el velo: versión calavera, y se apagan los faroles
    estado = Estado.CINEMATICA
    Sonido.sfx("velo", 0.0)
    await _temblor(0.8)
    Sonido.detener("latido", 0.0)   # el latido se corta de golpe
    Sonido.sfx("golpe", 0.0)
    _apagon_diferido()
    Sonido.bucle("viento", -26.0, 1.5)
    Sonido.detener("grillos", 1.0)
    Sonido.bucle("dron", -12.0, 2.5, "Musica")
    fade.color = Color(1, 1, 1, 0.9)
    dama.calavera = true
    fondo.tension = 0.0
    fondo.solo_farol = 5            # queda un solo farol encendido
    var tw2 := create_tween()
    tw2.tween_property(fade, "color:a", 0.0, 0.7)
    await tw2.finished
    await _hablar([
        ["Dama Tapada", "Soy la que llora por los hombres que nunca fueron fieles... No podrán derrotarme con objetos normales."],
        ["Detective Salcedo", "Mateo, yo no puedo pelear contra ella. Tengo amores en cada provincia del Ecuador, y ella ataca directo a los mujeriegos. Me acabaría en segundos."],
        ["Mateo", "¡¿En cada provincia?!"],
        ["Detective Salcedo", "Veinticuatro, hijo. Es un trabajo de tiempo completo. Pero tengo algo para ti."],
        ["Detective Salcedo", "La lanza de chonta, de los tsáchilas. Madera de chonta: la usaban para cazar y, sobre todo, en rituales de protección espiritual."],
        ["Detective Salcedo", "Es lo único que puede herirla. Tú eres un niño y tienes el alma limpia. ¡Ahora es tu turno!"],
        ["Mateo", "Entonces... yo la enfrentaré."],
    ])
    _mostrar_item("Obtuviste: LANZA DE CHONTA")
    await get_tree().create_timer(2.4).timeout
    var tw3 := create_tween()
    tw3.tween_property(fade, "color", Color(0, 0, 0, 1), 1.2)
    await tw3.finished
    get_tree().change_scene_to_file("res://scenes/escena4_calavera.tscn")


# ----------------------------------------------------------------- audio
func _crear_audio() -> void:
    Sonido.musica("", 0.0, 1.5)
    # viento y grillos de noche; el llanto que venía de la escena 2 sigue sonando
    Sonido.ambiente({"viento": -12.0, "grillos": -28.0}, 1.5, ["llanto"])


func _iniciar_llanto() -> void:
    llanto_apagado = false
    Sonido.bucle("llanto", -26.0, 0.0)


func _volumen_llanto() -> float:
    if llanto_apagado:
        return -60.0
    var x: float = jugador.position.x
    if etapa == 0:      # suena más fuerte conforme avanzas
        return remap(clampf(x, 100.0, X_CHICA), 100.0, X_CHICA, -26.0, -10.0)
    if etapa == 1:
        if estado == Estado.CINEMATICA:
            return -24.0    # baja mientras hablan con la señorita
        return remap(clampf(x, X_CHICA, X_CALLEJON), X_CHICA, X_CALLEJON, -14.0, -6.0)
    return remap(clampf(x, X_CALLEJON, X_TIO), X_CALLEJON, X_TIO, -6.0, 0.0)


func _actualizar_llanto(delta: float) -> void:
    var p := Sonido.obtener("llanto")
    if p == null:
        return
    p.volume_db = lerpf(p.volume_db, _volumen_llanto(), minf(1.0, 3.0 * delta))
    if llanto_apagado and p.volume_db < -50.0:
        Sonido.detener("llanto", 0.0)


func _apagon_diferido() -> void:
    await get_tree().create_timer(0.35).timeout
    Sonido.sfx("apagon", -4.0)


func _temblor(dur: float) -> void:
    var cam: Camera2D = jugador.get_node("Camera2D")
    var tw := create_tween()
    for i in 12:
        tw.tween_property(cam, "offset", Vector2(randf_range(-4.0, 4.0), randf_range(-3.0, 3.0)), dur / 12.0)
    tw.tween_property(cam, "offset", Vector2.ZERO, 0.05)
    await tw.finished


func _mostrar_item(txt: String) -> void:
    lbl_item.text = txt
    Sonido.sfx("item", -2.0)
    if tw_item:
        tw_item.kill()
    tw_item = create_tween()
    tw_item.tween_property(lbl_item, "modulate:a", 1.0, 0.4)
    tw_item.tween_interval(1.8)
    tw_item.tween_property(lbl_item, "modulate:a", 0.0, 0.4)


# ------------------------------------------------------- luces del lamento
func _draw() -> void:
    if etapa != 0:
        return
    # luces violetas que guían hacia donde llora la Dama
    for i in 14:
        var wx := 260.0 + float(i) * 125.0
        var wy := 285.0 + sin(t * 1.7 + float(i)) * 22.0
        var a := 0.5 + 0.5 * sin(t * 3.0 + float(i) * 1.3)
        draw_circle(Vector2(wx, wy), 12.0, Color(0.7, 0.55, 1.0, 0.06 + 0.06 * a))
        draw_circle(Vector2(wx, wy), 6.0, Color(0.8, 0.65, 1.0, 0.18 + 0.2 * a))
        draw_circle(Vector2(wx, wy), 2.5, Color(1.0, 1.0, 1.0, 0.5 + 0.4 * a))


# -------------------------------------------------------------------- UI
func _etiqueta(tam: int, color: Color) -> Label:
    var l := Label.new()
    l.add_theme_font_size_override("font_size", tam)
    l.add_theme_color_override("font_color", color)
    l.add_theme_color_override("font_outline_color", Color.BLACK)
    l.add_theme_constant_override("outline_size", 3)
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return l


func _crear_ui() -> void:
    var ui := CanvasLayer.new()
    add_child(ui)

    lbl_obj = _etiqueta(11, Color("#f2c46b"))
    lbl_obj.position = Vector2(8, 6)
    ui.add_child(lbl_obj)

    var ayuda := _etiqueta(9, Color(1, 1, 1, 0.5))
    ayuda.text = "WASD / Flechas: mover · Espacio / Enter / clic: avanzar diálogo"
    ayuda.position = Vector2(8, 340)
    ui.add_child(ayuda)

    lbl_lamento = _etiqueta(14, Color("#c9b6ff"))
    lbl_lamento.position = Vector2(0, 40)
    lbl_lamento.size = Vector2(640, 24)
    lbl_lamento.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    lbl_lamento.modulate.a = 0.0
    ui.add_child(lbl_lamento)

    lbl_item = _etiqueta(18, Color("#f2c46b"))
    lbl_item.position = Vector2(0, 110)
    lbl_item.size = Vector2(640, 30)
    lbl_item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    lbl_item.modulate.a = 0.0
    ui.add_child(lbl_item)

    var capa := CanvasLayer.new()
    capa.layer = 10
    add_child(capa)
    fade = ColorRect.new()
    fade.color = Color.BLACK
    fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    capa.add_child(fade)
    fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
