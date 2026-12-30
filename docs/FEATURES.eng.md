# CSOL Idle Plugin v35 · Feature reference

[README](../README.md)

## Binding and input

| Control | Behavior and limits |
|---|---|
| Binding | The F7 shortcut records the window handle and process ID. Canceling preserves the old selection. The script checks the window about every 300 ms and clears a lost binding. |
| Keyboard fire | On by default. Left and right hold J and K respectively. Turn it off to send mouse button messages. Stop firing before switching input methods. |
| Right-button repeat | Off by default. Only secondary mouse fire repeats the down message every 200 ms. It pauses during reload. |
| Linked movement | On by default. After five posted key-down messages, the script attempts one mouse-move message. Movement, repeated downs, J/K and R count. Releases and physical input do not. |

Linked moves oscillate near the client center without moving the desktop pointer. Stop all, rebind or toggle the checkbox to reset the counter. Successful delivery does not guarantee an in-game response.

## Movement and turning

| Mode | Actions |
|---|---|
| Shuffle | The base pool contains strafe, jump crouch and WASD. Extra moves add a side peek, advance and retreat, and an observation pause. Each cycle draws without replacement and avoids an immediate repeat at the boundary. Pair it with either attack or run it alone. |
| Wide circle | Moves forward, turns right and fires. W is refreshed every 300 ms and released briefly every three seconds. Turn defaults to 15% and ranges from 5 to 100%. Lower values usually widen the circle. |
| Right turn | Uses Right Arrow with a 30% default duty cycle, adjustable from 10 to 100%. Up and Down shortcuts change it by 10 percentage points. |
| Strafe and jump | A/D alternates sides. Jump crouch also uses Space and Ctrl. The WASD loop travels in the order W, D, S, A. |
| Step and return | Moves forward, steps back and turns right. Shared step time accepts whole milliseconds from 1 to 9999, default 80. The three extra moves cap it at 150, 240 and 180 ms respectively. |
| Look down and fire | Uses PageDown, L, V or N with secondary fire. Match the in-game look-down key. Auto-reload is disabled in this mode. |
| Solo circle | The P shortcut stops existing actions, enables keyboard fire, sets circle turn to 26% and starts a timed circle using the panel duration. Those settings persist after the run. |

## Three independent schedules

**Foreground visits** are enabled by default. After about five minutes of activity, the script waits for two idle seconds. It defers during reload, while finishing a cycle or with under eight seconds on the timer. It pauses background actions and focuses the game for about five seconds. The pointer sweeps horizontally and attempts a left-click about every 460 ms, even when background fire is secondary. It tries up to three times to restore focus. Interruption or failure can stop all actions.

The visit counter tracks completed automatic trips that switched windows, clicked and returned. Tests, visits starting in the game and failed returns do not count. Rebinding clears it. Stop all preserves it.

**Kill tracking** is on by default. Roughly once a second the script searches the top of the image for the left TOTAL KILL label and samples one to four digits. The right box shows the first valid value, then updates every five minutes. An asterisk marks a missed update. The previous value stays until a valid reading arrives. A threshold stop records the final value.

During activity, two consecutive readings at or above 5,000 trigger a stop if the second is at least the first. For example, 4999, 5000, 5002 stops at 5002. A failed read breaks the streak. Clearing the kill checkbox disables both sampling and the threshold stop.

**Stop timer** starts off. The field defaults to 30 minutes and accepts 1–1440. Start or reset counts from now. Canceling the timer leaves actions running. A movement cycle may finish first. Use Ctrl+Alt+F10 for an immediate stop.

## Reload and local data

Auto-reload starts off. By default it fires for eight seconds, pauses fire, taps R, waits three seconds and resumes. Select an interval from 2 to 60 seconds and a wait from 1 to 10 seconds. Manual reload uses the same wait.

Routine capture stays in memory. Only Ctrl+Alt+Y saves a HUD bitmap. The script does not upload it. Check for personal information before sharing. Closing the panel exits and attempts to release held keys.
