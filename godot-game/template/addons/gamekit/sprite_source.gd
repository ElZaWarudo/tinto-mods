extends RefCounted
## A sprite written as text, and the image it describes. make_sprite.gd saves
## that image and check_assets.gd compares it with the PNG in the repository,
## so the text a reviewer reads is the sprite the game ships.
##
##   ; a comment
##   size 8 8
##   color . transparent
##   color a 1a1c2c
##   color b f4f4f4
##   frame
##   ..aaaa..
##   (eight rows of eight characters; nothing else between them)
##   frame
##   ...
##
## Each `frame` line is followed by exactly `height` rows of `width`
## characters. The frames become one horizontal strip, left to right.


## The source of the file `path` (assets/sprites/hero-run.png →
## res://assets/src/hero-run.sprite.txt).
static func source_of(path: String) -> String:
	return "res://assets/src/%s.sprite.txt" % path.get_file().get_basename()


## {"problems": PackedStringArray, "image": Image, "frames": int}. `image` is
## only there when there are no problems.
static func render(text: String) -> Dictionary:
	var problems: PackedStringArray = []
	var width := 0
	var height := 0
	var colours := {}
	var frames: Array[PackedStringArray] = []
	var lines := text.split("\n")
	var at := 0
	while at < lines.size():
		var line := lines[at].trim_suffix("\r")
		at += 1
		var words := line.split(" ", false)
		if words.is_empty() or line.begins_with(";"):
			continue
		if words[0] == "size" and words.size() == 3:
			width = int(words[1])
			height = int(words[2])
		elif words[0] == "color" and words.size() == 3 and words[1].length() == 1:
			if words[2] == "transparent":
				colours[words[1]] = Color(0.0, 0.0, 0.0, 0.0)
			elif words[2].length() == 6 and words[2].is_valid_hex_number():
				colours[words[1]] = Color.html(words[2])
			else:
				problems.append("line %d: «%s» is not rrggbb or transparent" % [at, words[2]])
		elif words[0] == "frame" and words.size() == 1:
			if width <= 0 or height <= 0:
				problems.append("line %d: size must come before the first frame" % at)
				break
			var rows: PackedStringArray = []
			for n in height:
				rows.append(lines[at + n].trim_suffix("\r") if at + n < lines.size() else "")
			at += height
			frames.append(rows)
		else:
			problems.append("line %d: «%s» is not size, color or frame" % [at, line])
	if frames.is_empty() and problems.is_empty():
		problems.append("it has no frame")
	if not problems.is_empty():
		return {"problems": problems}

	var image := Image.create(width * frames.size(), height, false, Image.FORMAT_RGBA8)
	for f in frames.size():
		for y in height:
			var row := frames[f][y]
			if row.length() != width:
				problems.append(
					"frame %d, row %d: %d characters, not %d" % [f + 1, y + 1, row.length(), width]
				)
				continue
			for x in width:
				if not colours.has(row[x]):
					problems.append("frame %d, row %d: «%s» is no color" % [f + 1, y + 1, row[x]])
					break
				image.set_pixel(f * width + x, y, colours[row[x]])
	if not problems.is_empty():
		return {"problems": problems}
	return {"problems": problems, "image": image, "frames": frames.size()}
