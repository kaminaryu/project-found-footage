class_name DirtTexture
extends Node3D

signal cleaned

const CLEAN_THRESHOLD := 0.9
const DIRT_ALPHA_THRESHOLD := 0.001
const SNAP_DISTANCE := 0.2
const SURFACE_OFFSET := 0.001
const SURFACE_TOLERANCE := 0.02

@export var dirt_texture: Texture2D

var _surface: MeshInstance3D
var _material: ShaderMaterial
var _dirt_image: Image
var _mask_image: Image
var _mask_texture: ImageTexture
var _dirty_total := 0
var _dirty_remaining := 0
var _mask_dirty := false
var _cleaned_emitted := false
var _runtime_ready := false


func _ready() -> void :
	_surface = get_node_or_null("Surface") as MeshInstance3D

	if (_surface == null) :
		return

	_material = _surface.material_override as ShaderMaterial

	if (_material == null) :
		return

	_setup_mask()

	if (not _runtime_ready) :
		return

	_material.set_shader_parameter("dirt_albedo", dirt_texture)
	_material.set_shader_parameter("clean_mask", _mask_texture)
	get_tree().physics_frame.connect(_snap_to_surface, CONNECT_ONE_SHOT)

func _process(_delta: float) -> void :
	if (not _runtime_ready or not _mask_dirty) :
		return

	_mask_dirty = false
	_mask_texture.update(_mask_image)

func _setup_mask() -> void :
	if (dirt_texture == null) :
		push_warning("DirtTexture '%s' has no dirt_texture assigned." % name)
		return

	var source := dirt_texture.get_image()

	if (source == null) :
		push_warning("DirtTexture '%s' could not read its dirt texture." % name)
		return

	_dirt_image = source.duplicate()

	if (_dirt_image.is_compressed()) :
		_dirt_image.decompress()

	_dirt_image.convert(Image.FORMAT_RGBA8)

	var width := _dirt_image.get_width()
	var height := _dirt_image.get_height()
	_mask_image = Image.create(width, height, false, Image.FORMAT_R8)
	_mask_image.fill(Color.WHITE)
	_mask_texture = ImageTexture.create_from_image(_mask_image)
	_dirty_total = 0

	for y in height :
		for x in width :
			if (_dirt_image.get_pixel(x, y).a > DIRT_ALPHA_THRESHOLD) :
				_dirty_total += 1

	_dirty_remaining = _dirty_total
	_runtime_ready = true
	set_process(true)

func _snap_to_surface() -> void :
	if (_surface == null or not is_inside_tree()) :
		return

	var space := get_world_3d().direct_space_state

	if (space == null) :
		return

	var up := global_transform.basis.y.normalized()
	var from := global_position + up * SNAP_DISTANCE
	var to := global_position - up * SNAP_DISTANCE
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	var hit := space.intersect_ray(query)

	if (hit.is_empty()) :
		return

	_surface.position.y = to_local(hit.position).y + SURFACE_OFFSET

func erase_world(world_pos: Vector3, world_radius: float) -> bool :
	if (not _runtime_ready) :
		return false

	var pixel := world_to_pixel(world_pos)

	if (pixel.x < 0 or pixel.y < 0) :
		return false

	return _erase_pixels(pixel, world_radius_to_pixels(world_radius))

func _erase_pixels(pixel: Vector2i, radius: int) -> bool :
	if (radius <= 0) :
		return false

	var erased := false
	var radius_squared := radius * radius
	var width := _mask_image.get_width()
	var height := _mask_image.get_height()

	for x in range(-radius, radius + 1) :
		for y in range(-radius, radius + 1) :
			if (x * x + y * y > radius_squared) :
				continue

			var point := pixel + Vector2i(x, y)

			if (point.x < 0 or point.y < 0 or point.x >= width or point.y >= height) :
				continue

			if (_mask_image.get_pixelv(point).r <= 0.0) :
				continue

			_mask_image.set_pixelv(point, Color.BLACK)

			if (_dirt_image.get_pixelv(point).a > DIRT_ALPHA_THRESHOLD) :
				_dirty_remaining -= 1

			erased = true

	if (not erased) :
		return false

	_mask_dirty = true
	_emit_cleaned_if_done()
	return true

func world_to_pixel(world_pos: Vector3) -> Vector2i :
	if (not _runtime_ready) :
		return Vector2i(-1, -1)

	var local := to_local(world_pos)

	if (absf(local.y) > SURFACE_TOLERANCE) :
		return Vector2i(-1, -1)

	var u := local.x + 0.5
	var v := local.z + 0.5

	if (u < 0.0 or u > 1.0 or v < 0.0 or v > 1.0) :
		return Vector2i(-1, -1)

	var width := _mask_image.get_width()
	var height := _mask_image.get_height()
	var px := clampi(roundi(u * width), 0, width - 1)
	var py := clampi(roundi(v * height), 0, height - 1)
	return Vector2i(px, py)

func world_radius_to_pixels(world_radius: float) -> int :
	if (not _runtime_ready) :
		return 1

	var node_scale := global_transform.basis.get_scale()
	var scale_x := maxf(absf(node_scale.x), 0.0001)
	var scale_z := maxf(absf(node_scale.z), 0.0001)
	var pixels_per_x := float(_mask_image.get_width())
	var pixels_per_z := float(_mask_image.get_height())
	var local_radius_x := world_radius / scale_x
	var local_radius_z := world_radius / scale_z
	var pixels_x := local_radius_x * pixels_per_x
	var pixels_z := local_radius_z * pixels_per_z
	return maxi(1, roundi((pixels_x + pixels_z) * 0.5))

func get_progress() -> float :
	if (not _runtime_ready) :
		return 0.0

	if (_dirty_total <= 0) :
		return 1.0

	return clampf(1.0 - float(_dirty_remaining) / float(_dirty_total), 0.0, 1.0)

func is_cleaned() -> bool :
	return get_progress() >= CLEAN_THRESHOLD

func set_cleaned_immediately() -> void :
	_cleaned_emitted = true
	_dirty_remaining = 0

	if (_mask_image != null) :
		_mask_image.fill(Color.BLACK)
		_mask_dirty = true

	visible = false

func _emit_cleaned_if_done() -> void :
	if (_cleaned_emitted or get_progress() < CLEAN_THRESHOLD) :
		return

	_cleaned_emitted = true
	cleaned.emit()
	visible = false
