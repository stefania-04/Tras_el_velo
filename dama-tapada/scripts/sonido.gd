extends Node
## SISTEMA DE AUDIO CENTRAL (autoload "Sonido": se puede usar desde cualquier script).
##
## Buses (se crean solos al iniciar):  Master -> Musica · Ambiente · SFX
##   · Musica   : música de fondo (una a la vez, con crossfade)
##   · Ambiente : viento, grillos, llanto... (bucles)
##   · SFX      : pasos, golpes, efectos sueltos y voces de diálogo
##
## Uso rápido:
##   Sonido.sfx("punch", -2.0)                       # efecto suelto (elige una variante al azar)
##   Sonido.musica("musica_pelea", -2.0, 1.5)        # música con fundido (reemplaza la anterior)
##   Sonido.ambiente({"viento": -14.0}, 1.5)         # fija el ambiente de la escena
##   Sonido.bucle("llanto", -20.0, 1.0)              # inicia/ajusta un bucle con nombre
##   Sonido.detener("llanto", 1.0)                   # lo apaga con fundido
##   Sonido.voz("Mateo", 1.5)                        # "blips" de texto de diálogo
##
## Controles del jugador:  M = silenciar · - / + = bajar / subir volumen general

const RUTA := "res://audio/"
const MAX_SFX := 24
const CONFIG := "user://audio.cfg"

## volumen base (dB) de cada bus
const BUSES := {"Musica": -8.0, "Ambiente": -3.0, "SFX": 0.0}

## nombre lógico -> archivos (sin extensión). Se elige uno al azar en cada uso.
const SONIDOS := {
    "paso": ["paso_0", "paso_1", "paso_2", "paso_3", "paso_4"],
    "swish": ["swish_0", "swish_1", "swish_2"],
    "punch": ["punch_0", "punch_1", "punch_2"],
    "madera": ["madera_0", "madera_1", "madera_2"],
    "metal": ["metal_0", "metal_1", "metal_2"],
    "cristal": ["cristal_0", "cristal_1", "cristal_2"],
    "dano": ["dano_0", "dano_1", "dano_2"],
    "suave": ["suave_0", "suave_1"],
    "click": ["click_0", "click_1", "click_2"],
    "pregunta": ["pregunta_0", "pregunta_1"],
    "select": ["select_0", "select_1"],
}

## tono de la voz de cada personaje (blips de diálogo)
const VOCES := {
    "Mateo": 1.35, "Detective": 0.9, "Dama": 0.62, "Señorita": 1.25,
    "Tío": 0.75, "Viejo": 0.7, "Doña": 1.1, "Don": 0.85,
}

var _cache: Dictionary = {}
var _bucles: Dictionary = {}        # nombre -> AudioStreamPlayer
var _activos := 0
var _voz_id := 0
var _volumen := 1.0                 # 0..1 (volumen general que elige el jugador)
var _silencio := false
var _aviso_lbl: Label
var _tw_aviso: Tween


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _crear_buses()
    _cargar_config()
    _aplicar_volumen()
    var capa := CanvasLayer.new()
    capa.layer = 100
    add_child(capa)
    _aviso_lbl = Label.new()
    _aviso_lbl.add_theme_font_size_override("font_size", 10)
    _aviso_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
    _aviso_lbl.add_theme_constant_override("outline_size", 3)
    _aviso_lbl.position = Vector2(500, 340)
    _aviso_lbl.size = Vector2(132, 14)
    _aviso_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    _aviso_lbl.modulate.a = 0.0
    _aviso_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
    capa.add_child(_aviso_lbl)


# ----------------------------------------------------------------- buses
func _crear_buses() -> void:
    for nombre in BUSES:
        if AudioServer.get_bus_index(nombre) == -1:
            AudioServer.add_bus()
            var i := AudioServer.bus_count - 1
            AudioServer.set_bus_name(i, nombre)
            AudioServer.set_bus_send(i, "Master")
        AudioServer.set_bus_volume_db(AudioServer.get_bus_index(nombre), BUSES[nombre])
    # limitador en el Master: evita saturación cuando suenan muchos efectos a la vez
    if AudioServer.get_bus_effect_count(0) == 0:
        var lim := AudioEffectLimiter.new()
        lim.ceiling_db = -1.0
        AudioServer.add_bus_effect(0, lim)


