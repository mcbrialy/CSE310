# Detects a Player entering the ExitDoor Area2D and emits the win signal.
# The Sprite2D is a solid placeholder assigned at runtime.
extends Area2D
class_name ExitDoor

signal reached_exit
@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	sprite.texture = _make_solid_texture()
	sprite.scale = Vector2(56.0, 56.0)
	sprite.modulate = Color("#2ecc71")
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		reached_exit.emit()

func _make_solid_texture() -> ImageTexture:
	var image: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	return ImageTexture.create_from_image(image)
