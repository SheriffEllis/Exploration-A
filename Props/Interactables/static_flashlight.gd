extends MeshInstance3D

func _ready() -> void:
	Events.interaction_prompted.connect($GlowHandler.start_glowing)

func _on_static_interactable_interacted(_player: CharacterBody3D) -> void:
	Events.flashlight_collected.emit()
	Events.hint_triggered_await_input_with_prompt.emit("[Press F to toggle flashlight]", "flashlight")
	visible = false
	$StaticInteractable.toggle(false)
	$PickupAudio.play()
	$GlowHandler.stop_glowing()
