extends Node2D
## ESCENA 1 – "La noche que se perdió don Casimiro"
## Mateo busca a su tío Casimiro, que salió a beber con sus amigos y no volvió.
## Debe hablar con 3 vecinos para reunir 3 pistas; luego encuentra al detective
## que su tía contrató, y la Dama Tapada aparece al final de la calle.

signal dialogo_terminado

enum Estado { EXPLORAR, DIALOGO, CINEMATICA, FIN }

const PISTAS_TXT := {
    "farolero": "Salió solo de la cantina, cantando, rumbo al último farol.",
    "vendedora": "Hablaba con alguien de manto negro bajo un farol.",
    "borracho": "Se fue a acompañar a una señora de rostro cubierto.",
}

var estado: Estado = Estado.CINEMATICA
var pistas: Array = []          # ids de las pistas ya obtenidas
var lineas: Array = []
var idx := 0
var escribiendo := false
var tw_texto: Tween
var npcs: Array = []

@onready var jugador = $Jugador
@onready var detective = $Detective
@onready var dama = $Dama
@onready var fondo = $Fondo

var ui: CanvasLayer
var panel: PanelContainer
var lbl_nombre: Label
var lbl_texto: Label
var lbl_aviso: Label
var lbl_ayuda: Label
var lbl_objetivo: Label
var lbl_pistas: Label
var lbl_titulo: Label
var fade: ColorRect


func _ready() -> void:
    npcs = [$Farolero, $Vendedora, $Borracho, $Detective]
    _crear_ui()
    _actualizar_pistas()
    Sonido.musica("musica_calle", -2.0, 2.0)
    Sonido.ambiente({"viento": -18.0, "grillos": -20.0}, 2.0)
    jugador.puede_moverse = false
    await _intro()
    _explorar()


# ------------------------------------------------------------------ flujo
func _intro() -> void:
    fade.color = Color.BLACK
    lbl_titulo.modulate.a = 0.0
    var tw := create_tween()
    tw.tween_property(lbl_titulo, "modulate:a", 1.0, 1.4)
    tw.tween_interval(2.0)
    tw.tween_property(lbl_titulo, "modulate:a", 0.0, 1.0)
    tw.tween_property(fade, "color:a", 0.0, 1.5)
    await tw.finished
    await _dialogo([
        ["Mateo", "Mi tío Casimiro salió anoche a beber con sus amigos y no volvió a casa."],
        ["Mateo", "Mi tía está desesperada. Alguien en esta calle tuvo que verlo... Voy a preguntar a los vecinos."],
    ])


func _explorar() -> void:
    estado = Estado.EXPLORAR
    jugador.puede_moverse = true


func _process(_delta: float) -> void:
    if estado != Estado.EXPLORAR:
        lbl_aviso.visible = false
        return
    lbl_aviso.visible = _npc_cercano() != null
    # no se puede pasar al final de la calle sin las 3 pistas
    if jugador.position.x > 1250.0 and pistas.size() < 3:
        jugador.position.x = 1230.0
        _faltan_pistas()


func _npc_cercano():
    for n in npcs:
        if n.tipo == "detective" and pistas.size() < 3:
            continue
        if jugador.position.distance_to(n.position) < 55.0:
            return n
    return null


func _faltan_pistas() -> void:
    Sonido.sfx("error", -6.0)
    await _dialogo([["Mateo", "Todavía me faltan pistas. Debo hablar con los vecinos antes de seguir."]])
    _explorar()


func _hablar(n) -> void:
    Sonido.sfx("pregunta", -4.0)
    match n.tipo:
        "farolero":
            await _hablar_pista(n, "farolero", [
                ["Viejo Farolero", "Buenas noches, Mateo. ¿Qué hace en la calle a estas horas?"],
                ["Mateo", "Busco a mi tío Casimiro. Salió anoche con sus amigos y no regresó."],
                ["Viejo Farolero", "Ah, don Casimiro... Lo vi salir de la cantina pasada la medianoche, cantando a todo pulmón. Iba solo; sus amigos se quedaron adentro."],
                ["Viejo Farolero", "Tomó la calle hacia el último farol. Le advertí que de noche anda una dama tapada por ahí... y se rió de mí."],
            ], [
                ["Viejo Farolero", "Ojalá aparezca, hijo. Esta calle de noche no es para andar solo."],
            ])
        "vendedora":
            await _hablar_pista(n, "vendedora", [
                ["Doña Rosa", "¡Mateo! ¿Un canelazo para el frío?"],
                ["Mateo", "Gracias, doña Rosa. Busco a mi tío Casimiro, ¿lo vio pasar?"],
                ["Doña Rosa", "Claro que sí. Pasó tambaleándose y me pidió un canelazo fiado. Se lo tomó de un trago."],
                ["Doña Rosa", "Luego se quedó hablando con alguien bajo el farol. Yo solo alcancé a ver un manto negro. Qué raro, a esa hora..."],
            ], [
                ["Doña Rosa", "Tome, llévese un canelazo para el camino. Está calientito."],
            ])
        "borracho":
            await _hablar_pista(n, "borracho", [
                ["Don Pepe", "Hic... ¡Mateo! Tu tío es el mejor... hic... compañero de tragos."],
                ["Mateo", "Don Pepe, ¿a dónde se fue mi tío?"],
                ["Don Pepe", "Dijo que iba a acompañar a una señorita a su casa. Una señora muy fina... ¡que ni se le veía la cara, jajaja!"],
                ["Don Pepe", "Y me dejó pagando la cuenta. Dile que me debe cinco dólares... hic."],
            ], [
                ["Don Pepe", "Zzz... ¿eh? ¿Quién anda ahí?... hic."],
            ])
        "detective":
            await _final_detective()


