extends CanvasLayer

@onready var player: CharacterBody3D = get_parent().get_node("Player")
var inventory_panel: PanelContainer
var inventory_label: Label
var hotbar_buttons: Array[Button] = []
var hub_panel: PanelContainer
var settings_panel: PanelContainer
var chat_panel: PanelContainer
var chat_history: Label
var exit_confirmation: ConfirmationDialog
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
    _create_hub_buttons()
    _create_exit_button()
    if _is_touch_device():
        _create_mobile_controls()

func _create_exit_button() -> void:
    var exit_button := Button.new()
    exit_button.text = "SAIR"
    exit_button.tooltip_text = "Sair do Mine Launcher"
    exit_button.anchor_left = 1.0
    exit_button.anchor_right = 1.0
    exit_button.anchor_top = 0.0
    exit_button.anchor_bottom = 0.0
    exit_button.offset_left = -82
    exit_button.offset_right = -14
    exit_button.offset_top = 12
    exit_button.offset_bottom = 54
    exit_button.focus_mode = Control.FOCUS_NONE
    exit_button.add_theme_font_size_override("font_size", 14)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.35, 0.06, 0.07, 0.88)
    style.border_color = Color(1.0, 0.42, 0.38, 0.95)
    style.set_border_width_all(2)
    style.set_corner_radius_all(8)
    exit_button.add_theme_stylebox_override("normal", style)
    var hover := style.duplicate()
    hover.bg_color = Color(0.58, 0.10, 0.10, 0.98)
    exit_button.add_theme_stylebox_override("hover", hover)
    exit_button.pressed.connect(_show_exit_confirmation)
    add_child(exit_button)


func _show_exit_confirmation() -> void:
    if not is_instance_valid(exit_confirmation):
        exit_confirmation = ConfirmationDialog.new()
        exit_confirmation.title = "Sair do Mine Launcher"
        exit_confirmation.dialog_text = "Tem certeza de que deseja fechar o jogo?"
        exit_confirmation.confirmed.connect(func(): get_tree().quit())
        get_tree().root.add_child(exit_confirmation)
    exit_confirmation.popup_centered()


func _create_hotbar() -> void:
    var bar := HBoxContainer.new()
    bar.anchor_left = 0.5
    bar.anchor_right = 0.5
    bar.anchor_top = 1.0
    bar.anchor_bottom = 1.0
    bar.offset_left = -228
    bar.offset_right = 228
    bar.offset_top = -62
    bar.offset_bottom = -14
    bar.add_theme_constant_override("separation", 3)
    add_child(bar)
    for i in range(9):
        var slot := Button.new()
        slot.custom_minimum_size = Vector2(48, 48)
        slot.text = ""
        slot.icon = load("res://assets/textures/%s.svg" % BLOCKS[i])
        slot.expand_icon = true
        slot.icon_max_width = 30
        slot.tooltip_text = NAMES[i]
        slot.focus_mode = Control.FOCUS_NONE
        _style_inventory_slot(slot)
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
    var slots := GridContainer.new()
    slots.columns = 9
    slots.add_theme_constant_override("h_separation", 5)
    slots.add_theme_constant_override("v_separation", 5)
    content.add_child(slots)
    for i in range(BLOCKS.size()):
        var item := Button.new()
        item.text = ""
        item.custom_minimum_size = Vector2(42, 42)
        item.icon = load("res://assets/textures/%s.svg" % BLOCKS[i])
        item.expand_icon = true
        item.icon_max_width = 28
        item.tooltip_text = NAMES[i]
        item.focus_mode = Control.FOCUS_NONE
        _style_inventory_slot(item)
        item.pressed.connect(_choose_block.bind(BLOCKS[i]))
        slots.add_child(item)
    var close_button := Button.new()
    close_button.text = "Voltar ao jogo (E)"
    close_button.custom_minimum_size = Vector2(0, 44)
    close_button.pressed.connect(toggle_inventory)
    content.add_child(close_button)

func _style_inventory_slot(button: Button) -> void:
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.12, 0.12, 0.12, 0.88)
    normal.border_color = Color(0.34, 0.34, 0.34, 1.0)
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(3)
    button.add_theme_stylebox_override("normal", normal)
    var hover := normal.duplicate()
    hover.bg_color = Color(0.24, 0.24, 0.24, 0.96)
    button.add_theme_stylebox_override("hover", hover)
    var pressed := normal.duplicate()
    pressed.bg_color = Color(0.38, 0.34, 0.20, 1.0)
    button.add_theme_stylebox_override("pressed", pressed)

