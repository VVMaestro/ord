# 0002 — Global EventBus Autoload for Cross-System Facts

---
status: accepted
---

We introduce a single Godot Autoload node (`EventBus`) exposing statically declared, typed `signal`s and typed `emit_*` wrapper methods for cross-system domain **facts** only, and break the `NavTileMap` ↔ `StateCoreEntity` dependency cycle by extracting input/preview coordination into `PlayerController` and path rendering into `PathPreview`.

## Considered Options

- **Facts + commands (`*_requested`) on `EventBus`**: Convenient for firing actions without references, but obscures command ownership, risks duplicate handlers on a broadcast channel, and turns explicit control flow into implicit global dispatch. Kept `EventBus` strictly for facts in past tense; commands stay direct method calls on the owning object (e.g. `active_actor.command_move_to(tile)`).
- **Scene-local EventBus node passed via `@export`**: Preserves per-scene isolation, but replaces existing `@export` wiring with `@export var event_bus` on every node and breaks down as soon as `Actor`s or HUD elements are spawned dynamically.
- **Dynamic runtime event registration (`register("name")` / `add_user_signal` / `Dictionary[StringName, Callable]`)**: Keeps the bus agnostic of concrete events, but forfeits GDScript compile-time validation, introduces `_ready()` registration-order races, and duplicates Godot's native signal system.
- **Direct `EventBus.<signal>.emit(...)` without wrapper methods**: Slightly less boilerplate, but Godot 4's `Signal.emit(...)` is variadic and bypasses GDScript's strict `unsafe_call_argument` checks configured in `project.godot`. Typed `emit_*` wrappers restore compile-time argument checking and provide a single hook for debug tracing.
- **Multiple domain buses (`MapEvents`, `ActorEvents`, `PreviewEvents`) upfront**: Premature at the current scale (< 10 cross-system signals); logical sections inside one `EventBus` keep discovery simple and can be split cleanly if signal count grows past ~25–30.
- **Keep `NavTileMap` subscribed to `EventBus` while retaining `core_entity` / `a_star_grid` for preview rendering**: Only removes one side of the cycle and leaves `NavTileMap` querying `Actor` state and computing paths outside `ActionPlanner`. Moving routing to `PlayerController` and rendering to `PathPreview` decouples `NavTileMap` completely and exposes `preview_path_changed` and `active_actor_changed` for upcoming HUD elements.

## Consequences

- **Strict bus scope**: Only cross-system facts (map/cursor input, `Actor` selection and `Action Chain` lifecycle, path preview state) travel through `EventBus`. Component-internal signals (`State.state_ended`, `StateMachine` → `StateCoreEntity`) remain direct and local; duplicate local signals on `NavTileMap` and `StateCoreEntity` are removed so `EventBus` is the single source of truth.
- **Lifetime safety with `RefCounted` (ADR-0001)**: Because an Autoload outlives every scene, only `Node`-based objects may subscribe to `EventBus`, using named methods (never capturing lambdas) and disconnecting explicitly in `_exit_tree()`. `RefCounted` engine classes (`StateMachine`, `State`, `ActionPlanner`, `StateQueue`) never reference `EventBus`.
- **Zero-cycle scene wiring**: `NavTileMap` has no references to `StateCoreEntity`, `AStar`, or `Line2D`; `StateCoreEntity` has no reference to `NavTileMap`; `PlayerController` has no `@export` references to `StateCoreEntity` or `AStar` and receives its active `Actor` strictly via `EventBus.active_actor_changed(actor)` (supporting `null` for enemy turns or cleared selection).
- **Scene bootstrap order**: In v1 (before a `TurnManager` / `SelectionManager` exists), `Main._ready()` emits the initial `EventBus.emit_active_actor_changed(initial_actor)`. Relying on Godot's bottom-up `_ready()` order guarantees all child subscribers (`PlayerController`, `PathPreview`, future HUD) are connected before the initial fact is emitted.
