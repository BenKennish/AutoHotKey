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

        Sleep(delayBeforeCallSnapUI)

        ; Clear all modifier keys in a logical down state
        Send("{Ctrl up}{LControl up}{RControl up}"
            . "{Alt up}{LAlt up}{RAlt up}"
            . "{Shift up}{LShift up}{RShift up}"
            . "{LWin up}{RWin up}")

        ; Open Snap Layouts (Win+Z)
        Send("{LWin down}z{LWin up}")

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
