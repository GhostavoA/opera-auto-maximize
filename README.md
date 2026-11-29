# opera-auto-maximize

[AutoHotkey v2](https://www.autohotkey.com/) script for Windows that automatically maximizes the Opera window when a tab is dragged to another monitor.

Built for **Opera GX**, but it should work with the standard Opera browser as well, since both run as the same process (`opera.exe`).

Versão em português: branch [`pt-br`](https://github.com/GhostavoA/opera-auto-maximize/tree/pt-br).

## The problem

When you drag a tab out of a maximized Opera window onto another monitor, the new window inherits the size of the source window: it is as large as the screen (or nearly so), but **not maximized**. As a result:

- you have to maximize it manually every time;
- the window can cover the taskbar, including when the taskbar is set to auto-hide;
- the minimize, maximize and close buttons are not where you expect them.

Opera has no setting to change this behavior.

## What the script does

It runs in the background and, whenever an Opera window **appears** or **moves to another monitor**, checks whether it covers at least 90% of that monitor's work area without being maximized. If it does, the script maximizes it.

- It acts only after the mouse button is released, so it does not interfere with the drag.
- It leaves fullscreen alone (F11 or fullscreen video).
- Manually restoring or resizing a window on the same monitor is not undone.
- Windows smaller than the threshold are ignored.

## Requirements

- Windows 10 (version 1703 or later) or Windows 11
- AutoHotkey v2.0 or later
- Opera GX or Opera

## Installation

1. Install [AutoHotkey v2](https://www.autohotkey.com/).
2. Download `opera-auto-maximize.ahk`.
3. Double-click the file. An "H" icon appears in the system tray while the script is running.

**Start with Windows:** press `Win + R` → type `shell:startup` → put a shortcut to `opera-auto-maximize.ahk` in the folder that opens.

**Pause or exit:** right-click the tray icon → *Pause Script* or *Exit*.

## Configuration

Variables at the top of the file:

| Variable | Default | Purpose |
|---|---|---|
| `PROCESSES` | `opera.exe` | Monitored executables, in lowercase. Example with two: `Map("opera.exe", true, "chrome.exe", true)` |
| `THRESHOLD` | `0.90` | Minimum fraction of the monitor's work area (width and height) for a window to be maximized. Lower it (e.g. `0.5`) if you often drag tabs from a smaller monitor to a larger one. |
| `INTERVAL` | `200` | Interval between checks, in milliseconds. |

In principle it also works with other Chromium-based browsers (Chrome, Edge, Brave) if you add their executable to `PROCESSES`, but this has not been tested.

## How it works

1. Every `INTERVAL` ms, the script takes the active window and ignores it unless it belongs to a process in `PROCESSES`.
2. It skips the window if it is minimized, in fullscreen (no `WS_THICKFRAME` style), or if the left mouse button is held down.
3. It identifies the monitor from the window's center. If this is the first time the window is seen, or it has moved to another monitor since the last check, it evaluates it: normal state and size at least `THRESHOLD` of the work area → `WinMaximize`.
4. It remembers each window's monitor so it does not re-evaluate it needlessly; once a minute it drops entries for windows that have been closed.
5. The script declares itself *per-monitor DPI aware* (`SetThreadDpiAwarenessContext`) so sizes are compared correctly when monitors use different scaling.

Re-evaluating on monitor change also covers the case where the dragged tab is the only one in its window: Opera then moves the window itself (already restored) instead of creating a new one.

## Limitations

- Fullscreen detection relies on Chromium's behavior of removing the window's resizable border in that mode. If a future Opera version changes this, a fullscreen video could get maximized and drop out of fullscreen.
- A window you intentionally leave at 90% or more of the screen and move to another monitor will also be maximized.
- Only the active window is checked (a freshly dragged window is always active).

## License

[MIT](LICENSE)
