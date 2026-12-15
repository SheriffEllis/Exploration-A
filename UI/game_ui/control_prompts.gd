@abstract class_name ControlPrompts extends Control

const TRANSPARENT_COLOR := Color(0.0, 0.0, 0.0, 0.0)
const DEFAULT_COLOR := Color(1.0, 1.0, 1.0, 0.4)
const ATTENTION_COLOR := Color(0.25, 0.725, 1.0, 1.0)

func _ready() -> void:
	Events.input_prompted.connect(_on_input_prompted)
	Events.prompts_hidden.connect(reset_prompts)
	Events.prompts_hidden.connect(hide_all)


@abstract func _on_input_prompted(action_name: String)
@abstract func reset_prompts()
@abstract func hide_all()

func reveal_prompt(prompt : TextureRect, color := ATTENTION_COLOR) -> void:
	prompt.modulate = TRANSPARENT_COLOR
	prompt.visible = true
	var tween := prompt.create_tween()
	tween.tween_property(prompt, "modulate", color, 1)

func relax_prompt(prompt: TextureRect) -> void:
	var tween := prompt.create_tween()
	prompt.visible = true
	tween.tween_property(prompt, "modulate", DEFAULT_COLOR, 0.5)

func hide_prompt(prompt: TextureRect) -> void:
	var tween := prompt.create_tween()
	tween.tween_property(prompt, "modulate", TRANSPARENT_COLOR, 0.5)
	await tween.finished
	prompt.visible = false

#func hide_all() -> void:
	#var tween = create_tween()
	#tween.tween_property(self, "modulate", TRANSPARENT_COLOR, 1.0)
	#await tween.finished
	#visible = false
