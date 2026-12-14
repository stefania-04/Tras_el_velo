extends Node2D
## ESCENA 2 – La pelea contra la Dama Tapada.
## Mateo (vida 100) pelea con las armas que recoja del suelo (tecla E).
## Gana si la vida de la Dama llega a 0; pierde si la suya llega a 0.

const Armas = preload("res://scripts/armas.gd")
const PickupScript = preload("res://scripts/pickup.gd")
const Dialogo = preload("res://scripts/dialogo.gd")

## false = escena 2 (pelea con armas del suelo) · true = escena 4 (final: calavera + lanza de chonta)
@export var modo_final := false

const ANCHO_BARRA_J := 148.0
const ANCHO_BARRA_B := 296.0

@onready var jugador = $Jugador
@onready var jefe = $Jefe
@onready var camara: Camera2D = $Camara

var ui: CanvasLayer
var barra_j: ColorRect
var barra_b: ColorRect
var lbl_arma: Label
var lbl_prompt: Label
var lbl_msg: Label
var lbl_sub: Label

var fin := false
var puede_reiniciar := false
var reinicio_total := false      # al terminar el juego, Enter vuelve a la escena 1
var vida_j_prev: int = 100
var vida_b_prev: int = 300
var reloj_cura := 0.0
var tw_shake: Tween
var tw_msg: Tween


func _ready() -> void:
    y_sort_enabled = true
    jefe.jugador = jugador
    jugador.boss = jefe
    if modo_final:
        jugador.equipar("lanza")
    _crear_ui()
    if modo_final:
        Sonido.musica("musica_final", -2.0, 1.5)
        Sonido.ambiente({"viento": -16.0}, 1.5)
    else:
        Sonido.musica("musica_pelea", -3.0, 1.5)
        Sonido.ambiente({"viento": -20.0, "grillos": -24.0}, 1.5)
    jugador.vida_cambiada.connect(_on_vida_jugador)
    jugador.arma_cambiada.connect(_on_arma)
    jugador.murio.connect(_on_murio)
    jefe.vida_cambiada.connect(_on_vida_jefe)
    jefe.fase_cambiada.connect(_on_fase)
    jefe.derrotada.connect(_on_derrotada)
    vida_j_prev = jugador.vida
    vida_b_prev = jefe.vida
    _on_vida_jugador(jugador.vida, jugador.vida_max)
    _on_vida_jefe(jefe.vida, jefe.vida_max)
    _on_arma(jugador.arma_id)
    _colocar_objetos()
    if modo_final:
        _mensaje("Solo la lanza de chonta puede herirla.\n¡Golpéala cuando quede aturdida!", 4.5)
    else:
        _mensaje("«Ven conmigo, Mateo...»\n¡Recoge un arma del suelo (E) y derrótala!", 4.0)


func _process(delta: float) -> void:
    if fin:
        lbl_prompt.visible = false
        return
    # de vez en cuando aparece un canelazo para curarse (máximo 2 en el suelo)
    reloj_cura += delta
    if reloj_cura >= 22.0:
        reloj_cura = 0.0
        if _contar_pickups("canelazo") < 2:
            _crear_pickup("canelazo", Vector2(randf_range(40.0, 600.0), randf_range(215.0, 330.0)), 0.0)
    var p = _buscar_pickup()
    if p != null and jugador.vivo:
        lbl_prompt.text = "[ E ] Recoger: " + p.nombre()
        lbl_prompt.visible = true
    else:
        lbl_prompt.visible = false


# --------------------------------------------------------------- objetos
func _colocar_objetos() -> void:
    if modo_final:
        _crear_pickup("canelazo", Vector2(300, 300), 0.0)
        _crear_pickup("canelazo", Vector2(560, 225), 0.0)
        return
    _crear_pickup("machete", Vector2(170, 300), 0.0)
    _crear_pickup("garrote", Vector2(330, 325), 0.0)
    _crear_pickup("crucifijo", Vector2(560, 230), 0.0)
    _crear_pickup("canelazo", Vector2(90, 230), 0.0)
    _crear_pickup("canelazo", Vector2(300, 215), 0.0)


