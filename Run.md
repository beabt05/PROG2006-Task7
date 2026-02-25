# Run Instructions

## Prerequisites
- GHC installed (tested with GHC 9.6.7)

## Build
From the project root:

```bash
ghc --make app/Main.hs -isrc -o snake-game
```

## Run

```bash
./snake-game
```

## Controls
- Menu:
  - `1` = Single-player
  - `2` = Two-player
  - `q` = Quit
- In game:
  - Player 1: `W`, `A`, `S`, `D`
  - Player 2: Arrow keys
- Game over:
  - `r` = Restart
  - `m` = Back to menu
  - `q` = Quit

## Notes
- Grid size is `40x40`.
- Arena wraps at all edges.
- If you are in a non-interactive shell, keyboard input may not work as expected.
