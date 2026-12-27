extends SceneTree
## Builds each PNG a sprite spec lists from its source, by the spec's
## source.tool: assets/sprites/<name>.png from assets/src/<name>.aseprite
## ("aseprite") or from assets/src/<name>.sprite.txt ("gamekit", whose format
## is described in sprite_source.gd).
##
##   godot --headless --path . --script res://addons/gamekit/make_sprite.gd -- --spec <id>

const Aseprite := preload("res://addons/gamekit/aseprite.gd")
const SpriteSource := preload("res://addons/gamekit/sprite_source.gd")


func _init() -> void:
	quit(_run())


func _run() -> int:
	var id := _spec_id()
	if id.is_empty():
		printerr("make_sprite: --spec <id> is missing")
		return 2
	var spec = JSON.parse_string(FileAccess.get_file_as_string("res://assets/specs/%s.json" % id))
	if typeof(spec) != TYPE_DICTIONARY or typeof(spec.get("files")) != TYPE_ARRAY:
		printerr("make_sprite: assets/specs/%s.json is not a spec with files" % id)
		return 1
	var origin = spec.get("source")
	var tool := str(origin.get("tool", "")) if typeof(origin) == TYPE_DICTIONARY else ""
	if not tool in ["aseprite", "gamekit"]:
		printerr("make_sprite: the spec's source.tool must be aseprite or gamekit")
		return 1
	var drawn := tool == "aseprite"
	var failed := false
	var built := 0
	for entry in spec["files"]:
		var path := str(entry)
		var source: String = Aseprite.source_of(path) if drawn else SpriteSource.source_of(path)
		if not FileAccess.file_exists(source):
			printerr("make_sprite: %s does not exist" % source)
			failed = true
			continue
		var made: Dictionary = (
			Aseprite.render(source)
			if drawn
			else SpriteSource.render(FileAccess.get_file_as_string(source))
		)
		for problem in made["problems"]:
			printerr("%s: %s" % [source.trim_prefix("res://"), problem])
		if not made.has("image"):
			failed = true
			continue
		var target := ProjectSettings.globalize_path("res://" + path)
		DirAccess.make_dir_recursive_absolute(target.get_base_dir())
		var image: Image = made["image"]
		if image.save_png(target) != OK:
			printerr("make_sprite: cannot write %s" % path)
			failed = true
			continue
		print("%s: %dx%d" % [path, image.get_width(), image.get_height()])
		built += 1
	# A run that stopped on an error builds nothing and must not pass.
	return 1 if failed or built == 0 else 0


func _spec_id() -> String:
	var list := OS.get_cmdline_user_args()
	var at := list.find("--spec")
	return list[at + 1] if at >= 0 and at + 1 < list.size() else ""