func _hablar_pista(n, id: String, primera: Array, repetir: Array) -> void:
    if pistas.has(id):
        await _dialogo(repetir)
        _explorar()
        return
    await _dialogo(primera)
    pistas.append(id)
    Sonido.sfx("pista", -2.0)
    n.marcador = false
    _actualizar_pistas()
    if pistas.size() >= 3:
        await _dialogo([
            ["Mateo", "Tres vecinos y los tres hablan de lo mismo: una mujer de manto negro..."],
            ["Mateo", "Allá al fondo, bajo el último farol, hay un hombre con gabardina. Quizá él sepa algo."],
        ])
        detective.marcador = true
    _explorar()


func _final_detective() -> void:
    await _dialogo([
        ["Detective Salcedo", "Alto ahí, joven. Soy Ramiro Salcedo, detective. Su tía me contrató para encontrar a don Casimiro Villamar."],
        ["Mateo", "¡Es mi tío! Hablé con tres vecinos: salió solo y cantando, hablaba con un manto negro bajo un farol, y se fue a acompañar a una señora sin rostro."],
        ["Detective Salcedo", "Un manto negro... Encontré su sombrero justo aquí, bajo este farol. Sin una sola huella alrededor."],
        ["Detective Salcedo", "Llevo veinte años buscando gente perdida, y esto me suena a una vieja historia de esta calle: la Dama Tapada."],
        ["Mateo", "Don Aurelio me lo advirtió, pero pensé que eran cuentos."],
        ["Detective Salcedo", "(en voz baja) No se voltee, joven. ¿Siente ese frío?"],
    ])
    estado = Estado.CINEMATICA
    detective.marcador = false
    Sonido.musica("", 0.0, 3.0)
    Sonido.bucle("dron", -16.0, 3.0, "Musica")
    Sonido.sfx("apagon", -6.0)

    # los faroles parpadean y la dama aparece al fondo de la calle
    var tw := create_tween().set_parallel(true)
    tw.tween_property(fondo, "tension", 1.0, 1.5)
    tw.tween_property(dama, "modulate:a", 1.0, 2.5).set_delay(0.8)
    await tw.finished
    dama.volteada = true
    dama.llamando = true
    Sonido.sfx("campana", -4.0, 0.8)

    await _dialogo([["Mateo", "Ahí está... al final de la calle. Y parece que nos llama."]])
    estado = Estado.CINEMATICA
    await _final()


func _final() -> void:
    Sonido.sfx("golpe", 0.0, 0.9)
    Sonido.detener("grillos", 0.5)
    await _temblor(0.7)
    fondo.faroles_apagados = true
    Sonido.sfx("apagon", -2.0)
    fade.color = Color(1, 1, 1, 1)
    var tw := create_tween()
    tw.tween_property(fade, "color", Color(0, 0, 0, 1), 1.6)
    await tw.finished
    estado = Estado.FIN
    lbl_titulo.text = "¡Enfréntala!"
    Sonido.sfx("aviso", -6.0)
    lbl_titulo.modulate.a = 0.0
    var tw2 := create_tween()
    tw2.tween_property(lbl_titulo, "modulate:a", 1.0, 1.5)
    await tw2.finished
    await get_tree().create_timer(2.0).timeout
    get_tree().change_scene_to_file("res://scenes/escena2_jefe.tscn")


func _temblor(dur: float) -> void:
    var cam: Camera2D = jugador.get_node("Camera2D")
    var tw := create_tween()
    for i in 12:
        tw.tween_property(cam, "offset", Vector2(randf_range(-4.0, 4.0), randf_range(-3.0, 3.0)), dur / 12.0)
    tw.tween_property(cam, "offset", Vector2.ZERO, 0.05)
    await tw.finished


func _actualizar_pistas() -> void:
    var txt := "PISTAS %d/3" % pistas.size()
    for id in pistas:
        txt += "\n• " + PISTAS_TXT[id]
    lbl_pistas.text = txt


# --------------------------------------------------------------- diálogo
func _dialogo(l: Array) -> void:
    estado = Estado.DIALOGO
    jugador.puede_moverse = false
    lineas = l
    idx = 0
    panel.visible = true
    _mostrar_linea()
    await dialogo_terminado


