extends RefCounted
## Runs Aseprite without its window: finds it, and turns an .aseprite source
## into the strip of frames the game ships.

## Where the workbench's build script leaves it. A program already open does
## not see a PATH that changed after it started.
const BUILT := ".tinto/tools/aseprite/bin/aseprite.exe"


## The source of the file `path` (assets/sprites/hero-run.png →
## res://assets/src/hero-run.aseprite).
static func source_of(path: String) -> String:
	return "res://assets/src/%s.aseprite" % path.get_file().get_basename()


## The command that runs Aseprite, or "" when this machine has none.
static func command() -> String:
	var built := OS.get_environment("USERPROFILE").path_join(BUILT)
	for candidate in [built, "aseprite"]:
		if candidate == built and not FileAccess.file_exists(built):
			continue
		var said := []
		if OS.execute(candidate, ["--version"], said) == 0 and str(said[0]).begins_with("Aseprite"):
			return candidate
	return ""


## {"problems": PackedStringArray, "image": Image}: every frame of `source` in
## one horizontal strip. `image` is only there when there are no problems.
static func render(source: String) -> Dictionary:
	var program := command()
	if program.is_empty():
		return {"problems": PackedStringArray(["Aseprite is not installed, and this sprite needs it"])}
	var strip := OS.get_cache_dir().path_join("gamekit-%d-%s.png" % [OS.get_process_id(), source.get_file()])
	var said := []
	var code := OS.execute(
		program,
		["-b", ProjectSettings.globalize_path(source), "--sheet-type", "horizontal", "--sheet", strip],
		said,
		true
	)
	var image: Image = null
	if code == 0 and FileAccess.file_exists(strip):
		image = Image.load_from_file(strip)
		DirAccess.remove_absolute(strip)
	if image == null or image.is_empty():
		return {"problems": PackedStringArray(["Aseprite cannot export it: %s" % str(said[0]).strip_edges()])}
	image.convert(Image.FORMAT_RGBA8)
	return {"problems": PackedStringArray(), "image": image}
