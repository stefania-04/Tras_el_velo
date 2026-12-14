extends Node2D
## Objeto en el suelo que Mateo puede recoger con E.
## tipo = "garrote" | "machete" | "crucifijo" | "canelazo" (cura vida)

const Armas = preload("res://scripts/armas.gd")

@export var tipo: String = "garrote"

var retraso := 0.0      # mientras sea > 0 no se puede recoger (evita recoger lo que acabas de soltar)
var t := 0.0


func _ready() -> void:
    add_to_group("pickups")
    t = randf() * 6.0


func _process(delta: float) -> void:
    t += delta
    retraso = maxf(0.0, retraso - delta)
    queue_redraw()


func puede_recogerse() -> bool:
    return retraso <= 0.0


func nombre() -> String:
    if tipo == "canelazo":
        return "Canelazo (+30 vida)"
    var d: Dictionary = Armas.datos(tipo)
    return "%s (daño %d)" % [d["nombre"], d["dano"]]


func _draw() -> void:
    var a := 0.5 + 0.5 * sin(t * 3.0)
    var alfa := 0.35 if retraso <= 0.0 else 0.1
    draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.35))
    draw_circle(Vector2.ZERO, 14.0 + a * 2.0, Color(1.0, 0.85, 0.4, alfa))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    var y := -10.0 + sin(t * 3.0) * 2.0
    if tipo == "canelazo":
        draw_rect(Rect2(-5, y - 8, 10, 10), Color("#d8a05a"))
        draw_rect(Rect2(-5, y - 8, 10, 3), Color("#7a3b1e"))
        draw_arc(Vector2(6, y - 4), 3.0, -PI / 2.0, PI / 2.0, 8, Color("#d8a05a"), 1.5)
        draw_line(Vector2(-2, y - 11), Vector2(-1, y - 15), Color(1, 1, 1, 0.5), 1.0)
    else:
        Armas.dibujar(self, tipo, Vector2(0, y), 0.7)
