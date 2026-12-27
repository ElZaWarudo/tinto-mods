extends SceneTree
## Runs the game's tests and exits 1 when any fails.
##
##   godot --headless --path . --fixed-fps 60 --script res://addons/gamekit/run_tests.gd
##   godot --headless --path . --fixed-fps 60 --script res://addons/gamekit/run_tests.gd -- --file res://tests/jump_test.gd
##
## A test file is tests/**/*_test.gd. It extends RefCounted, and each of its
## methods named test_… is one test, on a new instance:
##
##   extends RefCounted
##
##   func test_a_second_jump_works_in_the_air(t) -> void:
##       var jump := Jump.new()
##       t.equal(jump.press(), true, "first jump")
##
## `t` is this script: t.check(condition, what), t.equal(got, wanted, what),
## t.root to add nodes to, and `await t.physics_frame` to let one step pass.
## A test with a script error fails, and so does one that checks nothing.

const ErrorWatch := preload("res://addons/gamekit/error_watch.gd")
const TESTS := "res://tests"
## Frames one test may take before it counts as stuck.
const LIMIT := 3600

var _errors := ErrorWatch.new()
var _failures: PackedStringArray = []
var _checks := 0
var _name := ""
var _frames := 0
var _failed := 0


func _initialize() -> void:
	OS.add_logger(_errors)
	process_frame.connect(_watch)
	_run()


func check(condition: bool, what: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(what)


func equal(got: Variant, wanted: Variant, what: String) -> void:
	_checks += 1
	# Values of different types are different, not an error.
	var same: bool = typeof(got) == typeof(wanted) and got == wanted
	if got is float and wanted is float:
		same = is_equal_approx(got, wanted)
	if not same:
		_failures.append("%s: got %s, wanted %s" % [what, var_to_str(got), var_to_str(wanted)])


func _run() -> void:
	# The game's autoloads are ready after the first frame.
	await process_frame
	var list := OS.get_cmdline_user_args()
	var at := list.find("--file")
	var files := _test_files(TESTS)
	if at >= 0:
		files = PackedStringArray([list[at + 1] if at + 1 < list.size() else ""])
	var ran := 0
	for file in files:
		var script := load(file) as GDScript if ResourceLoader.exists(file) else null
		if script == null or not script.can_instantiate():
			printerr("FAIL %s: it cannot be loaded" % file)
			_failed += 1
			continue
		for method in script.get_script_method_list():
			if not str(method["name"]).begins_with("test_"):
				continue
			ran += 1
			_name = "%s %s" % [file.trim_prefix("res://"), method["name"]]
			_failures.clear()
			_checks = 0
			_frames = 0
			_errors.count = 0
			var test: Object = script.new()
			await test.call(method["name"], self)
			_report()
	if at >= 0 and ran == 0:
		printerr("FAIL: %s has no tests" % files[0])
		_failed += 1
	print("run_tests: %d test(s), %d failed" % [ran, _failed])
	quit(1 if _failed > 0 else 0)


func _report() -> void:
	if _errors.count > 0:
		_failures.append("it stopped on a script error; see the output above")
	elif _checks == 0:
		_failures.append("it checks nothing")
	if _failures.is_empty():
		print("ok   " + _name)
		return
	_failed += 1
	printerr("FAIL " + _name)
	for failure in _failures:
		printerr("     " + failure)


## A test that stopped on an error while it waited never comes back.
func _watch() -> void:
	_frames += 1
	if _name != "" and (_frames > LIMIT or (_errors.count > 0 and _frames > 120)):
		_failures.append("it never ended")
		_report()
		print("run_tests: stopped at a test that never ended")
		quit(1)


func _test_files(folder: String) -> PackedStringArray:
	var found: PackedStringArray = []
	var dir := DirAccess.open(folder)
	if dir == null:
		return found
	for file in dir.get_files():
		if file.ends_with("_test.gd"):
			found.append(folder.path_join(file))
	for sub in dir.get_directories():
		found.append_array(_test_files(folder.path_join(sub)))
	return found
