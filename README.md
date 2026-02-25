# Snake Game (Haskell)

Classic Snake implemented in Haskell with single-player and two-player modes.

## Features
- 40x40 wrapping arena
- Continuous snake movement
- Single-player and two-player modes
- Shared food with timed spawn/despawn
- Score and high score tracking
- Game over + restart/menu flow
- Modular architecture (state, logic, rendering, mode rules)

## Controls
- Menu:
  - `1` single-player
  - `2` two-player
  - `q` quit
- In game:
  - Player 1: `WASD` (arrow keys also work in single-player)
  - Player 2: arrow keys
- Game over:
  - `r` restart
  - `m` menu
  - `q` quit

## Build

Using GHC directly:

```bash
ghc --make app/Main.hs -isrc -o snake-game
```

(If your environment allows network access and package index resolution, you can also use Cabal.)

## Run

```bash
./snake-game
```

## Spec
Detailed gameplay logic, including food appear/disappear policy, is in `SPEC.md`.

## Project Structure
- `app/Main.hs`: top-level setup and game loop orchestration.
- `src/State.hs`: world initialization and mode-based restart transitions.
- `src/Logic.hs`: per-tick simulation (movement, food, score, transitions).
- `src/SinglePlayer.hs`: single-player outcome rules.
- `src/Multiplayer.hs`: multiplayer outcome rules.
- `src/Render.hs`: terminal UI rendering.
- `src/Input.hs`: keyboard-to-action translation.
- `src/Types.hs`: shared data model and constants.

## AI Notes
- AI setup and usage report is documented in `AI.md`.

## Doctests
- Pure-function examples are embedded as Haddock doctests (`>>>`) in source modules.
- Run with a local doctest toolchain, for example:
```bash
doctest -isrc src/*.hs
```
