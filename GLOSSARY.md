# Ord

Tactical tile-based game where actors execute precomputed chains of actions across a navigation grid.

## Language

**Actor**:
A controllable entity on the map that plans and executes actions in response to commands.
_Avoid_: Unit, entity, character

**Tile**:
A discrete position on the navigation grid with terrain properties that govern how an actor traverses or interacts with it.
_Avoid_: Cell, point, tile index

**Action Chain**:
A deterministic, ordered sequence of steps planned upfront from a single player command and executed to completion.
_Avoid_: Path (when referring to planned behaviors rather than raw coordinates), state list

**Step**:
A single planned atomic item inside an action chain, targeting one tile with a specific behavior.
_Avoid_: State (for queued items), waypoint

**State**:
The active runtime behavior currently executing a single step for an actor.
_Avoid_: Step (for the active executor)
