# Ord

Tactical tile-based game where actors execute precomputed chains of actions across a navigation grid.

## Language

**Actor**:
A controllable entity on the map that plans and executes actions in response to commands.
_Avoid_: Unit, entity, character

**Tile**:
A discrete grid position on the map.
_Avoid_: Cell, point, tile index

**Terrain**:
Solid physical map geometry occupying a tile that blocks movement and may carry traversal traits such as climbability.
_Avoid_: Obstacle tile, wall block, collision tile

**Navigable Tile**:
An empty tile adjacent to terrain that an actor can occupy and traverse; all other empty tiles are impassable air.
_Avoid_: Air path, walkable cell, free tile

**Action Chain**:
A deterministic, ordered sequence of steps planned upfront from a single player command and executed to completion.
_Avoid_: Path (when referring to planned behaviors rather than raw coordinates), state list

**Step**:
A single planned atomic item inside an action chain, targeting one tile with a specific behavior.
_Avoid_: State (for queued items), waypoint

**State**:
The active runtime behavior currently executing a single step for an actor.
_Avoid_: Step (for the active executor)
