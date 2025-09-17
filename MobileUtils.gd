extends Node
class_name MobileUtils

# Utility functions for mobile game development

static func is_mobile() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("Android") or OS.has_feature("iOS")

static func get_screen_size() -> Vector2:
	return DisplayServer.screen_get_size()

static func get_viewport_size() -> Vector2:
	return DisplayServer.window_get_size()

static func lock_orientation_to_portrait():
	if is_mobile():
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)

static func lock_orientation_to_landscape():
	if is_mobile():
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)

static func enable_immersive_mode():
	if OS.has_feature("Android"):
		# This would require native Android code integration
		# For now, we'll just ensure fullscreen
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

static func handle_back_button():
	# Handle Android back button
	if OS.has_feature("Android"):
		# You can customize this behavior
		return true  # Return true to consume the event
	return false

static func vibrate(duration_ms: int = 100):
	if OS.has_feature("Android"):
		# This would require native Android code integration
		# For now, we'll just print a message
		print("Vibrate for ", duration_ms, "ms")

static func show_toast(message: String):
	if OS.has_feature("Android"):
		# This would require native Android code integration
		print("Toast: ", message)

static func get_device_info() -> Dictionary:
	var info = {
		"platform": OS.get_name(),
		"is_mobile": is_mobile(),
		"screen_size": get_screen_size(),
		"viewport_size": get_viewport_size(),
		"model": OS.get_model_name(),
		"version": OS.get_version()
	}
	return info

static func setup_mobile_input():
	# Configure input for mobile devices
	Input.set_use_accumulated_input(false)
	
	# Enable multi-touch
	if is_mobile():
		# Multi-touch is enabled by default in Godot 4
		pass

static func create_safe_area_margins() -> Rect2:
	# Calculate safe area margins for devices with notches
	var screen_size = get_screen_size()
	var viewport_size = get_viewport_size()
	
	# Basic safe area calculation (you might need to adjust this)
	var margin_top = 0
	var margin_bottom = 0
	var margin_left = 0
	var margin_right = 0
	
	# For devices with notches, you might need native code integration
	# to get the actual safe area
	
	return Rect2(
		margin_left,
		margin_top,
		viewport_size.x - margin_left - margin_right,
		viewport_size.y - margin_top - margin_bottom
	)
