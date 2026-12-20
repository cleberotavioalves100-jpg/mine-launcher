extends CanvasLayer

@onready var player: CharacterBody3D = get_parent().get_node("Player")

func _ready() -> void:
    var info = Label.new()
    info.position = Vector2(16, 12)
    info.add_theme_font_size_override("font_size", 17)
    info.text = "MINE LAUNCHER  |  WASD mover  |  ESPAÇO pular  |  E inventário\nClique esquerdo: quebrar  |  Direito: colocar  |  ESC: soltar mouse"
    add_child(info)

    var crosshair = Label.new()
    crosshair.text = "+"
    crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    crosshair.position = Vector2(-7, -16)
    crosshair.add_theme_font_size_override("font_size", 28)
    add_child(crosshair)

    if OS.has_feature("mobile"):
        _create_mobile_controls()

func _create_mobile_controls() -> void:
    var jump_button = _make_button("PULAR", Vector2(-150, -150), Vector2(120, 55), Control.PRESET_BOTTOM_RIGHT)
    jump_button.pressed.connect(player.jump_mobile)

    var break_button = _make_button("QUEBRAR", Vector2(-285, -90), Vector2(120, 55), Control.PRESET_BOTTOM_RIGHT)
    break_button.pressed.connect(player.break_target)

    var place_button = _make_button("COLOCAR", Vector2(-150, -85), Vector2(120, 55), Control.PRESET_BOTTOM_RIGHT)
    place_button.pressed.connect(player.place_target)

    var hint = Label.new()
    hint.text = "Toque e arraste para olhar"
    hint.position = Vector2(18, -38)
    hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
    add_child(hint)

func _make_button(caption: String, offset: Vector2, button_size: Vector2, preset: Control.LayoutPreset) -> Button:
    var button = Button.new()
    button.text = caption
    button.size = button_size
    button.set_anchors_and_offsets_preset(preset)
    button.position = offset
    add_child(button)
    return button
