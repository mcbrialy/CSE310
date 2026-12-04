# Prison Break project rules

- Target Godot 4.7.2, 2D, GDScript only, with strict static typing.
- Use Godot 4 syntax: `@onready`, `@export`, `super()`, and `create_tween()` where relevant.
- Project layout is `scenes/main.tscn`, `scripts/*.gd` (including the CampaignState autoload), and `tools/smoke_test.gd`.
- Verification: import, runtime, smoke test, and per-script `--check-only` commands from README.md.
- Do not introduce unrelated features or extra assets, scenes, scripts, or resources.
- Inspect target scenes before changing nodes and update README.md when behavior changes.
