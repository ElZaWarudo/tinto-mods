extends Node2D
## Runs toy.gd with the values of one variant at a time. Do not change this
## file: write the toy in toy.gd and what is compared in variants.json.
##
## 1 to 9 picks a variant, R starts again and reads variants.json again (so
## values can be changed while it runs), Esc closes.
## `-- --variant 2 --clean 1` starts on the second one without the text, for
## a capture.

const Toy := preload("res://toy.gd")

var _data := {}
var _at := 0
var _toy: Node
var _label := Label.new()


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var at := args.find("--variant")
	if at >= 0 and at + 1 < args.size():
		_at = maxi(int(args[at + 1]) - 1, 0)
	var layer := CanvasLayer.new()
	_label.position = Vector2(6, 4)
	_label.add_theme_font_size_override("font_size", 8)
	_label.visible = not args.has("--clean")
	layer.add_child(_label)
	add_child(layer)
	_start()


func _start() -> void:
	if _toy != null:
		remove_child(_toy)
		_toy.queue_free()
		_toy = null
	var read = JSON.parse_string(FileAccess.get_file_as_string("res://variants.json"))
	if typeof(read) != TYPE_DICTIONARY or read.get("variants", []).is_empty():
		_label.text = "variants.json no se puede leer. Corrígelo y pulsa R."
		push_error("variants.json is not valid JSON with variants")
		return
	_data = read
	var variants: Array = _data["variants"]
	_at = mini(_at, variants.size() - 1)
	var names: PackedStringArray = []
	for i in variants.size():
		names.append(("[%d %s]" if i == _at else "%d %s") % [i + 1, variants[i]["name"]])
	_label.text = "%s\n%s\n%s · R: reiniciar · Esc: salir" % [
		_data.get("question", ""), "   ".join(names), _data.get("controls", "")
	]
	_toy = Toy.new()
	_toy.values = variants[_at].get("values", {})
	add_child(_toy)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	var key: Key = event.keycode
	if key == KEY_ESCAPE:
		get_tree().quit()
	elif key == KEY_R:
		_start()
	elif key >= KEY_1 and key < KEY_1 + _data.get("variants", []).size():
		_at = key - KEY_1
		_start()
