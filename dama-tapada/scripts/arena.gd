extends Node2D
## Arena de la pelea: la misma calle de noche, dibujada por código (sin assets).

@export var callejon := false     # true = el callejón oscuro de la escena 4

var t := 0.0
var estrellas: Array = []
var alturas: Array = [110.0, 95.0, 125.0, 100.0, 115.0, 90.0, 120.0, 105.0]
var colores: Array = [Color("#2e2740"), Color("#3a2b2b"), Color("#26363c"), Color("#38342a")]
var faroles_x: Array = [60.0, 220.0, 420.0, 580.0]


func _ready() -> void:
    z_index = -1
    var rng := RandomNumberGenerator.new()
    rng.seed = 11
    for i in 60:
        estrellas.append(Vector2(rng.randf_range(0.0, 640.0), rng.randf_range(0.0, 110.0)))


func _process(delta: float) -> void:
    t += delta
    queue_redraw()


func _draw() -> void:
    if callejon:
        _dibujar_callejon()
        return
    # cielo
    for i in 8:
        var k := float(i)
        draw_rect(Rect2(0, i * 16, 640, 16), Color(0.05 + 0.008 * k, 0.05 + 0.006 * k, 0.12 + 0.015 * k))
    for e in estrellas:
        var p: Vector2 = e
        draw_circle(p, 0.8, Color(1, 1, 1, 0.5 + 0.4 * sin(t * 2.0 + p.x)))
    # luna
    draw_circle(Vector2(540, 50), 26.0, Color(0.9, 0.9, 0.75, 0.08))
    draw_circle(Vector2(540, 50), 17.0, Color("#e8e4c8"))
    # casas del fondo
    for k in 8:
        var h: float = alturas[k]
        var c: Color = colores[k % 4]
        var x := float(k * 80)
        draw_rect(Rect2(x, 190.0 - h, 78.0, h), c)
        draw_rect(Rect2(x, 190.0 - h, 78.0, 6.0), c.darkened(0.3))
        for v in 2:
            var vx := x + 14.0 + float(v) * 36.0
            var luz := (k + v) % 3 == 0
            draw_rect(Rect2(vx, 190.0 - h + 24.0, 14.0, 20.0), Color(1.0, 0.8, 0.4, 0.8) if luz else Color(0.05, 0.05, 0.1))
    # vereda y calle
    draw_rect(Rect2(0, 190, 640, 170), Color("#1d1a26"))
    draw_rect(Rect2(0, 190, 640, 14), Color("#2c2838"))
    draw_line(Vector2(0, 204), Vector2(640, 204), Color("#3a3548"), 2.0)
    for r in 7:
        var y := 214.0 + float(r) * 22.0
        draw_line(Vector2(0, y), Vector2(640, y), Color(1, 1, 1, 0.035), 1.0)
        var off := 0.0 if r % 2 == 0 else 14.0
        var x2 := off
        while x2 < 640.0:
            draw_line(Vector2(x2, y), Vector2(x2, y + 22.0), Color(1, 1, 1, 0.03), 1.0)
            x2 += 28.0
    # faroles
    for i in faroles_x.size():
        var fx: float = faroles_x[i]
        var luz2 := 0.85 + 0.15 * sin(t * 5.0 + float(i) * 1.7)
        draw_line(Vector2(fx, 200), Vector2(fx, 146), Color("#1c1a22"), 3.0)
        draw_rect(Rect2(fx - 5, 134, 10, 14), Color("#1c1a22"))
        draw_rect(Rect2(fx - 3.5, 136, 7, 10), Color(1.0, 0.82, 0.4, luz2))
        for rr in [34.0, 22.0, 12.0]:
            draw_circle(Vector2(fx, 141), rr, Color(1.0, 0.8, 0.4, 0.05 * luz2))
    # neblina
    for i in 5:
        var mx := fposmod(float(i) * 140.0 + t * 8.0, 760.0) - 60.0
        draw_circle(Vector2(mx, 325.0 - float(i) * 6.0), 70.0, Color(0.6, 0.65, 0.8, 0.03))


func _dibujar_callejon() -> void:
    # pared de ladrillo del fondo
    draw_rect(Rect2(0, 0, 640, 190), Color("#1a1218"))
    for r in range(0, 190, 14):
        draw_line(Vector2(0, r), Vector2(640, r), Color(0, 0, 0, 0.45), 1.0)
        var bx := 0.0 if r % 28 == 0 else 10.0
        while bx < 640.0:
            draw_line(Vector2(bx, r), Vector2(bx, r + 14), Color(0, 0, 0, 0.35), 1.0)
            bx += 20.0
    # tuberías, ventana tapiada y cajas
    draw_line(Vector2(70, 0), Vector2(70, 190), Color("#2a2733"), 6.0)
    draw_line(Vector2(580, 0), Vector2(580, 190), Color("#2a2733"), 6.0)
    draw_rect(Rect2(440, 50, 36, 46), Color("#07060b"))
    draw_rect(Rect2(520, 160, 40, 30), Color("#2e2218"))
    draw_rect(Rect2(530, 136, 28, 24), Color("#382a1c"))
    # suelo
    draw_rect(Rect2(0, 190, 640, 170), Color("#120f17"))
    draw_rect(Rect2(0, 190, 640, 4), Color("#06050a"))
    for i in 4:
        draw_set_transform(Vector2(90.0 + float(i) * 160.0, 300.0 - float(i % 2) * 40.0), 0.0, Vector2(1.0, 0.25))
        draw_circle(Vector2.ZERO, 34.0, Color(0.4, 0.45, 0.7, 0.08))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    # el único farol que queda encendido (parpadea y a veces se apaga un instante)
    var f := 0.8 + 0.2 * sin(t * 5.0)
    if sin(t * 1.3) > 0.93:
        f = 0.2
    draw_line(Vector2(320, 70), Vector2(320, 110), Color("#1c1a22"), 3.0)
    draw_rect(Rect2(313, 108, 14, 18), Color("#1c1a22"))
    draw_rect(Rect2(316, 111, 8, 12), Color(1.0, 0.82, 0.4, f))
    for rr in [110.0, 80.0, 52.0, 28.0]:
        draw_circle(Vector2(320, 117), rr, Color(1.0, 0.8, 0.4, 0.045 * f))
    draw_set_transform(Vector2(320, 268), 0.0, Vector2(1.0, 0.32))
    draw_circle(Vector2.ZERO, 170.0, Color(1.0, 0.8, 0.4, 0.06 * f))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    # neblina baja
    for i in 5:
        var mx := fposmod(float(i) * 140.0 + t * 8.0, 760.0) - 60.0
        draw_circle(Vector2(mx, 325.0 - float(i) * 6.0), 70.0, Color(0.6, 0.65, 0.8, 0.03))
