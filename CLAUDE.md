# Rules for working on this game

The user has tried building Roblox games with AI before. Each time the result looked
AI-made, the balance broke, and fixes broke other things. These rules exist to stop that.

## Scope

- `docs/DESIGN.md` is the source of truth. A feature that is not in it does not get built.
  If a change seems needed, propose the edit to DESIGN.md first and wait for the user.
- The user decides what the game is (theme, names, what is scary, what is fun).
  Claude proposes options and says what is easy or hard; it does not decide taste.
- Build in the stages listed in DESIGN.md. Do not start the next stage before the user
  has played the current one in Studio.

## No AI look

- No emoji anywhere, in code, UI or docs shown in game.
- No on-screen sentences. On-screen text is limited to numbers, floor labels and key hints.
- No icons drawn by Claude. The user supplies icons; leave a clear slot instead.
- On-screen language is English; Korean comes from Roblox automatic translation.
- Do not invent extra content (items, lore, notes, monsters) to fill the game.

## Changing code

- One fix or feature per commit, so any change can be reverted alone.
- Fix only what was reported. If the report is vague, ask where and what happened
  (a screenshot and "where, what I did, what happened") before changing anything.
- For a bug in the pure rules (`src/shared`), add a test that fails first, then fix.
- All tunable numbers live in `src/shared/Config.luau`. No gameplay numbers elsewhere.
- Rules that need no Roblox API go in `src/shared` as pure modules and get tests.
  Roblox glue (parts, lights, camera, input) stays thin and calls those modules.
- Fonts: GothamBlack for numbers painted in the world, GothamMedium for phone UI. Nothing else.

## Checks before every commit

```sh
cargo build --release --manifest-path tools/luaurun/Cargo.toml   # once
R=tools/luaurun/target/release/luaurun
$R src/shared/*.luau src/server/*.luau src/client/*.luau         # compiles
$R --run tests/run.luau                                          # rules tests
rojo build default.project.json -o Stairwell.rbxlx               # place file the user opens
```

Commit the rebuilt `Stairwell.rbxlx` with the source so the user can open it in Studio.

## What Claude cannot check

Claude cannot run Studio or see the 3D game. Anything about look, feel, light, sound
or scariness is unverified until the user plays it. Say so plainly in each report.
