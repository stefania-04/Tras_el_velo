extends Node2D
## LA DAMA TAPADA (jefe).
## Estados: APARECE -> ACECHA -> [AVISO -> EMBISTE] | CONJURA | [DESAPARECE -> REAPARECE -> AVISO]
## Fase 1: vida > 200 · Fase 2: > 100 · Fase 3: el resto (más rápida y con más orbes).
## Después de cada ataque se queda "aturdida" un momento: ahí es cuando hay que golpearla.

signal vida_cambiada(actual: int, maximo: int)
signal fase_cambiada(fase: int)
signal derrotada

const OrbeScript = preload("res://scripts/orbe.gd")
const DibujoDama = preload("res://scripts/dibujo_dama.gd")

enum Estado { APARECE, ACECHA, AVISO, EMBISTE, CONJURA, DESAPARECE, REAPARECE, MUERTA }

const X_MIN := 24.0
const X_MAX := 616.0
const Y_MIN := 205.0
const Y_MAX := 335.0
const DANO_EMBESTIDA := 18
const DANO_ORBE := 10

@export var calavera := false   # true = versión calavera (escena 4): empieza en fase 2

var vida_max: int = 300
var vida: int = 300
var estado: Estado = Estado.APARECE
var tiempo := 0.0               # tiempo dentro del estado actual (negativo = pausa extra)
var t := 0.0
var fase := 1
var jugador = null              # lo asigna la escena
var dir_embestida: Vector2 = Vector2.RIGHT
var ya_golpeo := false
var disparado := false
var parpadeo := 0.0
var ultimo_ataque := -1


func _ready() -> void:
    modulate.a = 0.0
    if calavera:
        fase = 2
        Sonido.sfx("golpe", -4.0, 0.8)
    Sonido.sfx("velo", -2.0, 0.7)
    Sonido.sfx("campana", -4.0, 0.6)


func _physics_process(delta: float) -> void:
    t += delta
    parpadeo = maxf(0.0, parpadeo - delta)
    if estado != Estado.MUERTA:
        tiempo += delta
    var hay_jugador: bool = jugador != null and is_instance_valid(jugador) and jugador.vivo
    match estado:
        Estado.APARECE:
            modulate.a = clampf(tiempo / 1.8, 0.0, 1.0)
            if tiempo >= 2.0:
                _cambiar(Estado.ACECHA)
                tiempo = -0.4
        Estado.ACECHA:
            _acechar(delta, hay_jugador)
        Estado.AVISO:
            _aviso(hay_jugador)
        Estado.EMBISTE:
            _embestir(delta, hay_jugador)
        Estado.CONJURA:
            if tiempo >= 0.7 and not disparado:
                disparado = true
                _lanzar_orbes(hay_jugador)
            if tiempo >= 1.2:
                _cambiar(Estado.ACECHA)
                tiempo = -0.5
        Estado.DESAPARECE:
            modulate.a = clampf(1.0 - tiempo / 0.35, 0.0, 1.0)
            if tiempo >= 0.35:
                _teletransportar()
                _cambiar(Estado.REAPARECE)
        Estado.REAPARECE:
            modulate.a = clampf(tiempo / 0.35, 0.0, 1.0)
            if tiempo >= 0.35:
                modulate.a = 1.0
                _cambiar(Estado.AVISO)
    queue_redraw()


# ------------------------------------------------------------ comportamiento
func _cambiar(e: Estado) -> void:
    match e:
        Estado.AVISO:
            Sonido.sfx("aviso", -7.0)
        Estado.EMBISTE:
            Sonido.sfx("embestida", -5.0)
        Estado.CONJURA:
            Sonido.sfx("conjuro", -5.0)
        Estado.DESAPARECE:
            Sonido.sfx("velo", -4.0, 1.3)
        Estado.REAPARECE:
            Sonido.sfx("velo", -4.0, 0.8)
    estado = e
    tiempo = 0.0
    disparado = false
    ya_golpeo = false


func _espera() -> float:
    match fase:
        1:
            return 1.7
        2:
            return 1.2
    return 0.8


