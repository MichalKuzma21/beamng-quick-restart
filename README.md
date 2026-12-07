# Quick Restart for BeamNG.drive

![Quick Restart in the Slippery Drift (short) challenge](docs/demo.gif)

***Drift. Crash. Repeat. Now faster.***

Restart the current mission / challenge with **one key** — no menus, no "Start" button.

1. Uses the game's own **Restart Mission** action (the one in the challenge radial menu):
   the car and the opponents go back to the start in under a second, the mission is not reloaded.
2. If a mission does not support that, it restarts the mission with the same settings and a
   short fade.
3. Presses **Start** on the start screen for you (and makes sure the screen never stays black).

Tested with BeamNG.drive 0.40 (time trials, AI races, delivery and drift challenges).

## Install

Download `quick_restart_mk.zip` from the latest release and put it into
`%LOCALAPPDATA%\BeamNG\BeamNG.drive\current\mods\`, start the game, then bind
**Options → Controls → Gameplay → "Quick Restart: restart challenge"** to any key, button or wheel.

## For other mods

```lua
quickRestart.restart()          -- quick (default)
quickRestart.restart("fast")    -- full restart with a short fade
```

## Build

Every push is checked and packaged by GitHub Actions; pushing a `v<VERSION>` tag publishes a
release with the zip. Locally: `./make-zip.sh` → `dist/quick_restart_mk.zip`.

## License

MIT, see `LICENSE`.
