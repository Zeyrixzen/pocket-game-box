class_name SafeAreaContainer
extends MarginContainer
## Keeps its content away from the notch / Dynamic Island and the home bar.
## Put backgrounds outside of it, so they still fill the whole screen.
##
## To try it on a PC, start the game with:  -- --simulate-notch

## Extra space on every side, on top of the safe area.
@export var padding := 48

# Unsafe share of the screen height on a modern iPhone (59 and 34 of 852 points).
const SIMULATED_TOP := 59.0 / 852.0
const SIMULATED_BOTTOM := 34.0 / 852.0


func _ready() -> void:
	get_viewport().size_changed.connect(_update_margins)
	_update_margins()


func _notification(what: int) -> void:
	# iOS can report the safe area late, so check again when the app gets focus.
	if what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_APPLICATION_RESUMED:
		if is_node_ready():
			_update_margins()


func _update_margins() -> void:
	var window_size := Vector2(get_window().size)
	if window_size.x <= 0.0 or window_size.y <= 0.0:
		return
	var safe := _get_safe_rect(window_size)
	# The safe area is in real pixels, the layout is in viewport units.
	var to_viewport := get_viewport_rect().size / window_size
	_set_margin("margin_left", safe.position.x * to_viewport.x)
	_set_margin("margin_top", safe.position.y * to_viewport.y)
	_set_margin("margin_right", (window_size.x - safe.end.x) * to_viewport.x)
	_set_margin("margin_bottom", (window_size.y - safe.end.y) * to_viewport.y)


func _get_safe_rect(window_size: Vector2) -> Rect2:
	if OS.has_feature("mobile"):
		return Rect2(DisplayServer.get_display_safe_area())
	if "--simulate-notch" in OS.get_cmdline_user_args():
		var top := window_size.y * SIMULATED_TOP
		var bottom := window_size.y * SIMULATED_BOTTOM
		return Rect2(0.0, top, window_size.x, window_size.y - top - bottom)
	return Rect2(Vector2.ZERO, window_size)


func _set_margin(margin_name: StringName, value: float) -> void:
	add_theme_constant_override(margin_name, padding + maxi(0, ceili(value)))