func _crear_pickup(tipo: String, pos: Vector2, retraso: float) -> void:
    var p = PickupScript.new()
    p.tipo = tipo
    p.position = Vector2(clampf(pos.x, 24.0, 616.0), clampf(pos.y, 208.0, 335.0))
    p.retraso = retraso
    add_child(p)


func _contar_pickups(tipo: String) -> int:
    var n := 0
    for nodo in get_tree().get_nodes_in_group("pickups"):
        var p = nodo
        if is_instance_valid(p) and not p.is_queued_for_deletion() and p.tipo == tipo:
            n += 1
    return n


func _buscar_pickup():
    var mejor = null
    var mejor_d := 34.0
    for nodo in get_tree().get_nodes_in_group("pickups"):
        var p = nodo
        if not is_instance_valid(p) or p.is_queued_for_deletion():
            continue
        if not p.puede_recogerse():
            continue
        var d: float = p.position.distance_to(jugador.position)
        if d < mejor_d:
            mejor_d = d
            mejor = p
    return mejor


func _interactuar() -> void:
    if fin or not jugador.vivo:
        return
    var p = _buscar_pickup()
    if p == null:
        return
    if p.tipo == "canelazo":
        if jugador.vida >= jugador.vida_max:
            _mensaje("Ya tienes toda la vida.", 1.2)
            Sonido.sfx("error", -6.0)
            return
        jugador.curar(30)
        Sonido.sfx("curar", -4.0)
        p.queue_free()
        return
    # cambiar de arma: la que llevaba se queda en el suelo
    var anterior: String = jugador.arma_id
    var nueva: String = p.tipo
    p.queue_free()
    Sonido.sfx("select", -2.0)
    jugador.equipar(nueva)
    if anterior != "punos":
        _crear_pickup(anterior, jugador.position + Vector2(0.0, 4.0), 1.0)


# ---------------------------------------------------------------- eventos
func _on_vida_jugador(actual: int, maximo: int) -> void:
    barra_j.size.x = ANCHO_BARRA_J * float(actual) / float(maximo)
    if actual < vida_j_prev:
        _sacudir(3.0, 0.25)
    vida_j_prev = actual


func _on_vida_jefe(actual: int, maximo: int) -> void:
    barra_b.size.x = ANCHO_BARRA_B * float(actual) / float(maximo)
    if actual < vida_b_prev:
        _sacudir(1.5, 0.15)
    vida_b_prev = actual


func _on_arma(id: String) -> void:
    var d: Dictionary = Armas.datos(id)
    lbl_arma.text = "Arma: %s · daño %d" % [d["nombre"], d["dano"]]


func _on_fase(f: int) -> void:
    if fin:
        return
    _mensaje("¡La Dama se enfurece!  (fase %d de 3)" % f, 2.0)
    Sonido.sfx("golpe", -4.0, 0.8)
    Sonido.sfx("velo", 0.0, 0.6)
    _sacudir(4.0, 0.4)


func _on_murio() -> void:
    if fin:
        return
    fin = true
    Sonido.musica("", 0.0, 0.8)
    Sonido.sfx("derrota", -2.0)
    _mensaje_fijo("Mateo cayó...\nLa Dama Tapada se lo lleva a la oscuridad.")
    _habilitar_reinicio()


func _on_derrotada() -> void:
    if fin:
        return
    fin = true
    jugador.puede_actuar = false
    for o in get_tree().get_nodes_in_group("orbes"):
        o.queue_free()
    _sacudir(5.0, 0.5)
    Sonido.musica("", 0.0, 1.0)
    Sonido.sfx("golpe", -2.0, 0.6)
    Sonido.sfx("desvanece", -4.0)
    if modo_final:
        _epilogo()
    else:
        _huye_llorando()


