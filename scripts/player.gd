extends CharacterBody3D

signal inventory_toggle_requested
signal selected_block_changed(kind: String)

const SPEED := 5.0
const JUMP_FORCE := 7.0
const GRAVITY := 20.0
const BLOCK_SIZE := 1.0

var mouse_sensitivity := 0.004
var selected_block := "dirt"
var mobile_move := Vector2.ZERO
var is_sneaking := false

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var ray: RayCast3D = $Head/Camera3D/RayCast3D

func _ready() -> void:
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_ESCAPE:
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
            get_viewport().set_input_as_handled()
        elif event.keycode == KEY_E:
            inventory_toggle_requested.emit()
            get_viewport().set_input_as_handled()

    if event is InputEventMouseButton and event.pressed:
        if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
            get_viewport().set_input_as_handled()
        elif event.button_index == MOUSE_BUTTON_LEFT:
            break_target()
            get_viewport().set_input_as_handled()
        elif event.button_index == MOUSE_BUTTON_RIGHT:
            place_target()
            get_viewport().set_input_as_handled()
        elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
            _select_block(1)
        elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            _select_block(-1)

    if event is InputEventScreenDrag:
        _look(event.relative * 0.65)

    if event is InputEventJoypadButton and event.pressed:
        if event.button_index == JOY_BUTTON_X:
            break_target()
        elif event.button_index == JOY_BUTTON_Y:
            place_target()

    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _look(event.relative)

func _look(delta: Vector2) -> void:
    rotation.y -= delta.x * mouse_sensitivity
    head.rotation.x = clampf(head.rotation.x - delta.y * mouse_sensitivity, -1.54, 1.54)

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= GRAVITY * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = JUMP_FORCE

    var keys := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var pad := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
    var movement := keys if keys.length() > 0.1 else pad
    movement += mobile_move
    movement = movement.limit_length(1.0)

    var direction := (transform.basis * Vector3(movement.x, 0, movement.y)).normalized()
    var current_speed := SPEED * (0.45 if is_sneaking or Input.is_action_pressed("sneak") else 1.0)
    velocity.x = direction.x * current_speed
    velocity.z = direction.z * current_speed

    var look_pad := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
    if look_pad.length() > 0.12:
        _look(look_pad * 7.0 * delta)

    move_and_slide()

func _select_block(direction: int) -> void:
    selected_block = "stone" if selected_block == "dirt" else "dirt"
    selected_block_changed.emit(selected_block)

func break_target() -> void:
    ray.force_raycast_update()
    if ray.is_colliding():
        var target := ray.get_collider()
        if target is Node and target.is_in_group("blocks"):
            target.queue_free()

func place_target() -> void:
    ray.force_raycast_update()
    if ray.is_colliding():
        var target := ray.get_collider()
        if target is Node and target.is_in_group("blocks"):
            var point: Vector3 = target.global_position + ray.get_collision_normal() * BLOCK_SIZE
            var grid := Vector3i(roundi(point.x / BLOCK_SIZE), roundi(point.y / BLOCK_SIZE), roundi(point.z / BLOCK_SIZE))
            var world := get_parent().get_node("World")
            world.add_block(grid, selected_block)

func jump_mobile() -> void:
    if is_on_floor():
        velocity.y = JUMP_FORCE
