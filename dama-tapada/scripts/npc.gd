extends Node2D
## NPC genérico dibujado por código. Cambia "tipo" en el inspector:
## farolero | vendedora | borracho | detective | chica (señorita del velo) | tio (Casimiro dormido)

@export var tipo := "farolero"

var t := 0.0
var marcador := true    # rombo amarillo "puedes hablar conmigo"
var camina := false     # anima las piernas cuando se mueve (detective)


func _ready() -> void:
    if tipo == "detective":
        marcador = false    # se activa al juntar las 3 pistas
    elif tipo == "chica" or tipo == "tio":
        marcador = false


func _process(delta: float) -> void:
    t += delta
    queue_redraw()


func _draw() -> void:
    if tipo != "chica":
        _sombra()       # la señorita del velo no proyecta sombra...
    match tipo:
        "farolero":
            _farolero()
        "vendedora":
            _vendedora()
        "borracho":
            _borracho()
        "detective":
            _detective()
        "chica":
            _chica()
        "tio":
            _tio()
    if marcador:
        var y := -62.0 + sin(t * 3.0) * 2.0
        draw_colored_polygon(PackedVector2Array([
            Vector2(0, y - 5), Vector2(4, y), Vector2(0, y + 5), Vector2(-4, y)
        ]), Color("#f2c46b"))


func _sombra() -> void:
    draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.35))
    draw_circle(Vector2.ZERO, 11.0, Color(0, 0, 0, 0.4))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _farolero() -> void:
    var luz := 0.85 + 0.15 * sin(t * 5.0)
    var resp := sin(t * 1.6) * 0.8
    draw_line(Vector2(-10, 0), Vector2(-9, -30), Color("#5a3d25"), 2.0)       # bastón
    draw_rect(Rect2(-6, -12, 5, 12), Color("#2a2420"))
    draw_rect(Rect2(1, -12, 5, 12), Color("#2a2420"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-9, -12), Vector2(9, -12), Vector2(7, -34 - resp), Vector2(-7, -34 - resp)
    ]), Color("#3d4a3a"))
    draw_circle(Vector2(0, -40 - resp), 6.0, Color("#b98a6a"))
    draw_rect(Rect2(-7, -48 - resp, 14, 5), Color("#2a2a35"))                 # gorra
    draw_rect(Rect2(-7, -44 - resp, 16, 2), Color("#2a2a35"))
    draw_rect(Rect2(-4, -37 - resp, 8, 3), Color("#cfcfcf"))                  # bigote
    draw_line(Vector2(8, -28), Vector2(14, -22), Color("#3d4a3a"), 3.0)       # farol
    draw_rect(Rect2(12, -24, 7, 9), Color("#1c1a22"))
    draw_rect(Rect2(13.5, -22.5, 4, 6), Color(1.0, 0.82, 0.4, luz))
    for r in [26.0, 16.0, 9.0]:
        draw_circle(Vector2(15.5, -19.5), r, Color(1.0, 0.8, 0.4, 0.05 * luz))


