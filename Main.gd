extends Node2D

# Mobile game main script

@onready var table_container: Control
var cube_position: Vector2i = Vector2i(0, 0)  # Current position of the red cube
var cells: Array[ColorRect] = []  # Array to store all cells for easy access
var movement_history: Array[Vector2i] = []  # Store red cube movement history

# Multi-level dejavu system
var dejavu_cubes: Array[Dictionary] = []  # Array of dejavu cubes with their data
var dejavu_colors: Array[Color] = [
	Color(1.0, 0.4, 0.2, 1.0),  # Red-orange (level 1)
	Color(1.0, 0.6, 0.0, 1.0),  # Orange (level 2)
	Color(1.0, 0.8, 0.0, 1.0)   # Yellow (level 3)
]

# Long press variables
var touch_start_time: float = 0.0
var is_long_touching: bool = false

# Swipe variables
var touch_start_position: Vector2 = Vector2.ZERO
var swipe_threshold: float = 50.0  # Minimum distance for a swipe

# Cube visual elements for proper layering
var red_cube_visual: ColorRect
var dejavu_cube_visuals: Array[ColorRect] = []  # Array of dejavu cube visuals

func _ready():
	# Configure for mobile
	setup_mobile_settings()
	
	# Create the 5x5 table
	create_5x5_table()
	
	# Create cube visual elements
	create_cube_visuals()
	
	# Place the red cube in the top left cell
	place_red_cube()
	
	# Initialize movement history with starting position
	movement_history.append(cube_position)

func setup_mobile_settings():
	# Ensure the game runs in portrait mode
	if OS.has_feature("mobile"):
		# Lock orientation to portrait
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
	
	# Set up touch input
	Input.set_use_accumulated_input(false)

func create_5x5_table():
	# Get screen size for centering
	var screen_size = get_viewport().get_visible_rect().size
	
	# Table configuration
	var rows = 5
	var cols = 5
	var screen_margin = 40.0  # Small border around the table
	var border_width = 3.0
	var cell_spacing = 5.0
	
	# Calculate available width (screen width minus margins)
	var available_width = screen_size.x - (2 * screen_margin)
	
	# Calculate cell size to fit the available width
	var total_spacing_width = (cols - 1) * cell_spacing + (2 * border_width)
	var cell_width = (available_width - total_spacing_width) / cols
	var cell_height = cell_width  # Keep cells square
	var cell_size = Vector2(cell_width, cell_height)
	
	# Calculate table dimensions
	var table_width = (cols * cell_size.x) + ((cols - 1) * cell_spacing) + (2 * border_width)
	var table_height = (rows * cell_size.y) + ((rows - 1) * cell_spacing) + (2 * border_width)
	
	# Center the table
	var table_position = Vector2(
		(screen_size.x - table_width) / 2,
		(screen_size.y - table_height) / 2
	)
	
	# Create table container
	table_container = Control.new()
	table_container.name = "TableContainer"
	table_container.position = table_position
	table_container.size = Vector2(table_width, table_height)
	add_child(table_container)
	
	# Create table background (border)
	var background = ColorRect.new()
	background.name = "TableBackground"
	background.color = Color(0.1, 0.1, 0.1, 1.0)  # Dark border
	background.size = Vector2(table_width, table_height)
	background.position = Vector2.ZERO
	table_container.add_child(background)
	
	# Create 5x5 grid of cells
	cells.clear()
	for row in range(rows):
		for col in range(cols):
			var cell = ColorRect.new()
			cell.name = "Cell_" + str(row) + "_" + str(col)
			cell.color = Color(0.9, 0.9, 0.9, 1.0)  # Light gray cells
			cell.size = cell_size
			
			# Calculate cell position
			var x = border_width + (col * (cell_size.x + cell_spacing))
			var y = border_width + (row * (cell_size.y + cell_spacing))
			cell.position = Vector2(x, y)
			
			# Store cell in array for easy access
			cells.append(cell)
			
			table_container.add_child(cell)

