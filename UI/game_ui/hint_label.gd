class_name HintLabel extends Label

@onready var sound_type : AudioStreamPlayer = $TypewriterAudio
const CHAR_DELAY := 0.001
const CHAR_DELAY_VARIANCE := 0.1
var text_queue : Array[Message] = []
var is_outputting := false
var queue_cancel := false
var current_message : Message

class Message:
	var text : String
	var is_awaiting_event := false
	var awaited_action_name := ""
	var will_display_prompt := false
	signal trigger_satisfied
	var triggered := false
	
	func _init(text_: String = "", awaited_event = null, display_prompt := false) -> void:
		self.text = text_
		if awaited_event is Signal:
			awaited_event.connect(_on_awaited_event_triggered)
			is_awaiting_event = true
		elif awaited_event is String and awaited_event: # not empty
			self.awaited_action_name = awaited_event
			is_awaiting_event = true
			will_display_prompt = display_prompt
	
	func check_awaited_input(event: InputEvent) -> bool:
		if awaited_action_name == "": return false
		if event.is_action_pressed(awaited_action_name):
			#trigger_satisfied.emit()
			_on_awaited_event_triggered()
			return true
		return false
	
	func attach_timer(timer: SceneTreeTimer) -> void:
		timer.timeout.connect(_on_awaited_event_triggered) # Time to read before fading
	
	func _on_awaited_event_triggered(..._args: Array) -> void:
		trigger_satisfied.emit()
		triggered = true


func _ready() -> void:
	Events.hint_triggered.connect(_on_hint_triggered)
	Events.hint_triggered_await_signal.connect(_on_hint_triggered_await)
	Events.hint_triggered_await_input.connect(_on_hint_triggered_await)
	Events.hint_triggered_await_input_with_prompt.connect(_on_hint_triggered_await_input_with_prompt)
	Events.hint_queue_cancelled.connect(_on_hint_queue_cancelled)


func _on_hint_triggered(input_text: String) -> void:
	_on_hint_triggered_await(input_text, null)

func _on_hint_triggered_await_input_with_prompt(input_text: String, await_event) -> void:
	_on_hint_triggered_await(input_text, await_event, true)

func _on_hint_triggered_await(input_text: String, await_event, display_prompt := false) -> void:
	text_queue.append(Message.new(input_text, await_event, display_prompt))
	if is_outputting: return
	is_outputting = true
	while not text_queue.is_empty():
		if not visible: 
			await Events.dialogue_queue_finished # Interrupted by dialogue
			queue_cancel = false
			if text_queue.is_empty(): # text queue can be cancelled in interim of dialogue
				break 
		await display_text(text_queue.pop_front())
	is_outputting = false
	queue_cancel = false
	Events.hint_queue_finished.emit()

func _on_hint_queue_cancelled() -> void:
	text_queue = []
	if is_outputting:
		queue_cancel = true
	if current_message:
		current_message.trigger_satisfied.emit()

func _input(event: InputEvent) -> void:
	if current_message:
		current_message.check_awaited_input(event)

func display_text(input_message: Message) -> void:
	var input_text := input_message.text
	current_message = input_message
	if current_message.will_display_prompt:
		Events.input_prompted.emit(current_message.awaited_action_name)
	var output_text := ""
	var sound_count := 0
	
	for character : String in input_text:
		if not visible:
			await Events.dialogue_queue_finished # Interrupted by dialogue
		if queue_cancel:
			text = ""
			queue_cancel = false
			return
		if current_message.triggered:
			break
		
		output_text = output_text + character
		text = output_text
		if sound_count < 3:
			sound_count += 1
		else:
			sound_type.play()
			sound_count = 0
		await get_tree().create_timer(CHAR_DELAY + randf()*CHAR_DELAY_VARIANCE*get_mouthfull_factor(), false).timeout # Time between letters
	
	if not current_message.is_awaiting_event:
		current_message.attach_timer(get_tree().create_timer(4.0 *get_mouthfull_factor(), false)) 
	if not current_message.triggered:
		await current_message.trigger_satisfied
	current_message = null

	if queue_cancel:
		text = ""
		queue_cancel = false
		return
	var tween = create_tween().set_trans(Tween.TRANS_LINEAR).set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	tween.tween_property(self, "modulate", Color(1,1,1,0), 0.5 * get_mouthfull_factor()) # Fade full sentence
	await tween.finished
	text = ""
	queue_cancel = false
	modulate = Color(1,1,1,1)

func get_mouthfull_factor() -> float:
	return 1.0/(0.5*text_queue.size()+1.0)