func _aplicar_volumen() -> void:
    AudioServer.set_bus_volume_db(0, linear_to_db(maxf(_volumen, 0.0001)))
    AudioServer.set_bus_mute(0, _silencio)


func _cargar_config() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(CONFIG) == OK:
        _volumen = clampf(float(cfg.get_value("audio", "volumen", 1.0)), 0.0, 1.0)
        _silencio = bool(cfg.get_value("audio", "silencio", false))


func _guardar_config() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("audio", "volumen", _volumen)
    cfg.set_value("audio", "silencio", _silencio)
    cfg.save(CONFIG)


func _unhandled_input(event: InputEvent) -> void:
    var k := event as InputEventKey
    if k == null or not k.pressed or k.echo:
        return
    match k.keycode:
        KEY_M:
            _silencio = not _silencio
            _mostrar_aviso("Sonido: NO" if _silencio else "Sonido: SÍ")
        KEY_MINUS, KEY_KP_SUBTRACT:
            _volumen = clampf(_volumen - 0.1, 0.0, 1.0)
            _silencio = false
            _mostrar_aviso("Volumen: %d%%" % roundi(_volumen * 100.0))
        KEY_EQUAL, KEY_PLUS, KEY_KP_ADD:
            _volumen = clampf(_volumen + 0.1, 0.0, 1.0)
            _silencio = false
            _mostrar_aviso("Volumen: %d%%" % roundi(_volumen * 100.0))
        _:
            return
    _aplicar_volumen()
    _guardar_config()


func _mostrar_aviso(txt: String) -> void:
    _aviso_lbl.text = txt
    _aviso_lbl.modulate.a = 1.0
    if _tw_aviso:
        _tw_aviso.kill()
    _tw_aviso = create_tween()
    _tw_aviso.tween_interval(1.2)
    _tw_aviso.tween_property(_aviso_lbl, "modulate:a", 0.0, 0.5)


# ------------------------------------------------------------ recursos
func _stream(nombre: String) -> AudioStream:
    var archivo: String = nombre
    if SONIDOS.has(nombre):
        var lista: Array = SONIDOS[nombre]
        archivo = lista[randi() % lista.size()]
    if _cache.has(archivo):
        return _cache[archivo]
    var ruta := RUTA + archivo + ".ogg"
    if not ResourceLoader.exists(ruta):
        push_warning("Sonido no encontrado: " + ruta)
        return null
    var st: AudioStream = load(ruta)
    _cache[archivo] = st
    return st


# ---------------------------------------------------------- efectos sueltos
## Reproduce un efecto una vez. db = volumen · pitch = tono · variacion = azar de tono (0.08 = ±8 %)
func sfx(nombre: String, db: float = 0.0, pitch: float = 1.0, variacion: float = 0.0, bus: String = "SFX") -> AudioStreamPlayer:
    if _activos >= MAX_SFX:
        return null
    var st := _stream(nombre)
    if st == null:
        return null
    var p := AudioStreamPlayer.new()
    p.stream = st
    p.volume_db = db
    p.pitch_scale = pitch * randf_range(1.0 - variacion, 1.0 + variacion)
    p.bus = bus
    add_child(p)
    _activos += 1
    p.finished.connect(func():
        _activos -= 1
        p.queue_free())
    p.play()
    return p


