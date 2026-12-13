extends MeshInstance3D

@export var cam: Camera3D
@export var screen: MeshInstance3D
@export var viewport: SubViewport
@export var animation_player: AnimationPlayer
@onready var default_fov := cam.fov
var zoom_tween : Tween

@export var cam_up : Marker3D
@export var cam_down : Marker3D

@export var texture_rect_pause_play : TextureRect 
@export var sound_pause : AudioStreamPlayer3D
@export var sound_play : AudioStreamPlayer3D
var pause_texture := preload("uid://drqhmsg2svrmo")
var play_texture := preload("uid://oy6jvw6xba2p")
var is_up := true : 
	set(new_val): 
		var tween = create_tween().set_trans(Tween.TRANS_CUBIC)
		var new_pos := cam_up.position if new_val else cam_down.position
		if new_val and not is_up:
			animation_player.play("Open")
			Events.camera_raised.emit()
		if not new_val and is_up:
			animation_player.play("Close")
			Events.camera_lowered.emit()
		tween.tween_property(self, "position", new_pos, 1.0)
		is_up = new_val

func _ready() -> void:
	screen.get_active_material(1).emission_texture = viewport.get_texture()
	Events.camcorder_collected.connect(_on_camcorder_collected)
	Events.camcorder_disabled.connect(_on_camcorder_disabled)
	Events.cam_cull_mask_changed.connect(_on_cull_mask_changed)
	Events.forced_image_deletion.connect(_on_forced_image_deletion)

func _on_camcorder_collected() -> void:
	visible = true
	await get_tree().create_timer(1.5).timeout
	stop_recording()

func _on_camcorder_disabled() -> void:
	visible = false

func _on_cull_mask_changed(layer_num: int, new_value: bool) -> void:
	cam.set_cull_mask_value(layer_num, new_value)

func start_viewfinding() -> void:
	is_up = true
	screen.get_active_material(1).emission_texture = viewport.get_texture()
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	sound_play.play()
	texture_rect_pause_play.texture = play_texture
	Events.image_deleted.emit()

func capture_image() -> void:
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	sound_pause.play()
	texture_rect_pause_play.texture = pause_texture
	Events.image_captured.emit()

func stop_recording(silent := false) -> void:
	is_up = false
	screen.get_active_material(1).emission_texture = null
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	if not silent: sound_play.play() # TODO sound for turning off camera
	Events.image_deleted.emit()

func _on_forced_image_deletion() -> void:
	stop_recording(true)

func _input(event: InputEvent) -> void:
	if not visible: return
	if event.is_action_pressed("zoom"):
		start_viewfinding()
		Events.zoomed_in.emit()
		zoom_tween = create_tween().set_trans(Tween.TRANS_CUBIC)
		zoom_tween.tween_property(cam, "fov", default_fov*0.1, 1.0)
	elif event.is_action_pressed("capture_image"):
		start_viewfinding()
	
	if event.is_action_released("zoom"):
		if zoom_tween: zoom_tween.kill()
		zoom_tween = create_tween().set_trans(Tween.TRANS_CUBIC)
		zoom_tween.tween_property(cam, "fov", default_fov, 1.0)
		#await zoom_tween.finished
		#if is_up and is_equal_approx(cam.fov, default_fov) and viewport.render_target_update_mode == SubViewport.UPDATE_ONCE and not zoom_tween.is_running():
			#capture_image() # FIXME
	elif event.is_action_released("capture_image") and is_up:
		capture_image()
	
	if event.is_action_pressed("hide_camera") and is_up:
		stop_recording()
