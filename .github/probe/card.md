# Films by the graphics card on Windows: what a person with a real card can tell us

WHAT IT IS. From 0.8 on Windows' own decoder and the graphics card can unpack films (H.264 on every Windows, VP9 and AV1 where Windows has them), in a locked
process of its own. It has only been seen with that decoder on the processor, as neither we nor GitHub have a Windows with a card. It guards itself: the first
picture of each film has to be what our own code makes of it, point for point, or our own code goes on and nobody notices.

THE BUILD. Branch win-card fd91c863f, made as a release is. It calls itself 0.7.1. Whoever is signed in to GitHub gets it for 90 days at
https://github.com/G-man3207/Hemoglobin/actions/runs/52596003398 at the bottom, "hemo-windows"; in it lies hemoglobin-windows-x86_64.zip,
sha256 2a803cdb1c6b1fe9287f169018433f287f7f03c02289150826dc39137d995ec0. For somebody without an account our user would have to put it somewhere (a yes of theirs).

WHAT IT NEEDS. Windows 10 or 11 with a card of Intel, AMD or NVIDIA, also one that is part of the processor, and a screen on it. Not over Remote Desktop.

HOW, five minutes. It touches nothing of an installed Hemoglobin: it lies in its own folder and keeps its things under another name.
1. Unpack the zip into a new folder, and in a PowerShell there (it stays free for the second line that way):

    Start-Process -NoNewWindow .\hemo.exe '--profile card https://www.youtube.com'

2. Play a film in 1080p60, wait 10 seconds, and paste this into the same PowerShell. It measures for 20 seconds and sends nothing anywhere:

    $a = @{}; Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | % { $a[$_.ProcessId] = $_.KernelModeTime + $_.UserModeTime }; Start-Sleep 20; Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | % { $k = if ($_.CommandLine -match '--(films|page|user32)') { $Matches[1] } else { 'browser' }; "$k $([int](($_.KernelModeTime + $_.UserModeTime - $a[$_.ProcessId]) / 200000)) ms a second" }; (Get-CimInstance Win32_VideoController).Name; (Get-CimInstance Win32_Processor).Name

WHAT TELLS US SOMETHING
- A line "films ... ms a second": the card is at it. "page" should be below 100 then; with the installed 0.7.1 and the same film it is 300 to 800. No such line: the card doesn't do this film, or gives other
  pictures than ours; the name of the card and the kind of film (right click, "Stats for nerds", Codecs) are what we need then.
- Task Manager, Performance, GPU: "Video Decode" moves while the film plays.
- Does it look right: colours, a green or grey edge, rows that lie wrong; on the whole screen and back, in the small window, after a jump, after a pause of a minute, after the lid was closed.
- Does it stand still now and then. On a laptop on battery: does it stay cooler, or last longer.

TWO LINES FOR JOKIBLACK (issue 41), IF OUR USER LIKES TO ASK, in their own words:
"You measure better than most, so may I ask you something? In the next version the graphics card can unpack films on Windows, and none of us has a Windows computer with a card: would you try a
build with a 1080p60 film, five minutes, and tell us what one line in PowerShell says?"
