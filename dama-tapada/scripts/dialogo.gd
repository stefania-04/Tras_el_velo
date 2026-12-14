extends CanvasLayer
## Caja de diálogo reutilizable (escenas 3 y 4).
## Uso:  await dlg.decir([["Mateo", "Hola"], ["Detective Salcedo", "Buenas"]])

signal terminado

var lineas: Array = []
var idx := 0
var escribiendo := false
var activo := false
var tw: Tween
var panel: PanelContainer
var lbl_nombre: Label
var lbl_texto: Label


func _ready() -> void:
    layer = 5
    panel = PanelContainer.new()
    panel.visible = false
    var sb := StyleBoxFlat.new()
    sb.bg_color = Color(0.05, 0.04, 0.09, 0.92)
    sb.border_color = Color("#c9a85a")
    sb.set_border_width_all(2)
    sb.set_corner_radius_all(4)
    sb.set_content_margin_all(8)
    panel.add_theme_stylebox_override("panel", sb)
    add_child(panel)
    panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
    panel.offset_left = 20
    panel.offset_right = -20
    panel.offset_top = -100
    panel.offset_bottom = -12
    panel.grow_vertical = Control.GROW_DIRECTION_BEGIN

    var vb := VBoxContainer.new()
    panel.add_child(vb)
    lbl_nombre = Label.new()
    lbl_nombre.add_theme_font_size_override("font_size", 12)
    vb.add_child(lbl_nombre)
    lbl_texto = Label.new()
    lbl_texto.add_theme_font_size_override("font_size", 12)
    lbl_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    lbl_texto.custom_minimum_size = Vector2(560, 40)
    vb.add_child(lbl_texto)


func decir(l: Array) -> void:
    lineas = l
    idx = 0
    activo = true
    panel.visible = true
    _mostrar()
    await terminado


func _color_nombre(n: String) -> Color:
    if n.begins_with("Dama") or n.begins_with("Señorita"):
        return Color("#c9b6ff")
    if n.begins_with("Mateo"):
        return Color("#9be08a")
    if n.begins_with("Detective"):
        return Color("#8fc7ff")
    return Color("#f2c46b")


func _mostrar() -> void:
    var l: Array = lineas[idx]
    var texto: String = l[1]
    lbl_nombre.text = l[0]
    lbl_nombre.add_theme_color_override("font_color", _color_nombre(l[0]))
    lbl_texto.text = texto
    lbl_texto.visible_characters = 0
    escribiendo = true
    Sonido.voz(l[0], texto.length() * 0.025)
    if tw:
        tw.kill()
    tw = create_tween()
    tw.tween_property(lbl_texto, "visible_characters", texto.length(), texto.length() * 0.025)
    tw.finished.connect(func(): escribiendo = false)


func _avanzar() -> void:
    Sonido.sfx("click", -4.0)
    if escribiendo:
        Sonido.voz_parar()
        if tw:
            tw.kill()
        lbl_texto.visible_characters = -1
        escribiendo = false
        return
    idx += 1
    if idx >= lineas.size():
        activo = false
        panel.visible = false
        terminado.emit()
    else:
        _mostrar()


func _unhandled_input(event: InputEvent) -> void:
    if not activo:
        return
    var click := event is InputEventMouseButton and (event as InputEventMouseButton).pressed
    var toque := event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed
    if click or toque or event.is_action_pressed("ui_accept"):
        get_viewport().set_input_as_handled()
        _avanzar()
