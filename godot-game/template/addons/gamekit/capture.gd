extends SceneTree
## Runs a scene with scripted input and saves a screenshot at the frames
## named: <out>/<name>-f<frame>.png. It needs a display (no --headless).
## Run it with --fixed-fps so the same input gives the same frames.
##
##   godot --path . --fixed-fps 60 --script res://addons/gamekit/capture.gd -- \
##       --scene res://levels/test.tscn --out <folder> --name <prefix> \
##       --shots 30,90 --input "10:press:jump,25:release:jump"
##
## --input is optional: frame:press|release:action, separated by commas.
## Shots start at frame 2: the scene enters the tree at the end of frame 1.
## The scene runs with the project's autoloads, as the game does. A script
## error while it runs makes the capture exit 1.

const ErrorWatch := preload("res://addons/gamekit/error_watch.gd")

var _errors := ErrorWatch.new()
var _shots: Array[int] = []
var _input := {}
var _frame := 0
var _last := 0
var _out := ""
var _name := ""
var _failed := false


func _initialize() -> void:
	OS.add_logger(_errors)
	var args := _args()
	for needed in ["scene", "out", "name", "shots"]:
		if not args.has(needed):
			_stop("--%s is missing" % needed)
			return
	_out = args["out"]
	_name = args["name"]
	for text in str(args["shots"]).split(",", false):
		_shots.append(int(text))
	if _shots.is_empty() or _shots.min() < 2:
		_stop("--shots needs frame numbers from 2")
		return
	_last = _shots.max()
	for text in str(args.get("input", "")).split(",", false):
		var parts := text.strip_edges().split(":")
		if parts.size() != 3 or not (parts[1] in ["press", "release"]):
			_stop("«%s» is not frame:press|release:action" % text)
			return
		if not InputMap.has_action(parts[2]):
			_stop("the project has no input action «%s»" % parts[2])
			return
		var frame := int(parts[0])
		if not _input.has(frame):
			_input[frame] = []
		_input[frame].append([parts[2], parts[1] == "press"])
	DirAccess.make_dir_recursive_absolute(_out)
	if change_scene_to_file(args["scene"]) != OK:
		_stop("cannot open the scene %s" % args["scene"])
		return
	process_frame.connect(_on_frame)


func _on_frame() -> void:
	_frame += 1
	# A shot that stopped on an error never quits: do not wait for ever.
	if _frame > _last + 120:
		_stop("the last shot was never saved")
		return
	for event in _input.get(_frame, []):
		var action := InputEventAction.new()
		action.action = event[0]
		action.pressed = event[1]
		Input.parse_input_event(action)
	if _frame in _shots:
		_shoot(_frame)


func _shoot(frame: int) -> void:
	await RenderingServer.frame_post_draw
	var target := _out.path_join("%s-f%d.png" % [_name, frame])
	if root.get_texture().get_image().save_png(target) != OK:
		printerr("capture: cannot write %s" % target)
		_failed = true
	else:
		print(target)
	if frame == _last:
		if _errors.count > 0:
			printerr("capture: the scene had %d script error(s)" % _errors.count)
			_failed = true
		quit(1 if _failed else 0)


func _stop(why: String) -> void:
	printerr("capture: " + why)
	quit(2)


func _args() -> Dictionary:
	var found := {}
	var list := OS.get_cmdline_user_args()
	var at := 0
	while at + 1 < list.size():
		if list[at].begins_with("--"):
			found[list[at].trim_prefix("--")] = list[at + 1]
			at += 2
		else:
			at += 1
	return found
