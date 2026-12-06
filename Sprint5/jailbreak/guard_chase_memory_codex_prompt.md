# Codex task: Implement level-scaled guard chase memory

## Project root

C:\Users\alyss\OneDrive\Desktop\Fall 2026\CSE310\Sprint5\jailbreak

All paths below are relative to this directory.

## Inspect before editing

Read all applicable AGENTS.md files, then inspect:

- scenes/main.tscn
- scripts/guard.gd
- tools/smoke_test.gd
- README.md
- project.godot

Do not edit files until the existing guard state machine, scene structure, and verification setup are understood.

## Allowed modifications

Only modify:

- scripts/guard.gd
- tools/smoke_test.gd
- README.md

Do not modify:

- scenes/main.tscn
- scripts/main.gd
- scripts/campaign_state.gd
- project.godot
- scripts/maze_data.gd
- Any unrelated file

## Project constraints

- Godot 4.7.2
- 2D project
- GDScript only
- Strict static typing
- Godot 4 syntax
- Do not add scenes, nodes, scripts, resources, guard states, or unrelated features.
- Preserve existing movement, collision, patrol, BFS, CatchZone, campaign, timer, UI, and result behavior.

Do not change:

- Player movement or speed
- Guard speed
- Guard detection distance
- Wall-raycast behavior
- Collision layers or masks
- CatchZone behavior
- Exit behavior
- Patrol waypoint data, order, or positions
- Level geometry
- Campaign state
- Scene transitions
- Timer behavior
- UI behavior

## Current issue

- README.md says the guard remembers the player for one active physics second.
- scripts/guard.gd returns to patrol immediately after losing line of sight.
- guard.gd already contains memory_elapsed, but it is not used to delay the return.

## Required level-scaled configuration

Add these typed constants to scripts/guard.gd:

~~~gdscript
const CHASE_MEMORY_BASE_SECONDS: float = 0.5
const CHASE_MEMORY_INCREMENT_SECONDS: float = 0.1
~~~

Add this helper:

~~~gdscript
func _get_chase_memory_seconds() -> float:
    var chase_level_index: int = maxi(level_number - 5, 0)
    return CHASE_MEMORY_BASE_SECONDS + float(chase_level_index) * CHASE_MEMORY_INCREMENT_SECONDS
~~~

The runtime chase logic must call _get_chase_memory_seconds() for every timeout comparison. Do not hard-code timeout values elsewhere.

Required durations:

- Level 5: 0.5 seconds
- Level 6: 0.6 seconds
- Level 7: 0.7 seconds
- Level 8: 0.8 seconds
- Level 9: 0.9 seconds
- Level 10: 1.0 second

Levels 1–4 are patrol-only. Their calculated helper value must not affect gameplay because chase logic is disabled for those levels.

Do not export these values or add another configuration system.

## Existing guard architecture to preserve

Preserve:

- State.PATROL
- State.CHASE
- returning
- last_visible_tile
- chase_segment_target
- return_waypoint_index
- Existing BFS pathfinding
- Existing patrol routing
- Existing _get_target_position()
- Existing _move_toward()

Do not add a SEARCH state.

State meanings:

- State.PATROL + returning == false: normal patrol
- State.CHASE + returning == false: visible chase or hidden-memory pursuit
- State.CHASE + returning == true: return-to-patrol phase

## Required behavior

### 1. Visibility priority

Evaluate visibility before timeout handling on every physics update.

If the player becomes visible during the same physics update in which the memory timer would reach or exceed its threshold, visibility wins. The guard must remain in chase and must not begin returning.

### 2. Visible player

When _can_see_player() returns true:

- If the guard is changing from patrol to chase, preserve:
  return_waypoint_index = current_waypoint_index
- Capture return_waypoint_index only during that patrol-to-chase transition.
- Do not overwrite return_waypoint_index every frame while already chasing.
- Set state = State.CHASE.
- Set returning = false.
- Set memory_elapsed = 0.0.
- Set last_visible_tile = _current_player_tile().
- Clear or recompute chase_segment_target using the existing BFS behavior.
- Resume normal chase.

### 3. Hidden player while not chasing

If the player is hidden and state != State.CHASE:

- Preserve normal patrol behavior.
- Do not start chase.
- Do not accumulate chase memory.

### 4. Hidden player during chase memory

If the player is hidden, state == State.CHASE, and returning == false:

- Add the physics delta to memory_elapsed.
- Preserve last_visible_tile.
- Compare only against _get_chase_memory_seconds().

While:

~~~text
memory_elapsed < _get_chase_memory_seconds()
~~~

the guard must:

- Remain in State.CHASE.
- Keep returning == false.
- Continue routing toward last_visible_tile.

On the first physics update where:

~~~text
memory_elapsed >= _get_chase_memory_seconds()
~~~

the guard must:

- Set returning = true.
- Keep state == State.CHASE.
- Clear chase_segment_target.
- Stop increasing memory_elapsed.
- Continue into the existing return-routing logic during that same update.

Do not exit _update_chase() immediately after setting returning = true if that would skip safe return-target selection.

### 5. Reaching the last-known tile

During hidden-memory pursuit:

- Reuse a valid chase_segment_target.
- When the target is reached, calculate the next BFS step toward last_visible_tile.
- If the guard is already on last_visible_tile, allow _next_path_step() to return Vector2i(-1, -1).
- Leave the target invalid in that case.
- Keep the guard at the last-known tile until the configured timer expires.
- Do not begin returning merely because the last-known tile was reached.

### 6. Return phase

While returning == true:

- Keep state == State.CHASE.
- Do not increment memory_elapsed.
- Preserve return_waypoint_index.
- Use existing wall-safe return routing.
- Do not move directly through walls.
- Do not bypass _get_target_position() or _move_toward().
- Do not select a new patrol waypoint.

### 7. Return completion

When the guard reaches the stored patrol waypoint:

- Set state = State.PATROL.
- Set returning = false.
- Set memory_elapsed = 0.0.
- Set last_visible_tile = Vector2i(-1, -1).
- Set chase_segment_target = Vector2i(-1, -1).
- Preserve existing patrol progression.

### 8. Visibility restored during return

If visibility returns while returning == true:

- Cancel the return route.
- Set state = State.CHASE.
- Set returning = false.
- Set memory_elapsed = 0.0.
- Set last_visible_tile = _current_player_tile().
- Clear or recompute chase_segment_target.
- Resume BFS pursuit.
- Do not modify the waypoint list or order.

### 9. Level-load reset

When configure() runs, reset:

- state = State.PATROL
- returning = false
- memory_elapsed = 0.0
- last_visible_tile = Vector2i(-1, -1)
- chase_segment_target = Vector2i(-1, -1)

Preserve existing waypoint initialization, starting position, and current_waypoint_index behavior.

## Level requirements

- Levels 1–4 remain patrol-only.
- Levels 5–10 retain chase behavior.
- Preserve chase_enabled = level_number >= 5.
- Runtime memory duration increases by 0.1 seconds per level from Level 5 through Level 10.

## Documentation requirements

Update README.md so the chase section states:

- Levels 1–4 are patrol-only.
- Levels 5–10 use visibility-based chase.
- Visibility uses the existing detection distance and wall-only raycast.
- After losing line of sight, the guard remains in State.CHASE.
- It pursues the tile recorded by _current_player_tile() during the last visible update.
- Memory duration is level-scaled:
  - Level 5: 0.5 seconds
  - Level 6: 0.6 seconds
  - Level 7: 0.7 seconds
  - Level 8: 0.8 seconds
  - Level 9: 0.9 seconds
  - Level 10: 1.0 second
- The guard begins returning on the first physics update where accumulated hidden time reaches or exceeds that level’s duration.
- Regaining visibility resets the timer and resumes pursuit.
- Remove the old one-second description completely.
- Do not change unrelated level metrics or gameplay documentation.

## Testing requirements

Inspect tools/smoke_test.gd before editing it. Preserve all existing tests.

Add deterministic tests for:

- Levels 1–4 having chase_enabled == false.
- Levels 5–10 having chase_enabled == true.
- A configured chase guard starting in State.PATROL.
- memory_elapsed == 0.0 after configuration.
- _get_chase_memory_seconds() returning 0.5, 0.6, 0.7, 0.8, 0.9, and 1.0 for Levels 5–10.
- No immediate return after losing visibility.
- Continued chase before each level’s configured threshold.
- Return beginning when memory_elapsed >= _get_chase_memory_seconds().
- memory_elapsed stopping once return begins.
- Reaching the last-known tile not causing early return.
- Visibility recovery before timeout.
- Visibility recovery during return.
- Return completion restoring patrol.
- Return completion clearing chase-memory fields.
- configure() resetting chase-memory fields.

Tests must exercise production guard logic where practical.

Tests may use deterministic scene setup, controlled positions, and existing guard methods. Do not add a new gameplay state or test-only runtime system. Do not require display or keyboard input.

If complete raycast-driven testing is impractical within the existing smoke-test architecture, add the strongest deterministic state-transition coverage possible and report the remaining manual checks.

## Verification

Run:

1. The existing smoke test.
2. --check-only for every modified GDScript file.
3. Headless project startup if Godot is available.

If Godot is unavailable:

- Do not claim runtime tests passed.
- Perform all available static checks.
- Clearly report the unavailable runtime verification.

## Completion criteria

The task is complete only when:

- Levels 5–10 use the runtime helper for memory durations from 0.5 through 1.0 seconds.
- The guard does not return immediately after losing visibility.
- Return movement remains wall-safe and uses existing routing.
- Regaining visibility cancels return and resumes chase.
- Levels 1–4 remain patrol-only.
- Existing movement, collision, patrol, campaign, timer, UI, and result behavior remain unchanged.
- README.md matches the implementation.
- Existing and new tests pass if Godot is available.
- If Godot is unavailable, static verification is completed and the limitation is reported.
- Only scripts/guard.gd, tools/smoke_test.gd, and README.md are modified.

## Final response

Report:

- Files changed
- Implemented behavior
- Final memory duration for each chase-enabled level
- Verification results
- Unavailable checks
- Remaining manual playtest recommendations
