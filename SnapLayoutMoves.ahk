#Requires AutoHotkey v2.0
#SingleInstance Force

;SendMode("Play")
;SetKeyDelay(50, 50)       ; 50 ms between keys, 50 ms hold (applies for Play/Event)
; https://www.autohotkey.com/docs/v2/lib/SetKeyDelay.htm says..
; "SetKeyDelay is not obeyed by SendInput; there is no delay between keystrokes in that mode. This same is true for Send when SendMode Input is in effect."

; Defines some shotcuts to Windows 11's Snap Layout zones
;
; Ctrl+Alt+ (Left/Down/Right) -> Moves current window to a column of Windows 11's Snap Layout with three-columns in a 1:2:1 width ratio
; (via WinKey+Z, "9", then "1"/"2"/"3")

; monitor with a grid of colours in top
TraySetIcon("shell32.dll", 162)

; set the delays (milliseconds) between keycombos for the Snap UI
delayBeforeCallSnapUI := 250      ; time to wait (ms) before sending WinKey+Z   WAS 250
delayBeforeGridTypeChoice := 500  ; time to wait (ms) for Snap WinKey+Z popup to appear before pressing 9  WAS 1250, 180, 250, 350, 400
delayBeforeZoneIdChoice := 250    ; time to wait (ms) after pressing 9 before selecting the Snap Zone (1/2/3)

; =======================
ShowComplete(message, durationMs := 1250)
{
    ToolTip message, 60, 20
    ; one-shot timer to clear it
    SetTimer ToolTip, -durationMs
}


; =======================
^!Left:: ; Ctrl-Alt-Left  (can't use Ctrl-Win-Left as this is for switching virtual desktops)
^#End::  ; Ctrl-Win-End
{
    DoSnap(1)
    return
}


; =======================
^!Down::      ; Ctrl-Alt-Down
^#NumpadDiv:: ; Ctrl-Win-NumDiv
{
    DoSnap(2)
    return
}


; =======================
^!Right::  ; Ctrl-Alt-Right  (can't use Ctrl-Win-Right as this is for switching virtual desktops)
^#Home::   ; Ctrl-Win-Home
{
    DoSnap(3)
    return
}


; =======================
DoSnap(SnapZone)
{
    try
    {
        global delayBeforeCallSnapUI, delayBeforeGridTypeChoice, delayBeforeZoneIdChoice

        ; Clear all modifier keys in a logical down state
        Send("{Ctrl up}{LControl up}{RControl up}"
            . "{Alt up}{LAlt up}{RAlt up}"
            . "{Shift up}{LShift up}{RShift up}"
            . "{LWin up}{RWin up}")

        Sleep(delayBeforeCallSnapUI)

        ; Open Snap Layouts (Win+Z)

        Send("{LWin down}")
        Sleep(80)  ; "80 ms is roughly the minimum time Windows reliably sees a held key + new key combination."
        Send("z")

        Sleep(200)  ; "Z triggers the Snap Layout UI modal. Windows takes a little time (~150–250 ms) to render the grid of layouts."
        Send("{LWin up}")

        Sleep(delayBeforeGridTypeChoice)

        ; Choose the 3-column 1:2:1 layout option (9)
        Send("9")

        Sleep(delayBeforeZoneIdChoice)

        ; Choose the zone (1=left, 2=center, 3=right)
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

        Sleep(50)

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
        Sleep(50)  ; "tiny pause to ensure the system sees all keys released, especially if an exception occurred."

        Send("{Ctrl up}{LControl up}{RControl up}"
            . "{Alt up}{LAlt up}{RAlt up}"
            . "{Shift up}{LShift up}{RShift up}"
            . "{LWin up}{RWin up}")

        ;;ShowComplete("Snap Move Completed")

        ; Play the default Windows sound
        ;DllCall("user32\MessageBeep", "UInt", 0)

        ; Flags: SND_ALIAS (0x00010000) | SND_ASYNC (0x0001)
        ; PlaySoundW(alias, NULL, flags)
        ;
        DllCall("winmm\PlaySoundW", "WStr", "MessageNudge", "Ptr", 0, "UInt", 0x00010001)
        ;
        ; other aliases in addition to MessageNudge can be found by running this:
        ; Get-ChildItem 'HKCU:\AppEvents\Schemes\Apps' -Recurse | Select-Object -ExpandProperty Name | Sort-Object -Unique
    }

    return
}