func _choose_block(kind: String) -> void:
    player.selected_block = kind
    _update_selected(kind)

func _update_selected(kind: String) -> void:
    var index := BLOCKS.find(kind)
    if is_instance_valid(inventory_label):
        inventory_label.text = "Inventário"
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


func _is_touch_device() -> bool:
    return OS.has_feature("mobile") or OS.get_name() == "Android" or OS.get_name() == "iOS" or DisplayServer.is_touchscreen_available()

func _create_hub_buttons() -> void:
    # Atalhos no topo, inspirados no HUD do Bedrock: configurações, menu e chat.
    var chat := _make_hub_button("☰", Vector2(-82, 12), Vector2(48, 46))
    chat.tooltip_text = "Chat"
    chat.pressed.connect(_toggle_chat)
    var home := _make_hub_button("⌂", Vector2(-24, 12), Vector2(48, 46))
    home.tooltip_text = "Menu"
    home.pressed.connect(_toggle_hub_menu)
    var gear := _make_hub_button("⚙", Vector2(34, 12), Vector2(48, 46))
    gear.tooltip_text = "Configurações"
    gear.pressed.connect(_toggle_settings)
    _create_hub_menu()
    _create_settings_panel()
    _create_chat_panel()
    # Mostrar os três atalhos superiores apenas em dispositivos com toque.
    for top_button in [chat, home, gear]:
        top_button.visible = _is_touch_device()
        if top_button.visible:
            top_button.modulate.a = 0.0
            var intro := create_tween()
            intro.set_parallel(true)
            intro.tween_property(top_button, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
            intro.tween_property(top_button, "position:y", top_button.position.y + 4.0, 0.28).from(top_button.position.y - 8.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _make_hub_button(caption: String, offset: Vector2, button_size: Vector2 = Vector2(46, 42)) -> Button:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = button_size
    button.size = button_size
    button.anchor_left = 0.5
    button.anchor_right = 0.5
    button.anchor_top = 0.0
    button.anchor_bottom = 0.0
    button.offset_left = offset.x
    button.offset_right = offset.x + button_size.x
    button.offset_top = offset.y
    button.offset_bottom = offset.y + button_size.y
    button.focus_mode = Control.FOCUS_NONE
    button.add_theme_font_size_override("font_size", 17)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.04, 0.10, 0.16, 0.82)
    style.border_color = Color(0.70, 0.84, 0.95, 0.95)
    style.set_border_width_all(2)
    style.set_corner_radius_all(8)
    button.add_theme_stylebox_override("normal", style)
    var pressed := style.duplicate()
    pressed.bg_color = Color(0.14, 0.34, 0.48, 0.96)
    button.add_theme_stylebox_override("pressed", pressed)
    add_child(button)
    return button

func _create_hub_menu() -> void:
    hub_panel = PanelContainer.new()
    hub_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    hub_panel.position = Vector2(-170, -125)
    hub_panel.size = Vector2(340, 310)
    hub_panel.visible = false
    add_child(hub_panel)
    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation", 12)
    hub_panel.add_child(content)
    var title := Label.new()
    title.text = "MINE LAUNCHER"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 24)
    content.add_child(title)
    var resume := Button.new()
    resume.text = "Continuar jogando"
    resume.custom_minimum_size = Vector2(0, 48)
    resume.pressed.connect(_toggle_hub_menu)
    content.add_child(resume)
    var settings := Button.new()
    settings.text = "Configurações"
    settings.custom_minimum_size = Vector2(0, 48)
    settings.pressed.connect(_toggle_settings)
    content.add_child(settings)
    var exit_button := Button.new()
    exit_button.text = "Sair do jogo"
    exit_button.custom_minimum_size = Vector2(0, 48)
    exit_button.pressed.connect(_show_exit_confirmation)
    content.add_child(exit_button)
    var note := Label.new()
    note.text = "Menu de pausa"
    note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    content.add_child(note)

