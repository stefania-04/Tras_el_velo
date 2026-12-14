extends RefCounted
## Dibujo compartido: la Dama en su versión calavera.
## Lo llaman dama.gd (escena 3) y dama_jefe.gd (escena 4) desde su _draw().


static func cara(c: CanvasItem, fl: float, t: float) -> void:
    var br := 0.6 + 0.4 * sin(t * 5.0)
    # hueco de la capucha
    c.draw_circle(Vector2(0, -42.0 + fl), 8.0, Color("#0a080e"))
    # cráneo y mandíbula
    c.draw_circle(Vector2(0, -43.0 + fl), 6.5, Color("#e9e4d2"))
    c.draw_rect(Rect2(-4.0, -39.0 + fl, 8.0, 5.0), Color("#e9e4d2"))
    # cuencas de los ojos con brillo rojo
    c.draw_circle(Vector2(-2.6, -44.0 + fl), 2.0, Color("#140808"))
    c.draw_circle(Vector2(2.6, -44.0 + fl), 2.0, Color("#140808"))
    c.draw_circle(Vector2(-2.6, -44.0 + fl), 1.0, Color(1.0, 0.25, 0.2, br))
    c.draw_circle(Vector2(2.6, -44.0 + fl), 1.0, Color(1.0, 0.25, 0.2, br))
    # nariz y dientes
    c.draw_colored_polygon(PackedVector2Array([
        Vector2(0, -42.0 + fl), Vector2(-1.0, -39.5 + fl), Vector2(1.0, -39.5 + fl)
    ]), Color("#2a2020"))
    for i in 5:
        var dx := -3.0 + float(i) * 1.5
        c.draw_line(Vector2(dx, -37.0 + fl), Vector2(dx, -34.5 + fl), Color("#4a4238"), 1.0)
    # manos de hueso
    c.draw_circle(Vector2(-9.0, -28.0 + fl), 2.0, Color("#e9e4d2"))
    c.draw_circle(Vector2(9.0, -28.0 + fl), 2.0, Color("#e9e4d2"))
