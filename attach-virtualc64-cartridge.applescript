on run arguments
    if (count of arguments) is not 3 then error "Expected a VirtualC64 PID, cartridge path, and startup flag"

    set targetPid to (item 1 of arguments) as integer
    set cartridgePath to item 2 of arguments
    set startedVirtualC64 to item 3 of arguments
    set targetProcess to missing value

    tell application "System Events"
        repeat 600 times
            set matches to every application process whose unix id is targetPid
            if (count of matches) is greater than 0 then
                set targetProcess to item 1 of matches
                tell targetProcess
                    if (count of windows) is greater than 0 then exit repeat
                end tell
            end if
            delay 0.1
        end repeat

        if targetProcess is missing value then error "VirtualC64 did not start"
        tell targetProcess
            if (count of windows) is 0 then error "VirtualC64 did not create a window"
        end tell

        tell targetProcess to set frontmost to true
        if startedVirtualC64 is "yes" then delay 3
        repeat 100 times
            tell targetProcess
                if exists menu item "Attach Cartridge..." of menu "Expansion" of menu bar 1 then
                    if enabled of menu item "Attach Cartridge..." of menu "Expansion" of menu bar 1 then exit repeat
                end if
            end tell
            delay 0.1
        end repeat
        tell targetProcess
            if not (exists menu item "Attach Cartridge..." of menu "Expansion" of menu bar 1) then error "VirtualC64's cartridge menu is unavailable"
            click menu item "Attach Cartridge..." of menu "Expansion" of menu bar 1
        end tell

        repeat 50 times
            tell targetProcess
                if exists sheet 1 of window 1 then exit repeat
            end tell
            delay 0.1
        end repeat
        tell targetProcess
            if not (exists sheet 1 of window 1) then error "VirtualC64 did not open the cartridge chooser"
        end tell

        keystroke "g" using {command down, shift down}
        delay 0.2
        keystroke cartridgePath
        key code 36
        delay 0.5
        key code 36
    end tell
end run