func _toggle_hub_menu() -> void:
    _animate_panel(hub_panel, not hub_panel.visible)
    if hub_panel.visible:
        settings_panel.visible = false
        chat_panel.visible = false
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _create_settings_panel() -> void:
    settings_panel = PanelContainer.new()
    settings_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    settings_panel.position = Vector2(-180, -125)
    settings_panel.size = Vector2(360, 250)
    settings_panel.visible = false
    add_child(settings_panel)
    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation", 10)
    settings_panel.add_child(content)
    var title := Label.new()
    title.text = "Configurações"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 22)
    content.add_child(title)
    var sensitivity_label := Label.new()
    sensitivity_label.text = "Sensibilidade do mouse: %.1f" % (player.mouse_sensitivity * 1000.0)
    content.add_child(sensitivity_label)
    var sensitivity := HSlider.new()
    sensitivity.min_value = 1.0
    sensitivity.max_value = 8.0
    sensitivity.step = 0.5
    sensitivity.value = player.mouse_sensitivity * 1000.0
    sensitivity.value_changed.connect(func(value: float):
        player.mouse_sensitivity = value / 1000.0
        sensitivity_label.text = "Sensibilidade do mouse: %.1f" % value
    )
    content.add_child(sensitivity)
    var distance_label := Label.new()
    distance_label.text = "Distância de visão: %d blocos" % int(player.camera.far)
    content.add_child(distance_label)
    var distance := HSlider.new()
    distance.min_value = 24
    distance.max_value = 128
    distance.step = 8
    distance.value = clampf(player.camera.far, 24.0, 128.0)
    distance.value_changed.connect(func(value: float):
        player.camera.far = value
        distance_label.text = "Distância de visão: %d blocos" % int(value)
    )
    content.add_child(distance)
    var close := Button.new()
    close.text = "Voltar"
    close.custom_minimum_size = Vector2(0, 44)
    close.pressed.connect(func():
        settings_panel.visible = false
        if not OS.has_feature("mobile"):
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    )
    content.add_child(close)

func _toggle_settings() -> void:
    _animate_panel(settings_panel, not settings_panel.visible)
    if settings_panel.visible:
        hub_panel.visible = false
        chat_panel.visible = false
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _create_chat_panel() -> void:
    chat_panel = PanelContainer.new()
    chat_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
    chat_panel.position = Vector2(16, 58)
    chat_panel.size = Vector2(310, 190)
    chat_panel.visible = false
    add_child(chat_panel)
    var content := VBoxContainer.new()
    chat_panel.add_child(content)
    var title := Label.new()
    title.text = "Chat do mundo"
    content.add_child(title)
    chat_history = Label.new()
    chat_history.text = "Chat local ativado."
    chat_history.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    chat_history.custom_minimum_size = Vector2(280, 90)
    content.add_child(chat_history)
    var entry := LineEdit.new()
    entry.placeholder_text = "Digite uma mensagem..."
    entry.text_submitted.connect(_send_chat_message.bind(entry))
    content.add_child(entry)
    var close := Button.new()
    close.text = "Fechar chat"
    close.pressed.connect(func(): chat_panel.visible = false)
    content.add_child(close)

func _send_chat_message(message: String, entry: LineEdit) -> void:
    var clean_message := message.strip_edges()
    if clean_message.is_empty():
        return
    chat_history.text += "\nVocê: " + clean_message
    entry.clear()

func _toggle_chat() -> void:
    _animate_panel(chat_panel, not chat_panel.visible)
    if chat_panel.visible:
        hub_panel.visible = false
        settings_panel.visible = false
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _animate_panel(panel: Control, show: bool) -> void:
    if not is_instance_valid(panel):
        return
    var tween := create_tween()
    tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
    if show:
        panel.visible = true
        panel.modulate.a = 0.0
        panel.scale = Vector2(0.96, 0.96)
        tween.set_parallel(true)
        tween.tween_property(panel, "modulate:a", 1.0, 0.18)
        tween.tween_property(panel, "scale", Vector2.ONE, 0.18)
    else:
        tween.set_parallel(true)
        tween.tween_property(panel, "modulate:a", 0.0, 0.14)
        tween.tween_property(panel, "scale", Vector2(0.97, 0.97), 0.14)
        tween.chain().tween_callback(func(): panel.visible = false)
