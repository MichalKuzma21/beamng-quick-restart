# Texts for the BeamNG repository page (copy & paste)

## Title
Quick Restart - one-key challenge restart

## Tagline
Restart any mission or challenge with a single key - no menus, no Start button.

## Version
1.0.0

## Description (Overview)

Tired of clicking through menus every time you want another try at a challenge?
**Quick Restart** puts a full restart on one key, button or wheel input.

**What it does**
- Uses the game's own *Restart Mission* action: your car and the opponents are back at the
  start in under a second, the mission is not reloaded.
- If a mission does not support that, it restarts the mission with the same settings
  (same vehicle and options) and a short fade instead.
- Presses **Start** on the start screen for you, and makes sure the screen never stays black.

**How to use**
1. Install the mod.
2. Open *Options → Controls*, search for **"Quick Restart: restart challenge"** and bind it
   to any key, gamepad button or wheel button.
3. In any mission or challenge press the key - you are back at the start, ready to go.

Works with time trials, AI races, drift and delivery challenges.
Tested with BeamNG.drive 0.40.

**For modders**
`quickRestart.restart()` (or `quickRestart.restart("fast")`) can be called from other Lua mods.
