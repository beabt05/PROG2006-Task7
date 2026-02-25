# AI Usage Report

## Environment and Setup
- AI assistant used: Codex (terminal-based coding agent).
- Workspace: local repo at `/home/beabt/task07`.
- Primary workflow: inspect code with `rg`/`sed`, apply targeted patches, then validate with `cabal build`.
- Constraint: sandbox prevented writing Cabal logs under `/home/beabt/.cabal/logs`, so validation was run with local redirection and workspace-local build artifacts.

## Where AI Was Helpful
- Fast structural refactor:
  - split responsibilities into explicit modules:
    - `State` for world lifecycle/state transitions
    - `Logic` for tick simulation
    - `Render` for terminal UI
    - `SinglePlayer` and `Multiplayer` for mode-specific outcome rules
- Consistency updates:
  - aligned module imports/exports and `snake-game.cabal` `other-modules`.
  - kept `Main` focused on top-level orchestration.
- Documentation acceleration:
  - generated and refined doctest examples and concise algorithm comments.
  - expanded specification sections quickly while keeping them grounded in implementation.

## Where AI Was Not Helpful / Needed Manual Corrections
- AI attempted a normal `cabal build`, which compiled but failed at final log write due to sandbox permissions.
  - Manual adjustment was needed to run build checks with output redirected to a writable path.
- Doctest design required manual judgment:
  - deciding practical scope for examples and choosing deterministic cases (especially for RNG-related helpers).

## Prompt/Trace Documentation Decision
- Full prompt transcript is not included.
- Reason: this document focuses on engineering outcomes, tradeoffs, and failures rather than chat history.
- Reproducibility is preserved through:
  - source history (module/file changes),
  - explicit build commands,
  - doctest examples embedded beside pure functions.

## Net Result
- AI materially improved implementation speed and structural quality.
- Human oversight was still required for requirement changes, sandbox constraints, and quality control of tests/docs.