func _habilitar_reinicio() -> void:
    await get_tree().create_timer(1.5).timeout
    puede_reiniciar = true
    lbl_sub.text = "Pulsa Enter o R para jugar otra vez"
    lbl_sub.visible = true


func _unhandled_input(event: InputEvent) -> void:
    var k := event as InputEventKey
    if k == null or not k.pressed or k.echo:
        return
    if k.keycode == KEY_E:
        _interactuar()
    elif puede_reiniciar and (k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER or k.keycode == KEY_R):
        puede_reiniciar = false
        if reinicio_total:
            get_tree().change_scene_to_file("res://scenes/escena1_calle.tscn")
        else:
            get_tree().reload_current_scene()


# ------------------------------------------------------------------ efectos
func _sacudir(fuerza: float, dur: float) -> void:
    if tw_shake:
        tw_shake.kill()
    tw_shake = create_tween()
    var pasos := 6
    for i in pasos:
        tw_shake.tween_property(camara, "offset", Vector2(randf_range(-fuerza, fuerza), randf_range(-fuerza, fuerza)), dur / float(pasos))
    tw_shake.tween_property(camara, "offset", Vector2.ZERO, 0.05)


func _mensaje(txt: String, dur: float) -> void:
    if tw_msg:
        tw_msg.kill()
    lbl_msg.text = txt
    lbl_msg.modulate.a = 1.0
    tw_msg = create_tween()
    tw_msg.tween_interval(dur)
    tw_msg.tween_property(lbl_msg, "modulate:a", 0.0, 0.6)


func _mensaje_fijo(txt: String) -> void:
    if tw_msg:
        tw_msg.kill()
    lbl_msg.text = txt
    lbl_msg.modulate.a = 1.0


# ---------------------------------------------------------------------- UI
func _etiqueta(tam: int, color: Color) -> Label:
    var l := Label.new()
    l.add_theme_font_size_override("font_size", tam)
    l.add_theme_color_override("font_color", color)
    l.add_theme_color_override("font_outline_color", Color.BLACK)
    l.add_theme_constant_override("outline_size", 3)
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return l


func _crear_barra(pos: Vector2, ancho: float, color: Color) -> ColorRect:
    var fondo := ColorRect.new()
    fondo.color = Color(0, 0, 0, 0.65)
    fondo.position = pos
    fondo.size = Vector2(ancho + 2.0, 10.0)
    fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
    ui.add_child(fondo)
    var relleno := ColorRect.new()
    relleno.color = color
    relleno.position = Vector2(1, 1)
    relleno.size = Vector2(ancho, 8)
    relleno.mouse_filter = Control.MOUSE_FILTER_IGNORE
    fondo.add_child(relleno)
    return relleno


func _crear_ui() -> void:
    ui = CanvasLayer.new()
    add_child(ui)

    var n_j := _etiqueta(10, Color("#9be08a"))
    n_j.text = "MATEO"
    n_j.position = Vector2(8, 2)
    ui.add_child(n_j)
    barra_j = _crear_barra(Vector2(8, 18), ANCHO_BARRA_J, Color("#4fc25a"))

    var n_b := _etiqueta(10, Color("#c9b6ff"))
    n_b.text = "LA DAMA CALAVERA" if modo_final else "LA DAMA TAPADA"
    n_b.position = Vector2(170, 2)
    n_b.size = Vector2(300, 14)
    n_b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    ui.add_child(n_b)
    barra_b = _crear_barra(Vector2(170, 18), ANCHO_BARRA_B, Color("#8a5cd6"))

    var ayuda := _etiqueta(9, Color(1, 1, 1, 0.55))
    ayuda.text = "WASD mover · Espacio/J/clic atacar · E recoger"
    ayuda.position = Vector2(8, 32)
    ui.add_child(ayuda)

    lbl_arma = _etiqueta(11, Color("#f2c46b"))
    lbl_arma.position = Vector2(8, 340)
    ui.add_child(lbl_arma)

    lbl_prompt = _etiqueta(12, Color("#f2c46b"))
    lbl_prompt.position = Vector2(120, 314)
    lbl_prompt.size = Vector2(400, 18)
    lbl_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    lbl_prompt.visible = false
    ui.add_child(lbl_prompt)

    lbl_msg = _etiqueta(16, Color.WHITE)
    lbl_msg.position = Vector2(40, 70)
    lbl_msg.size = Vector2(560, 70)
    lbl_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    lbl_msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    lbl_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    lbl_msg.modulate.a = 0.0
    ui.add_child(lbl_msg)

    lbl_sub = _etiqueta(12, Color("#f2c46b"))
    lbl_sub.position = Vector2(120, 150)
    lbl_sub.size = Vector2(400, 20)
    lbl_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    lbl_sub.visible = false
    ui.add_child(lbl_sub)


