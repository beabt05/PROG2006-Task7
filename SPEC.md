# Snake Game Specification

## Functional Requirements

### Grid and Movement
- Grid size is fixed at `40 x 40`.
- World wrapping is enabled on both axes.
  - Moving right from `x = 39` wraps to `x = 0`.
  - Moving left from `x = 0` wraps to `x = 39`.
  - Moving down from `y = 39` wraps to `y = 0`.
  - Moving up from `y = 0` wraps to `y = 39`.
- Snake movement is continuous at one cell per tick.
- Opposite-direction turns are rejected (no immediate 180-degree reversal).

### Food / Coin Logic
- There is at most one food item on the board at a time.
- Food lifecycle:
  - After food is eaten, there is a `20 tick` cooldown (`NoFood 20`).
  - After cooldown reaches zero, food spawns at a random empty cell.
  - Spawned food remains visible for `120 ticks`.
  - If not eaten before timeout, food despawns and cooldown resets to `20`.
- Random position generation:
  - Uses deterministic LCG RNG with seed stored in world state.
  - Candidate cells occupied by any snake segment are rejected.
  - If repeated random attempts fail, first available empty cell is used.
  - If no empty cell exists, no food is spawned.

### Scoring and Growth
- Eating food increases snake score by `+1`.
- Eating food increases snake length by exactly `+1` segment.
- High score persists across rounds for the lifetime of the process.

### Single-Player Mode
- One snake is active, initial length is 3.
- Controls: `WASD` (arrow keys also accepted for player 1).
- Loss condition: self-collision.
- On game over, restart (`r`) and return-to-menu (`m`) are available.

### Two-Player Mode
- Two snakes are active and share the same food entity.
- Controls:
  - Player 1: `WASD`
  - Player 2: arrow keys
- Rendering glyphs:
  - Player 1: head `O`, body `o`
  - Player 2: head `X`, body `x`
- Loss conditions per player:
  - self-collision
  - head collision with any segment of opponent
- Outcome rules:
  - exactly one dead -> other player wins
  - both dead on same tick -> draw

### Rendering and UI
- Terminal rendering includes:
  - score HUD
  - border
  - full `40x40` arena
- Menu supports:
  - `1` single-player
  - `2` two-player
  - `q` quit

## Non-Functional Requirements
- Determinism:
  - Given identical initial seed and input sequence, pure simulation state transitions are deterministic.
- Modularity:
  - State lifecycle, simulation logic, rendering, and input handling are implemented in separate modules.
  - Single-player and multiplayer win/loss rules are isolated in dedicated modules.
- Maintainability:
  - Key algorithms (movement/wrapping, food spawn policy, outcome resolution) are documented inline.
  - Pure functions include doctest examples.
- Performance:
  - Per-tick logic is bounded for a `40x40` board and uses set/map structures for occupancy/render composition.
