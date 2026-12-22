
@tool
extends Marker3D
class_name PlanetSurfaceMarker

@export var flip_up := false
@export var invert_forward := false

@export var stick_in_game := true
@export var align_to_normal := true
@export var surface_offset := 0.0

@export var planet: MaskedPlanet:
	set(v):
		planet = v
		
		
		
		if is_inside_tree():
			_snap_to_surface()

var _last_pos: Vector3

var _updating := false

func _ready() -> void:
	_last_pos = global_position
	_snap_to_surface()


func _process(_delta: float) -> void:
	if _updating:
		return

	if Engine.is_editor_hint():
		if global_position != _last_pos:
			_snap_to_surface()
	elif stick_in_game:
		_snap_to_surface()


func _snap_to_surface() -> void:
	if not planet or not is_instance_valid(planet):
		return

	var local_pos: Vector3 = planet.to_local(global_position)
	if local_pos.length_squared() < 0.0001:
		return

	var dir_local: Vector3 = local_pos.normalized()
	var surface_point = planet.get_surface_point(dir_local)
	var snapped_world: Vector3 = planet.to_global(surface_point[0])
	var up_dir: Vector3 = (planet.global_transform.basis * dir_local).normalized()

	if not is_zero_approx(surface_offset):
		snapped_world += up_dir* surface_offset

	_updating = true
	var t := global_transform
	t.origin = snapped_world
	if align_to_normal:
		
		
		t.basis = _align_basis(up_dir, t.basis)
	global_transform = t
	
	
	_last_pos = global_position
	_updating = false

func _align_basis(up: Vector3, current_basis: Basis) -> Basis:
	up = up.normalized()
	if flip_up:
		up = -up

	
	var forward := -current_basis.z
	if invert_forward:
		forward = -forward

	forward = forward - up * forward.dot(up)

	if forward.length_squared() < 0.0001:
		var ref := Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT
		forward = (ref -up * ref.dot(up) ).normalized()
	else:
		forward = forward.normalized()

	var right: Vector3 = up.cross(forward).normalized()
	forward = right.cross(up).normalized()

	var scale := current_basis.get_scale()
	
	var aligned := Basis(right, up, -forward)
	return aligned.scaled(scale)
