# Prison Break

Prison Break is a Godot 4.7.2 ten-level 2D campaign. Each attempt starts from the selected level's `P` and guard waypoint zero, measures active time with `Time.get_ticks_usec()`, and ends at the exit or CatchZone.

## Baseline recorded before the campaign extension

The original Level 1 source was `scripts/maze_data.gd`: a 16×9 grid, Player `(1,1)`, Exit `(14,7)`, and patrol `(7,5) → (9,5) → (9,7) → (7,7)` with initial target index 1. `project.godot` specified a 1024×576 viewport, 64 px tiles, canvas-item stretch, 200 px/s Player speed, 100 px/s Guard speed, 40×40 actor shapes, 48×48 CatchZone, layers/masks Player `2/1`, Guard `4/1`, CatchZone `4/2`, Exit `8/2`, and walls `1/0`. `scripts/ui.gd` used a paused-tree-safe UI, R restart, hidden result controls, and the messages `ESCAPE SUCCESSFUL` / `YOU WERE CAUGHT`. There was no campaign owner, timer, continue input, focus latch, or chase behavior. The Level 1 data was preserved exactly.

## Running and controls

Open the project in Godot 4.7.2 and press Play. Move with WASD or the arrow keys. R restarts active play, a loss, a passed level, or the completed campaign. On Levels 1–9, a success screen accepts C to continue. Level 10 has no C action. The Restart button follows the same transition guard as R.

The Input Map contains `move_up`, `move_down`, `move_left`, `move_right`, `restart`, and `continue_level`, all with deadzone `0.5`. The physical keycodes are W 87 / Up 4194320, S 83 / Down 4194322, A 65 / Left 4194319, D 68 / Right 4194321, R 82, and C 67. The UI sees C/R before GUI focus handling, ignores echoes, accepts only up-to-down transitions, clears latches on focus loss, and preserves latches across scene reloads.

## Architecture

`MazeData` is the one canonical catalog. `CampaignState` is an autoload that persists the committed level, staged level, transition guard, attempt state, and physical-key latches. `Main` loads and validates the selected level, fits the rendered playfield, owns the monotonic attempt timer, and accepts the first valid result. `Background` and `Walls` use the selected catalog rows. `Guard` is configured from the selected record and retains physics movement, wall collisions, CatchZone detection, patrol, and chase-ready routing. `UI` is a CanvasLayer with process mode Always; its controls remain available while gameplay is paused.

Attempt states are `LOADING`, `ACTIVE`, `RESULT`, and `TRANSITION_PENDING`. A valid result closes the timer before pausing. Success text is `Level N Passed! Continue? (C)` plus `Time: MM:SS.cc`, or `YOU WIN! Restart (R)` on Level 10. Time is truncated, not rounded, to hundredths. Loss remains `YOU WERE CAUGHT`.

Playfield nodes stay in 64 px gameplay coordinates. Main applies one uniform scale `min(1024 / (columns*64), 576 / (rows*64))` and centers it; the CanvasLayer UI remains in viewport coordinates. Level 1 therefore renders at scale 1.

## Canonical level metrics

| Level | Size | Shortest path | Patrol tiles | Junctions | Chase |
|---:|---:|---:|---:|---:|---|
| 1 | 16×9 | 19 | 8 | 6 | Off |
| 2 | 17×10 | 21 | 10 | 8 | Off |
| 3 | 18×10 | 23 | 12 | 10 | Off |
| 4 | 19×11 | 25 | 14 | 12 | Off |
| 5 | 20×11 | 27 | 16 | 14 | On |
| 6 | 21×12 | 29 | 18 | 16 | On |
| 7 | 22×12 | 31 | 20 | 18 | On |
| 8 | 23×13 | 33 | 22 | 20 | On |
| 9 | 24×13 | 35 | 24 | 22 | On |
| 10 | 25×14 | 37 | 26 | 24 | On |

Metrics are computed from the catalog by four-directional BFS, closed-route tile coverage, and walkable cells with at least three orthogonal neighbors. Preflight also checks IDs, dimensions, allowed symbols, markers, outer walls, waypoint alignment and walkability, exit reachability, and the connected floor component. Any error prints its level and relevant coordinate/index and leaves gameplay inactive.

## Levels and playtest routes

The exact ASCII rows, marker coordinates, patrol waypoints, and expected metrics are in `scripts/maze_data.gd`. Candidate routes below are starting points only; no route is claimed as a human-verified playtest.

