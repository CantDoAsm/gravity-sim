
# Gravity Simulator

A simple gravity simulator written in Odin

## QuickStart

This projects requires the [Odin programming language](https://github.com/odin-lang/odin) to be installed.

```Bourne Shell
git clone https://github.com/CantDoAsm/gravity-sim
cd gravity-sim/src
odin run .
```

## Controls

|    Key     |                          Action                           |
| :--------: | :-------------------------------------------------------: |
|   Space    |               Start or stop the simulation                |
|   Escape   | Pause the simulation; in the particle prompt, cancel or finish with defaults |
|   Enter    | Select the highlighted menu item or confirm the current particle field |
| Mouse click | Start creating a particle at the clicked position |
|  Up/Down   | Navigate menus; move the camera up/down during simulation |
| Left/Right |                Move the camera left/right                 |
|     A      |                          Zoom in                          |
|     S      |                         Zoom out                          |
|     Q      |         Increase the simulation time-scale value          |
|     W      |         Decrease the simulation time-scale value          |
|     Z      |              Increase camera movement speed               |
|     X      |              Decrease camera movement speed               |
|     F3     |                    Toggle The Info HUD                    |

In the particle prompt, enter a positive radius and mass, then RGB color values
separated by spaces (each from 0 to 255), followed by `vel.x` and `vel.y`.
Press Enter to confirm each field. Invalid input characters are ignored. The
particle is added when `vel.y` is confirmed; Escape cancels until both radius
and mass are set, then adds the particle with any unfinished fields left at
their defaults (zero velocity and gray color).

While paused, choose **Save simulation** to save the current particles in
`saves/`. Choose an existing save to overwrite it, or choose **Create new file**
and enter a name; the `.grav` extension is added automatically. From the main
menu, choose **Load from save** to load a saved particle set. Save files store
particle positions, velocities, masses, radii, and colors.
