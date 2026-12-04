# Draws the maze-sized checkerboard for the Background Node2D.
# This script has no class_name because it is only a scene implementation.
extends Node2D

var rows: Array[String] = []

func configure(level_number: int) -> void:
	rows = MazeData.rows_for(level_number)
	queue_redraw()

func _draw() -> void:
	for row: int in range(rows.size()):
		for col: int in range(rows[row].length()):
			var color: Color = Color("#4a4a4a") if (row + col) % 2 == 0 else Color("#424242")
			draw_rect(Rect2(col * MazeData.TILE_SIZE, row * MazeData.TILE_SIZE, MazeData.TILE_SIZE, MazeData.TILE_SIZE), color)
