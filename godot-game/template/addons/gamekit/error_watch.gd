extends Logger
## Counts the script errors Godot reports, which stop a function and leave
## the exit code alone. OS.add_logger(ErrorWatch.new()) starts it.
## Needs Godot 4.5 or later.

var count := 0


func _log_error(
	_function: String,
	_file: String,
	_line: int,
	_code: String,
	_rationale: String,
	_editor_notify: bool,
	error_type: int,
	_script_backtraces: Array[ScriptBacktrace]
) -> void:
	if error_type == ERROR_TYPE_SCRIPT:
		count += 1
