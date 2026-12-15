extends MeshInstance3D

@export var tape_mesh : Node3D

func _ready() -> void:
	Events.interaction_prompted.connect($GlowHandler.start_glowing)

func _on_static_interactable_interacted(_player: CharacterBody3D) -> void:
	Events.camcorder_collected.emit()
	Events.hint_triggered_await_input_with_prompt.emit("[Hold LMB to Record,\n Let go to capture]", "capture_image")
	Events.hint_triggered_await_input_with_prompt.emit("[Hold X to zoom in]", "zoom")
	Events.hint_triggered_await_input_with_prompt.emit("[Press RMB to delete image\n and lower camcorder]", "hide_camera")
	visible = false
	tape_mesh.visible = false
	$StaticInteractable.toggle(false)
	$PickupAudio.play()
	$GlowHandler.stop_glowing()
