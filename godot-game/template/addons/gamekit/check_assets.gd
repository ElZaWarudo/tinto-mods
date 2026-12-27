extends SceneTree
## Validates the asset specs in assets/specs and the files they name.
## Prints one line per problem and exits 1 when there is any.
##
##   godot --headless --path . --script res://addons/gamekit/check_assets.gd
##   godot --headless --path . --script res://addons/gamekit/check_assets.gd -- --spec <id>
##
## Without --spec it checks every spec, and that every image, model and audio
## file under assets/ belongs to one. With --spec it checks that one only.
## Needs Godot 4.5 or later, as the rest of the kit.

const Aseprite := preload("res://addons/gamekit/aseprite.gd")
const SpriteSource := preload("res://addons/gamekit/sprite_source.gd")

const SPECS := "res://assets/specs"
const ASSETS := "res://assets"
const WITHOUT_SPEC := "res://assets/specs/without-spec.txt"
const PALETTE := "res://design/palette.hex"
const EXTENSIONS := {
	"sprite": ["png"],
	"model": ["glb"],
	"audio": ["ogg", "wav", "mp3"],
}
const ASSET_EXTENSIONS := ["png", "glb", "ogg", "wav", "mp3"]

var problems: PackedStringArray = []


func _init() -> void:
	var palette := _palette()
	var claimed := {}
	var list := OS.get_cmdline_user_args()
	var at := list.find("--spec")
	if at >= 0:
		var file := (list[at + 1] if at + 1 < list.size() else "") + ".json"
		if FileAccess.file_exists(SPECS.path_join(file)):
			_checked("assets/specs/" + file, _check_spec(file, palette, claimed))
		else:
			problems.append("assets/specs/%s: it does not exist" % file)
	else:
		var specs := DirAccess.open(SPECS)
		if specs != null:
			for file in specs.get_files():
				if file.get_extension() == "json":
					_checked("assets/specs/" + file, _check_spec(file, palette, claimed))
		var accepted := _without_spec()
		for path in _asset_files(ASSETS):
			if not claimed.has(path) and not accepted.has(path) and not _from_model(path, claimed):
				problems.append("%s: no spec lists it" % path)
	for line in problems:
		printerr(line)
	print("check_assets: %d problem(s)" % problems.size())
	quit(1 if problems.size() > 0 else 0)


## A check that stopped on an error returns false instead of true: that is a
## problem, never a pass.
func _checked(what: String, finished: bool) -> void:
	if not finished:
		problems.append("%s: its check stopped on an error; see the output above" % what)


func _is_number(value) -> bool:
	return typeof(value) == TYPE_FLOAT or typeof(value) == TYPE_INT


## The palette's colours as 0xRRGGBB keys. Lines that are not six hex digits
## (blank lines, comments) are skipped.
func _palette() -> Dictionary:
	var colours := {}
	if not FileAccess.file_exists(PALETTE):
		return colours
	for line in FileAccess.get_file_as_string(PALETTE).split("\n"):
		var text := line.strip_edges().trim_prefix("#")
		if text.length() == 6 and text.is_valid_hex_number():
			colours[text.hex_to_int()] = true
	return colours


## The files that were in the repository before the kit, which need no spec.
func _without_spec() -> Dictionary:
	var paths := {}
	if FileAccess.file_exists(WITHOUT_SPEC):
		for line in FileAccess.get_file_as_string(WITHOUT_SPEC).split("\n"):
			paths[line.strip_edges()] = true
	return paths


## Whether `path` is a texture Godot took out of a model a spec lists: it
## writes crate_wood.png beside crate.glb.
func _from_model(path: String, claimed: Dictionary) -> bool:
	for model: String in claimed:
		if model.get_extension() == "glb" and path.begins_with(model.get_basename() + "_"):
			return true
	return false