func _mostrar_linea() -> void:
    var l: Array = lineas[idx]
    var texto: String = l[1]
    lbl_nombre.text = l[0]
    lbl_texto.text = texto
    lbl_texto.visible_characters = 0
    escribiendo = true
    Sonido.voz(l[0], texto.length() * 0.025)
    if tw_texto:
        tw_texto.kill()
    tw_texto = create_tween()
    tw_texto.tween_property(lbl_texto, "visible_characters", texto.length(), texto.length() * 0.025)
    tw_texto.finished.connect(func(): escribiendo = false)


func _avanzar() -> void:
    Sonido.sfx("click", -4.0)
    if escribiendo:
        Sonido.voz_parar()
        if tw_texto:
            tw_texto.kill()
        lbl_texto.visible_characters = -1
        escribiendo = false
        return
    idx += 1
    if idx >= lineas.size():
        panel.visible = false
        dialogo_terminado.emit()
    else:
        _mostrar_linea()


func _unhandled_input(event: InputEvent) -> void:
    var click := event is InputEventMouseButton and (event as InputEventMouseButton).pressed
    var toque := event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed
    if not (event.is_action_pressed("ui_accept") or click or toque):
        return
    if estado == Estado.DIALOGO:
        _avanzar()
    elif estado == Estado.EXPLORAR:
        var n = _npc_cercano()
        if n != null:
            _hablar(n)


# -------------------------------------------------------------------- UI
func _etiqueta_hud(tam: int, color: Color) -> Label:
    var l := Label.new()
    l.add_theme_font_size_override("font_size", tam)
    l.add_theme_color_override("font_color", color)
    l.add_theme_color_override("font_outline_color", Color.BLACK)
    l.add_theme_constant_override("outline_size", 3)
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return l


func _crear_ui() -> void:
    ui = CanvasLayer.new()
    add_child(ui)

    fade = ColorRect.new()
    fade.color = Color.BLACK
    fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    ui.add_child(fade)
    fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    lbl_titulo = Label.new()
    lbl_titulo.text = "LA DAMA TAPADA\nCapítulo 1 · La noche que se perdió don Casimiro"
    lbl_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    lbl_titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    lbl_titulo.add_theme_font_size_override("font_size", 20)
    lbl_titulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
    ui.add_child(lbl_titulo)
    lbl_titulo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    lbl_ayuda = _etiqueta_hud(10, Color(1, 1, 1, 0.55))
    lbl_ayuda.text = "WASD/Flechas: mover · Espacio: hablar"
    lbl_ayuda.position = Vector2(8, 4)
    ui.add_child(lbl_ayuda)

    lbl_objetivo = _etiqueta_hud(11, Color("#f2c46b"))
    lbl_objetivo.text = "Objetivo: reunir 3 pistas sobre el tío Casimiro"
    lbl_objetivo.position = Vector2(8, 20)
    ui.add_child(lbl_objetivo)

    lbl_pistas = _etiqueta_hud(10, Color(0.9, 0.95, 1.0, 0.95))
    lbl_pistas.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    ui.add_child(lbl_pistas)
    lbl_pistas.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    lbl_pistas.offset_left = -250
    lbl_pistas.offset_right = -8
    lbl_pistas.offset_top = 4
    lbl_pistas.offset_bottom = 90

    lbl_aviso = _etiqueta_hud(12, Color("#f2c46b"))
    lbl_aviso.text = "[ Espacio / Enter ] Hablar"
    lbl_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    lbl_aviso.visible = false
    ui.add_child(lbl_aviso)
    lbl_aviso.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
    lbl_aviso.offset_top = -30
    lbl_aviso.offset_bottom = -10

    panel = PanelContainer.new()
    panel.visible = false
    var sb := StyleBoxFlat.new()
    sb.bg_color = Color(0.05, 0.04, 0.09, 0.92)
    sb.border_color = Color("#c9a85a")
    sb.set_border_width_all(2)
    sb.set_corner_radius_all(4)
    sb.set_content_margin_all(8)
    panel.add_theme_stylebox_override("panel", sb)
    ui.add_child(panel)
    panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
    panel.offset_left = 20
    panel.offset_right = -20
    panel.offset_top = -100
    panel.offset_bottom = -12
    panel.grow_vertical = Control.GROW_DIRECTION_BEGIN

    var vb := VBoxContainer.new()
    panel.add_child(vb)

    lbl_nombre = Label.new()
    lbl_nombre.add_theme_font_size_override("font_size", 12)
    lbl_nombre.add_theme_color_override("font_color", Color("#f2c46b"))
    vb.add_child(lbl_nombre)

    lbl_texto = Label.new()
    lbl_texto.add_theme_font_size_override("font_size", 12)
    lbl_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    lbl_texto.custom_minimum_size = Vector2(560, 40)
    vb.add_child(lbl_texto)
