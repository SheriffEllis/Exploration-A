extends ControlPrompts

@export var interact_control : TextureRect
@export var flashlight_control : TextureRect

func _ready() -> void:
	Events.interaction_prompted.connect(reveal_prompt.bind(interact_control))
	Events.flashlight_collected.connect(reveal_prompt.bind(flashlight_control))
	Events.flashlight_collected.connect(relax_prompt.bind(interact_control))
	Events.camcorder_collected.connect(relax_prompt.bind(interact_control))
	Events.flashlight_turned_on.connect(relax_prompt.bind(flashlight_control))
