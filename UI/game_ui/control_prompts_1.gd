extends ControlPrompts

@export var interact_prompt : TextureRect
@export var flashlight_prompt : TextureRect

func _ready() -> void:
	super()
	if not GameGlobals.load_saved_game:
		Events.interacted.connect(relax_interact)

func _on_input_prompted(action_name: String) -> void:
	match(action_name):
		"interact":
			reveal_interact()
		"flashlight":
			reveal_flashlight()

func reveal_interact() -> void:
	reveal_prompt(interact_prompt)
	if not Events.interacted.is_connected(relax_interact):
		Events.interacted.connect(relax_interact)

func relax_interact(do_tween := true) -> void:
	if do_tween: relax_prompt(interact_prompt)
	if Events.interacted.is_connected(relax_interact):
		Events.interacted.disconnect(relax_interact)


func reveal_flashlight() -> void:
	reveal_prompt(flashlight_prompt)
	Events.flashlight_turned_on.connect(relax_flashlight)
	Events.flashlight_turned_off.connect(relax_flashlight)

func relax_flashlight(do_tween := true) -> void:
	if do_tween: relax_prompt(flashlight_prompt)
	if Events.flashlight_turned_on.is_connected(relax_flashlight):
		Events.flashlight_turned_on.disconnect(relax_flashlight)
		Events.flashlight_turned_off.disconnect(relax_flashlight)


func reset_prompts() -> void:
	relax_interact(false)
	relax_flashlight(false)

func hide_all() -> void:
	hide_prompt(interact_prompt)
	hide_prompt(flashlight_prompt)
