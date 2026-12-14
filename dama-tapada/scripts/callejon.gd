extends Node2D
## Callejón oscuro al final de la calle de la escena 3 (x de 2260 a 2600).

const X0 := 2260.0
const X1 := 2600.0
const Y_SUELO := 250.0

var t := 0.0


func _process(delta: float) -> void:
    t += delta
    queue_redraw()


func _draw() -> void:
    var ancho := X1 - X0
    # la calle se oscurece antes de la boca del callejón
    for i in 8:
        draw_rect(Rect2(X0 - 8.0 * float(i + 1), 0.0, 8.0, 360.0), Color(0.03, 0.03, 0.05, 0.9 * (1.0 - float(i) / 8.0)))
    # paredes y una franja de cielo casi negro
    draw_rect(Rect2(X0, 0.0, ancho, 360.0), Color("#0a0910"))
    draw_rect(Rect2(X0 + 70.0, 0.0, 170.0, 60.0), Color("#131226"))
    # ladrillos
    for fila in range(60, 250, 14):
        draw_line(Vector2(X0, fila), Vector2(X1, fila), Color(1, 1, 1, 0.035), 1.0)
        var off := 0.0 if fila % 28 == 0 else 10.0
        var bx := X0 + off
        while bx < X1:
            draw_line(Vector2(bx, fila), Vector2(bx, fila + 14), Color(1, 1, 1, 0.03), 1.0)
            bx += 20.0
    # tubería, cajas y ventana tapiada
    draw_line(Vector2(X0 + 40.0, 40.0), Vector2(X0 + 40.0, Y_SUELO), Color("#1d1b26"), 5.0)
    draw_rect(Rect2(X0 + 180.0, 90.0, 30.0, 44.0), Color("#07060b"))
    draw_rect(Rect2(X0 + 280.0, Y_SUELO - 24.0, 30.0, 24.0), Color("#2a2018"))
    draw_rect(Rect2(X0 + 290.0, Y_SUELO - 40.0, 24.0, 16.0), Color("#33281c"))
    # suelo y charcos
    draw_rect(Rect2(X0, Y_SUELO, ancho, 110.0), Color("#14111a"))
    draw_rect(Rect2(X0, Y_SUELO, ancho, 4.0), Color("#05040a"))
    for i in 3:
        draw_set_transform(Vector2(X0 + 90.0 + float(i) * 110.0, 300.0 + float(i % 2) * 22.0), 0.0, Vector2(1.0, 0.25))
        draw_circle(Vector2.ZERO, 26.0, Color(0.4, 0.45, 0.7, 0.10))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    # neblina baja
    for i in 3:
        var mx := X0 + fposmod(float(i) * 140.0 + t * 6.0, ancho + 100.0) - 50.0
        draw_set_transform(Vector2(mx, 305.0 + float(i) * 8.0), 0.0, Vector2(1.0, 0.2))
        draw_circle(Vector2.ZERO, 120.0, Color(0.6, 0.65, 0.85, 0.05))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
