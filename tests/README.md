# MasterBlaster Test Suite

Automated unit, gameplay simulation, and multi-peer loopback tests for MasterBlaster.

## Contents

- `test_common.bmx` — Shared assertion helpers and non-zero failure exit handling.
- `engine_harness.bmx` — Headless harness importing `source/game_globals.bmx`, `netgame_mock.bmx`, `Menu.bmx`, `game.bmx`, and `reg.bmx` without opening a GUI window or mutating asset/highscore files.
- `test_engine_gameplay.bmx` — Headless tests calling the real game engine functions:
  - Level generation (`Normal`, `Empty`, `Maze`), tile bitmasks (`GetMap`), and `BuildItem` slot wrapping up to `C_MaxItems - 1`.
  - Player registration (`Menu_AddPlayer` dedupe & 9-player cap), `SetupPlayers`, and `GAME_CleanUp` stat/round resets.
  - Player movement (`MovePlayer`), iron wall collision, and idle facing resets.
  - Normal & controller bombs (`TryToDropBomb`), kicking bombs (`TryToPushBomb` + `HandleMap`), wall pushing (`TryToPushWall`), and `IgniteBomb` explosions.
  - Power-ups (`CollectItem` for Fire, Speed clamping, Coins, Bag, Ghost vs. Alarm cutoff, team-aware Stop, Ankh revive), scoring (`PlayerShouldDie` kills/suicides/YinYang/Ghost), and arena shrinking (`ShrinkLevel`).
  - Config parsing (`findvalue#`, `ParseAdditional`) and highscore ranking (`HS_Insert`, `Reg_FormatString$`).
- `test_netgame_transport.bmx` — Unit and 3-peer (`Host` + 2 `Client`s) loopback tests for `source/netgame_mock.bmx` (ID assignment, broadcast vs. unicast, `101`/`102` disconnect events, `:port` override, and reconnect).
- `test_protocol_and_shop.bmx` — `Shop_Joiner` coin-pyramid regression (`0..50` coins), protocol wire encoding, and Wheel → Shop → Game → early `READY`/`GO` loopback flow.
- `test_network_real_handlers.bmx` — Unit and 2-peer loopback tests directly invoking `NET_Broadcast`, `NET_Listen`, `HandleInput`, `Menu_AddPlayer`, and `SetupPlayers` end-to-end.
- `run_tests.sh` — Builds and runs all static, unit, engine, and loopback integration tests cleanly.

## Running

```bash
./tests/run_tests.sh
```

To also verify that the full GUI application compiles:

```bash
./tests/run_tests.sh --with-app
```

If `bmk` is not on your `PATH`, pass it via `BMK`:

```bash
BMK=/path/to/BlitzMax/bin/bmk ./tests/run_tests.sh
```
