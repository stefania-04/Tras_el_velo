extends Node2D
## La Dama Tapada: manto negro, rostro cubierto, flota apenas sobre el suelo.

const DibujoDama = preload("res://scripts/dibujo_dama.gd")

@export var calavera := false   # true = versión calavera (escena 3, después de la revelación)

var t := 0.0
var volteada := false   # false = de espaldas, true = de frente (se ven los ojos)
var llamando := false   # hace señas con la mano


func _process(delta: float) -> void:
    t += delta
    queue_redraw()


func _draw() -> void:
    var fl := sin(t * 1.8) * 2.0 - 3.0
    # aura fantasmal
    for r in [46.0, 34.0, 22.0]:
        draw_circle(Vector2(0, -30 + fl), r, Color(0.5, 1.0, 0.7, 0.05) if calavera else Color(0.55, 0.65, 1.0, 0.04))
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
    # brazo que hace señas
    if llamando:
        var mano := Vector2(20, -30 + fl + sin(t * 6.0) * 4.0)
        draw_line(Vector2(8, -36 + fl), mano, Color("#17131f"), 3.0)
        draw_circle(mano, 2.2, Color("#d8d0e0"))
    # rostro cubierto: solo brillan los ojos (o calavera)
    if calavera:
        DibujoDama.cara(self, fl, t)
    elif volteada:
        draw_rect(Rect2(-5, -44 + fl, 10, 6), Color("#0a080e"))
        var br := 0.6 + 0.4 * sin(t * 4.0)
        draw_circle(Vector2(-2, -41 + fl), 1.2, Color(1.0, 0.9, 0.55, br))
        draw_circle(Vector2(2, -41 + fl), 1.2, Color(1.0, 0.9, 0.55, br))
