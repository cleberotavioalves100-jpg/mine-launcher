extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const WorldScript = preload("res://scripts/world.gd")
const HudScript = preload("res://scripts/hud.gd")

func _ready() -> void:
    var world = Node3D.new()
    world.name = "World"
    world.set_script(WorldScript)
    add_child(world)

    var player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(12, 9, 12)
    player.set_script(PlayerScript)

    var collision = CollisionShape3D.new()
    var capsule = CapsuleShape3D.new()
    capsule.radius = 0.30
    capsule.height = 1.8
    collision.shape = capsule
    collision.position = Vector3(0, 0.9, 0)
    player.add_child(collision)

    var head = Node3D.new()
    head.name = "Head"
    head.position = Vector3(0, 1.62, 0)
    player.add_child(head)

    var camera = Camera3D.new()
    camera.name = "Camera3D"
    camera.current = true
    camera.fov = 75.0
    head.add_child(camera)

    var arm := MeshInstance3D.new()
    arm.name = "FirstPersonArm"
    var arm_mesh := BoxMesh.new()
    arm_mesh.size = Vector3(0.22, 0.24, 0.62)
    arm.mesh = arm_mesh
    arm.position = Vector3(0.40, -0.38, -0.48)
    var arm_material := StandardMaterial3D.new()
    arm_material.albedo_color = Color(0.72, 0.48, 0.32)
    arm_material.roughness = 1.0
    arm.material_override = arm_material
    camera.add_child(arm)

    var ray = RayCast3D.new()
    ray.name = "RayCast3D"
    ray.target_position = Vector3(0, 0, -5)
    ray.enabled = true
    camera.add_child(ray)

    # Adiciona o jogador só depois de criar os filhos usados por @onready.
    add_child(player)

    var hud = CanvasLayer.new()
    hud.name = "HUD"
    hud.set_script(HudScript)
    add_child(hud)
