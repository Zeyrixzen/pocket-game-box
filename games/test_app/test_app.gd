extends Control
## Phase 1 test app: vibration, saving, 3D and the version number.

const GAME_ID := "test_app"
const VIBRATION_MS := 80
const SPIN_SPEED := 0.8 # radians per second

var _count := 0

@onready var _counter_label: Label = %CounterLabel
@onready var _status_label: Label = %StatusLabel
@onready var _spinner: Node3D = %Spinner


func _ready() -> void:
	%VersionLabel.text = "Version %s" % ProjectSettings.get_setting("application/config/version")
	%TapButton.pressed.connect(_on_tap_button_pressed)
	_count = int(SaveManager.get_value(GAME_ID, "counter", 0))
	_counter_label.text = str(_count)
	_status_label.text = "Loaded from your save" if _count > 0 else "No taps yet"
	if SaveManager.is_read_only:
		_status_label.text = "This save needs a newer app version"


func _process(delta: float) -> void:
	_spinner.rotate_y(SPIN_SPEED * delta)


func _on_tap_button_pressed() -> void:
	Input.vibrate_handheld(VIBRATION_MS)
	_count += 1
	_counter_label.text = str(_count)
	var saved := SaveManager.set_value(GAME_ID, "counter", _count)
	_status_label.text = "Saved" if saved else "NOT SAVED - please report this"
