extends SceneTree
## Saves four views of a model as Godot imports it, a quarter turn apart:
## <out>/<name>-view<1..4>.png. It needs a display (no --headless), and the
## model must be imported first (godot --headless --path . --import).
##
##   godot --path . --script res://addons/gamekit/turntable.gd -- \
##       --model res://assets/models/<id>.glb --out <folder> --name <prefix>

const BACKGROUND := Color("3a3a3a")

var _frames := 0


func _initialize() -> void:
	var args := _args()
	for needed in ["model", "out", "name"]:
		if not args.has(needed):
			_stop("--%s is missing" % needed)
			return
	var packed := load(args["model"]) as PackedScene
	if packed == null:
		_stop("cannot load %s: import the project first" % args["model"])
		return
	var model := packed.instantiate() as Node3D
	if model == null:
		_stop("%s is not a 3D scene" % args["model"])
		return
	var pivot := Node3D.new()
	root.add_child(pivot)
	pivot.add_child(model)
	process_frame.connect(_watch)
	DirAccess.make_dir_recursive_absolute(args["out"])
	_turn(pivot, model, str(args["out"]), str(args["name"]))


## Views that stopped on an error never quit: do not wait for ever.
func _watch() -> void:
	_frames += 1
	if _frames > 600:
		_stop("the views were never saved")


func _turn(pivot: Node3D, model: Node3D, out: String, prefix: String) -> void:
	# Nodes have no place in the world until the tree has run a frame.
	await process_frame
	var bounds := _bounds(model)
	if bounds.size == Vector3.ZERO:
		_stop("the model has no visible mesh")
		return
	# The model turns around its own centre.
	model.position -= bounds.get_center()
	var radius := bounds.size.length() / 2.0

	var camera := Camera3D.new()
	root.add_child(camera)
	camera.look_at_from_position(Vector3(0.0, radius * 1.3, radius * 2.4), Vector3.ZERO)
	camera.current = true
	var light := DirectionalLight3D.new()
	root.add_child(light)
	light.rotation_degrees = Vector3(-45.0, 30.0, 0.0)
	# Dim enough that each face of a pale model keeps its own shade.
	light.light_energy = 0.7
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = BACKGROUND
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color.WHITE
	environment.ambient_light_energy = 0.3
	var world := WorldEnvironment.new()
	world.environment = environment
	root.add_child(world)

	var failed := false
	for view in 4:
		# From a corner, so every view shows three faces.
		pivot.rotation_degrees.y = 45.0 + view * 90.0
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		var target := out.path_join("%s-view%d.png" % [prefix, view + 1])
		if root.get_texture().get_image().save_png(target) != OK:
			printerr("turntable: cannot write %s" % target)
			failed = true
		else:
			print(target)
	quit(1 if failed else 0)


## The box that holds every visible mesh under `node`, in world space.
func _bounds(node: Node) -> AABB:
	var box := AABB()
	var first := true
	var pending: Array[Node] = [node]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		pending.append_array(current.get_children())
		var visual := current as VisualInstance3D
		if visual != null:
			var own: AABB = visual.global_transform * visual.get_aabb()
			box = own if first else box.merge(own)
			first = false
	return box


func _stop(why: String) -> void:
	printerr("turntable: " + why)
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