| Level | Spawn → Exit | Patrol | Route/timing note |
|---:|---|---|---|
| 1 | `(1,1) → (14,7)` | `(7,5),(9,5),(9,7),(7,7)` | Existing route: wait at `(6,5)`, cross when the guard turns south. |
| 2 | `(1,7) → (15,2)` | `(8,3),(11,3),(11,5),(8,5)` | Keep moving along the candidate route; no planned wait. |
| 3 | `(16,7) → (1,7)` | `(11,3),(11,6),(8,6),(8,3)` | Candidate wait about 0.4 s at `(12,4)`; manual timing not yet verified. |
| 4 | `(17,2) → (1,1)` | `(6,6),(10,6),(10,3),(6,3)` | Candidate wait about 0.8 s at `(11,5)`; manual timing not yet verified. |
| 5 | `(1,8) → (18,8)` | `(9,7),(9,3),(13,3),(13,7)` | Candidate wait about 1.4 s at `(8,5)`; chase timing not yet verified. |
| 6 | `(1,10) → (19,1)` | `(11,8),(11,6),(13,6),(13,4),(8,4),(8,8)` | Candidate wait about 2.8 s at `(7,6)`; chase timing not yet verified. |
| 7 | `(20,10) → (1,10)` | `(15,4),(10,4),(10,9),(15,9)` | Keep moving along the candidate route; chase timing not yet verified. |
| 8 | `(1,2) → (21,11)` | `(15,4),(15,8),(9,8),(9,3),(13,3),(13,4)` | Candidate wait about 1.2 s at `(8,7)`; chase timing not yet verified. |
| 9 | `(22,2) → (1,10)` | `(12,9),(16,9),(16,3),(10,3),(10,8),(12,8)` | Keep moving along the candidate route; chase timing not yet verified. |
| 10 | `(1,12) → (23,1)` | `(16,9),(15,9),(15,10),(9,10),(9,4),(16,4)` | Candidate wait about 0.6 s at `(8,8)`; chase timing not yet verified. |

## Guard chase

Levels 1–4 remain patrol-only. Levels 5–10 start in `PATROL`; visible Player centers within 192 gameplay pixels and unobstructed by wall-only raycast can enter `CHASE`. Chase routes through walkable tiles with BFS neighbor order up, right, down, left. When line of sight is lost, the Guard remains in `CHASE` and pursues the last visible tile for a level-scaled memory duration: 0.5 seconds on Level 5, increasing by 0.1 seconds per level through 1.0 second on Level 10. On the first physics update where the configured duration is reached or exceeded, the Guard returns to the stored patrol waypoint and resumes patrol. Regaining visibility resets the memory timer and resumes pursuit. Every level load resets chase state.

## Verification

Detected engine: `4.7.2.stable.official.ed1daf0bf`.

```text
Godot_v4.7.2-stable_win64_console.exe --headless --path . --import
Godot_v4.7.2-stable_win64_console.exe --headless --path . --quit-after 120
Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/smoke_test.gd
Godot_v4.7.2-stable_win64_console.exe --headless --path . --check-only --script res://scripts/<file>.gd
```

Automated checks: **PASS** — runtime loaded with exit 0; all eight game scripts passed `--check-only`; smoke tests 1–11 passed, including catalog preflight, metrics, fit, Level 1 baseline, progression, loss, timer truncation, chase readiness, disconnected-floor fixture, and node configuration. Import exited 0 but is **BLOCKED** as a clean-import result by host `user://logs` and editor-settings write errors; no project parser or scene-load error was found.

Simulations: **PASS** for catalog metrics, timer formatting, transition/result logic exercised by the smoke runner, and chase initialization. Actual Godot playtests: **NOT RUN** because this environment has no human display/keyboard session. Pending checks include manual clearing routes for Levels 1–10, exact chase timing/difficulty, focus loss and regain with held C/R, duplicate requests during replacement loading, and full visual inspection.

## Manual playtest checklist

- [ ] Clear Level 1 from spawn to exit; record result and time: `[ ] ____`
- [ ] Clear Level 2 from spawn to exit; record result and time: `[ ] ____`
- [ ] Clear Level 3 from spawn to exit; record result and time: `[ ] ____`
- [ ] Clear Level 4 from spawn to exit; record result and time: `[ ] ____`
- [ ] Clear Level 5 with chase active; record result and time: `[ ] ____`
- [ ] Clear Level 6 with chase active; record result and time: `[ ] ____`
- [ ] Clear Level 7 with chase active; record result and time: `[ ] ____`
- [ ] Clear Level 8 with chase active; record result and time: `[ ] ____`
- [ ] Clear Level 9 with chase active; record result and time: `[ ] ____`
- [ ] Clear Level 10 and verify `YOU WIN! Restart (R)`: `[ ] ____`
- [ ] Confirm the full board is visible at each level size and UI remains viewport-scaled: `[ ] ____`
- [ ] Test WASD, arrows, C/R release/repress, Restart button focus, and focus loss/regain: `[ ] ____`

## Implementation decisions and assumptions

The previous single-level `MazeData.LAYOUT` remains the Level 1 catalog record, while `LAYOUT` remains as a compatibility alias. A small autoload campaign owner was added because the existing project had no persistent owner and scene reloads must not reset the committed level or key latches. The approved prompt data contains two rows whose copied text was one character short of their stated widths; the exact approved rows were used: Level 7 row 8 ends `...#.###`, and Level 10 rows 7 and 11 end `...####`. This is a source-data correction documented rather than silently padding gameplay. Placeholder texture helpers remain duplicated in the existing scripts because no extra asset/resource files are allowed.