## Sonido del golpe de cada arma al dar en el blanco.
func golpe_arma(id: String) -> void:
    match id:
        "garrote":
            sfx("madera", -2.0, 1.0, 0.06)
        "machete":
            sfx("metal", -3.0, 1.0, 0.06)
        "crucifijo":
            sfx("campana", -6.0, 1.7)
            sfx("cristal", -4.0, 1.0, 0.05)
        "lanza":
            sfx("madera", -4.0, 1.25, 0.05)
            sfx("cristal", -3.0, 0.8, 0.05)
        _:
            sfx("punch", -2.0, 1.0, 0.08)
    sfx("cristal", -12.0, 0.6)      # eco fantasmal: la Dama no es de este mundo


# ------------------------------------------------------------------ bucles
func _fade(p: AudioStreamPlayer, db: float, dur: float) -> Tween:
    if p.has_meta("tw"):
        var viejo = p.get_meta("tw")
        if viejo is Tween and viejo.is_valid():
            viejo.kill()
    if dur <= 0.0:
        p.volume_db = db
        return null
    var tw := create_tween()
    p.set_meta("tw", tw)
    tw.tween_property(p, "volume_db", db, dur)
    return tw


## Inicia un bucle con nombre (o ajusta su volumen si ya está sonando).
func bucle(nombre: String, db: float = 0.0, fade: float = 1.0, bus: String = "Ambiente") -> AudioStreamPlayer:
    if _bucles.has(nombre):
        var existente = _bucles[nombre]
        if is_instance_valid(existente):
            _fade(existente, db, fade)
            return existente
    var st := _stream(nombre)
    if st == null:
        return null
    var copia: AudioStream = st.duplicate()
    copia.set("loop", true)
    var p := AudioStreamPlayer.new()
    p.stream = copia
    p.bus = bus
    p.volume_db = -60.0 if fade > 0.0 else db
    add_child(p)
    p.play()
    _bucles[nombre] = p
    _fade(p, db, fade)
    return p


## Devuelve el reproductor de un bucle que esté sonando (o null).
func obtener(nombre: String) -> AudioStreamPlayer:
    if _bucles.has(nombre) and is_instance_valid(_bucles[nombre]):
        return _bucles[nombre]
    return null


func detener(nombre: String, fade: float = 1.0) -> void:
    if not _bucles.has(nombre):
        return
    var p = _bucles[nombre]
    _bucles.erase(nombre)
    if not is_instance_valid(p):
        return
    if fade <= 0.0:
        p.queue_free()
        return
    var tw := _fade(p, -60.0, fade)
    tw.finished.connect(p.queue_free)


func detener_todo(fade: float = 1.0) -> void:
    for n in _bucles.keys():
        detener(n, fade)


## Música de fondo: reemplaza (con fundido) cualquier otra música. "" = silencio.
func musica(nombre: String, db: float = 0.0, fade: float = 1.5) -> void:
    for n in _bucles.keys():
        var p = _bucles[n]
        if n != nombre and is_instance_valid(p) and p.bus == "Musica":
            detener(n, fade)
    if nombre != "":
        bucle(nombre, db, fade, "Musica")


## Fija el ambiente de la escena: {"viento": -14.0, "grillos": -22.0}.
## Apaga los ambientes anteriores que no estén en la lista (salvo los de "conservar").
func ambiente(config: Dictionary, fade: float = 1.5, conservar: Array = []) -> void:
    for n in _bucles.keys():
        var p = _bucles[n]
        if is_instance_valid(p) and p.bus == "Ambiente" and not config.has(n) and not conservar.has(n):
            detener(n, fade)
    for n in config:
        bucle(n, float(config[n]), fade, "Ambiente")


# ------------------------------------------------------- voces de diálogo
## "Blips" mientras se escribe el texto. Se cancela solo al llamar a voz_parar() o voz() de nuevo.
func voz(personaje: String, duracion: float) -> void:
    _voz_id += 1
    var id := _voz_id
    var tono := 1.0
    for k in VOCES:
        if personaje.begins_with(k):
            tono = VOCES[k]
    var n := int(duracion / 0.075)
    for i in n:
        if id != _voz_id:
            return
        sfx("blip", -13.0, tono, 0.07)
        await get_tree().create_timer(0.075).timeout


func voz_parar() -> void:
    _voz_id += 1
