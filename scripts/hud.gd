extends CanvasLayer

@onready var player: CharacterBody3D = get_parent().get_node("Player")
var inventory_panel: PanelContainer
var inventory_label: Label
var hotbar_label: Label

func _ready() -> void:
    player.inventory_toggle_requested.connect(toggle_inventory)
    player.selected_block_changed.connect(_update_selected)

    var info := Label.new()
    info.position = Vector2(16, 12)
    info.add_theme_font_size_override("font_size", 16)
    info.text = "MINE LAUNCHER  |  WASD mover  |  ESPAÇO pular  |  E inventário\nMouse: olhar | Clique esquerdo: quebrar | Direito: colocar | ESC: soltar mouse"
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
    bar.position = Vector2(-105, -68)
    bar.add_theme_constant_override("separation", 6)
    add_child(bar)

    var dirt := Button.new()
    dirt.custom_minimum_size = Vector2(90, 48)
    dirt.text = "1\nTerra"
    dirt.pressed.connect(func(): _choose_block("dirt"))
    bar.add_child(dirt)

    var stone := Button.new()
    stone.custom_minimum_size = Vector2(90, 48)
    stone.text = "2\nPedra"
    stone.pressed.connect(func(): _choose_block("stone"))
    bar.add_child(stone)

    hotbar_label = Label.new()
    hotbar_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
    hotbar_label.position = Vector2(-95, -105)
    hotbar_label.text = "Selecionado: Terra"
    hotbar_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    add_child(hotbar_label)

func _create_inventory() -> void:
    inventory_panel = PanelContainer.new()
    inventory_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    inventory_panel.position = Vector2(-190, -145)
    inventory_panel.size = Vector2(380, 290)
    inventory_panel.visible = false
    add_child(inventory_panel)

    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation", 12)
    inventory_panel.add_child(content)

    inventory_label = Label.new()
    inventory_label.text = "INVENTÁRIO"
    inventory_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    inventory_label.add_theme_font_size_override("font_size", 22)
    content.add_child(inventory_label)

    var hint := Label.new()
    hint.text = "Escolha um bloco para colocar na mão:"
    content.add_child(hint)

    var dirt_button := Button.new()
    dirt_button.text = "Terra"
    dirt_button.custom_minimum_size = Vector2(0, 48)
    dirt_button.pressed.connect(func(): _choose_block("dirt"))
    content.add_child(dirt_button)

    var stone_button := Button.new()
    stone_button.text = "Pedra"
    stone_button.custom_minimum_size = Vector2(0, 48)
    stone_button.pressed.connect(func(): _choose_block("stone"))
    content.add_child(stone_button)

    var close_button := Button.new()
    close_button.text = "Fechar (E)"
    close_button.pressed.connect(toggle_inventory)
    content.add_child(close_button)

func _choose_block(kind: String) -> void:
    player.selected_block = kind
    _update_selected(kind)

func _update_selected(kind: String) -> void:
    var name := "Terra" if kind == "dirt" else "Pedra"
    hotbar_label.text = "Selecionado: " + name
    if is_instance_valid(inventory_label):
        inventory_label.text = "INVENTÁRIO — " + name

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
