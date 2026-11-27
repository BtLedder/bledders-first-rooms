# Bledder's First Rooms: makes the "BFR Zombies (LAN)" shortcut, run by Install.bat.
#
# The shortcut runs bfr_lan.ps1 (in the mod's folder), which starts Plutonium's Black Ops 2 Zombies with
# the BFR mod loaded, in LAN mode (no Plutonium servers: friends join over a LAN or something like
# ZeroTier, once you're in a game). bfr_lan.ps1 finds your name itself: your Plutonium name if you've
# played BFR through Plutonium before, otherwise it asks once.
#
#   -Folder  where to put the shortcut as well as the desktop (the folder Install.bat is in)
#
# Exit codes: 0 made, 2 Plutonium's game folder or bfr_lan.ps1 not found, 3 couldn't save the shortcut.

param(
    [string]$Folder = ''
)

$ErrorActionPreference = 'Stop'
$pluto = Join-Path $env:LOCALAPPDATA 'Plutonium'
$launcher = Join-Path $pluto 'storage\t6\mods\zm_bfr\bfr_lan.ps1'
$game = ''

try {
    $config = Get-Content -Raw (Join-Path $pluto 'config.json') | ConvertFrom-Json
    $game = "$($config.t6Path)"
} catch {
    $game = ''
}

if (-not $game -or -not (Test-Path (Join-Path $game 't6zm.exe')) -or -not (Test-Path $launcher)) {
    exit 2
}

$places = @([Environment]::GetFolderPath('Desktop'))

if ($Folder -and (Test-Path $Folder)) {
    $places += $Folder
}

try {
    $shell = New-Object -ComObject WScript.Shell

    foreach ($place in $places) {
        $link = $shell.CreateShortcut((Join-Path $place 'BFR Zombies (LAN).lnk'))
        $link.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $link.Arguments = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$launcher`""
        $link.WorkingDirectory = $pluto
        $link.WindowStyle = 7
        $link.IconLocation = (Join-Path $game 't6zm.exe') + ',0'
        $link.Description = 'Black Ops 2 Zombies (Plutonium, LAN) with the BFR mod'
        $link.Save()
    }
} catch {
    exit 3
}

exit 0