func create_cube_visuals():
	# Get cell size for proper sizing
	var cell_size = Vector2(100, 100)  # Default size, will be updated after table creation
	if cells.size() > 0:
		cell_size = cells[0].size
	
	# Create red cube visual element
	red_cube_visual = ColorRect.new()
	red_cube_visual.name = "RedCubeVisual"
	red_cube_visual.color = Color.RED
	red_cube_visual.size = cell_size  # Same size as cells
	table_container.add_child(red_cube_visual)
	
	# Create dejavu cube visuals (initially hidden)
	for i in range(dejavu_colors.size()):
		var dejavu_visual = ColorRect.new()
		dejavu_visual.name = "DejavuCubeVisual_" + str(i)
		dejavu_visual.color = dejavu_colors[i]
		dejavu_visual.size = cell_size  # Same size as cells
		dejavu_visual.visible = false  # Hide initially until dejavu is activated
		table_container.add_child(dejavu_visual)
		dejavu_cube_visuals.append(dejavu_visual)
	
	# Ensure red cube is always on top
	red_cube_visual.move_to_front()

func place_red_cube():
	# Place the red cube visual in the top left cell (position 0,0)
	update_red_cube_position()
	
	# Place the door image in the bottom right cell (position 4,4)
	place_door()

func place_door():
	# Get the bottom right cell (position 4,4)
	var door_cell_index = 4 * 5 + 4  # row 4, col 4
	if door_cell_index < cells.size():
		var door_cell = cells[door_cell_index]
		
		# Create a TextureRect for the door image
		var door_texture = TextureRect.new()
		door_texture.name = "Door"
		door_texture.texture = load("res://icon.svg")
		door_texture.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		door_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		
		# Position the door to fill the cell with proper sizing
		door_texture.position = Vector2.ZERO
		door_texture.size = door_cell.size
		
		# Add the door to the cell
		door_cell.add_child(door_texture)

func update_red_cube_position():
	if red_cube_visual and cells.size() > 0:
		var cell_index = cube_position.y * 5 + cube_position.x
		if cell_index < cells.size():
			var cell = cells[cell_index]
			# Position the red cube visual exactly over the cell (same position and size)
			red_cube_visual.position = cell.position
			red_cube_visual.size = cell.size
			red_cube_visual.visible = true
			# Ensure red cube is always on top
			red_cube_visual.move_to_front()

func update_dejavu_cube_position(cube_index: int):
	if cube_index < dejavu_cube_visuals.size() and cube_index < dejavu_cubes.size() and cells.size() > 0:
		var cube_data = dejavu_cubes[cube_index]
		var cube_position = cube_data["position"]
		var cell_index = cube_position.y * 5 + cube_position.x
		if cell_index < cells.size():
			var cell = cells[cell_index]
			var visual = dejavu_cube_visuals[cube_index]
			# Position the dejavu cube visual exactly over the cell (same position and size)
			visual.position = cell.position
			visual.size = cell.size
			visual.visible = true
		else:
			dejavu_cube_visuals[cube_index].visible = false

func _input(event):
	# Handle touch input
	if event is InputEventScreenTouch:
		if event.pressed:
			handle_touch_start(event.position)
		else:
			handle_touch_end(event.position)
	
	# Handle keyboard input (arrow keys and enter)
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ENTER:
			activate_orange_cube()
		else:
			handle_keyboard_input(event.keycode)

func _process(delta):
	# Handle long touch detection
	if is_long_touching:
		var elapsed_time = Time.get_ticks_msec() / 1000.0 - touch_start_time
		if elapsed_time >= 2.0:  # 2 seconds
			activate_orange_cube()
			is_long_touching = false

func handle_touch_start(position: Vector2):
	# Start long touch detection
	touch_start_time = Time.get_ticks_msec() / 1000.0
	touch_start_position = position
	is_long_touching = true

func handle_touch_end(position: Vector2):
	if is_long_touching:
		var elapsed_time = Time.get_ticks_msec() / 1000.0 - touch_start_time
		if elapsed_time < 2.0:  # Short touch - check for swipe
			handle_swipe(position)
		is_long_touching = false

