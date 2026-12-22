extends CharacterBody3D

@onready var animation_player: AnimationPlayer = $Untitled/AnimationPlayer

@export var enemy_spawner:Marker3D

@export var planet: MaskedPlanet
@export var SPEED := 3.0
@export var target_marker: Node3D

var path: PackedVector3Array = []
var path_index: int = 0
var final_target_global: Vector3
var previous_location = Vector3(0,0,0)
var has_target:bool = false

func _ready() -> void:
	if enemy_spawner:
		planet = enemy_spawner.planet
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	if target_marker:
		update_target_location(target_marker.global_transform.origin)
	if target_marker != null:
		update_target_location(target_marker.global_transform.origin)
	else:
		set_physics_process(false)

func _physics_process(delta: float) -> void:
	if planet == null or not has_target:
		return

	 #only follow navmesh only
	if path_index >= path.size():
		clear_target()
		return

	var target_global: Vector3 = planet.to_global(path[path_index])
	var current_location: Vector3 = global_position
	var local_pos: Vector3 = planet.to_local(current_location)
	up_direction = (planet.global_basis * local_pos).normalized()

	var tangential: Vector3 = (target_global - current_location).slide(up_direction)

	if tangential.length() < 0.2:
		path_index += 1
		return

	velocity = tangential.normalized() * SPEED
	move_and_slide()
	if hit_base():
		clear_target()
		return
	var new_local: Vector3 = planet.to_local(global_position)
	global_position = planet.to_global(planet.get_surface_point(new_local.normalized())[0])

	look_at(global_position + tangential, up_direction)

	# Play animation based on actual displacement
	#if animation_changes == true:
		#update_animation(distance_moved > 0.01)
	#print(animation_player.current_animation)


#func update_animation(is_moving: bool) -> void:
	#if is_moving:
		#if animation_player.current_animation != "IDLE":
			#animation_player.play("IDLE??")
	#else:
		#if animation_player.current_animation != "MOVING":
			#animation_player.play("MOVING")


func set_target_node(marker: Node3D) -> void:
	target_marker = marker
	if target_marker == null:
		clear_target()
		return
	update_target_location(target_marker.global_transform.origin)

func clear_target() -> void:
	has_target = false
	path.clear()
	path_index = 0
	velocity = Vector3.ZERO
	set_physics_process(false)
	#update_animation(false)

func update_target_location(target_location_global: Vector3) -> void:
	if planet == null:
		return
	if not target_location_global.is_finite():
		clear_target()
		return

	final_target_global = target_location_global
	var from_local: Vector3 = planet.to_local(global_transform.origin)
	var to_local_pos: Vector3 = planet.to_local(target_location_global)
	path = planet.GetPath(from_local, to_local_pos)
	path_index = 0
	has_target = true
	set_physics_process(true)
	
	
func hit_base() -> bool:
	for i in  get_slide_collision_count():
		var body = get_slide_collision(i).get_collider() as Node
		if  body and body.is_in_group("base"):
			
			return true
	return false
