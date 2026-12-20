extends CanvasLayer

@onready var player: CharacterBody3D = get_parent().get_node("Player")
var inventory_panel: PanelContainer
var inventory_label: Label
var hotbar_buttons: Array[Button] = []
const BLOCKS := ["dirt", "stone", "sand", "wood", "planks", "glass", "coal_ore", "leaves", "grass"]
const NAMES := ["Terra", "Pedra", "Areia", "Tronco", "Tábuas", "Vidro", "Minério de carvão", "Folhas", "Grama"]

func _ready() -> void:
    player.inventory_toggle_requested.connect(toggle_inventory)
    player.selected_block_changed.connect(_update_selected)
    var info := Label.new()
    info.position = Vector2(16, 12)
    info.add_theme_font_size_override("font_size", 16)
    info.text = "MINE LAUNCHER | WASD mover | ESPAÇO pular | SHIFT agachar | E inventário\nMouse: olhar | Clique esquerdo: quebrar | Direito: colocar | ESC: liberar mouse"
    add_child(info)
    var crosshair := Label.new()
    crosshair.text = "+"
    crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    crosshair.position = Vector2(-7, -16)
    crosshair.add_theme_font_size_override("font_size", 28)
    add_child(crosshair)
    _create_hotbar()
    _create_inventory()
    if OS.has_feature("mobile") or OS.get_name() == "Android" or OS.get_name() == "iOS":
        _create_mobile_controls()

func _create_hotbar() -> void:
    var bar := HBoxContainer.new()
    bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
    bar.position = Vector2(-225, -72)
    bar.add_theme_constant_override("separation", 3)
    add_child(bar)
    for i in range(9):
        var slot := Button.new()
        slot.custom_minimum_size = Vector2(48, 48)
        slot.text = str(i + 1) + "\n" + NAMES[i]
        slot.add_theme_font_size_override("font_size", 10)
        slot.focus_mode = Control.FOCUS_NONE
        slot.pressed.connect(_choose_block.bind(BLOCKS[i]))
        bar.add_child(slot)
        hotbar_buttons.append(slot)
    _update_selected(player.selected_block)

func _create_inventory() -> void:
    inventory_panel = PanelContainer.new()
    inventory_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    inventory_panel.position = Vector2(-230, -205)
    inventory_panel.size = Vector2(460, 410)
    inventory_panel.visible = false
    add_child(inventory_panel)
    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation", 10)
    inventory_panel.add_child(content)
    inventory_label = Label.new()
    inventory_label.text = "Inventário"
    inventory_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    inventory_label.add_theme_font_size_override("font_size", 24)
    content.add_child(inventory_label)
    var hint := Label.new()
    hint.text = "Selecione um bloco para colocar na barra rápida"
    content.add_child(hint)
    var slots := GridContainer.new()
    slots.columns = 3
    slots.add_theme_constant_override("h_separation", 8)
    slots.add_theme_constant_override("v_separation", 8)
    content.add_child(slots)
    for i in range(BLOCKS.size()):
        var item := Button.new()
        item.text = NAMES[i]
        item.custom_minimum_size = Vector2(120, 62)
        item.focus_mode = Control.FOCUS_NONE
        item.pressed.connect(_choose_block.bind(BLOCKS[i]))
        slots.add_child(item)
    var close_button := Button.new()
    close_button.text = "Voltar ao jogo (E)"
    close_button.custom_minimum_size = Vector2(0, 44)
    close_button.pressed.connect(toggle_inventory)
    content.add_child(close_button)

func _choose_block(kind: String) -> void:
    player.selected_block = kind
    _update_selected(kind)

func _update_selected(kind: String) -> void:
    var index := BLOCKS.find(kind)
    if is_instance_valid(inventory_label):
        inventory_label.text = "Inventário — selecionado: " + NAMES[maxi(index, 0)]
    for i in range(hotbar_buttons.size()):
        hotbar_buttons[i].modulate = Color(1.0, 0.85, 0.45) if BLOCKS[i] == kind else Color.WHITE

