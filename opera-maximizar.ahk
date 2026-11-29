#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent

; opera-maximizar.ahk
; Maximiza automaticamente janelas do Opera que ficam "quase tela cheia" sem
; estar maximizadas (caso típico: aba arrastada para outro monitor).
; Uma janela só é avaliada quando aparece pela primeira vez ou quando muda de
; monitor; restaurar ou redimensionar manualmente no mesmo monitor não é desfeito.

; Coordenadas reais mesmo com escalas (DPI) diferentes entre monitores
DllCall("SetThreadDpiAwarenessContext", "ptr", -4, "ptr")

PROCESSOS := Map("opera.exe", true)  ; executáveis monitorados (nomes em minúsculas)
LIMIAR := 0.90                       ; largura E altura >= 90% da área útil do monitor
INTERVALO := 200                     ; ms entre verificações

ultimoMonitor := Map()               ; hwnd -> monitor em que a janela foi vista por último

SetTimer(Verificar, INTERVALO)
SetTimer(Limpar, 60000)

Verificar() {
    hwnd := WinExist("A")
    if !hwnd
        return
    try {
        if !PROCESSOS.Has(StrLower(WinGetProcessName(hwnd)))
            return
        estado := WinGetMinMax(hwnd)          ; 1 = maximizada, 0 = normal, -1 = minimizada
        if (estado = -1)
            return
        if !(WinGetStyle(hwnd) & 0x40000)     ; sem borda redimensionável = tela cheia (F11/vídeo): não mexer
            return
        if GetKeyState("LButton", "P")        ; arraste em andamento: esperar soltar
            return
        WinGetPos(&x, &y, &w, &h, hwnd)
    } catch
        return

    m := MonitorDoPonto(x + w // 2, y + h // 2)
    if !m
        return
    if (ultimoMonitor.Has(hwnd) && ultimoMonitor[hwnd] = m)
        return                                ; mesma janela, mesmo monitor: nada a fazer
    ultimoMonitor[hwnd] := m

    if (estado = 0) {
        MonitorGetWorkArea(m, &l, &t, &r, &b)
        if (w >= (r - l) * LIMIAR && h >= (b - t) * LIMIAR)
            WinMaximize(hwnd)
    }
}

MonitorDoPonto(px, py) {
    Loop MonitorGetCount() {
        MonitorGetWorkArea(A_Index, &l, &t, &r, &b)
        if (px >= l && px < r && py >= t && py < b)
            return A_Index
    }
    return 0
}

Limpar() {
    fechadas := []
    for h in ultimoMonitor
        if !WinExist(h)
            fechadas.Push(h)
    for h in fechadas
        ultimoMonitor.Delete(h)
}
