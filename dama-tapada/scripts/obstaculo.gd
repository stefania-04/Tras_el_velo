extends StaticBody2D
## Obstáculo sólido de la persecución (escena 3): cajón, barril o bote de basura.
## La posición es la base (los "pies") del objeto.

@export var tipo := "cajon"


func _ready() -> void:
    var cs := CollisionShape2D.new()
    var r := RectangleShape2D.new()
    r.size = Vector2(22, 14)
    cs.shape = r
    cs.position = Vector2(0, -7)
    add_child(cs)


func _draw() -> void:
    draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.35))
    draw_circle(Vector2.ZERO, 14.0, Color(0, 0, 0, 0.35))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    match tipo:
        "barril":
            draw_rect(Rect2(-8, -24, 16, 24), Color("#5a3a22"))
            draw_rect(Rect2(-8, -24, 16, 3), Color("#6e4a2c"))
            draw_rect(Rect2(-8, -19, 16, 2), Color("#2a2a30"))
            draw_rect(Rect2(-8, -8, 16, 2), Color("#2a2a30"))
        "bote":
            draw_rect(Rect2(-9, -22, 18, 22), Color("#4a5560"))
            draw_rect(Rect2(-11, -26, 22, 5), Color("#5d6a76"))
            for i in 3:
                draw_line(Vector2(-5.0 + float(i) * 5.0, -20), Vector2(-5.0 + float(i) * 5.0, -2), Color(0, 0, 0, 0.25), 1.0)
        _:
            draw_rect(Rect2(-11, -18, 22, 18), Color("#6e5030"))
            draw_rect(Rect2(-11, -18, 22, 18), Color("#3a2a18"), false, 1.0)
            draw_line(Vector2(-11, -18), Vector2(11, 0), Color("#3a2a18"), 1.0)
            draw_line(Vector2(11, -18), Vector2(-11, 0), Color("#3a2a18"), 1.0)
