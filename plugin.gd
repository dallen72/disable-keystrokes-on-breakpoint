@tool
extends EditorPlugin

var debugger_plugin: EditorDebuggerPlugin
var input_blocker: Control

func _enter_tree():
	print("[DisableKeystrokesPlugin] Plugin entering tree...")
	# Create a custom debugger plugin to intercept breakpoint events
	debugger_plugin = preload("debugger_plugin.gd").new()
	debugger_plugin.plugin = self
	add_debugger_plugin(debugger_plugin)
	print("[DisableKeystrokesPlugin] Debugger plugin added")
	
	# Create an invisible control node that will capture input
	input_blocker = preload("input_blocker.gd").new()
	input_blocker.name = "InputBlocker"
	input_blocker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	input_blocker.visible = false
	input_blocker.focus_mode = Control.FOCUS_ALL
	
	# Add to the editor's base control to intercept all input
	var base_control = get_editor_interface().get_base_control()
	base_control.add_child(input_blocker)
	input_blocker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	# Connect to focus signals to monitor focus changes
	input_blocker.focus_entered.connect(_on_input_blocker_focus_entered)
	input_blocker.focus_exited.connect(_on_input_blocker_focus_exited)

func _exit_tree():
	# Clean up
	if debugger_plugin:
		remove_debugger_plugin(debugger_plugin)
	if input_blocker:
		input_blocker.queue_free()

func _on_breakpoint_hit():
	print("[DisableKeystrokesPlugin] ===== BREAKPOINT HIT - _on_breakpoint_hit() called =====")
	# Enable input blocking when breakpoint is hit
	if input_blocker:
		# Make the control capture input by grabbing focus
		print("[DisableKeystrokesPlugin] Moving input blocker to front...")
		input_blocker.move_to_front()
		
		print("[DisableKeystrokesPlugin] Attempting to grab focus on input blocker...")
		var focus_grab_result = input_blocker.grab_focus()
		print("[DisableKeystrokesPlugin] grab_focus() returned: ", focus_grab_result)
		
		# Verify focus was grabbed
		await get_tree().process_frame  # Wait one frame for focus to update
		if input_blocker.has_focus():
			print("[DisableKeystrokesPlugin] ✓ SUCCESS: Input blocker has focus - keyboard input will be blocked")
		else:
			print("[DisableKeystrokesPlugin] ✗ WARNING: Input blocker does NOT have focus after grab_focus() call")
			# Try again
			input_blocker.grab_focus()
			await get_tree().process_frame
			if input_blocker.has_focus():
				print("[DisableKeystrokesPlugin] ✓ SUCCESS: Input blocker has focus after retry")
			else:
				print("[DisableKeystrokesPlugin] ✗ ERROR: Failed to grab focus on input blocker")
		
		print("[DisableKeystrokesPlugin] Current focus owner: ", get_viewport().gui_get_focus_owner())
	else:
		print("[DisableKeystrokesPlugin] WARNING: input_blocker is null!")
	
	print("[DisableKeystrokesPlugin] Breakpoint hit - blocking editor keyboard input")

func _on_breakpoint_continue():
	print("[DisableKeystrokesPlugin] ===== EXECUTION CONTINUED =====")
	# Keep focus on input blocker to prevent editor from stealing focus
	if input_blocker:
		print("[DisableKeystrokesPlugin] Execution continued - maintaining focus on input blocker to prevent editor focus steal")
		# Ensure input blocker stays in front and has focus
		input_blocker.move_to_front()
		
		# Immediately try to grab focus
		input_blocker.grab_focus()
		print("[DisableKeystrokesPlugin] Called grab_focus() immediately after continue")
		
		# Also use call_deferred to ensure focus is grabbed after editor tries to steal it
		call_deferred("_ensure_input_blocker_focus")
	else:
		print("[DisableKeystrokesPlugin] WARNING: input_blocker is null!")

func _ensure_input_blocker_focus():
	# This is called deferred to ensure it runs after any editor focus changes
	if input_blocker:
		var current_focus = get_viewport().gui_get_focus_owner()
		print("[DisableKeystrokesPlugin] Deferred check - Current focus owner: ", current_focus)
		
		if current_focus != input_blocker:
			print("[DisableKeystrokesPlugin] Focus was stolen! Re-grabbing focus on input blocker...")
			input_blocker.move_to_front()
			input_blocker.grab_focus()
			
			# Check again after a frame
			await get_tree().process_frame
			if input_blocker.has_focus():
				print("[DisableKeystrokesPlugin] ✓ SUCCESS: Re-grabbed focus on input blocker")
			else:
				print("[DisableKeystrokesPlugin] ✗ WARNING: Failed to re-grab focus after continue")
				# Try one more time
				input_blocker.grab_focus()
		else:
			print("[DisableKeystrokesPlugin] ✓ Focus still on input blocker - no action needed")
		
		print("[DisableKeystrokesPlugin] Final focus owner: ", get_viewport().gui_get_focus_owner())

func _on_input_blocker_focus_entered():
	print("[DisableKeystrokesPlugin] ✓ Focus entered input blocker")

func _on_input_blocker_focus_exited():
	print("[DisableKeystrokesPlugin] ✗ Focus exited input blocker - attempting to re-grab...")
	# If focus is lost, try to grab it back
	if input_blocker:
		await get_tree().process_frame
		input_blocker.grab_focus()
		if input_blocker.has_focus():
			print("[DisableKeystrokesPlugin] ✓ Successfully re-grabbed focus")
		else:
			print("[DisableKeystrokesPlugin] ✗ Failed to re-grab focus")

