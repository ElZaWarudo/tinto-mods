extends Node2D
## A sample to replace: a box that jumps. `values` holds the numbers of the
## variant being played; everything the variants differ in comes from it.
## The screen is 320 by 180.

var values := {}

var _body := CharacterBody2D.new()


func _ready() -> void:
	_block(Rect2(0, 160, 320, 20), Color("5d6d7e"))
	_block(Rect2(120, 128, 50, 8), Color("5d6d7e"))
	_block(Rect2(205, 100, 50, 8), Color("5d6d7e"))
	_body.position = Vector2(40, 150)
	_shape(_body, Vector2(12, 16), Color("f4d35e"))
	add_child(_body)


func _physics_process(delta: float) -> void:
	_body.velocity.x = Input.get_axis("left", "right") * values["run"]
	var gravity: float = values["rise"] if _body.velocity.y < 0.0 else values["fall"]
	_body.velocity.y += gravity * delta
	if _body.is_on_floor() and Input.is_action_just_pressed("a"):
		_body.velocity.y = -values["jump"]
	_body.move_and_slide()


func _block(rect: Rect2, colour: Color) -> void:
	var block := StaticBody2D.new()
	block.position = rect.get_center()
	_shape(block, rect.size, colour)
	add_child(block)


func _shape(body: Node2D, size: Vector2, colour: Color) -> void:
	var box := RectangleShape2D.new()
	box.size = size
	var collision := CollisionShape2D.new()
	collision.shape = box
	body.add_child(collision)
	var look := ColorRect.new()
	look.size = size
	look.position = -size / 2.0
	look.color = colour
	body.add_child(look)
