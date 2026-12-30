# CSOL Idle Plugin v35 · User guide

[README](../README.md)

## 1. Install AutoHotkey v2 first

1. On Windows, open the [AutoHotkey website](https://www.autohotkey.com/), download **v2** and install it. If you only have v1, install v2 first. The runtime is not bundled.
2. Extract the ZIP to a writable folder. Exit older scripts and double-click `CSOL-Idle-Plugin-v35.en.ahk`. If prompted, choose AutoHotkey v2. The panel should appear.
3. Both languages use the same global shortcuts. To switch languages, press **Ctrl+Alt+F10**, close the old panel and open the other script.

## 2. Bind and verify

1. Test only where automation is allowed. Clear **Focus every 5 min** to avoid unexpected visits. Use a window with the top scoreboard visible.
2. Focus the actual game and press Ctrl+Alt+F7. Verify the title, process and PID before choosing Yes. Avoid binding a launcher, chat or the panel.
3. Map J to primary fire and K to secondary. Check WASD, Space, Ctrl, Right Arrow, R and look down. Disable Keyboard fire to use background mouse button messages.
4. Press Ctrl+Alt+F5 and check the ammunition counter. Stop with Ctrl+Alt+F10. Test Ctrl+Alt+M separately. Once both work, try Ctrl+Alt+G or H.
5. Enter 1 minute and click Start / Reset timer. Verify the countdown and stop. Typing a duration alone does not start it.

## 3. All shortcuts

| Shortcut | Action |
|---|---|
| `Ctrl+Alt+F7` | Confirm and bind the active game window. |
| `Ctrl+Alt+F10` | Stop all, cancel the timer and pending visit, and release held keys. |
| `Ctrl+Alt+M` | Toggle shuffled movement without starting fire. |
| `Ctrl+Alt+G` | Shuffle with primary fire. |
| `Ctrl+Alt+H` | Shuffle with secondary fire. |
| `Ctrl+Alt+F1` | Briefly release and reapply W during a wide circle. |
| `Ctrl+Alt+F2` | Toggle wide circle with primary fire. |
| `Ctrl+Alt+F3` | Toggle A/D jump crouch. |
| `Ctrl+Alt+F4` | Toggle the W, D, S, A loop. |
| `Ctrl+Alt+F5` | Toggle primary hold. |
| `Ctrl+Alt+F6` | Toggle A/D strafe. |
| `Ctrl+Alt+F8` | Toggle secondary hold. |
| `Ctrl+Alt+F9` | Toggle right turn. |
| `Ctrl+Alt+F11` | Toggle step, return and turn. |
| `Ctrl+Alt+Up` | Increase right-turn duty by 10 points. |
| `Ctrl+Alt+Down` | Decrease right-turn duty by 10 points. |
| `Ctrl+Alt+B` | Toggle look down with secondary fire. |
| `Ctrl+Alt+R` | Reload once. |
| `Ctrl+Alt+P` | Start or stop a timed solo circle. |
| `Ctrl+Alt+T` | Test a foreground visit with real left-clicks. |
| `Ctrl+Alt+Y` | Save the HUD strip with the bound game in front. |

## 4. Common tasks

**Monitor only.** Bind the game and enable the kill checkbox. Leave movement off. The left box should follow the game and the right shows a timestamped sample. Stop any actions if the values disagree.

**Change modes.** A second press may finish the current pass. To change immediately, stop all, start the next mode and reset the timer if needed. Stop firing before changing keyboard mode.

**Reload.** Pick a fire interval and wait, then enable auto-reload. Increase the wait if fire resumes too soon. Clearing the box cancels future scheduled reloads.

**Test focus switching.** Close menus, shops and chat. Switch to another ordinary window, press Ctrl+Alt+T and release all controls. The test attempts to focus the game, move the pointer, left-click repeatedly and return. A pending test expires after about 30 seconds. It works even with automatic visits disabled and does not increment the visit count.

## 5. Troubleshooting and exit

| Symptom | What to check |
|---|---| 
| On but no action | Verify binding and key mappings. Compare a short foreground test with a background test. Some clients reject background messages. |
| Minimized, capture failed or black frame | Restore the game, uncover the top of the window and check it in front. |
| No HUD title or unclear digits | Show the full left TOTAL KILL label. Use Ctrl+Alt+Y and inspect TOTAL_KILL_date_time.bmp beside the script. Resolution, scaling and fonts can affect recognition. |
| Focus not restored | Check that the original window still exists. A third window taking focus can interrupt the visit. Press Ctrl+Alt+F10 and return manually. |
| Key still held | Keep the game open, retry Ctrl+Alt+F10 and check held keys before exiting. |

To exit, press Ctrl+Alt+F10 and close the panel. Stop all leaves the binding and monitoring in place. Clear the kill checkbox or exit to stop capture.
