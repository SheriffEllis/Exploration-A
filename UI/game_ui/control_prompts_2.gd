extends ControlPrompts

@export var mouse_prompt : TextureRect
const MB_TEX : Texture = preload("uid://7skye064na3m")
const LMB_TEX : Texture = preload("uid://maisdpols7i4")
const RMB_TEX : Texture = preload("uid://c8hfieu6hf3rb")
const MB_ATTENTION_COLOR := Color(1.0, 1.0, 1.0, 1.0)

@export var capture_prompt : TextureRect
@export var delete_prompt : TextureRect
@export var zoom_prompt : TextureRect

func _ready() -> void:
	Events.camcorder_collected.connect(reveal_mouse_left)

func reveal_mouse_left() -> void:
	reveal_prompt(mouse_prompt, MB_ATTENTION_COLOR) 
	mouse_prompt.texture = LMB_TEX
	reveal_prompt(capture_prompt)
	Events.image_captured.connect(reveal_zoom)

func reveal_zoom() -> void:
	Events.image_captured.disconnect(reveal_zoom)
	relax_prompt(capture_prompt)
	relax_prompt(mouse_prompt)
	mouse_prompt.texture = MB_TEX
	reveal_prompt(zoom_prompt)
	Events.zoomed_in.connect(reveal_mouse_right)

func reveal_mouse_right() -> void:
	Events.zoomed_in.disconnect(reveal_mouse_right)
	relax_prompt(zoom_prompt)
	reveal_prompt(mouse_prompt, MB_ATTENTION_COLOR)
	mouse_prompt.texture = RMB_TEX
	reveal_prompt(delete_prompt)
	Events.camera_lowered.connect(relax_mouse_right)

func relax_mouse_right() -> void:
	Events.camera_lowered.disconnect(relax_mouse_right)
	relax_prompt(delete_prompt)
	relax_prompt(mouse_prompt)
	mouse_prompt.texture = MB_TEX
