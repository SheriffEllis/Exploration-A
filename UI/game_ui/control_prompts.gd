class_name ControlPrompts extends Control

const TRANSPARENT_COLOR := Color(0.0, 0.0, 0.0, 0.0)
const DEFAULT_COLOR := Color(1.0, 1.0, 1.0, 0.4)
const ATTENTION_COLOR := Color(0.25, 0.725, 1.0, 1.0)


func reveal_prompt(prompt : TextureRect, color := ATTENTION_COLOR) -> void:
	prompt.modulate = TRANSPARENT_COLOR
	prompt.visible = true
	var tween := prompt.create_tween()
	tween.tween_property(prompt, "modulate", color, 1)

func relax_prompt(prompt: TextureRect) -> void:
	var tween := prompt.create_tween()
	prompt.visible = true
	tween.tween_property(prompt, "modulate", DEFAULT_COLOR, 0.5)

#func hide_prompt(prompt: TextureRect) -> void:
	#prompt.visible = false
