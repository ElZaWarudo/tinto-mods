extends SceneTree
## Lays a sprite spec's images out enlarged, each on a dark and on a light
## background, in one PNG: <out>/<name>.png
##
##   godot --headless --path . --script res://addons/gamekit/contact_sheet.gd -- \
##       --spec res://assets/specs/<id>.json --out <folder> --name <file name>

const DARK := Color("2b2b2b")
const LIGHT := Color("d8d8d8")
const PAD := 16
## Images are enlarged by a whole factor until they are about this wide.
const TARGET_WIDTH := 768
const MAX_SCALE := 8


func _init() -> void:
	quit(_run())


func _run() -> int:
	var args := _args()
	for needed in ["spec", "out", "name"]:
		if not args.has(needed):
			printerr("contact_sheet: --%s is missing" % needed)
			return 2
	var spec = JSON.parse_string(FileAccess.get_file_as_string(args["spec"]))
	if typeof(spec) != TYPE_DICTIONARY or typeof(spec.get("files")) != TYPE_ARRAY:
		printerr("contact_sheet: %s is not a spec with files" % args["spec"])
		return 1

	var images: Array[Image] = []
	for entry in spec["files"]:
		var image: Image = null
		if typeof(entry) == TYPE_STRING:
			image = Image.load_from_file(ProjectSettings.globalize_path("res://" + entry))
		if image == null or image.is_empty():
			printerr("contact_sheet: cannot read %s" % entry)
			return 1
		image.convert(Image.FORMAT_RGBA8)
		var factor := clampi(TARGET_WIDTH / image.get_width(), 1, MAX_SCALE)
		image.resize(
			image.get_width() * factor, image.get_height() * factor, Image.INTERPOLATE_NEAREST
		)
		images.append(image)
	if images.is_empty():
		printerr("contact_sheet: the spec lists no files")
		return 1

	var width := 0
	var height := PAD
	for image in images:
		width = maxi(width, image.get_width())
		height += 2 * (image.get_height() + PAD)
	width += 2 * PAD
	var sheet := Image.create(width, height, false, Image.FORMAT_RGBA8)
	sheet.fill(DARK)
	var top := PAD
	for image in images:
		var size := image.get_size()
		for background in [DARK, LIGHT]:
			sheet.fill_rect(Rect2i(0, top - PAD / 2, width, size.y + PAD), background)
			sheet.blend_rect(image, Rect2i(Vector2i.ZERO, size), Vector2i(PAD, top))
			top += size.y + PAD

	DirAccess.make_dir_recursive_absolute(args["out"])
	var target: String = str(args["out"]).path_join(str(args["name"]) + ".png")
	if sheet.save_png(target) != OK:
		printerr("contact_sheet: cannot write %s" % target)
		return 1
	print(target)
	return 0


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
