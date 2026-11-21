extends Node
@export var ominous_audio : AudioStreamPlayer3D
@export var crickets_audio : AudioStreamPlayer

var current_tween : Tween

func _on_wall_walk_entry_body_entered() -> void:
	Events.wind_sound_on.emit()
	if current_tween: current_tween.stop()
	current_tween = create_tween()
	current_tween.tween_property(crickets_audio, "volume_linear", 0.0, 5.0)
	if not ominous_audio.playing:
		ominous_audio.play()


func _on_wall_walk_exit_body_entered() -> void:
	Events.wind_sound_off.emit()
	if current_tween: current_tween.stop()
	current_tween = create_tween()
	current_tween.tween_property(crickets_audio, "volume_linear", db_to_linear(-10), 5.0)
	ominous_audio.stop()
