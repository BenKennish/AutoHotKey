#Requires AutoHotkey v2.0
#SingleInstance Force

; good night icon
TraySetIcon("shell32.dll", 26)

; --- Simple helpers ---
/*
Log(message)
{
    logPath := A_ScriptDir . "\power_shortcuts.log"
    ts := SubStr(A_Now, 1, 4) . "-" . SubStr(A_Now, 5, 2) . "-" . SubStr(A_Now, 7, 2)
    . " " . SubStr(A_Now, 9, 2) . ":" . SubStr(A_Now, 11, 2) . ":" . SubStr(A_Now, 13, 2)
    FileAppend("[" . ts . "] " . message . "`n", logPath)
}

Toast(message, ms := 700)
{
    ToolTip(message, 10, 10)
    Sleep(ms)
    ToolTip()
}
*/

; --- Hotkeys ---
; Ctrl+Alt+D  -> display off
; Ctrl+Alt+S  -> sleep
; Ctrl+Alt+P  -> Print Screen

; --- 1) Turn display off (broadcast WM_SYSCOMMAND SC_MONITORPOWER, 2) ---
^!d::
{
    ;Log("Hotkey: Ctrl+Alt+D -> display off requested")

    ; constants
    HWND_BROADCAST := 0xFFFF
    WM_SYSCOMMAND := 0x0112
    SC_MONITORPOWER := 0xF170

    ; lParam: 2 = power off, 1 = low power, -1 = on
    ; Use PostMessage so the call returns immediately


    ToolTip "Turning off display..."
    SetTimer ToolTip, -1500
    Sleep(1000)


    try
    {
        DllCall("PostMessageW"
            , "Ptr", HWND_BROADCAST
            , "UInt", WM_SYSCOMMAND
            , "Ptr", SC_MONITORPOWER
            , "Ptr", 2)
        ;Toast("Display off")
        ;Log("Display off: PostMessage sent")
    }
    catch
    {
        ;Toast("Display off FAILED")
        ;Log("Display off: PostMessage failed")
    }
    return
}

; --- 2) Send computer to sleep ---
^!s::
{
    ;Log("Hotkey: Ctrl+Alt+S -> sleep requested")
    ; Try native API first
    succeeded := false

    ToolTip "Sleeping..."
    SetTimer ToolTip, -1500
    Sleep(1000)

    try
    {
        ; SetSuspendState(hibernate, forceCritical, disableWakeEvent)
        ; Use 0,0,0 to request regular sleep (not hibernate)
        DllCall("PowrProf\SetSuspendState", "Int", 0, "Int", 0, "Int", 0)
        succeeded := true
        ;Log("SetSuspendState called (no error thrown)")
        ;Toast("Sleep requested")
    }
    catch
    {
        ;Log("SetSuspendState failed") ; . ErrorLevel)
    }

    ; Fallback (can behave slightly differently on some Windows builds)
    if (!succeeded)
    {
        try
        {
            RunWait("rundll32.exe powrprof.dll,SetSuspendState 0,0,0")
            ;Toast("Sleep (fallback) requested")
            ;Log("rundll32 fallback invoked")
        }
        catch
        {
            ;Toast("Sleep failed")
            ;Log("rundll32 fallback failed")
        }
    }
    return
}

; --- 3) Send computer into hibernation ---
^!h::
{
    ;Log("Hotkey: Ctrl+Alt+H -> hibernate requested")
    ; Try native API first
    succeeded := false

    try
    {
        ; SetSuspendState(hibernate, forceCritical, disableWakeEvent)
        ; Use 1,0,0 to request hibernation
        DllCall("PowrProf\SetSuspendState", "Int", 1, "Int", 0, "Int", 0)
        succeeded := true
    }
    catch
    {
        ;Log("SetSuspendState failed") ; . ErrorLevel)
    }

    ; Fallback (can behave slightly differently on some Windows builds)
    if (!succeeded)
    {
        try
        {
            RunWait("rundll32.exe powrprof.dll,SetSuspendState 1,0,0")
            ;Toast("Sleep (fallback) requested")
            ;Log("rundll32 fallback invoked")
        }
        catch
        {
            ;Toast("Sleep failed")
            ;Log("rundll32 fallback failed")
        }
    }
    return
}

; --- 4) Perform Print Screen ---
^!p::
{
    ;Log("Hotkey: Ctrl+Alt+P -> PrintScreen")
    Send("{PrintScreen}")
    ;Toast("PrtScr sent")
    return
}

/*
; system mute toggle

^!m::  ; Ctrl+Alt+M
{
    ; Get current mute state
    mute := SoundGet("Master", "Mute")

    ; Toggle mute
    if (mute)
        SoundSet(0, "Master", "Mute")  ; Unmute
    else
        SoundSet(1, "Master", "Mute")  ; Mute
}
*/
