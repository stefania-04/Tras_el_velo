extends CharacterBody2D
## Mateo en combate: vida, ataque cuerpo a cuerpo y arma equipada.
## Controles: WASD/Flechas = mover · Espacio / J / clic izquierdo = atacar.
## (Recoger armas con E lo maneja escena2.gd)

signal vida_cambiada(actual: int, maximo: int)
signal arma_cambiada(id: String)
signal murio

const Armas = preload("res://scripts/armas.gd")
const VELOCIDAD := 95.0
const DURACION_ATAQUE := 0.22   # animación del golpe
const RETARDO_GOLPE := 0.08     # el daño se aplica a mitad de la animación
const INVULNERABLE := 0.9       # segundos sin recibir daño tras un golpe
## sonido del ataque de cada arma: [volumen dB, tono]
const SWISH := {
    "punos": [-12.0, 1.4], "garrote": [-6.0, 0.9], "machete": [-5.0, 1.15],
    "crucifijo": [-6.0, 0.75], "lanza": [-5.0, 1.0],
}

var vida_max: int = 100
var vida: int = 100
var arma_id: String = "punos"
var vivo := true
var puede_actuar := true
var boss = null                 # lo asigna la escena

var mirando := 1
var caminando := false
var t := 0.0
var reloj := 0.0
var cd := 0.0
var atacando := 0.0
var golpe_pendiente := false
var timer_golpe := 0.0
var invuln := 0.0
var empuje: Vector2 = Vector2.ZERO
var reloj_paso := 0.0


func _ready() -> void:
    motion_mode = CharacterBody2D.MOTION_MODE_FLOATING


func _physics_process(delta: float) -> void:
    reloj += delta
    cd = maxf(0.0, cd - delta)
    invuln = maxf(0.0, invuln - delta)
    atacando = maxf(0.0, atacando - delta)

    var dir := Vector2.ZERO
    if puede_actuar and vivo:
        dir.x = float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
        dir.y = float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
        dir = dir.normalized()
        if _quiere_atacar() and cd <= 0.0:
            _atacar()

    velocity = dir * VELOCIDAD + empuje
    empuje = empuje.move_toward(Vector2.ZERO, 700.0 * delta)
    move_and_slide()
    # límites de la arena
    position.x = clampf(position.x, 20.0, 620.0)
    position.y = clampf(position.y, 205.0, 335.0)

    if golpe_pendiente:
        timer_golpe -= delta
        if timer_golpe <= 0.0:
            golpe_pendiente = false
            if vivo:
                _resolver_golpe()

    if dir.x > 0.0 and atacando <= 0.0:
        mirando = 1
    elif dir.x < 0.0 and atacando <= 0.0:
        mirando = -1
    caminando = dir != Vector2.ZERO
    if caminando:
        reloj_paso -= delta
        if reloj_paso <= 0.0:
            reloj_paso = 0.286
            Sonido.sfx("paso", -8.0, 1.0, 0.1)
    else:
        reloj_paso = 0.0
    t += delta * (11.0 if caminando else 2.0)

    # parpadeo mientras es invulnerable
    if invuln > 0.0 and int(reloj * 20.0) % 2 == 0:
        modulate.a = 0.35
    else:
        modulate.a = 1.0
    queue_redraw()


func _quiere_atacar() -> bool:
    return Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_J) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)


func _atacar() -> void:
    var d: Dictionary = Armas.datos(arma_id)
    cd = float(d["cd"])
    atacando = DURACION_ATAQUE
    golpe_pendiente = true
    timer_golpe = RETARDO_GOLPE
    var sw: Array = SWISH.get(arma_id, [-6.0, 1.0])
    Sonido.sfx("swish", sw[0], sw[1], 0.08)
    # si la Dama está cerca, Mateo se voltea hacia ella (golpear es más fácil)
    if boss != null and is_instance_valid(boss):
        var dx: float = boss.position.x - position.x
        if absf(dx) < 90.0 and absf(boss.position.y - position.y) < 40.0:
            mirando = 1 if dx >= 0.0 else -1


