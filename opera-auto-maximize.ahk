#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent

; opera-auto-maximize.ahk
; Automatically maximizes Opera windows that end up "almost fullscreen" without
; being maximized (typical case: a tab dragged to another monitor).
; A window is only evaluated when it first appears or when it moves to another
; monitor; manually restoring or resizing it on the same monitor is not undone.

; Real coordinates even when monitors use different scaling (DPI)
DllCall("SetThreadDpiAwarenessContext", "ptr", -4, "ptr")

PROCESSES := Map("opera.exe", true)  ; monitored executables (lowercase names)
THRESHOLD := 0.90                    ; width AND height >= 90% of the monitor's work area
INTERVAL := 200                      ; ms between checks

lastMonitor := Map()                 ; hwnd -> monitor the window was last seen on

SetTimer(Check, INTERVAL)
SetTimer(Cleanup, 60000)

Check() {
    hwnd := WinExist("A")
    if !hwnd
        return
    try {
        if !PROCESSES.Has(StrLower(WinGetProcessName(hwnd)))
            return
        state := WinGetMinMax(hwnd)           ; 1 = maximized, 0 = normal, -1 = minimized
        if (state = -1)
            return
        if !(WinGetStyle(hwnd) & 0x40000)     ; no resizable border = fullscreen (F11/video): leave it alone
            return
        if GetKeyState("LButton", "P")        ; drag in progress: wait for release
            return
        WinGetPos(&x, &y, &w, &h, hwnd)
    } catch
        return

    m := MonitorAtPoint(x + w // 2, y + h // 2)
    if !m
        return
    if (lastMonitor.Has(hwnd) && lastMonitor[hwnd] = m)
        return                                ; same window, same monitor: nothing to do
    lastMonitor[hwnd] := m

    if (state = 0) {
        MonitorGetWorkArea(m, &l, &t, &r, &b)
        if (w >= (r - l) * THRESHOLD && h >= (b - t) * THRESHOLD)
            WinMaximize(hwnd)
    }
}

MonitorAtPoint(px, py) {
    Loop MonitorGetCount() {
        MonitorGetWorkArea(A_Index, &l, &t, &r, &b)
        if (px >= l && px < r && py >= t && py < b)
            return A_Index
    }
    return 0
}

Cleanup() {
    closed := []
    for h in lastMonitor
        if !WinExist(h)
            closed.Push(h)
    for h in closed
        lastMonitor.Delete(h)
}
