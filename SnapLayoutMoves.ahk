#Requires AutoHotkey v2.0

; Defines some shotcuts to Windows 11's Snap Layout zones
;
; Ctrl+Alt+ (Left/Down/Right) -> Moves current window to a column of Windows 11's Snap Layout with three-columns in a 1:2:1 width ratio
; (via WinKey+Z, "9", then "1"/"2"/"3")

; monitor with a grid of colours in top
TraySetIcon("shell32.dll", 162)

; set the delays (milliseconds) between keycombos for the Snap UI
delayBeforeCallSnapUI := 250      ; time to wait (ms) before sending WinKey+Z
delayBeforeGridTypeChoice := 1000  ; time to wait (ms) for Snap WinKey+Z popup to appear before pressing 9
delayBeforeZoneIdChoice := 250   ; time to wait (ms) after pressing 9 before selecting the Snap Zone (1/2/3)

^!Left::
{
    DoSnap(1)
    return
}

^!Down::
{
    DoSnap(2)
    return
}

^!Right::
{
    DoSnap(3)
    return
}

DoSnap(SnapZone)
{
    try
    {
        global delayBeforeCallSnapUI, delayBeforeGridTypeChoice, delayBeforeZoneIdChoice

        ;snapPopUpCriteria := "ahk_class Notepad ahk_exe Notepad.exe"
        ;snapPopUpCriteria := "PopupHost ahk_class Xaml_WindowedPopupClass ahk_exe explorer.exe"
        ;snapPopUpCriteria := "ahk_class XamlExplorerHostIslandWindow ahk_exe explorer.exe"

        Sleep(delayBeforeCallSnapUI)

        ; Release all modifier keys
        ; Send("{Ctrl up}{Alt up}{Shift up}{LWin up}{RWin up}")

        Send("{Ctrl up}{LControl up}{RControl up}"
            . "{Alt up}{LAlt up}{RAlt up}"
            . "{Shift up}{LShift up}{RShift up}"
            . "{LWin up}{RWin up}")

        ; Open Snap Layouts (Win+Z)
        Send("{LWin down}z{LWin up}")

        ; debugging
        ;ListWindowsByClass("Xaml_WindowedPopupClass")

        /* ; ----- wait for the Snap UI popup to appear (or timeout)
        ; how often to poll for presence of the Snap UI popup
        ;pollInterval := 40
        
        start := A_TickCount
        while (A_TickCount - start < delayBeforeGridTypeChoice)
        {
            if WinExist(snapPopUpCriteria)
                break
            Sleep(pollInterval)
        }
        
        if !WinExist(snapPopUpCriteria)
        {
            OutputDebug("Snap UI didn't appear")
            ;TrayTip("Snap UI didn't appear", "Please check if Snap Layouts is enabled in Settings > System > Multitasking", 5)
            ; return ; UI didn't appear, abort
        }
        */

        Sleep(delayBeforeGridTypeChoice)

        ; Choose the 3-column 1:2:1 layout option (9)
        Send("9")

        Sleep(delayBeforeZoneIdChoice)

        ; Choose the zone (1=left,2=center,3=right)
        if (SnapZone = 1)
        {
            Send("1")
        }
        else if (SnapZone = 2)
        {
            Send("2")
        }
        else
        {
            Send("3")
        }

        ; if "When I snap a window, suggest what I can snap next to it" is checked
        ; we need to press Esc to dismiss the suggestion selection
        ;
        ; might cause problems if Snap doesnt trigger selection of a new window (e.g. all sections already contain windows)
        ; as issuing an Esc would send that to the moved window
        ;
        ;Send("{Esc}")
    }
    finally
    {
        ; Ensure modifiers aren't stuck
        ; runs even on error
        ;Send("{Ctrl up}{Alt up}{Shift up}{LWin up}{RWin up}")
    }

    return
}

/*
; debug helper function to list all windows of a specific class
ListWindowsByClass(targetClass)
{
    ;DetectHiddenWindows true

    idList := WinGetList()
    for id in idList
    {
        class := WinGetClass(id)
        title := WinGetTitle(id)
        exe := WinGetProcessName(id)
        if (class = targetClass)
            MsgBox("Found: " title " | " class " | " exe)
    }
}
*/
