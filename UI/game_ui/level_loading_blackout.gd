extends ColorRect
@onready var loading_symbol : TextureRect = $LoadingSymbol

func _ready() -> void:
	Events.started_loading_level.connect(_on_started_loading_level)
	Events.level_loaded.connect(_on_level_loaded)
	loading_symbol.set_process(false)

func _on_started_loading_level() -> void:
	visible = true
	loading_symbol.rotation = 0.0
	loading_symbol.set_process(true)

func _on_level_loaded() -> void:
	visible = false
	loading_symbol.set_process(false)
