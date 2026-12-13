extends RichTextLabel

func _ready() -> void:
	Events.hint_triggered_await_signal.connect(_on_hint_triggered_awaiting)
	Events.hint_triggered_await_input.connect(_on_hint_triggered_awaiting)
	Events.hint_triggered.connect(_on_hint_triggered)
	Events.dialogue_triggered.connect(_on_dialogue_triggered)
	Events.append_text_history.connect(_on_hint_triggered)

func _on_hint_triggered_awaiting(new_text: String, _event) -> void:
	_on_hint_triggered(new_text)

func _on_hint_triggered(new_text: String) -> void:
	append_text(new_text+"\n")

func _on_dialogue_triggered(new_text: String) -> void:
	append_text("[color=#ffee58]"+new_text+"[/color]\n")