func _vendedora() -> void:
    var resp := sin(t * 1.6) * 0.8
    var brasa := 0.7 + 0.3 * sin(t * 6.0)
    # puesto de canelazo
    draw_rect(Rect2(14, -20, 44, 4), Color("#5a3d25"))
    draw_rect(Rect2(16, -16, 3, 16), Color("#3d2a18"))
    draw_rect(Rect2(53, -16, 3, 16), Color("#3d2a18"))
    draw_rect(Rect2(22, -30, 18, 10), Color("#8a8f98"))
    draw_rect(Rect2(20, -32, 22, 3), Color("#6d727a"))
    draw_rect(Rect2(44, -26, 8, 6), Color("#c9a85a"))
    draw_circle(Vector2(31, -14), 14.0, Color(1.0, 0.5, 0.2, 0.10 * brasa))
    draw_rect(Rect2(25, -12, 12, 4), Color(1.0, 0.45, 0.15, brasa))
    for i in 3:
        var vx := 27.0 + i * 5.0 + sin(t * 3.0 + i) * 2.0
        var vy := -34.0 - fposmod(t * 12.0 + i * 5.0, 14.0)
        draw_circle(Vector2(vx, vy), 1.5, Color(1, 1, 1, 0.25))
    # doña Rosa
    draw_colored_polygon(PackedVector2Array([
        Vector2(-8, -34 - resp), Vector2(8, -34 - resp), Vector2(11, 0), Vector2(-11, 0)
    ]), Color("#8a3b3b"))
    draw_rect(Rect2(-6, -22, 12, 22), Color("#e8dcc4"))                       # delantal
    draw_colored_polygon(PackedVector2Array([
        Vector2(-9, -34 - resp), Vector2(9, -34 - resp), Vector2(6, -24), Vector2(-6, -24)
    ]), Color("#4a6a8a"))                                                      # chal
    draw_circle(Vector2(0, -40 - resp), 6.0, Color("#c68c5e"))
    draw_circle(Vector2(0, -48 - resp), 4.0, Color("#1a1010"))                # moño
    draw_rect(Rect2(-6, -46 - resp, 12, 3), Color("#1a1010"))


func _borracho() -> void:
    var giro := sin(t * 1.4) * 0.10
    draw_set_transform(Vector2.ZERO, giro, Vector2.ONE)
    draw_rect(Rect2(-6, -12, 5, 12), Color("#3a2f2a"))
    draw_rect(Rect2(1, -12, 5, 12), Color("#3a2f2a"))
    draw_rect(Rect2(-7, -32, 14, 20), Color("#b8b090"))                       # camisa
    draw_rect(Rect2(-1, -32, 2, 12), Color("#8a8468"))
    draw_rect(Rect2(-9, -30, 3, 12), Color("#b8b090"))
    draw_rect(Rect2(6, -30, 3, 9), Color("#b8b090"))
    draw_rect(Rect2(9, -26, 4, 9), Color("#2f6b3a"))                          # botella
    draw_rect(Rect2(10, -30, 2, 4), Color("#2f6b3a"))
    draw_circle(Vector2(0, -38), 6.0, Color("#c68c5e"))
    draw_circle(Vector2(2, -37), 1.6, Color("#d9645a"))                       # nariz roja
    draw_rect(Rect2(-9, -43, 18, 3), Color("#d9cf9a"))                        # sombrero chueco
    draw_rect(Rect2(-5, -49, 10, 7), Color("#d9cf9a"))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    draw_string(ThemeDB.fallback_font, Vector2(12, -44), "hic...", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1, 1, 1, 0.5 + 0.4 * sin(t * 2.0)))


func _detective() -> void:
    var resp := sin(t * 1.6) * 0.6
    var brasa := 0.6 + 0.4 * sin(t * 5.0)
    var paso := sin(t * 11.0) * 4.0 if camina else 0.0
    draw_rect(Rect2(-6.0 + paso * 0.5, -12, 5, 12), Color("#1f1c24"))
    draw_rect(Rect2(1.0 - paso * 0.5, -12, 5, 12), Color("#1f1c24"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-10, -10), Vector2(10, -10), Vector2(8, -36 - resp), Vector2(-8, -36 - resp)
    ]), Color("#8a7a5a"))                                                      # gabardina
    draw_rect(Rect2(-1, -34 - resp, 2, 24), Color("#6b5c40"))
    draw_rect(Rect2(-9, -22, 18, 2), Color("#5a4a30"))                        # cinturón
    draw_circle(Vector2(0, -41 - resp), 6.0, Color("#c68c5e"))
    draw_rect(Rect2(-10, -46 - resp, 20, 3), Color("#3a3228"))                # sombrero
    draw_rect(Rect2(-6, -53 - resp, 12, 8), Color("#3a3228"))
    draw_rect(Rect2(-6, -48 - resp, 12, 2), Color("#aa3333"))
    draw_rect(Rect2(8, -26, 6, 8), Color("#e8e0c8"))                          # libreta
    draw_circle(Vector2(8, -38 - resp), 1.3, Color(1.0, 0.5, 0.2, brasa))     # cigarro


