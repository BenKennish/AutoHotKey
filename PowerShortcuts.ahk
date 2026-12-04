#Requires AutoHotkey v2.0
#SingleInstance Force

; good night icon
TraySetIcon("shell32.dll", 26)

; so that MouseGetPos and ToolTip coordinates are relative to the screen, not the active window
CoordMode "Mouse", "Screen"
CoordMode "ToolTip", "Screen"

; display a notification near the mouse cursor for a short time (ms)
Toast(message, ms := 1000)
{
    MouseGetPos &mx, &my

    ToolTip message, mx + 30, my

    ; set a timer to call ToolTip again with no args - clears the currently displayed tooltip
    SetTimer ToolTip, -1450

    Sleep 1500
}

; --- Hotkeys ---
; Ctrl+Alt+D  -> display off
; Ctrl+Alt+S  -> sleep
; Ctrl+Alt+P  -> Print Screen

; --- 1) Turn display off
^!d::
{
    ; constants
    HWND_BROADCAST := 0xFFFF
    WM_SYSCOMMAND := 0x0112
    SC_MONITORPOWER := 0xF170

    Toast "Turning off display..."

    ; lParam: 2 = power off, 1 = low power, -1 = on
    ; Use PostMessage so the call returns immediately

    DllCall("PostMessageW"
        , "Ptr", HWND_BROADCAST
        , "UInt", WM_SYSCOMMAND
        , "Ptr", SC_MONITORPOWER
        , "Ptr", 2)

}

; --- 2) Send computer to sleep ---
^!s::
{
    Toast "Sleeping..."

    ; SetSuspendState(hibernate, forceCritical, disableWakeEvent)
    ; Use 0,0,0 to request regular sleep (not hibernate)
    DllCall("PowrProf\SetSuspendState", "Int", 0, "Int", 0, "Int", 0)

}

; --- 3) Send computer into hibernation ---
^!h::
{
    Toast "Hibernating..."

    ; SetSuspendState(hibernate, forceCritical, disableWakeEvent)
    ; Use 1,0,0 to request hibernation
    DllCall("PowrProf\SetSuspendState", "Int", 1, "Int", 0, "Int", 0)

}

; --- 4) Perform Print Screen ---
^!p::
{
    Send("{PrintScreen}")
}
