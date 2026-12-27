extends SceneTree
## Proves this machine can make sprites with Aseprite: draws and saves a tiny
## animation, exports it and reads it in Godot. Prints the command to run
## Aseprite with, and exits 1 when any step fails. It leaves nothing behind.
##
##   godot --headless --path . --script res://addons/gamekit/check_aseprite.gd

const Aseprite := preload("res://addons/gamekit/aseprite.gd")
const DRAW := """
local sprite = Sprite(4, 4)
for frame, colour in ipairs({ Color(255, 0, 0), Color(0, 0, 255) }) do
  if frame > 1 then sprite:newEmptyFrame() end
  local image = Image(4, 4)
  image:drawPixel(frame, 2, colour)
  sprite:newCel(sprite.layers[1], frame, image)
end
sprite:saveAs(app.params.out)
"""


func _init() -> void:
	quit(_run())


func _run() -> int:
	var program: String = Aseprite.command()
	if program.is_empty():
		printerr("check_aseprite: Aseprite is not installed")
		return 1
	var base := OS.get_cache_dir().path_join("gamekit-check-%d" % OS.get_process_id())
	var script := FileAccess.open(base + ".lua", FileAccess.WRITE)
	if script == null:
		printerr("check_aseprite: cannot write in %s" % base.get_base_dir())
		return 1
	script.store_string(DRAW)
	script.close()
	var said := []
	OS.execute(
		program,
		["-b", "--script-param", "out=%s.aseprite" % base, "--script", base + ".lua"],
		said,
		true
	)
	var made: Dictionary = Aseprite.render(base + ".aseprite")
	for left in [base + ".lua", base + ".aseprite"]:
		if FileAccess.file_exists(left):
			DirAccess.remove_absolute(left)
	if not made.has("image"):
		printerr("check_aseprite: %s %s" % [str(said[0]).strip_edges(), made["problems"][0]])
		return 1
	var image: Image = made["image"]
	if (
		image.get_size() != Vector2i(8, 4)
		or image.get_pixel(1, 2) != Color.RED
		or image.get_pixel(6, 2) != Color.BLUE
	):
		printerr("check_aseprite: what it exported is not what was drawn")
		return 1
	print("check_aseprite: it works. Command: %s" % program)
	return 0
