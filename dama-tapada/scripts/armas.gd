extends RefCounted
## Datos y dibujo de las armas.
## Para agregar un arma nueva: 1) una entrada en DATOS, 2) un caso en dibujar(),
## 3) colocar un pickup con ese "tipo" en escena2.gd (_colocar_objetos).

const DATOS := {
    "punos": {"nombre": "Puños", "dano": 4, "alcance": 26.0, "cd": 0.32},
    "garrote": {"nombre": "Garrote", "dano": 9, "alcance": 38.0, "cd": 0.34},
    "machete": {"nombre": "Machete", "dano": 14, "alcance": 34.0, "cd": 0.50},
    "crucifijo": {"nombre": "Crucifijo bendito", "dano": 26, "alcance": 30.0, "cd": 0.85},
    "lanza": {"nombre": "Lanza de chonta", "dano": 22, "alcance": 54.0, "cd": 0.55},
}


static func datos(id: String) -> Dictionary:
    if DATOS.has(id):
        return DATOS[id]
    return DATOS["punos"]


## Dibuja el arma apuntando hacia arriba (-Y) y rotada "rot" radianes.
## Debe llamarse desde dentro del _draw() del nodo "c".
static func dibujar(c: CanvasItem, id: String, base: Vector2, rot: float) -> void:
    c.draw_set_transform(base, rot, Vector2.ONE)
    match id:
        "garrote":
            c.draw_line(Vector2(0, 0), Vector2(0, -24), Color("#7a5530"), 4.0)
            c.draw_line(Vector2(0, -16), Vector2(0, -24), Color("#4e3418"), 5.0)
        "machete":
            c.draw_line(Vector2(0, 0), Vector2(0, -8), Color("#4a2f1a"), 3.0)
            c.draw_line(Vector2(0, -8), Vector2(0, -30), Color("#d5dbe6"), 4.0)
            c.draw_line(Vector2(0, -8), Vector2(0, -30), Color("#ffffff"), 1.0)
        "crucifijo":
            c.draw_circle(Vector2(0, -22), 6.0, Color(1.0, 0.95, 0.6, 0.30))
            c.draw_line(Vector2(0, 0), Vector2(0, -26), Color("#e6c25a"), 3.0)
            c.draw_line(Vector2(-6, -18), Vector2(6, -18), Color("#e6c25a"), 3.0)
        "lanza":
            c.draw_line(Vector2(0, 8), Vector2(0, -44), Color("#4a2f1a"), 3.0)
            for k in 6:
                var vy := -4.0 - float(k) * 7.0
                c.draw_line(Vector2(-1.5, vy), Vector2(1.5, vy - 2.0), Color("#8a5a2e"), 1.0)
            c.draw_colored_polygon(PackedVector2Array([Vector2(0, -58), Vector2(-3, -44), Vector2(3, -44)]), Color("#e8dca8"))
            c.draw_circle(Vector2(0, -50), 8.0, Color(1.0, 0.9, 0.5, 0.18))
    c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
