class_name QuantumObject extends MeshInstance3D

var is_occupied := false ## Used to prevent disappearing when inside a quantum object
var is_highlighted := false
var unshaded_material : StandardMaterial3D

func _ready() -> void:
	unshaded_material = get_unshaded_material()
	Events.flashlight_turned_on.connect(_on_flashlight_turned_on)
	Events.flashlight_turned_off.connect(_on_flashlight_turned_off)

func toggle_door(is_on: bool) -> void:
	get_parent().visible = is_on
	#is_interactable = is_on

func is_door_visible() -> bool:
	#return visible and is_interactable
	return get_parent().visible

func _on_exclusion_area_body_entered(_body: Node3D) -> void:
	is_occupied = true

func _on_exclusion_area_body_exited(_body: Node3D) -> void:
	is_occupied = false

func get_unshaded_material() -> StandardMaterial3D:
	if not get_active_material(0): return null
	var material : StandardMaterial3D = get_active_material(0).duplicate()
	#material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.emission_enabled = true
	material.emission_texture = material.albedo_texture
	return material

func highlight_on() -> void:
	is_highlighted = true

func highlight_off() -> void:
	is_highlighted = false
	_on_flashlight_turned_off()

func apply_highlight_on() -> void:
	material_override = unshaded_material
	unshaded_material.emission_energy_multiplier = 0.5
	create_tween().tween_property(unshaded_material,"emission_energy_multiplier", 0.0, 0.5)

func apply_highlight_off() -> void:
	material_override = null

func _on_flashlight_turned_on() -> void:
	apply_highlight_off()

func _on_flashlight_turned_off() -> void:
	if is_highlighted:
		apply_highlight_on()
	else:
		apply_highlight_off()
