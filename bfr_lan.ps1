# Bledder's First Rooms: starts Black Ops 2 Zombies in LAN mode (no Plutonium servers) with the BFR mod.
# The "BFR Zombies (LAN)" shortcut runs this. Install.bat copies it into the mod's folder.
#
# A LAN game has no Plutonium login, so the game is given your name here:
#   1. your Plutonium name, which the mod saves whenever you play through Plutonium normally
#      (scriptdata\firstrooms\pluto_name.txt in the mod's folder);
#   2. or the name you typed here before (lan_name.txt next to this file);
#   3. or it asks you once, and keeps what you type (until it finds your Plutonium name).

$pluto = Join-Path $env:LOCALAPPDATA 'Plutonium'
$boot = Join-Path $pluto 'bin\plutonium-bootstrapper-win32.exe'
$mod = Join-Path $pluto 'storage\t6\mods\zm_bfr'
$saved = Join-Path $mod 'scriptdata\firstrooms\pluto_name.txt'
$typed = Join-Path $mod 'lan_name.txt'

Add-Type -AssemblyName Microsoft.VisualBasic, System.Windows.Forms

function Say([string]$text) {
    [System.Windows.Forms.MessageBox]::Show($text, "Bledder's First Rooms (LAN)") | Out-Null
}

# (No quotes or odd characters: the name goes on the game's command line.)
function Clean([string]$name) {
    return ($name -replace '["%^&|<>\r\n]', '').Trim()
}

function ReadName([string]$path) {
    if (Test-Path $path) {
        try { return Clean (Get-Content -Raw $path) } catch { }
    }
    return ''
}

# The game folder, from Plutonium's own settings.
$game = ''
try { $game = "$((Get-Content -Raw (Join-Path $pluto 'config.json') | ConvertFrom-Json).t6Path)" } catch { }

if (-not $game -or -not (Test-Path (Join-Path $game 't6zm.exe')) -or -not (Test-Path $boot)) {
    Say "Couldn't find your Black Ops 2 folder. Start Black Ops 2 Zombies from Plutonium once, then try again."
    exit 2
}

$name = ReadName $saved

if (-not $name) {
    $name = ReadName $typed
}

if (-not $name) {
    $name = Clean ([Microsoft.VisualBasic.Interaction]::InputBox("Your name for LAN games (use your Plutonium name, so your records go under it).`n`nOnce you've played BFR through Plutonium normally, your Plutonium name is used by itself.", "Bledder's First Rooms (LAN)", $env:USERNAME))

    if (-not $name) {
        exit 1
    }

    try { Set-Content -Path $typed -Value $name -Encoding UTF8 } catch { }
}

Start-Process -FilePath $boot -WorkingDirectory $pluto -ArgumentList "t6zm `"$game`" -lan +name `"$name`" +set fs_game `"mods/zm_bfr`" +set bfr_lan 1"
