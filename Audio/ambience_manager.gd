extends Node

@onready var sound_wind : AudioStreamPlayer = $Wind
const ROOM_ENVIRONMENT : Environment = preload("uid://blgomx5vch5p4")

var footsteps_carpet : AudioStreamRandomizer = preload("uid://wmcs6hng7q6l")
var footsteps_wood : AudioStreamRandomizer = preload("uid://l3p3wfd4t13a")

func _ready() -> void:
	Events.wind_sound_on.connect(_on_wind_sound_on)
	Events.wind_sound_off.connect(_on_wind_sound_off)

func _on_wind_sound_on() -> void:
	sound_wind.play()

func _on_wind_sound_off() -> void:
	sound_wind.stop()

func _on_area_3d_room_body_entered(_body: Node3D) -> void:
	Events.wind_sound_off.emit()
	Events.floor_changed.emit(footsteps_carpet)
	Events.cam_cull_mask_changed.emit(5, true) # Outside visual layer
	Events.cam_cull_mask_changed.emit(3, false) # Hallway visual layer
	#environment.background_energy_multiplier = initial_background_energy
	GameGlobals.change_environment(ROOM_ENVIRONMENT)

func _on_area_3d_room_body_exited(_body: Node3D) -> void:
	Events.wind_sound_on.emit()
	Events.floor_changed.emit(footsteps_wood)
	Events.cam_cull_mask_changed.emit(5, false) # Outside visual layer
	Events.cam_cull_mask_changed.emit(3, true) # Hallway visual layer
	#environment.background_energy_multiplier = 0
	GameGlobals.change_environment()
