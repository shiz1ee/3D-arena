extends Node

signal sector_loaded(sector_name: String)

const FADE_DURATION = 0.4

var world: Node3D
var player: CharacterBody3D
var fade_rect: ColorRect

var active_sector: Node3D
var is_transitioning: bool = false


func setup(
	world_node: Node3D,
	player_node: CharacterBody3D,
	overlay: ColorRect
) -> void:
	world = world_node
	player = player_node
	fade_rect = overlay
	active_sector = null
	is_transitioning = false
	fade_rect.modulate.a = 1.0


func fade_to(alpha: float) -> void:
	var tween = fade_rect.create_tween()

	tween.tween_property(
		fade_rect,
		"modulate:a",
		alpha,
		FADE_DURATION
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	await tween.finished


func change_sector(sector_scene: PackedScene) -> void:
	if is_transitioning:
		return

	var next_sector = sector_scene.instantiate() as Node3D
	var spawn = next_sector.get_node_or_null(
		"SpawnPoints/DefaultSpawn"
	) as Marker3D

	if spawn == null:
		push_error("Sector is missing DefaultSpawn!")
		next_sector.free()
		return

	is_transitioning = true

	player.set_physics_process(false)
	player.set_process_unhandled_input(false)

	if is_instance_valid(active_sector):
		await fade_to(1.0)

		world.remove_child(active_sector)
		active_sector.queue_free()

	active_sector = next_sector
	world.add_child(active_sector)

	player.call("spawn_at", spawn.global_transform)

	sector_loaded.emit(active_sector.name)

	await fade_to(0.0)

	player.set_physics_process(true)
	player.set_process_unhandled_input(true)

	is_transitioning = false