func _asset_files(folder: String) -> PackedStringArray:
	var found: PackedStringArray = []
	var dir := DirAccess.open(folder)
	if dir == null:
		return found
	for file in dir.get_files():
		if file.get_extension().to_lower() in ASSET_EXTENSIONS:
			found.append(folder.path_join(file).trim_prefix("res://"))
	for sub in dir.get_directories():
		found.append_array(_asset_files(folder.path_join(sub)))
	return found


func _check_spec(file: String, palette: Dictionary, claimed: Dictionary) -> bool:
	var where := "assets/specs/" + file
	var spec = JSON.parse_string(FileAccess.get_file_as_string(SPECS.path_join(file)))
	if typeof(spec) != TYPE_DICTIONARY:
		problems.append("%s: it is not a JSON object" % where)
		return true
	if str(spec.get("id", "")) != file.get_basename():
		problems.append("%s: its id must be «%s»" % [where, file.get_basename()])
	var kind := str(spec.get("kind", ""))
	if not EXTENSIONS.has(kind):
		problems.append("%s: its kind must be sprite, model or audio" % where)
		return true
	if str(spec.get("brief", "")).strip_edges().is_empty():
		problems.append("%s: it has no brief" % where)
	var source = spec.get("source")
	if typeof(source) != TYPE_DICTIONARY or str(source.get("tool", "")).is_empty():
		problems.append("%s: its source must name the tool" % where)
		source = {}
	var files = spec.get("files")
	if typeof(files) != TYPE_ARRAY or files.is_empty():
		problems.append("%s: it lists no files" % where)
		return true
	for entry in files:
		if typeof(entry) != TYPE_STRING:
			problems.append("%s: each of its files must be a path in quotes" % where)
			continue
		var path: String = entry
		if not path.begins_with("assets/") or path.contains(".."):
			problems.append("%s: «%s» must be a path under assets/" % [where, path])
		elif not (path.get_extension().to_lower() in EXTENSIONS[kind]):
			problems.append("%s: «%s» is not a %s file" % [where, path, kind])
		elif not FileAccess.file_exists("res://" + path):
			problems.append("%s: «%s» does not exist" % [where, path])
		else:
			claimed[path] = true
			var tool := str(source.get("tool", ""))
			match kind:
				"sprite":
					_checked(path, _check_sprite(path, spec, palette, tool))
				"model":
					_checked(path, _check_model(path, spec))
				"audio":
					_checked(path, _check_audio(path, spec))
	return true


func _check_sprite(path: String, spec: Dictionary, palette: Dictionary, tool: String) -> bool:
	var image := Image.load_from_file(ProjectSettings.globalize_path("res://" + path))
	if image == null or image.is_empty():
		problems.append("%s: it is not a readable PNG" % path)
		return true
	image.convert(Image.FORMAT_RGBA8)
	if tool in ["aseprite", "gamekit"]:
		_check_built(path, image, tool == "aseprite")
	var frame = spec.get("frame")
	if (
		typeof(frame) != TYPE_ARRAY
		or frame.size() != 2
		or not _is_number(frame[0])
		or not _is_number(frame[1])
		or int(frame[0]) <= 0
		or int(frame[1]) <= 0
	):
		problems.append("%s: its spec needs frame [width, height]" % path)
		return true
	var frame_width := int(frame[0])
	var frame_height := int(frame[1])
	var width := image.get_width()
	var height := image.get_height()
	if width % frame_width != 0 or height % frame_height != 0:
		problems.append(
			"%s: %dx%d is not a multiple of its %dx%d frame"
			% [path, width, height, frame_width, frame_height]
		)
	else:
		var held := (width / frame_width) * (height / frame_height)
		var wanted = spec.get("frames", 1)
		if not _is_number(wanted):
			problems.append("%s: its spec's frames must be a number" % path)
		elif held < int(wanted):
			problems.append("%s: it holds %d frame(s) and its spec asks for %d" % [path, held, wanted])

	var hard_alpha: bool = spec.get("hard_alpha", false) == true
	var on_palette: bool = spec.get("palette", false) == true
	if on_palette and palette.is_empty():
		problems.append("%s: its spec asks for the palette and design/palette.hex has no colours" % path)
		on_palette = false
	if not hard_alpha and not on_palette:
		return true
	var data := image.get_data()
	var soft := 0
	var stray := 0
	for at in range(0, data.size(), 4):
		var alpha := data[at + 3]
		if alpha == 0:
			continue
		if hard_alpha and alpha != 255:
			soft += 1
		if on_palette and not palette.has((data[at] << 16) | (data[at + 1] << 8) | data[at + 2]):
			stray += 1
	if soft > 0:
		problems.append("%s: %d pixel(s) are partly transparent" % [path, soft])
	if stray > 0:
		problems.append("%s: %d pixel(s) are not a palette colour" % [path, stray])
	return true


