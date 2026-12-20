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
    player.position = Vector3(18, 6, 18)
    player.set_script(PlayerScript)
    add_child(player)

    var collision = CollisionShape3D.new()
    var capsule = CapsuleShape3D.new()
    capsule.radius = 0.35
    capsule.height = 1.7
    collision.shape = capsule
    player.add_child(collision)

    var head = Node3D.new()
    head.name = "Head"
    head.position = Vector3(0, 0.65, 0)
    player.add_child(head)

    var camera = Camera3D.new()
    camera.name = "Camera3D"
    camera.current = true
    camera.fov = 80.0
    head.add_child(camera)

    var ray = RayCast3D.new()
    ray.name = "RayCast3D"
    ray.target_position = Vector3(0, 0, -6)
    ray.enabled = true
    camera.add_child(ray)

    var hud = CanvasLayer.new()
    hud.name = "HUD"
    hud.set_script(HudScript)
    add_child(hud)
