@tool
extends Marker3D
class_name PlanetTargetMarker

@export var area_size := 3.0
@export var enemy_scene: PackedScene
@export var max_enemies := 10
@export var player_base_parent: Node3D
@export var spawn_timer: Timer
var player_bases= []

@export var planet: MaskedPlanet:
	set(v):
		planet = v
		if is_inside_tree():
			_snap()


func _ready() -> void:
	if player_base_parent:
		for child in player_base_parent.get_children():
			if child is Marker3D:
				player_bases.append(child)
	
	_snap()
	if Engine.is_editor_hint():
		return
	if spawn_timer != null and not spawn_timer.timeout.is_connected(_on_spawn_timer_timeout):
		spawn_timer.timeout.connect(_on_spawn_timer_timeout)

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		_snap()

func _on_spawn_timer_timeout() -> void:
	if Engine.is_editor_hint():
		return
	if enemy_scene == null or not planet or not is_instance_valid(planet):
		return
	if get_enemy_count() >= max_enemies:
		return
	spawn_enemy()

func _snap() -> void:
	if not planet or not is_instance_valid(planet):
		return
	var local_pos: Vector3 = planet.to_local(global_transform.origin)
	if local_pos.length() < 0.01:
		return
	var surface_point = planet.get_surface_point(local_pos.normalized())
	global_transform.origin = planet.to_global(surface_point[0])

func get_random_surface_point_in_area() -> Vector3:
	if not planet or not is_instance_valid(planet):
		return global_transform.origin

	var local_pos: Vector3 = planet.to_local(global_transform.origin)
	if local_pos.length() < 0.01:
		return global_transform.origin

	var up_dir: Vector3 = (planet.global_transform.basis * local_pos.normalized()).normalized()
	var rand_vec := Vector3(
		randf_range(-1.0, 1.0),
		randf_range(-1.0, 1.0),
		randf_range(-1.0, 1.0)
	)
	var tangent_dir: Vector3 = rand_vec.slide(up_dir)
	if tangent_dir.length_squared() < 0.0001:
		tangent_dir = up_dir.cross(Vector3.RIGHT)
	tangent_dir = tangent_dir.normalized()

	var candidate_world: Vector3 = global_transform.origin + tangent_dir * randf_range(0.0, area_size)
	var candidate_local_dir: Vector3 = planet.to_local(candidate_world).normalized()
	var surface_point = planet.get_surface_point(candidate_local_dir)
	return planet.to_global(surface_point[0])

func spawn_enemy() -> void:
	var spawn_pos: Vector3 = get_random_surface_point_in_area()
	var enemy := enemy_scene.instantiate() as CharacterBody3D
	if enemy == null:
		return

	#var parent_node: Node = enemy_parent if enemy_parent != null else get_parent()
	self.add_child(enemy)
	enemy.global_position = spawn_pos
	
	enemy.add_to_group("spawned_enemies")

	if "planet" in enemy:
		enemy.planet = planet
	enemy.set_target_node(player_bases[0])#a func in the enemy script don forget dumass

func get_enemy_count() -> int:
	return get_tree().get_nodes_in_group("spawned_enemies").size()