# ----------------------------------------------------- final de cada pelea
func _fundido_a_negro(dur: float) -> void:
    var capa := CanvasLayer.new()
    capa.layer = 20
    add_child(capa)
    var f := ColorRect.new()
    f.color = Color(0, 0, 0, 0)
    f.mouse_filter = Control.MOUSE_FILTER_IGNORE
    capa.add_child(f)
    f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var tw := create_tween()
    tw.tween_property(f, "color:a", 1.0, dur)
    await tw.finished


## Escena 2 -> la Dama huye llorando y empieza la persecución (escena 3).
func _huye_llorando() -> void:
    _mensaje_fijo("¡Ganaste! La Dama Tapada huye entre lamentos y llantos...\n«Aaaay... aaaay...»")
    Sonido.bucle("llanto", -14.0, 1.5)
    await get_tree().create_timer(3.6).timeout
    await _fundido_a_negro(1.0)
    get_tree().change_scene_to_file("res://scenes/escena3_persecucion.tscn")


## Escena 4 -> el tío despierta, se oyen los lamentos y "Continuará...".
func _epilogo() -> void:
    _mensaje_fijo("La Dama Calavera se desvanece...")
    Sonido.sfx("victoria", -4.0)
    await get_tree().create_timer(2.6).timeout
    lbl_msg.modulate.a = 0.0
    var dlg = Dialogo.new()
    add_child(dlg)
    await dlg.decir([
        ["Mateo", "¿A dónde se fue...?"],
        ["Detective Salcedo", "No importa, Mateo. Ya no volverá esta noche. ¡Apúrate y ayúdame con tu tío!"],
        ["Tío Casimiro", "¿Eh...? ¿Qué pasó? Sobrino, conocí a una linda chica... ¿sabes dónde está?"],
        ["Mateo", "Ay, tío... mejor vámonos a casa."],
    ])
    _mensaje_fijo("(a lo lejos se oyen otra vez los lamentos de la Dama...)")
    Sonido.bucle("llanto", -22.0, 2.0)
    await get_tree().create_timer(3.8).timeout
    await _fundido_a_negro(1.5)
    var capa := CanvasLayer.new()
    capa.layer = 21
    add_child(capa)
    Sonido.sfx("continuara", -2.0)
    Sonido.detener("llanto", 4.0)
    Sonido.detener("viento", 4.0)
    var l := _etiqueta(26, Color.WHITE)
    l.text = "CONTINUARÁ..."
    l.position = Vector2(0, 130)
    l.size = Vector2(640, 40)
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    capa.add_child(l)
    var l2 := _etiqueta(12, Color("#f2c46b"))
    l2.text = "Pulsa Enter para jugar de nuevo desde el principio"
    l2.position = Vector2(0, 190)
    l2.size = Vector2(640, 20)
    l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    capa.add_child(l2)
    reinicio_total = true
    puede_reiniciar = true