## A sprite the kit built is exactly what its source describes.
func _check_built(path: String, image: Image, drawn: bool) -> void:
	var source: String = Aseprite.source_of(path) if drawn else SpriteSource.source_of(path)
	if not FileAccess.file_exists(source):
		problems.append("%s: its source %s does not exist" % [path, source.trim_prefix("res://")])
		return
	var made: Dictionary = (
		Aseprite.render(source)
		if drawn
		else SpriteSource.render(FileAccess.get_file_as_string(source))
	)
	for problem in made["problems"]:
		problems.append("%s: %s" % [source.trim_prefix("res://"), problem])
	if not made.has("image"):
		return
	var wanted: Image = made["image"]
	if wanted.get_size() != image.get_size() or wanted.get_data() != image.get_data():
		problems.append("%s: it is not what its source describes; build it again" % path)


func _check_model(path: String, spec: Dictionary) -> bool:
	var budget = spec.get("max_triangles", 0)
	if not _is_number(budget) or int(budget) <= 0:
		problems.append("%s: its spec needs max_triangles" % path)
		return true
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	if document.append_from_file(ProjectSettings.globalize_path("res://" + path), state) != OK:
		problems.append("%s: Godot cannot read it as glTF" % path)
		return true
	var triangles := 0
	for gltf_mesh: GLTFMesh in state.get_meshes():
		var mesh := gltf_mesh.mesh
		if mesh == null:
			continue
		for surface in mesh.get_surface_count():
			var arrays := mesh.get_surface_arrays(surface)
			var indices = arrays[Mesh.ARRAY_INDEX]
			if indices != null and indices.size() > 0:
				triangles += indices.size() / 3
			else:
				triangles += arrays[Mesh.ARRAY_VERTEX].size() / 3
	if triangles > int(budget):
		problems.append("%s: %d triangles, over its budget of %d" % [path, triangles, budget])
	return true


func _check_audio(path: String, spec: Dictionary) -> bool:
	var absolute := ProjectSettings.globalize_path("res://" + path)
	var stream: AudioStream = null
	match path.get_extension().to_lower():
		"ogg":
			stream = AudioStreamOggVorbis.load_from_file(absolute)
		"wav":
			stream = AudioStreamWAV.load_from_file(absolute)
		"mp3":
			stream = AudioStreamMP3.load_from_file(absolute)
	if stream == null:
		problems.append("%s: Godot cannot read it as audio" % path)
		return true
	var seconds = spec.get("seconds")
	if (
		typeof(seconds) != TYPE_ARRAY
		or seconds.size() != 2
		or not _is_number(seconds[0])
		or not _is_number(seconds[1])
	):
		problems.append("%s: its spec needs seconds [min, max]" % path)
		return true
	var length := stream.get_length()
	if length < float(seconds[0]) or length > float(seconds[1]):
		problems.append(
			"%s: it lasts %.1f s, outside its %s to %s s" % [path, length, seconds[0], seconds[1]]
		)
	# A WAV carries its loop points; other formats loop by their import
	# settings, which this check does not read.
	var wav := stream as AudioStreamWAV
	if spec.get("loop", false) == true and wav != null and wav.loop_mode == AudioStreamWAV.LOOP_DISABLED:
		problems.append("%s: its spec says it loops and the file carries no loop points" % path)
	return true