func handle_swipe(end_position: Vector2):
	# Calculate swipe direction and distance
	var swipe_vector = end_position - touch_start_position
	var swipe_distance = swipe_vector.length()
	
	# Check if it's a valid swipe (minimum distance)
	if swipe_distance < swipe_threshold:
		return
	
	# Determine swipe direction
	var swipe_direction = Vector2.ZERO
	
	# Check horizontal swipe (left/right)
	if abs(swipe_vector.x) > abs(swipe_vector.y):
		if swipe_vector.x > 0:
			swipe_direction = Vector2(1, 0)  # Right
		else:
			swipe_direction = Vector2(-1, 0)  # Left
	# Check vertical swipe (up/down)
	else:
		if swipe_vector.y > 0:
			swipe_direction = Vector2(0, 1)  # Down
		else:
			swipe_direction = Vector2(0, -1)  # Up
	
	# Calculate target position based on swipe direction
	var target_position = Vector2i(
		cube_position.x + int(swipe_direction.x),
		cube_position.y + int(swipe_direction.y)
	)
	
	# Check if the target position is within bounds
	if target_position.x >= 0 and target_position.x < 5 and target_position.y >= 0 and target_position.y < 5:
		# Check if the target cell is a neighbor (up, down, left, right only)
		if is_neighbor(cube_position, target_position):
			move_cube_to(target_position)

func handle_keyboard_input(keycode: Key):
	# Calculate target position based on arrow key
	var target_position = cube_position
	
	match keycode:
		KEY_UP:
			target_position.y -= 1
		KEY_DOWN:
			target_position.y += 1
		KEY_LEFT:
			target_position.x -= 1
		KEY_RIGHT:
			target_position.x += 1
		_:
			return  # Not an arrow key, ignore
	
	# Check if the target position is within bounds
	if target_position.x >= 0 and target_position.x < 5 and target_position.y >= 0 and target_position.y < 5:
		move_cube_to(target_position)

func activate_orange_cube():
	# Check if we can create more dejavu cubes
	if dejavu_cubes.size() >= dejavu_colors.size():
		print("Maximum dejavu cubes reached!")
		return
	
	# Determine which cube to copy from
	var source_history: Array[Vector2i]
	if dejavu_cubes.size() == 0:
		# First dejavu cube copies from red cube
		source_history = movement_history.duplicate()
		movement_history.clear()
	else:
		# Subsequent dejavu cubes copy from the previous dejavu cube
		var previous_cube = dejavu_cubes[dejavu_cubes.size() - 1]
		source_history = previous_cube["history"].duplicate()
	
	# Create new dejavu cube
	var new_cube_data = {
		"position": Vector2i(0, 0),
		"history": source_history,
		"history_index": 0,
		"level": dejavu_cubes.size() + 1
	}
	dejavu_cubes.append(new_cube_data)
	
	# Reset ALL cubes to top-left position
	cube_position = Vector2i(0, 0)
	update_red_cube_position()
	
	# Reset all existing dejavu cubes to top-left and reset their history indices
	for i in range(dejavu_cubes.size()):
		dejavu_cubes[i]["position"] = Vector2i(0, 0)
		dejavu_cubes[i]["history_index"] = 0
		update_dejavu_cube_position(i)
	
	# Initialize red cube's new movement history
	movement_history.append(cube_position)
	
	# Update highlighting
	update_dejavu_cube_highlighting()
	
	print("Dejavu cube level ", new_cube_data["level"], " activated! All cubes reset to top-left. History passed: ", source_history)

func is_neighbor(current: Vector2i, target: Vector2i) -> bool:
	# Check if target is a direct neighbor (no diagonal moves)
	var dx = abs(target.x - current.x)
	var dy = abs(target.y - current.y)
	
	# Valid move: exactly one step in one direction (not diagonal)
	return (dx == 1 and dy == 0) or (dx == 0 and dy == 1)

