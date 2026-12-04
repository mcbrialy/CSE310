# Project Rules
- Engine: Godot 4.7.2 (2D project, Mobile renderer, GDScript only).
- Use strict static typing (`var speed: float = 200.0`, `func _ready() -> void:`).
- Always use Godot 4 syntax (`@onready`, `@export`, `super()`, `create_tween()`). Never use Godot 3 syntax.
- Before creating or modifying nodes, inspect the target `.tscn` scene using the `godot-mcp` tools.
- Keep scripts small, modular, and decoupled using signals and reusable child components.
- After making changes, run the project or verify there are no parser/runtime errors.
