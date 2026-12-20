extends Node3D

const BLOCK_SIZE := 1.0
const WORLD_SIZE := 24
var materials: Dictionary = {}
var sun: DirectionalLight3D
var world_environment: WorldEnvironment
var day_time := 0.30
const DAY_LENGTH_SECONDS := 600.0

func _ready() -> void:
    _create_materials()
    _create_lighting()
    _generate_terrain()
    _update_day_night()

func _process(delta: float) -> void:
    day_time = fposmod(day_time + delta / DAY_LENGTH_SECONDS, 1.0)
    _update_day_night()

func _update_day_night() -> void:
    var daylight := maxf(0.0, sin((day_time - 0.25) * TAU))
    if is_instance_valid(sun):
        sun.rotation_degrees = Vector3(-day_time * 360.0, -35.0, 0.0)
        sun.light_energy = lerpf(0.08, 1.15, daylight)
    if is_instance_valid(world_environment) and world_environment.environment != null:
        var night_color := Color(0.025, 0.045, 0.12)
        var day_color := Color(0.48, 0.72, 0.95)
        world_environment.environment.background_color = night_color.lerp(day_color, daylight)
        world_environment.environment.ambient_light_energy = lerpf(0.18, 0.65, daylight)

func _create_materials() -> void:
    var colors := {
        "grass": Color(0.25, 0.62, 0.20),
        "dirt": Color(0.38, 0.23, 0.12),
        "stone": Color(0.48, 0.49, 0.51),
        "wood": Color(0.42, 0.25, 0.10),
        "leaves": Color(0.12, 0.43, 0.16),
        "sand": Color(0.85, 0.76, 0.48),
        "planks": Color(0.68, 0.46, 0.25),
        "glass": Color(0.65, 0.88, 0.95),
        "coal_ore": Color(0.42, 0.42, 0.42)
    }
    var texture_paths := {
        "grass": "res://assets/textures/grass.svg",
        "dirt": "res://assets/textures/dirt.svg",
        "stone": "res://assets/textures/stone.svg",
        "wood": "res://assets/textures/wood.svg",
        "leaves": "res://assets/textures/leaves.svg",
        "sand": "res://assets/textures/sand.svg",
        "planks": "res://assets/textures/planks.svg",
        "glass": "res://assets/textures/glass.svg",
        "coal_ore": "res://assets/textures/coal_ore.svg"
    }
    for kind in colors:
        var material := StandardMaterial3D.new()
        material.albedo_color = colors[kind]
        material.albedo_texture = load(texture_paths[kind])
        material.roughness = 1.0
        if kind == "glass":
            material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
            material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        materials[kind] = material

func _create_lighting() -> void:
    sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-55, -35, 0)
    sun.light_energy = 1.0
    sun.shadow_enabled = true
    sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
    add_child(sun)

    world_environment = WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.48, 0.72, 0.95)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.72, 0.78, 0.88)
    environment.ambient_light_energy = 0.6
    world_environment.environment = environment
    add_child(world_environment)

func _generate_terrain() -> void:
    for x in range(WORLD_SIZE):
        for z in range(WORLD_SIZE):
            var height := clampi(3 + roundi(1.4 * sin(x * 0.22) * cos(z * 0.19)), 2, 5)
            for y in range(height):
                var kind := "grass" if y == height - 1 else ("dirt" if y >= height - 3 else "stone")
                add_block(Vector3i(x, y, z), kind)
    _make_tree(Vector3i(7, 5, 7))
    _make_tree(Vector3i(17, 4, 16))
    # Faixa de areia e pequenas manchas de minério para ampliar a variedade.
    for x in range(2, 7):
        for z in range(18, 23):
            var surface_y := clampi(3 + roundi(1.4 * sin(x * 0.22) * cos(z * 0.19)), 2, 5) - 1
            var node := get_node_or_null(NodePath("Block_%d_%d_%d" % [x, surface_y, z]))
            if node != null:
                node.queue_free()
            add_block(Vector3i(x, surface_y, z), "sand")
    for p in [Vector3i(10, 1, 10), Vector3i(11, 1, 10), Vector3i(10, 1, 11)]:
        var old := get_node_or_null(NodePath("Block_%d_%d_%d" % [p.x, p.y, p.z]))
        if old != null:
            old.queue_free()
        add_block(p, "coal_ore")

func add_block(grid_position: Vector3i, kind: String = "dirt") -> void:
    if get_node_or_null(NodePath("Block_%d_%d_%d" % [grid_position.x, grid_position.y, grid_position.z])) != null:
        return
    var body := StaticBody3D.new()
    body.name = "Block_%d_%d_%d" % [grid_position.x, grid_position.y, grid_position.z]
    body.position = Vector3(grid_position) * BLOCK_SIZE
    body.add_to_group("blocks")
    body.set_meta("block_type", kind)

    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3.ONE * BLOCK_SIZE
    mesh_instance.mesh = mesh
    mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    mesh_instance.material_override = materials.get(kind, materials["dirt"])
    if kind == "glass":
        mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    body.add_child(mesh_instance)

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3.ONE * BLOCK_SIZE
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

func _make_tree(origin: Vector3i) -> void:
    for y in range(3):
        add_block(origin + Vector3i(0, y, 0), "wood")
    for x in range(-2, 3):
        for z in range(-2, 3):
            for y in range(2, 4):
                if abs(x) + abs(z) < 4:
                    add_block(origin + Vector3i(x, y, z), "leaves")