func _dur_aviso() -> float:
    return 0.75 if fase < 3 else 0.55


func _acechar(delta: float, hay_jugador: bool) -> void:
    if not hay_jugador or tiempo < 0.0:
        return
    var a: Vector2 = jugador.position - position
    if a.length() > 64.0:
        position += a.normalized() * 32.0 * delta
        _limitar()
    if tiempo >= _espera():
        _elegir_ataque()


func _elegir_ataque() -> void:
    var opciones: Array = [0, 1]            # 0 = embestida, 1 = orbes
    if fase >= 2:
        opciones.append(2)                  # 2 = desaparece y embiste por la espalda
    var r: int = opciones[randi() % opciones.size()]
    if opciones.size() > 1 and r == ultimo_ataque:
        r = opciones[(opciones.find(r) + 1) % opciones.size()]
    ultimo_ataque = r
    match r:
        0:
            _cambiar(Estado.AVISO)
        1:
            _cambiar(Estado.CONJURA)
        _:
            _cambiar(Estado.DESAPARECE)


func _aviso(hay_jugador: bool) -> void:
    var dur := _dur_aviso()
    # la línea roja sigue a Mateo y se "congela" justo antes de embestir
    if hay_jugador and tiempo < dur - 0.15:
        var d: Vector2 = (jugador.position - position).normalized()
        if d != Vector2.ZERO:
            dir_embestida = d
    if tiempo >= dur:
        _cambiar(Estado.EMBISTE)


func _embestir(delta: float, hay_jugador: bool) -> void:
    position += dir_embestida * 340.0 * delta
    _limitar()
    if not ya_golpeo and hay_jugador and position.distance_to(jugador.position) < 24.0:
        var dio: bool = jugador.recibir_dano(DANO_EMBESTIDA, position)
        if dio:
            ya_golpeo = true
    if tiempo >= 0.42:
        _cambiar(Estado.ACECHA)
        tiempo = -0.7       # aturdida: ventana para atacarla


func _lanzar_orbes(hay_jugador: bool) -> void:
    Sonido.sfx("orbe", -6.0, 1.0 - 0.1 * float(fase - 1))
    var vel: float = 95.0 + 15.0 * float(fase - 1)
    var origen: Vector2 = position + Vector2(0.0, -26.0)
    if randi() % 2 == 0:
        # anillo de orbes
        var n: int = 8 + 2 * (fase - 1)
        var desfase: float = randf() * TAU
        for i in n:
            var ang: float = desfase + TAU * float(i) / float(n)
            _crear_orbe(origen, Vector2.from_angle(ang) * vel)
    else:
        # abanico dirigido a Mateo
        var base: float = PI
        if hay_jugador:
            base = (jugador.position + Vector2(0.0, -18.0) - origen).angle()
        var k: int = 3 if fase == 1 else 5
        for i in k:
            var ang: float = base + (float(i) - float(k - 1) / 2.0) * 0.30
            _crear_orbe(origen, Vector2.from_angle(ang) * vel * 1.15)


func _crear_orbe(pos: Vector2, v: Vector2) -> void:
    var o = OrbeScript.new()
    o.position = pos
    o.vel = v
    o.dano = DANO_ORBE
    o.jugador = jugador
    get_parent().add_child(o)


func _teletransportar() -> void:
    if jugador != null and is_instance_valid(jugador):
        var lado: float = -float(jugador.mirando)      # detrás de Mateo
        var destino: Vector2 = jugador.position + Vector2(lado * 80.0, 0.0)
        if destino.x < X_MIN + 10.0 or destino.x > X_MAX - 10.0:
            destino.x = jugador.position.x - lado * 80.0
        position = destino
    else:
        position = Vector2(320.0, 265.0)
    _limitar()


func _limitar() -> void:
    position.x = clampf(position.x, X_MIN, X_MAX)
    position.y = clampf(position.y, Y_MIN, Y_MAX)


# -------------------------------------------------------------------- daño
func _fase_actual() -> int:
    if calavera:
        return 2 if vida > 120 else 3
    if vida > 200:
        return 1
    if vida > 100:
        return 2
    return 3


