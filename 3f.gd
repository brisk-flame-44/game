extends Node2D

@export var player_scene: PackedScene
@export var npc_scene: PackedScene

@onready var spawn_point: Marker2D = $SpawnPoint
@onready var npc_spawn: Marker2D = $NPCSpawnPoint

func _ready() -> void:
	var player = player_scene.instantiate()
	add_child(player)
	player.global_position = spawn_point.global_position
	player.add_to_group("player") # important for NPC chasing

	var npc = npc_scene.instantiate()
	add_child(npc)
	npc.global_position = npc_spawn.global_position
