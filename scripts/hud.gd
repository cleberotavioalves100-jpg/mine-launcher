extends CanvasLayer

@onready var player: CharacterBody3D = get_parent().get_node("Player")
var inventory_panel: PanelContainer
var inventory_label: Label
var hotbar_buttons: Array[Button] = []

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

    if OS.has_feature("mobile"):
        _create_mobile_controls()

func _create_hotbar() -> void:
    var bar := HBoxContainer.new()
    bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
    bar.position = Vector2(-225, -72)
    bar.add_theme_constant_override("separation", 4)
    add_child(bar)

    for i in range(9):
        var slot := Button.new()
        slot.custom_minimum_size = Vector2(48, 48)
        slot.text = str(i + 1)
        slot.focus_mode = Control.FOCUS_NONE
        if i == 0:
            slot.text = "1\nTerra"
            slot.pressed.connect(func(): _choose_block("dirt"))
        elif i == 1:
            slot.text = "2\nPedra"
            slot.pressed.connect(func(): _choose_block("stone"))
        else:
            slot.text = str(i + 1)
        bar.add_child(slot)
        hotbar_buttons.append(slot)
    _update_selected(player.selected_block)

func _create_inventory() -> void:
    inventory_panel = PanelContainer.new()
    inventory_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    inventory_panel.position = Vector2(-230, -190)
    inventory_panel.size = Vector2(460, 380)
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
    hint.text = "Blocos disponíveis"
    content.add_child(hint)

    var slots := GridContainer.new()
    slots.columns = 3
    slots.add_theme_constant_override("h_separation", 8)
    slots.add_theme_constant_override("v_separation", 8)
    content.add_child(slots)

    var dirt := Button.new()
    dirt.text = "Terra"
    dirt.custom_minimum_size = Vector2(120, 62)
    dirt.pressed.connect(func(): _choose_block("dirt"))
    slots.add_child(dirt)

    var stone := Button.new()
    stone.text = "Pedra"
    stone.custom_minimum_size = Vector2(120, 62)
    stone.pressed.connect(func(): _choose_block("stone"))
    slots.add_child(stone)

    for i in range(7):
        var empty_slot := Button.new()
        empty_slot.text = ""
        empty_slot.custom_minimum_size = Vector2(120, 62)
        empty_slot.disabled = true
        slots.add_child(empty_slot)

    var close_button := Button.new()
    close_button.text = "Voltar ao jogo (E)"
    close_button.custom_minimum_size = Vector2(0, 44)
    close_button.pressed.connect(toggle_inventory)
    content.add_child(close_button)

func _choose_block(kind: String) -> void:
    player.selected_block = kind
    _update_selected(kind)

func _update_selected(kind: String) -> void:
    if not is_instance_valid(inventory_label):
        return
    inventory_label.text = "Inventário — selecionado: " + ("Terra" if kind == "dirt" else "Pedra")
    if hotbar_buttons.size() >= 2:
        hotbar_buttons[0].text = "[Terra]" if kind == "dirt" else "Terra"
        hotbar_buttons[1].text = "[Pedra]" if kind == "stone" else "Pedra"

func toggle_inventory() -> void:
    inventory_panel.visible = not inventory_panel.visible
    if inventory_panel.visible:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _create_mobile_controls() -> void:
    var jump_button := _make_button("PULAR", Vector2(-150, -150), Vector2(120, 55), Control.PRESET_BOTTOM_RIGHT)
    jump_button.pressed.connect(player.jump_mobile)
    var break_button := _make_button("QUEBRAR", Vector2(-285, -90), Vector2(120, 55), Control.PRESET_BOTTOM_RIGHT)
    break_button.pressed.connect(player.break_target)
    var place_button := _make_button("COLOCAR", Vector2(-150, -85), Vector2(120, 55), Control.PRESET_BOTTOM_RIGHT)
    place_button.pressed.connect(player.place_target)
    var hint := Label.new()
    hint.text = "Toque e arraste para olhar"
    hint.position = Vector2(18, -38)
    hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
    add_child(hint)

func _make_button(caption: String, offset: Vector2, button_size: Vector2, preset: Control.LayoutPreset) -> Button:
    var button := Button.new()
    button.text = caption
    button.size = button_size
    button.set_anchors_and_offsets_preset(preset)
    button.position = offset
    add_child(button)
    return button
