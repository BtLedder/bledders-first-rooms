# Bledder's First Room Challenges: builds the zm_bfr mod into Plutonium's mods folder.
#
#   mod.ff   (OAT Linker, from zone_source\mod.zone): the Look files (vision\*.vision)
#   mod.iwd  (a zip): scripts\zm\*.gsc (the menu), images\*.iwi (the textures) and ui\t6\*.lua
#                     (the main menu: Rooms instead of Custom Games, no Server Browser / Solo Play)
#   mod.json (the name, author and version the Mods menu shows)
#
# Run it with build.bat (release build) or test.bat (test build), next to this, or:
#   powershell -NoProfile -ExecutionPolicy Bypass -File build.ps1 [-Test] [-Out <folder>]
# -Test: the test build. The menu's scripts are left loose in the mod folder (scripts\zm), not packed
#   into mod.iwd, so a changed script only needs copying there (-ScriptsOnly) and a map_restart in game.
#   A release build packs them back in and takes the loose ones out.
# -ScriptsOnly: just copies the scripts into a test build's scripts\zm (works with the game open).
# -Out: where the mod goes (default: Plutonium's storage\t6\mods\zm_bfr). The game must be closed to
#   replace mod.ff or mod.iwd.

param(
    [switch]$Test,
    [switch]$ScriptsOnly,
    [string]$Out = (Join-Path $env:LOCALAPPDATA 'Plutonium\storage\t6\mods\zm_bfr')
)

$ErrorActionPreference = 'Stop'
$Src = $PSScriptRoot
$Linker = Join-Path $env:USERPROFILE 'Desktop\COD Editing Apps\Linker.exe'
$Loose = Join-Path $Out 'scripts'

New-Item -ItemType Directory -Force -Path $Out | Out-Null

# The version lives in mod.json only. Each build writes it into the script (level.fr_version, shown in
# the in-game menu and sent with each run) and the main menu (CoD.BFR.Version, under the title), so the
# three never disagree. (Latin-1 in and out: every byte of the files comes back as it was.)
function Sync-Version {
    $version = "$((Get-Content (Join-Path $Src 'mod.json') -Raw | ConvertFrom-Json).version)"

    # (A name like "BETA v1.0" from beta 1.0: letters, digits, dots, underscores and spaces.)
    if ($version -notmatch '^[0-9A-Za-z][0-9A-Za-z._ ]*$') {
        throw "mod.json: version '$version' doesn't look like a version"
    }

    $enc = [Text.Encoding]::GetEncoding(28591)
    $places = @(
        @{ file = 'scripts\zm\BFR.gsc'; find = 'level\.fr_version = "[^"]*";'; put = "level.fr_version = `"$version`";" },
        @{ file = 'ui\t6\mainlobby.lua'; find = 'CoD\.BFR\.Version = "[^"]*"'; put = "CoD.BFR.Version = `"$version`"" }
    )

    foreach ($place in $places) {
        $path = Join-Path $Src $place.file
        $text = [IO.File]::ReadAllText($path, $enc)

        if ([regex]::Matches($text, $place.find).Count -ne 1) {
            throw "$($place.file): the version line wasn't found exactly once"
        }

        $new = [regex]::Replace($text, $place.find, $place.put)

        if ($new -ne $text) {
            [IO.File]::WriteAllText($path, $new, $enc)
            Write-Host "Version $version written into $($place.file)"
        }
    }
}

Sync-Version

# The menu's scripts, loose in the mod folder (a test build).
function Copy-Scripts {
    Remove-Item -Recurse -Force $Loose -ErrorAction SilentlyContinue
    Copy-Item -Recurse (Join-Path $Src 'scripts') $Loose
    Write-Host "Copied the scripts to $Loose"
}

if ($ScriptsOnly) {
    Copy-Scripts
    exit
}

if (-not (Test-Path $Linker)) {
    throw "OAT Linker not found: $Linker"
}

# (The game keeps the mod's files open while it's running.)
if (Get-Process -Name 'plutonium-bootstrapper-win32' -ErrorAction SilentlyContinue) {
    throw 'Plutonium is running: close the game first (it has the mod open). With a test build, "test.bat scripts" works with the game open.'
}

# mod.ff
$tmp = Join-Path $env:TEMP 'bfr_mod_build'
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
& $Linker --add-asset-search-path "$Src;$Src\chars" --add-source-search-path "$Src\zone_source" --output-folder "$tmp" mod

if ($LASTEXITCODE -ne 0 -or -not (Test-Path "$tmp\mod.ff")) {
    throw 'Linker failed to build mod.ff'
}

Copy-Item "$tmp\mod.ff" $Out -Force
Remove-Item -Recurse -Force $tmp

# mod.iwd: a zip with forward slashes in its names (Windows PowerShell's Compress-Archive writes
# backslashes, which the game doesn't read). The scripts go in it only in a release build.
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$iwd = Join-Path $Out 'mod.iwd'
Remove-Item $iwd -Force -ErrorAction SilentlyContinue
$zip = [IO.Compression.ZipFile]::Open($iwd, 'Create')
$folders = @('scripts', 'images', 'ui', 'ui_mp')

if ($Test) {
    $folders = @('images', 'ui', 'ui_mp')
}

try {
    foreach ($folder in $folders) {
        Get-ChildItem -Path (Join-Path $Src $folder) -Recurse -File | ForEach-Object {
            $name = $_.FullName.Substring($Src.Length + 1).Replace('\', '/')
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $_.FullName, $name, 'Optimal')
        }
    }

    # (The CIA and CDC models' textures are NOT in mod.iwd: anything in it beats a player's own textures
    # in storage\t6\images, which is where custom outfits go. They're copied there instead, only where
    # there's no file of that name: bfr_char_images, below.)
} finally {
    $zip.Dispose()
}

Copy-Item (Join-Path $Src 'mod.json') $Out -Force

# The CIA and CDC models' textures (chars\images), beside the mod in bfr_char_images (the game doesn't
# load that folder). Install.bat and the records helper copy each into storage\t6\images if there isn't
# one of that name already, so a custom outfit always wins. (Their models and materials are in mod.ff.)
$charOut = Join-Path $Out 'bfr_char_images'
Remove-Item -Recurse -Force $charOut -ErrorAction SilentlyContinue

if (Test-Path (Join-Path $Src 'chars\images')) {
    New-Item -ItemType Directory -Force -Path $charOut | Out-Null
    Copy-Item (Join-Path $Src 'chars\images\*.iwi') $charOut
}

# The key binds file (which button opens the BFR menu): only if the mod folder hasn't one, so changes
# made to it are kept.
if (-not (Test-Path (Join-Path $Out 'bfr_keybinds.cfg'))) {
    Copy-Item (Join-Path $Src 'bfr_keybinds.cfg') $Out
}

if ($Test) {
    Copy-Scripts
} else {
    Remove-Item -Recurse -Force $Loose -ErrorAction SilentlyContinue
}

$kind = 'release'

if ($Test) {
    $kind = 'test'
}

Write-Host "Built zm_bfr ($kind build) in $Out"
Get-ChildItem $Out -File | ForEach-Object { Write-Host ("  {0,-10} {1,10:N0} bytes" -f $_.Name, $_.Length) }
