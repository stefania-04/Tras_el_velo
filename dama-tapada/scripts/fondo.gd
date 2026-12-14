extends Node2D
## Fondo: calle colonial de Guayaquil de noche (todo dibujado por código,
## así corre sin necesitar ningún asset; luego puedes reemplazarlo por sprites).

@export var ancho := 1600       # ancho del mundo (la escena 3 usa 2600)
const ALTO := 360
const Y_SUELO := 250

var t := 0.0
var tension := 0.0              # 0 = calma, 1 = los faroles parpadean
var faroles_apagados := false
var estrellas: Array = []
var casas: Array = []
@export var faroles_x: Array = [200, 560, 920, 1280, 1480]
@export var cantina := true         # cartel de la cantina en la primera casa
var solo_farol := -1            # >= 0: solo ese farol queda encendido
var colores_casa: Array = [Color("#4a3f5c"), Color("#5c4747"), Color("#3d5058"), Color("#5a5240"), Color("#44505c")]


func _ready() -> void:
    z_index = -1
    var rng := RandomNumberGenerator.new()
    rng.seed = 7
    for i in 90:
        estrellas.append(Vector2(rng.randf_range(0, ancho), rng.randf_range(0, 130)))
    var x := 0
    while x < ancho:
        var w: int = rng.randi_range(110, 170)
        casas.append({
            "x": x,
            "w": w,
            "h": rng.randi_range(120, 160),
            "c": colores_casa[rng.randi() % colores_casa.size()],
            "luz": rng.randf() < 0.35,
        })
        x += w


func _process(delta: float) -> void:
    t += delta
    queue_redraw()


func _draw() -> void:
    _cielo()
    _casas()
    if cantina:
        _cartel_cantina()
    _calle()
    _faroles()
    _neblina()


func _cielo() -> void:
    var arriba := Color("#0a0e1f")
    var abajo := Color("#2a2550")
    var pasos := 25
    var alto_franja := Y_SUELO / float(pasos)
    for i in pasos:
        var f := float(i) / float(pasos - 1)
        draw_rect(Rect2(0, i * alto_franja, ancho, alto_franja + 1.0), arriba.lerp(abajo, f))
    for i in estrellas.size():
        var e: Vector2 = estrellas[i]
        var a := 0.5 + 0.5 * sin(t * 1.5 + i)
        draw_rect(Rect2(e, Vector2(1.5, 1.5)), Color(1, 1, 0.9, a * 0.9))
    # luna
    draw_circle(Vector2(1180, 60), 44.0, Color(0.9, 0.9, 1.0, 0.05))
    draw_circle(Vector2(1180, 60), 26.0, Color("#f3efd9"))
    draw_circle(Vector2(1172, 54), 5.0, Color("#d9d3b8"))
    draw_circle(Vector2(1189, 66), 4.0, Color("#d9d3b8"))


func _casas() -> void:
    for c in casas:
        var x: float = c["x"]
        var w: float = c["w"]
        var h: float = c["h"]
        var col: Color = c["c"]
        var luz: bool = c["luz"]
        var top := Y_SUELO - h
        draw_rect(Rect2(x, top, w, h), col)
        draw_rect(Rect2(x, top, w, 8), col.darkened(0.35))      # cornisa
        draw_rect(Rect2(x, top, 3, h), col.darkened(0.25))      # borde
        # balcón con barandas
        draw_rect(Rect2(x + 8, top + 52, w - 16, 5), Color("#2a1f1a"))
        for bx in range(int(x) + 10, int(x + w) - 10, 7):
            draw_rect(Rect2(bx, top + 42, 2, 10), Color("#2a1f1a"))
        # ventanas (algunas con luz)
        if luz:
            draw_rect(Rect2(x + 14, top + 16, 30, 34), Color(1.0, 0.75, 0.3, 0.12))
            draw_rect(Rect2(x + w - 44, top + 16, 30, 34), Color(1.0, 0.75, 0.3, 0.12))
        var vcol := Color("#f2c46b") if luz else Color("#14111c")
        draw_rect(Rect2(x + 18, top + 20, 22, 26), vcol)
        draw_rect(Rect2(x + w - 40, top + 20, 22, 26), vcol)
        # puerta
        draw_rect(Rect2(x + w / 2.0 - 11.0, Y_SUELO - 46, 22, 46), Color("#1d1520"))


func _calle() -> void:
    draw_rect(Rect2(0, Y_SUELO, ancho, ALTO - Y_SUELO), Color("#2a2632"))
    draw_rect(Rect2(0, Y_SUELO, ancho, 16), Color("#3b3646"))       # vereda
    draw_rect(Rect2(0, Y_SUELO + 16, ancho, 2), Color("#14111c"))
    # adoquines
    for fila in 5:
        var y: int = Y_SUELO + 24 + fila * 21
        draw_line(Vector2(0, y), Vector2(ancho, y), Color(0, 0, 0, 0.18), 1.0)
        for xx in range((fila % 2) * 12, ancho, 24):
            draw_line(Vector2(xx, y), Vector2(xx, y + 21), Color(0, 0, 0, 0.12), 1.0)


func _faroles() -> void:
    for i in faroles_x.size():
        var x: float = faroles_x[i]
        var base := Vector2(x, Y_SUELO + 12)
        draw_rect(Rect2(base.x - 2, base.y - 110, 4, 110), Color("#15121c"))
        draw_rect(Rect2(base.x - 7, base.y - 124, 14, 14), Color("#15121c"))
        var f := 0.0
        if not faroles_apagados:
            f = 0.85 + 0.15 * sin(t * 3.0 + i)
            if tension > 0.0 and sin(t * 23.0 + i * 4.0) > 0.2:
                f *= 1.0 - 0.6 * tension
            if solo_farol >= 0 and i != solo_farol:
                f = 0.0
        var centro := Vector2(base.x, base.y - 117)
        draw_rect(Rect2(centro.x - 4, centro.y - 4, 8, 8), Color(1.0, 0.85, 0.5, 0.3 + 0.7 * f))
        for r in [70.0, 50.0, 32.0, 18.0]:
            draw_circle(centro, r, Color(1.0, 0.8, 0.4, 0.035 * f))
        # charco de luz en el piso
        draw_set_transform(Vector2(base.x, base.y + 30), 0.0, Vector2(1.0, 0.3))
        draw_circle(Vector2.ZERO, 60.0, Color(1.0, 0.8, 0.4, 0.08 * f))
        draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _neblina() -> void:
    for i in 6:
        var x := fposmod(i * 330.0 + t * (8.0 + i * 2.0), ancho + 400.0) - 200.0
        draw_set_transform(Vector2(x, Y_SUELO + 6 + (i % 3) * 14), 0.0, Vector2(1.0, 0.18))
        draw_circle(Vector2.ZERO, 180.0, Color(0.75, 0.8, 0.95, 0.05 + tension * 0.04))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _cartel_cantina() -> void:
    # la cantina de donde salió don Casimiro (primera casa)
    var c0: Dictionary = casas[0]
    var cx := float(c0["x"])
    draw_rect(Rect2(cx + 20.0, Y_SUELO - 72, 64, 15), Color("#5a3d25"))
    draw_rect(Rect2(cx + 20.0, Y_SUELO - 72, 64, 15), Color("#c9a85a"), false, 1.0)
    draw_string(ThemeDB.fallback_font, Vector2(cx + 26.0, Y_SUELO - 61), "CANTINA", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#f2c46b"))
