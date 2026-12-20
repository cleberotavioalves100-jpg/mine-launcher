extends CharacterBody3D

signal inventory_toggle_requested
signal selected_block_changed(kind: String)

const SPEED := 5.0
const JUMP_FORCE := 7.0
const GRAVITY := 20.0
const BLOCK_SIZE := 1.0
const STAND_HEIGHT := 1.8
const CROUCH_HEIGHT := 1.5

var mouse_sensitivity := 0.0035
var selected_block := "dirt"
var mobile_move := Vector2.ZERO
var is_sneaking := false
var inventory_open := false
var pitch := 0.0

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var ray: RayCast3D = $Head/Camera3D/RayCast3D
@onready var body_shape: CollisionShape3D = $CollisionShape3D

func _ready() -> void:
    ray.enabled = true
    ray.collision_mask = 1
    ray.add_exception(self)
    motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
    up_direction = Vector3.UP
    floor_snap_length = 0.35
    floor_max_angle = deg_to_rad(50.0)
    safe_margin = 0.02
    velocity = Vector3.ZERO
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    set_process_input(true)
    set_physics_process(true)

func _input(event: InputEvent) -> void:
    if event is InputEventKey:
        if event.pressed and not event.echo:
            if event.keycode == KEY_ESCAPE:
                Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
                get_viewport().set_input_as_handled()
            elif event.keycode == KEY_E:
                inventory_toggle_requested.emit()
                get_viewport().set_input_as_handled()
            elif event.keycode >= KEY_1 and event.keycode <= KEY_9:
                _select_hotbar_slot(event.keycode - KEY_1)
        if event.keycode == KEY_SHIFT:
            is_sneaking = event.pressed
    if event is InputEventJoypadButton and event.button_index == JOY_BUTTON_B:
        is_sneaking = event.pressed

    if event is InputEventMouseButton and event.pressed:
        if inventory_open:
            return
        if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
            return
        match event.button_index:
            MOUSE_BUTTON_LEFT:
                break_target()
                get_viewport().set_input_as_handled()
            MOUSE_BUTTON_RIGHT:
                place_target()
                get_viewport().set_input_as_handled()
            MOUSE_BUTTON_WHEEL_UP:
                _select_block(1)
            MOUSE_BUTTON_WHEEL_DOWN:
                _select_block(-1)

    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not inventory_open:
        _look(event.relative)

    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE and not inventory_open:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

    if event is InputEventJoypadButton and event.pressed:
        match event.button_index:
            JOY_BUTTON_X, JOY_BUTTON_RIGHT_SHOULDER:
                break_target()
            JOY_BUTTON_Y, JOY_BUTTON_LEFT_SHOULDER:
                place_target()
            JOY_BUTTON_A:
                jump_mobile()
            JOY_BUTTON_B:
                is_sneaking = true
            JOY_BUTTON_DPAD_LEFT:
                _select_block(-1)
            JOY_BUTTON_DPAD_RIGHT:
                _select_block(1)

func _input(event: InputEvent) -> void:
    if event is InputEventScreenDrag and not inventory_open:
        var screen_width := get_viewport().get_visible_rect().size.x
        # Área central-direita livre para olhar, sem interferir nos botões da tela.
        if event.position.x > screen_width * 0.30 and event.position.x < screen_width - 210.0 and event.position.y > 54.0:
            _look(event.relative * 1.25)

func _look(delta: Vector2) -> void:
    rotate_y(-delta.x * mouse_sensitivity)
    pitch = clampf(pitch - delta.y * mouse_sensitivity, deg_to_rad(-89), deg_to_rad(89))
    head.rotation.x = pitch

func _physics_process(delta: float) -> void:
    var capsule := body_shape.shape as CapsuleShape3D
    var crouch_now := is_sneaking or Input.is_key_pressed(KEY_SHIFT)
    var target_height := CROUCH_HEIGHT if crouch_now else STAND_HEIGHT
    capsule.height = move_toward(capsule.height, target_height, delta * 6.0)
    body_shape.position.y = capsule.height * 0.5
    head.position.y = 1.62 if not crouch_now else 1.32

    if not is_on_floor():
        velocity.y -= GRAVITY * delta
    else:
        if velocity.y < 0.0:
            velocity.y = -0.5
        if Input.is_key_pressed(KEY_SPACE) or Input.is_action_just_pressed("jump"):
            velocity.y = JUMP_FORCE

    var movement := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var pad_move := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
    if pad_move.length() > 0.15 and movement.length() < 0.1:
        movement = pad_move
    movement = (movement + mobile_move).limit_length(1.0)

    var direction := (transform.basis * Vector3(movement.x, 0, movement.y)).normalized()
    var current_speed := SPEED * (0.45 if crouch_now else 1.0)
    velocity.x = direction.x * current_speed
    velocity.z = direction.z * current_speed

    var look_pad := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
    if look_pad.length() > 0.12:
        _look(look_pad * 7.0 * delta)

    move_and_slide()

func _select_hotbar_slot(slot: int) -> void:
    var blocks := ["dirt", "stone", "sand", "wood", "planks", "glass", "coal_ore", "leaves", "grass"]
    if slot >= 0 and slot < blocks.size():
        selected_block = blocks[slot]
    selected_block_changed.emit(selected_block)

func _select_block(direction: int) -> void:
    var blocks := ["dirt", "stone", "sand", "wood", "planks", "glass", "coal_ore", "leaves", "grass"]
    var index := blocks.find(selected_block)
    index = posmod(index + direction, blocks.size())
    selected_block = blocks[index]
    selected_block_changed.emit(selected_block)

func break_target() -> void:
    ray.force_raycast_update()
    if ray.is_colliding():
        var target := ray.get_collider()
        if target is Node and target.is_in_group("blocks"):
            target.queue_free()

func place_target() -> void:
    ray.force_raycast_update()
    if not ray.is_colliding():
        return
    var target := ray.get_collider()
    if not (target is Node and target.is_in_group("blocks")):
        return
    var normal := ray.get_collision_normal()
    var point: Vector3 = target.global_position + normal * BLOCK_SIZE
    var grid := Vector3i(roundi(point.x), roundi(point.y), roundi(point.z))
    var block_center := Vector3(grid)
    var player_center := global_position + Vector3(0, 0.2, 0)
    if absf(block_center.x - player_center.x) < 0.8 and absf(block_center.z - player_center.z) < 0.8 and absf(block_center.y - player_center.y) < 1.2:
        return
    get_parent().get_node("World").add_block(grid, selected_block)

func jump_mobile() -> void:
    if is_on_floor():
        velocity.y = JUMP_FORCE
