# Moves the Player CharacterBody2D from normalized eight-directional input.
# The body uses physics collision against generated walls.
extends CharacterBody2D
class_name Player

@export var speed: float = 200.0
@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	sprite.texture = _make_solid_texture()
	sprite.scale = Vector2(40.0, 40.0)
	sprite.modulate = Color("#ff8c00")
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _physics_process(_delta: float) -> void:
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	move_and_slide()

func _make_solid_texture() -> ImageTexture:
	var image: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	return ImageTexture.create_from_image(image)
