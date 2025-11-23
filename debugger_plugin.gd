@tool
extends EditorDebuggerPlugin

var plugin: EditorPlugin

func _capture(message: String, data: Array, session_id: int) -> bool:
	# Called when debugger messages are received
	# Breakpoint messages come through here
	print("[DisableKeystrokesPlugin] Debugger message received: ", message)
	print("[DisableKeystrokesPlugin] Data: ", data)
	
	# Check if this is a breakpoint message
	# Breakpoint messages typically have message type "breakpoint" or similar
	if message == "breakpoint" or message == "debugger:breakpoint" or (data.size() > 0 and str(data[0]).contains("breakpoint")):
		print("[DisableKeystrokesPlugin] BREAKPOINT DETECTED!")
		if plugin:
			plugin._on_breakpoint_hit()
		return false  # Don't prevent the breakpoint, just handle it
	
	# Check if execution is continuing (breakpoint cleared/continued)
	# Look for continue/resume/step messages
	if message == "continue" or message == "resume" or message == "debugger:continue" or message == "debugger:resume" or \
	   message == "step" or message == "step_over" or message == "step_into" or message == "step_out" or \
	   (data.size() > 0 and (str(data[0]).contains("continue") or str(data[0]).contains("resume") or str(data[0]).contains("step"))):
		print("[DisableKeystrokesPlugin] EXECUTION CONTINUING DETECTED!")
		if plugin:
			plugin._on_breakpoint_continue()
		return false  # Don't prevent the continue, just handle it
	
	return false  # Allow other messages to pass through

func _breakpoint(message: Dictionary) -> bool:
	# Alternative method - called when a breakpoint is hit (if this method exists)
	print("[DisableKeystrokesPlugin] _breakpoint method called with: ", message)
	# Notify the main plugin
	if plugin:
		plugin._on_breakpoint_hit()
	return false  # Don't prevent the breakpoint, just handle it

