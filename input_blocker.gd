@tool
extends Control

# This control intercepts and consumes all keyboard input when active

func _gui_input(event: InputEvent) -> void:
	# Consume all keyboard events when this control has focus
	if event is InputEventKey and has_focus():
		accept_event()  # Mark the event as handled, preventing it from propagating

