# Creates one StaticBody2D wall child for every wall tile under Walls.
# This script has no class_name because it is only a scene implementation.
extends Node2D

var configured_level: int = -1

func configure(level_number: int) -> void:
	if configured_level == level_number and not get_children().is_empty():
		return
	configured_level = level_number
	for child: Node in get_children():
		child.queue_free()
	call_deferred("_build_walls", level_number)

func _build_walls(level_number: int) -> void:
	var wall_shape: RectangleShape2D = RectangleShape2D.new()
	wall_shape.size = Vector2(64.0, 64.0)
	var wall_texture: ImageTexture = _make_solid_texture()
	var rows: Array[String] = MazeData.rows_for(level_number)
	for row: int in range(rows.size()):
		for col: int in range(rows[row].length()):
			if rows[row][col] == "#":
				_create_wall(col, row, wall_shape, wall_texture)

func _create_wall(col: int, row: int, wall_shape: RectangleShape2D, wall_texture: ImageTexture) -> void:
		var wall: StaticBody2D = StaticBody2D.new()
		wall.name = "Wall"
		wall.position = MazeData.tile_to_pixel(col, row)
		wall.collision_layer = 1
		wall.collision_mask = 0
		var collision: CollisionShape2D = CollisionShape2D.new()
		collision.shape = wall_shape
		wall.add_child(collision)
		var sprite: Sprite2D = Sprite2D.new()
		sprite.texture = wall_texture
		sprite.scale = Vector2(64.0, 64.0)
		sprite.modulate = Color("#1f1f1f")
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		wall.add_child(sprite)
		add_child(wall)

func _make_solid_texture() -> ImageTexture:
	var image: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	return ImageTexture.create_from_image(image)
