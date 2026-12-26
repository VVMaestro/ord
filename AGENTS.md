# AGENTS.md

## Project
- Godot project, not a package-manager repo; there are no discovered test, lint, formatter, CI, or task-runner configs (`res://tests/` does not exist).
- `project.godot` targets Godot `4.8` (`config/features`) with Forward Plus and runs `res://main.tscn`; default canvas texture filter is Nearest (pixel art).
- Prefer the Godot editor for scene/resource/project edits when possible; if editing `.tscn`/`.tres` manually, keep `uid://`, `unique_id`, and `ExtResource` references stable.
- `.gitattributes` normalizes text files to LF.

## Code Style
- Keep code self-documenting by extracting logical phases or non-obvious blocks into small, clearly named helper functions instead of writing explanatory comments. Reserve comments strictly for non-obvious invariants or external constraints that cannot be expressed in code.

## Godot AI MCP
- `addons/godot_ai/` is the Godot AI editor plugin (MCP server, `godot-ai` tools); it is enabled in `[editor_plugins]` and registers the `_mcp_game_helper` autoload in `project.godot`.
- With the editor open, prefer the `godot-ai` MCP tools for scene/node/script edits, running the game, and reading editor/game logs; `script_create`/`script_patch` return GDScript diagnostics.
- Do not edit files under `addons/godot_ai/` unless the task is about the plugin itself.

## Commands
- Run the game with a Godot 4.8 binary from the repo root: `godot --path .`.
- Export uses preset `Windows Desktop` from `export_presets.cfg`; it writes `./Ord.exe`, embeds the PCK, and enables the console wrapper (`Ord.console.exe`).
- `.gitignore` ignores `.godot/`, `.vscode/`, `.idea/`, and `*.exe`; do not treat exported executables or the Godot import cache as source changes.

## Runtime Wiring
- `main.tscn` instantiates the `base` `TileMapLayer`, `Characters/Mo/Mo.tscn`, `Common/AStarGrid/a_star_grid.tscn` (`AStarGrid`), and a `Camera2D`.
- Node references are exported properties wired in `main.tscn`: `base.a_star_grid`/`base.core_entity`, `Mo.a_star_grid`/`Mo.tile_map`, `AStarGrid.tile_map`.
- `base` uses `Common/nav_tile_map.gd` (`NavTileMap`); it routes `_input` through `Common/input_event_processor.gd` (strategies keyed by `InputEvent` class name), draws the preview path `Line2D` while `Mo` is `IDLE`, syncs `nav_line` clearing/redrawing with `chain_started`/`chain_finished`, and emits `entered_map`, `entered_tile`, `exit_map`, `clicked_tile`.
- Click-to-move flows from `NavTileMap.clicked_tile` -> `StateCoreEntity.command_move_to()` -> `ActionPlanner.plan_move()` -> `StateMachine.run_chain()`.

## State Machine
- Core classes are in `Common/StateMachine/`: `StateCoreEntity` (`CharacterBody2D` base for actors) plus `RefCounted` engine classes `StateMachine`, `StateFactory`, `StateQueue`, `StateStep`, `State`, and `ActionPlanner`.
- `Mo.tscn` uses `Characters/Mo/Scripts/mo_controller.gd`; `MoController extends StateCoreEntity`, and `StateCoreEntity._ready()` wires `ActionPlanner`, `StateMachine`, and `tile_map.clicked_tile`. `StateCoreEntity` expects `AnimationPlayer` and `Sprite2D` children.
- New states extend `State` (or `MoveState` in `Characters/Mo/Scripts/States/SuperStates/`), need a `class_name`, a `_init(core_entity, state_step)`-compatible constructor, both `get_state_name()` and `static get_static_state_name()` returning a `StatesConstants.State` value from `constants/states_constants.gd`, and must be added to `MoController.get_states()`, or `StateFactory` cannot resolve them.
- `StateMachine` owns `StateFactory` and `StateQueue`, instantiates each `State` from its queued `StateStep` on activation, advances on `State.state_ended`, and returns to `IDLE` when the queue drains. States reach the actor via `entity` and their target via `step`.
- Animation names are mapped in `StatesConstants.ANIM`; `CLIMB` currently reuses the `hit` animation.

## Navigation And Tiles
- `Common/AStarGrid/a_star.gd` (`AStar`) builds an `AStarGrid2D` from the exported `tile_map` and marks cells solid when their tile type is `TilemapConstants.TileType.OBST` (including empty cells in the used rect).
- Tile types are an int enum in `constants/tilemap_constants.gd` (`OBST = 0`, `PATH = 1`, `CLIMB = 2`), read from custom data key `TILE_TYPE_KEY = "type"`; the `type` layer in `Environment/Fields/fields_tile_set.tres` is an int layer, so keep enum order and tileset values in sync.
- `ActionPlanner._resolve_tile_step()` maps tile metadata (`PATH` -> `RUN`, `CLIMB` -> `CLIMB`, `OBST` -> abort) into `StateStep`s upfront before execution.
- `Environment/Forest/` and `Environment/Tiled/` (Tiled `.tmx`/`.tsx` sources) are not used by `main.tscn`.

## Assets
- Aseprite `.import` files reference source `.aseprite` paths that are not present in the repo; available source assets are the checked-in PNGs plus Mo sprite JSON frame data.
- `docs/a_star_improvements.md` holds notes on path smoothing ideas.

## Agent skills

### Issue tracker

Issues and specs are tracked in GitHub Issues for `VVMaestro/ord` via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Uses the default five canonical triage labels (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). See `docs/agents/triage-labels.md`.

### Domain docs

Single-context layout (`GLOSSARY.md` and `docs/adr/` at the repo root). See `docs/agents/domain.md`.