func toggle_inventory() -> void:
    inventory_panel.visible = not inventory_panel.visible
    if inventory_panel.visible:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _create_mobile_controls() -> void:
    # Joystick virtual: arraste o círculo para mover e solte para parar.
    var pad := Panel.new()
    pad.name = "TouchJoystick"
    pad.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
    pad.position = Vector2(22, -184)
    pad.size = Vector2(154, 154)
    pad.mouse_filter = Control.MOUSE_FILTER_STOP
    _style_round_panel(pad, Color(0.03, 0.08, 0.12, 0.48), Color(0.72, 0.86, 1.0, 0.85), 77)
    add_child(pad)
    var knob := Panel.new()
    knob.name = "JoystickKnob"
    knob.position = Vector2(48, 48)
    knob.size = Vector2(58, 58)
    knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _style_round_panel(knob, Color(0.45, 0.65, 0.82, 0.75), Color.WHITE, 30)
    pad.add_child(knob)
    pad.gui_input.connect(_on_virtual_joystick_input.bind(pad, knob))

    var jump_button := _make_button("↑", Vector2(-104, -208), Vector2(68, 68), Control.PRESET_BOTTOM_RIGHT)
    jump_button.pressed.connect(player.jump_mobile)
    var break_button := _make_button("⛏", Vector2(-186, -92), Vector2(68, 68), Control.PRESET_BOTTOM_RIGHT)
    break_button.pressed.connect(player.break_target)
    var place_button := _make_button("▣", Vector2(-104, -92), Vector2(68, 68), Control.PRESET_BOTTOM_RIGHT)
    place_button.pressed.connect(player.place_target)
    var sneak_button := _make_button("AGACHAR", Vector2(-186, -166), Vector2(68, 58), Control.PRESET_BOTTOM_RIGHT)
    sneak_button.button_down.connect(func(): player.is_sneaking = true)
    sneak_button.button_up.connect(func(): player.is_sneaking = false)
    var inventory_button := _make_button("BOLSA", Vector2(-104, -166), Vector2(68, 58), Control.PRESET_BOTTOM_RIGHT)
    inventory_button.pressed.connect(toggle_inventory)
    var previous := _make_button("‹", Vector2(-186, -244), Vector2(58, 48), Control.PRESET_BOTTOM_RIGHT)
    previous.pressed.connect(func(): player._select_block(-1))
    var next := _make_button("›", Vector2(-104, -244), Vector2(58, 48), Control.PRESET_BOTTOM_RIGHT)
    next.pressed.connect(func(): player._select_block(1))
    var hint := Label.new()
    hint.text = "Arraste o lado direito para olhar"
    hint.position = Vector2(18, -28)
    hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
    add_child(hint)

func _on_virtual_joystick_input(event: InputEvent, pad: Control, knob: Control) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            _update_virtual_joystick(event.position, pad, knob)
        else:
            player.mobile_move = Vector2.ZERO
            knob.position = (pad.size - knob.size) * 0.5
    elif event is InputEventScreenDrag:
        _update_virtual_joystick(event.position, pad, knob)

func _update_virtual_joystick(point: Vector2, pad: Control, knob: Control) -> void:
    var center := pad.size * 0.5
    var radius := 48.0
    var offset := (point - center).limit_length(radius)
    player.mobile_move = Vector2(offset.x / radius, offset.y / radius)
    knob.position = center - knob.size * 0.5 + offset

func _style_round_panel(panel: Panel, fill: Color, outline: Color, radius: int) -> void:
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = outline
    style.set_border_width_all(2)
    style.set_corner_radius_all(radius)
    panel.add_theme_stylebox_override("panel", style)

func _make_button(caption: String, offset: Vector2, button_size: Vector2, preset: Control.LayoutPreset) -> Button:
    var button := Button.new()
    button.text = caption
    button.size = button_size
    button.custom_minimum_size = button_size
    button.set_anchors_and_offsets_preset(preset)
    button.position = offset
    button.focus_mode = Control.FOCUS_NONE
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.04, 0.10, 0.16, 0.78)
    normal.border_color = Color(0.65, 0.84, 1.0, 0.95)
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(int(min(button_size.x, button_size.y) * 0.5))
    button.add_theme_stylebox_override("normal", normal)
    var pressed := normal.duplicate()
    pressed.bg_color = Color(0.12, 0.34, 0.52, 0.95)
    button.add_theme_stylebox_override("pressed", pressed)
    add_child(button)
    return button
