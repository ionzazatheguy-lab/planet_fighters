@tool
extends PlanetSurfaceMarker

@export var footprint_radius := 1.5
@export var footprint_samples := 6

func _snap_to_surface() -> void:
	if not planet or not is_instance_valid( planet):
		return

	var local_pos: Vector3 = planet.to_local(global_position)
	if local_pos.length_squared() < 0.0001:
		return

	var dir_local: Vector3 = local_pos.normalized()
	
	var center_local: Vector3 = planet.get_surface_point(dir_local)[0]
	var up_local: Vector3 = dir_local.normalized()

	var highest_local: Vector3 = center_local
	var highest_h: float = center_local.dot(up_local)

	for i in range(footprint_samples):
		var angle := (TAU * float(i))/ float(footprint_samples)
		var tangent := up_local.cross(Vector3.UP)
		if tangent.length_squared() < 0.0001:
			tangent = up_local.cross(Vector3.RIGHT)
			
		tangent = tangent.normalized()
		
		var bitangent := up_local.cross(tangent).normalized()
		var ring_offset := (tangent *cos(angle)+ bitangent * sin(angle)) *footprint_radius
		
		
		var sample_dir := (center_local + ring_offset).normalized()
		var pt: Vector3 = planet.get_surface_point(sample_dir)[0]
		var h := pt.dot(up_local)
		
		
		if h > highest_h:
			highest_h = h
			highest_local = pt

	var snapped_world: Vector3 = planet.to_global(highest_local)
	var up_world: Vector3 = (planet.global_transform.basis * up_local).normalized()

	if not is_zero_approx(surface_offset):
		snapped_world += up_world * surface_offset

	_updating = true
	
	var t := global_transform
	t.origin = snapped_world
	
	if align_to_normal:
		t.basis = _align_basis(up_world, t.basis)
	global_transform = t
	_last_pos = global_position
	_updating = false