## Devuelve true si el golpe sí le hizo daño (no puede ser dañada mientras aparece o se teletransporta).
func recibir_dano(cantidad: int, _desde: Vector2) -> bool:
    if estado == Estado.MUERTA or estado == Estado.APARECE or estado == Estado.DESAPARECE or estado == Estado.REAPARECE:
        return false
    vida = maxi(0, vida - cantidad)
    parpadeo = 0.15
    vida_cambiada.emit(vida, vida_max)
    if vida <= 0:
        _morir()
        return true
    var f := _fase_actual()
    if f != fase:
        fase = f
        fase_cambiada.emit(fase)
        if estado == Estado.ACECHA:
            _cambiar(Estado.DESAPARECE)
    return true


func _morir() -> void:
    estado = Estado.MUERTA
    derrotada.emit()
    var tw := create_tween()
    tw.tween_property(self, "modulate:a", 0.0, 2.2)


# ------------------------------------------------------------------ dibujo
func _draw() -> void:
    var fl := sin(t * 1.8) * 2.0 - 3.0
    var conjurando := estado == Estado.CONJURA
    # línea de aviso de la embestida
    if estado == Estado.AVISO:
        draw_line(Vector2.ZERO, dir_embestida * 230.0, Color(1.0, 0.2, 0.3, 0.25 + 0.2 * sin(t * 30.0)), 12.0)
    # aura fantasmal
    var extra := (tiempo * 30.0) if conjurando else 0.0
    for r in [46.0, 34.0, 22.0]:
        draw_circle(Vector2(0, -30 + fl), r + extra, Color(0.5, 1.0, 0.7, 0.05) if calavera else Color(0.55, 0.65, 1.0, 0.04))
    # sombra tenue
    draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.3))
    draw_circle(Vector2.ZERO, 12.0, Color(0, 0, 0, 0.25))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    # falda larga
    var falda := PackedVector2Array([
        Vector2(-9, -30 + fl), Vector2(9, -30 + fl), Vector2(17, -2 + fl), Vector2(-17, -2 + fl)
    ])
    draw_colored_polygon(falda, Color("#0c0a12"))
    draw_polyline(PackedVector2Array([falda[0], falda[3], falda[2], falda[1]]), Color("#3a3350"), 1.0)
    # manto que cubre torso y cabeza
    var manto := PackedVector2Array([
        Vector2(-11, -28 + fl), Vector2(11, -28 + fl), Vector2(8, -46 + fl), Vector2(0, -53 + fl), Vector2(-8, -46 + fl)
    ])
    draw_colored_polygon(manto, Color("#17131f"))
    draw_polyline(PackedVector2Array([manto[0], manto[4], manto[3], manto[2], manto[1]]), Color("#3a3350"), 1.0)
    # brazos en alto al conjurar
    if conjurando:
        draw_line(Vector2(8, -36 + fl), Vector2(18, -54 + fl), Color("#17131f"), 3.0)
        draw_line(Vector2(-8, -36 + fl), Vector2(-18, -54 + fl), Color("#17131f"), 3.0)
        draw_circle(Vector2(18, -54 + fl), 2.5, Color("#d8d0e0"))
        draw_circle(Vector2(-18, -54 + fl), 2.5, Color("#d8d0e0"))
    if calavera:
        DibujoDama.cara(self, fl, t)
    else:
        # rostro cubierto: solo brillan los ojos
        draw_rect(Rect2(-5, -44 + fl, 10, 6), Color("#0a080e"))
        var br := 0.6 + 0.4 * sin(t * 4.0)
        var ojo := Color(1.0, 0.9, 0.55, br) if fase < 3 else Color(1.0, 0.3, 0.3, br)
        draw_circle(Vector2(-2, -41 + fl), 1.2, ojo)
        draw_circle(Vector2(2, -41 + fl), 1.2, ojo)
    # destello al recibir un golpe
    if parpadeo > 0.0:
        draw_circle(Vector2(0, -30 + fl), 20.0, Color(1, 1, 1, 0.45))
