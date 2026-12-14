extends Node2D
## Orbe de lamento lanzado por la Dama. Lo crea dama_jefe.gd.

var vel: Vector2 = Vector2.ZERO
var dano: int = 10
var jugador = null
var t := 0.0


func _ready() -> void:
    add_to_group("orbes")


func _process(delta: float) -> void:
    t += delta
    position += vel * delta
    # fuera de la pantalla -> se elimina
    if position.x < -20.0 or position.x > 660.0 or position.y < -20.0 or position.y > 380.0:
        queue_free()
        return
    if jugador != null and is_instance_valid(jugador) and jugador.vivo:
        var centro: Vector2 = jugador.position + Vector2(0.0, -18.0)
        if position.distance_to(centro) < 13.0:
            # si Mateo está en invulnerabilidad, el orbe lo atraviesa
            var dio: bool = jugador.recibir_dano(dano, position)
            if dio:
                queue_free()
                return
    queue_redraw()


func _draw() -> void:
    var p := 0.6 + 0.4 * sin(t * 12.0)
    draw_circle(Vector2.ZERO, 9.0, Color(0.6, 0.4, 1.0, 0.18))
    draw_circle(Vector2.ZERO, 5.5, Color(0.75, 0.6, 1.0, 0.85))
    draw_circle(Vector2.ZERO, 2.5, Color(1.0, 1.0, 1.0, p))
