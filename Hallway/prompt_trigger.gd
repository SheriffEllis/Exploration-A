class_name PromptTrigger extends TextTrigger

#@export var dialogue_text_queue : Array[String]
#@export var hint_text_queue : Array[String]
@export var hint_prompt_queue : Array[String]
#@export var oneshot := true


#func _ready() -> void:
	#if not body_entered.is_connected(_on_body_entered):
		#body_entered.connect(_on_body_entered)
#
#func _on_triggered() -> void:
	#_on_body_entered(null)

func _on_body_entered(_body: Node3D) -> void:
	for text in dialogue_text_queue:
		Events.dialogue_triggered.emit(text)
	var idx := 0
	for text in hint_text_queue:
		Events.hint_triggered_await_input_with_prompt.emit(text, hint_prompt_queue[idx])
		idx += 1
	if oneshot: queue_free()