func _resolver_golpe() -> void:
    if boss == null or not is_instance_valid(boss):
        return
    var d: Dictionary = Armas.datos(arma_id)
    var alcance: float = float(d["alcance"])
    var rel: Vector2 = boss.position - position
    if absf(rel.y) > 26.0:
        return
    if rel.x * float(mirando) < -6.0:      # está a mi espalda
        return
    if absf(rel.x) > alcance + 12.0:
        return
    if boss.recibir_dano(int(d["dano"]), position):
        Sonido.golpe_arma(arma_id)


# ------------------------------------------------------------------ API
func recibir_dano(cantidad: int, desde: Vector2) -> bool:
    if not vivo or invuln > 0.0:
        return false
    vida = maxi(0, vida - cantidad)
    Sonido.sfx("dano", -2.0, 1.0, 0.06)
    invuln = INVULNERABLE
    var empujar: Vector2 = position - desde
    if empujar.length() < 0.01:
        empujar = Vector2(-float(mirando), 0.0)
    empuje = empujar.normalized() * 170.0
    vida_cambiada.emit(vida, vida_max)
    if vida <= 0:
        vivo = false
        puede_actuar = false
        golpe_pendiente = false
        modulate.a = 1.0
        murio.emit()
    return true


func curar(cantidad: int) -> void:
    if not vivo:
        return
    vida = mini(vida_max, vida + cantidad)
    vida_cambiada.emit(vida, vida_max)


func equipar(id: String) -> void:
    arma_id = id
    arma_cambiada.emit(id)


# ---------------------------------------------------------------- dibujo
func _draw() -> void:
    var s := float(mirando)
    var bob := absf(sin(t)) * 2.0 if caminando else sin(t) * 0.6
    var paso := sin(t) * 4.0 if caminando else 0.0
    # sombra
    draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.35))
    draw_circle(Vector2.ZERO, 11.0, Color(0, 0, 0, 0.4))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    if not vivo:
        # Mateo cae al suelo
        draw_set_transform(Vector2(0, -2), 1.45 * s, Vector2.ONE)
        bob = 0.0
        paso = 0.0
    # piernas
    draw_rect(Rect2(-5.0 + paso * 0.5, -10, 4, 10), Color("#2b2f45"))
    draw_rect(Rect2(1.0 - paso * 0.5, -10, 4, 10), Color("#2b2f45"))
    # camisa, cinturón y brazos
    draw_rect(Rect2(-6, -26 - bob, 12, 17), Color("#d9d2c0"))
    draw_rect(Rect2(-6, -16 - bob, 12, 3), Color("#6b3f2a"))
    draw_rect(Rect2(-8, -25 - bob, 3, 11), Color("#d9d2c0"))
    draw_rect(Rect2(5, -25 - bob, 3, 11), Color("#d9d2c0"))
    # cabeza
    draw_circle(Vector2(0, -32 - bob), 6.0, Color("#c68c5e"))
    # sombrero de paja toquilla
    draw_rect(Rect2(-10, -38 - bob, 20, 3), Color("#e8dca8"))
    draw_rect(Rect2(-5, -45 - bob, 10, 8), Color("#e8dca8"))
    draw_rect(Rect2(-5, -39 - bob, 10, 2), Color("#3a2a1a"))
    # ojo
    draw_rect(Rect2(2.0 * s - 1.0, -33 - bob, 2, 2), Color("#1a1010"))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    if not vivo:
        return
    # arma / puño
    var p := 1.0 - atacando / DURACION_ATAQUE if atacando > 0.0 else -1.0
    if arma_id == "punos":
        if p >= 0.0:
            draw_circle(Vector2((8.0 + 10.0 * sin(p * PI)) * s, -20.0 - bob), 3.0, Color("#c68c5e"))
    else:
        var base := Vector2(7.0 * s, -18.0 - bob)
        var rot := 0.55 * s
        if p >= 0.0:
            rot = lerpf(-1.4, 1.6, p) * s
        Armas.dibujar(self, arma_id, base, rot)
