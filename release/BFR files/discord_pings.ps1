# Discord pings: asks for your Discord user ID and saves it for the records helper (settings.txt in
# storage\t6\BFR records helper: discord_id=...). The helper then links it to your game name on the
# records sheet, and the sheet pings you on Discord when someone beats one of your world records (solo or
# co-op). Run by Install.bat (if you say yes) and by "Discord pings.bat".
#
# Exit codes: 0 pings on, 1 not a user ID (nothing changed), 2 nothing changed, 3 pings off.
param([string]$T6 = (Join-Path $env:LOCALAPPDATA 'Plutonium\storage\t6'), [switch]$Check)

# -Check (Install.bat, before it asks): is your game name already on the records sheet's Discord tab with
# a user ID (put there by Bledder)? Exit 0 if so, 4 if not or it can't tell. The name is the one the BFR
# main menu last saw (players\bfr_clips.cfg).
if ($Check) {
    $cfg = Join-Path $T6 'players\bfr_clips.cfg'
    $name = ''

    if (Test-Path $cfg) {
        foreach ($line in [IO.File]::ReadAllLines($cfg)) {
            if ($line -match '^seta bfr_self_name "(.*)"\s*$') {
                $name = $Matches[1].Trim()
            }
        }
    }

    if (-not $name) {
        exit 4
    }

    try {
        $url = 'https://script.google.com/macros/s/AKfycbw13-FkHmbY6iU6sDReNgqvUWrh_cK68jHlwQuzk-E7NcP3XA-Y57Ff1b6crH-xD5KT0w/exec?discordof=' + [Uri]::EscapeDataString($name)
        $text = "$((Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 20).Content)".Trim()
    } catch {
        exit 4
    }

    if ($text -eq 'BFR|discord|yes') {
        exit 0
    }

    exit 4
}

$helper = Join-Path $T6 'BFR records helper'
$settings = Join-Path $helper 'settings.txt'
$lines = @()

if (Test-Path $settings) {
    $lines = @([IO.File]::ReadAllLines($settings))
}

$now = ''

foreach ($line in $lines) {
    if ($line -match '^\s*discord_id\s*=\s*(\d{15,21})\s*$') {
        $now = $Matches[1]
    }
}

Write-Host ''
Write-Host ' DISCORD PINGS'
Write-Host ' Get a ping on Discord when someone beats one of your world records, solo or co-op.'
Write-Host ''
Write-Host ' 1. Join the BFR Discord server (the ping can only reach its members):'
Write-Host '      https://discord.gg/bCK2c2c6kH'
Write-Host ' 2. In Discord: User Settings (the cog) > Advanced > turn on Developer Mode.'
Write-Host ' 3. Right-click your own name (in a chat or the member list) > Copy User ID.'
Write-Host ''

if ($now) {
    Write-Host " Pings are on now (User ID $now)."
    Write-Host ''
}

$answer = "$(Read-Host ' Paste your User ID and press Enter (Enter alone: no change; off: no pings)')".Trim()

if (-not $answer) {
    Write-Host ' Nothing changed.'
    exit 2
}

$id = ''

if ($answer -match '^(off|no|stop)$') {
    if (-not $now) {
        Write-Host ' Pings were off already.'
        exit 2
    }
} elseif ($answer -match '^\d{15,21}$') {
    $id = $answer
} else {
    Write-Host " That isn't a Discord User ID: it's a long number, like 123456789012345678. Nothing changed."
    exit 1
}

New-Item -ItemType Directory -Force -Path $helper | Out-Null
$kept = @($lines | Where-Object { $_ -notmatch '^\s*discord_id\s*=' })
[IO.File]::WriteAllLines($settings, [string[]]($kept + "discord_id=$id"))

if ($id) {
    Write-Host ' Saved. Open Black Ops 2 to the BFR main menu once (with the records helper running)'
    Write-Host ' and your game name is linked to your Discord.'
    exit 0
}

Write-Host ' Pings off. The records helper takes you off the list next time Black Ops 2 is open.'
exit 3