func _chica() -> void:
    var resp := sin(t * 1.6) * 0.6
    # flota apenas sobre el suelo (pista de que algo no está bien)
    draw_set_transform(Vector2(0.0, -3.0 + sin(t * 1.4) * 1.2), 0.0, Vector2.ONE)
    draw_rect(Rect2(-8, -46 - resp, 16, 26), Color("#1a0f12"))                # cabello largo
    draw_colored_polygon(PackedVector2Array([
        Vector2(-7, -32 - resp), Vector2(7, -32 - resp), Vector2(14, -1), Vector2(-14, -1)
    ]), Color("#7a2f4f"))                                                      # vestido vino
    draw_rect(Rect2(-7, -26 - resp, 14, 2), Color("#c9a85a"))                 # cinturón dorado
    draw_circle(Vector2(0, -40 - resp), 6.0, Color("#e8c4a8"))                # cabeza
    draw_colored_polygon(PackedVector2Array([
        Vector2(-9, -47 - resp), Vector2(9, -47 - resp), Vector2(11, -26 - resp), Vector2(-11, -26 - resp)
    ]), Color(0.93, 0.9, 0.97, 0.45))                                          # velo de encaje
    draw_circle(Vector2(-2.2, -41 - resp), 0.9, Color("#2a1a1a"))             # ojos
    draw_circle(Vector2(2.2, -41 - resp), 0.9, Color("#2a1a1a"))
    draw_circle(Vector2(-3.6, -38.5 - resp), 1.2, Color(1.0, 0.5, 0.55, 0.35))   # mejillas
    draw_circle(Vector2(3.6, -38.5 - resp), 1.2, Color(1.0, 0.5, 0.55, 0.35))
    draw_rect(Rect2(-1.5, -37.5 - resp, 3, 1), Color("#c04a5a"))              # labios
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _tio() -> void:
    # bote de basura
    draw_rect(Rect2(-46, -26, 20, 26), Color("#4a5560"))
    draw_rect(Rect2(-48, -30, 24, 5), Color("#5d6a76"))
    for i in 3:
        draw_line(Vector2(-42.0 + float(i) * 7.0, -24), Vector2(-42.0 + float(i) * 7.0, -2), Color(0, 0, 0, 0.25), 1.0)
    # el tío, acostado y dormido (figura de pie girada casi 90 grados)
    draw_set_transform(Vector2(-16.0, -3.0), 1.5, Vector2.ONE)
    draw_rect(Rect2(-6, -12, 5, 12), Color("#3a2f2a"))
    draw_rect(Rect2(1, -12, 5, 12), Color("#3a2f2a"))
    draw_rect(Rect2(-7, -32, 14, 20), Color("#c8c0a0"))                       # camisa
    draw_rect(Rect2(-9, -30, 3, 12), Color("#c8c0a0"))
    draw_rect(Rect2(6, -30, 3, 14), Color("#c8c0a0"))                         # brazo derecho
    draw_rect(Rect2(8, -20, 4, 10), Color(0.75, 0.88, 0.8, 0.9))              # botella de caña en su mano derecha
    draw_rect(Rect2(9, -23, 2, 3), Color(0.75, 0.88, 0.8, 0.9))
    draw_circle(Vector2(0, -38), 6.0, Color("#c68c5e"))                       # cabeza
    draw_rect(Rect2(-3, -36, 6, 2), Color("#2a1f1a"))                         # bigote
    draw_rect(Rect2(-9, -43, 18, 3), Color("#d9cf9a"))                        # sombrero
    draw_rect(Rect2(-5, -49, 10, 7), Color("#d9cf9a"))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    draw_string(ThemeDB.fallback_font, Vector2(24, -30.0 - fposmod(t * 6.0, 12.0)), "Zzz...", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1, 1, 1, 0.55))