func move_cube_to(new_position: Vector2i):
	# Check if the target cell is occupied by any dejavu cube
	for i in range(dejavu_cubes.size()):
		var cube_data = dejavu_cubes[i]
		if new_position == cube_data["position"]:
			print("Cannot move to cell occupied by dejavu cube!")
			return
	
	# Check if the target cell will be occupied by any dejavu cube in the next move
	for i in range(dejavu_cubes.size()):
		var cube_data = dejavu_cubes[i]
		var history_index = cube_data["history_index"]
		var history = cube_data["history"]
		if history_index + 1 < history.size():
			var next_position = history[history_index + 1]
			if new_position == next_position:
				print("Cannot move to cell that dejavu cube will occupy next!")
				return
	
	# Update cube position
	cube_position = new_position
	
	# Add movement to history
	movement_history.append(cube_position)
	
	# Update red cube visual position
	update_red_cube_position()
	
	# Move all dejavu cubes
	move_all_dejavu_cubes()
	
	# Update highlighting for dejavu cubes' next positions
	update_dejavu_cube_highlighting()
	
	# Print movement history for debugging
	print("Movement history: ", movement_history)
	
	# Check if the cube reached the door (bottom right cell at position 4,4)
	if cube_position == Vector2i(4, 4):
		show_win_message()

func move_all_dejavu_cubes():
	# Move each dejavu cube to its next position in history
	for i in range(dejavu_cubes.size()):
		var cube_data = dejavu_cubes[i]
		var history_index = cube_data["history_index"]
		var history = cube_data["history"]
		
		# Move to next position in history
		history_index += 1
		if history_index < history.size():
			cube_data["position"] = history[history_index]
		
		cube_data["history_index"] = history_index
		
		# Update visual position
		update_dejavu_cube_position(i)

func update_dejavu_cube_highlighting():
	# Clear all highlighting first
	for i in range(cells.size()):
		if cells[i].color == Color(0.7, 0.7, 0.7, 1.0):  # Light gray highlighting
			cells[i].color = Color(0.9, 0.9, 0.9, 1.0)  # Back to normal gray
	
	# Highlight cells that dejavu cubes will occupy next
	for i in range(dejavu_cubes.size()):
		var cube_data = dejavu_cubes[i]
		var history_index = cube_data["history_index"]
		var history = cube_data["history"]
		
		if history_index + 1 < history.size():
			var next_position = history[history_index + 1]
			var next_index = next_position.y * 5 + next_position.x
			if next_index < cells.size():
				# Only highlight if it's not the red cube's current position
				if next_position != cube_position:
					cells[next_index].color = Color(0.7, 0.7, 0.7, 1.0)  # Light gray highlighting

func show_win_message():
	# Create a popup background
	var popup = ColorRect.new()
	popup.name = "WinPopup"
	popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup.color = Color(0, 0, 0, 0.7)  # Semi-transparent black background
	add_child(popup)
	
	# Create the main popup container
	var popup_container = ColorRect.new()
	popup_container.name = "PopupContainer"
	popup_container.color = Color(0.2, 0.2, 0.2, 0.95)  # Dark gray background
	
	# Center the popup container
	var screen_size = get_viewport().get_visible_rect().size
	var popup_width = 400
	var popup_height = 300
	popup_container.position = Vector2(
		(screen_size.x - popup_width) / 2,
		(screen_size.y - popup_height) / 2
	)
	popup_container.size = Vector2(popup_width, popup_height)
	popup.add_child(popup_container)
	
	# Create the "YOU WON!" title
	var title_label = Label.new()
	title_label.name = "TitleLabel"
	title_label.text = "YOU WON!"
	title_label.add_theme_font_size_override("font_size", 64)
	title_label.add_theme_color_override("font_color", Color.GREEN)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.position = Vector2(50, 50)
	title_label.size = Vector2(300, 80)
	popup_container.add_child(title_label)
	
	# Create the "Next" button
	var next_button = Button.new()
	next_button.name = "NextButton"
	next_button.text = "Next"
	next_button.add_theme_font_size_override("font_size", 32)
	next_button.position = Vector2(150, 180)
	next_button.size = Vector2(100, 60)
	next_button.pressed.connect(_on_next_button_pressed)
	popup_container.add_child(next_button)
	
	# Print to console as well
	print("YOU WON! The red cube reached the door!")

func _on_next_button_pressed():
	# Reload the current scene (since we don't have a next level yet)
	get_tree().reload_current_scene()
