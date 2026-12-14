extends CharacterBody2D
## Mateo, el protagonista. Se mueve con WASD o flechas.
## (Dibujado por código; luego puedes cambiarlo por un AnimatedSprite2D.)

const VELOCIDAD := 95.0

var puede_moverse := true
@export var x_max := 1584.0    # borde derecho del mundo (escena 1 = 1584, escena 3 = 2584)
var mult_velocidad := 1.0      # 1.5 = corre (persecución)
var forzar_caminar := false     # para animar la caminata en cinemáticas
var mirando := 1
var caminando := false
var t := 0.0
var reloj_paso := 0.0


func _ready() -> void:
    motion_mode = CharacterBody2D.MOTION_MODE_FLOATING


func _physics_process(delta: float) -> void:
    var dir := Vector2.ZERO
    if puede_moverse:
        dir.x = float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
        dir.y = float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
        dir = dir.normalized()
    velocity = dir * VELOCIDAD * mult_velocidad
    move_and_slide()
    # límites de la calle
    position.x = clampf(position.x, 16.0, x_max)
    position.y = clampf(position.y, 268.0, 338.0)
    if dir.x > 0.0:
        mirando = 1
    elif dir.x < 0.0:
        mirando = -1
    caminando = dir != Vector2.ZERO or forzar_caminar
    if caminando:
        reloj_paso -= delta
        if reloj_paso <= 0.0:
            reloj_paso = 0.286
            Sonido.sfx("paso", -4.0 + (1.5 if mult_velocidad > 1.0 else 0.0), 1.0, 0.1)
    else:
        reloj_paso = 0.0
    t += delta * (11.0 if caminando else 2.0)
    queue_redraw()


func _draw() -> void:
    var s := float(mirando)
    var bob := absf(sin(t)) * 2.0 if caminando else sin(t) * 0.6
    var paso := sin(t) * 4.0 if caminando else 0.0
    # sombra
    draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.35))
    draw_circle(Vector2.ZERO, 11.0, Color(0, 0, 0, 0.4))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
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
    # ojo (indica hacia dónde mira)
    draw_rect(Rect2(2.0 * s - 1.0, -33 - bob, 2, 2), Color("#1a1010"))
