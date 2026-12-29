# MANSOURI CITY — VALORIA

A third-person 3D city exploration game made with Godot 3.6.3 for Windows 10/11 x64.

## Current playable milestone

- KAYZER VEX third-person character with walking, running, jumping and mouse camera.
- WESTSIDE starter district plus four surrounding district blocks: HIGH HILLS, DOWNTOWN, INDUSTRIAL PORT and SUNSET BEACH.
- Procedurally assembled buildings, roads, sidewalks, street props and a football field.
- Moving ambient traffic: 10 cars with simple looping lane movement.
- 18 pedestrian NPCs walking along the sidewalks.
- Animated red/green traffic signal props.
- Compatibility renderer (GLES2) for older Windows PCs.

## Controls

| Key | Action |
|---|---|
| WASD / Arrow keys | Move |
| Shift | Run |
| Space | Jump |
| Mouse | Look |
| Escape | Release mouse |

Click the game window to capture the mouse again.

## Windows build

The GitHub Actions workflow exports a Windows x64 executable and uploads a ZIP containing `MANSOURI_CITY.exe`.

Download the latest successful ZIP from **Actions → Build and test Windows game → latest run → Artifacts → MANSOURI-CITY-Windows**. CI validates the source in headless mode, then starts the actual graphical project under Xvfb with Mesa software OpenGL before checking the exported Windows PE architecture, embedded game data, ZIP contents and launcher files. This catches scene, script and renderer startup failures that a headless-only test cannot catch. It is still not a substitute for testing the Windows executable on a real PC with its graphics driver. A tagged version (`v*`) also publishes a GitHub Release.

## Run from source

1. Install Godot 3.6.3 Standard.
2. Import this folder in Godot.
3. Press F5.

## Project status

This is an evolving early open-world prototype. The current districts are compact procedural blockouts and the traffic/pedestrian systems are lightweight ambient simulations. This is not a finished AAA game and does not contain GTA maps, characters, logos or proprietary assets.


The CI graphical smoke test uses Mesa software rendering in a virtual display; this supplements, but does not replace, a real Windows hardware test.
