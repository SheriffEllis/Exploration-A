extends ControlPrompts

@export var mouse_prompt : TextureRect
const MB_TEX : Texture = preload("uid://7skye064na3m")
const LMB_TEX : Texture = preload("uid://maisdpols7i4")
const RMB_TEX : Texture = preload("uid://c8hfieu6hf3rb")
const MB_ATTENTION_COLOR := Color(1.0, 1.0, 1.0, 1.0)

@export var capture_prompt : TextureRect
@export var delete_prompt : TextureRect
@export var zoom_prompt : TextureRect


func _on_input_prompted(action_name: String) -> void:
	match(action_name):
		"capture_image":
			reveal_mouse_left()
		"zoom":
			reveal_zoom()
		"hide_camera":
			reveal_mouse_right()

func reveal_mouse_left() -> void:
	reveal_prompt(mouse_prompt, MB_ATTENTION_COLOR) 
	mouse_prompt.texture = LMB_TEX
	reveal_prompt(capture_prompt)
	Events.image_captured.connect(relax_mouse)

func reveal_mouse_right() -> void:
	reveal_prompt(mouse_prompt, MB_ATTENTION_COLOR) 
	mouse_prompt.texture = RMB_TEX
	reveal_prompt(delete_prompt)
	Events.camera_lowered.connect(relax_mouse)

func relax_mouse(do_tween := true) -> void:
	mouse_prompt.texture = MB_TEX
	if do_tween: relax_prompt(mouse_prompt)
	if Events.image_captured.is_connected(relax_mouse):
		if do_tween: relax_prompt(capture_prompt)
		Events.image_captured.disconnect(relax_mouse)
		
	if Events.camera_lowered.is_connected(relax_mouse):
		if do_tween: relax_prompt(delete_prompt)
		Events.camera_lowered.disconnect(relax_mouse)


func reveal_zoom() -> void:
	reveal_prompt(zoom_prompt)
	Events.zoomed_in.connect(relax_zoom)

func relax_zoom(do_tween := true) -> void:
	if do_tween: relax_prompt(zoom_prompt)
	if Events.zoomed_in.is_connected(relax_zoom):
		Events.zoomed_in.disconnect(relax_zoom)


func reset_prompts() -> void:
	relax_mouse(false)
	relax_zoom(false)

func hide_all() -> void:
	hide_prompt(mouse_prompt)
	hide_prompt(capture_prompt)
	hide_prompt(delete_prompt)
	hide_prompt(zoom_prompt)
	
