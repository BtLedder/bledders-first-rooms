# Puts a BFR version on GitHub: the release zip (what Install.bat comes in) as a GitHub Release, and the
# source as the repository. The in-game updater (BFR_records_helper.ps1, "Updates") reads that repository's
# latest release, so the repository has to be public.
#
# Needs GitHub CLI (gh), signed in once:  gh auth login --web
# Then:  powershell -NoProfile -ExecutionPolicy Bypass -File publish.ps1 [-Repo bledders-first-rooms] [-DryRun]
# -DryRun: builds the zip and the repository folder, nothing sent.
#
# The version is mod.json's ("BETA v1.17" -> tag v1.17). The notes are the changelog file next to this
# ("BFR_Beta_v<n> changelog*.txt").

param([string]$Repo = 'bledders-first-rooms', [switch]$DryRun)

$ErrorActionPreference = 'Stop'
$Src = $PSScriptRoot
$Dist = Join-Path $Src 'dist'
$version = "$((Get-Content (Join-Path $Src 'mod.json') -Raw | ConvertFrom-Json).version)"
$number = ([regex]::Match($version, '\d+(\.\d+)*')).Value
$tag = "v$number"
$name = 'BFR_' + ($version -replace '\s+', '_')     # BFR_BETA_v1.17
$enc = New-Object Text.UTF8Encoding($true)

$gh = (Get-Command gh -ErrorAction SilentlyContinue).Source
if (-not $gh) { $gh = 'C:\Program Files\GitHub CLI\gh.exe' }

$owner = 'OWNER'
if (-not $DryRun) {
    $owner = (& $gh api user --jq .login).Trim()
    if (-not $owner) { throw 'GitHub CLI is not signed in: run  gh auth login --web' }
}
$full = "$owner/$Repo"
Write-Host "Publishing $version as $tag to github.com/$full"

# 1. The helper checks this repository for updates.
$helper = Join-Path $Src 'BFR_records_helper.ps1'
$t = [IO.File]::ReadAllText($helper)
if (-not $DryRun) { $t = [regex]::Replace($t, "(?m)^\`$UpdateRepo = '[^']*'", "`$UpdateRepo = '$full'") }
[IO.File]::WriteAllText($helper, $t, $enc)

# 2. The release build, into the release folder.
$rel = Join-Path $Src "release v$number"
$tmp = Join-Path $env:TEMP 'bfr_publish_build'
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Src 'build.ps1') -Out $tmp | Out-Host
foreach ($f in 'mod.ff', 'mod.iwd', 'mod.json') { Copy-Item (Join-Path $tmp $f) (Join-Path $rel "BFR files\zm_bfr") -Force }
# (The CIA / CDC textures that v1.17-v1.19 shipped: not any more.)
Remove-Item -Recurse -Force (Join-Path $rel 'BFR files\zm_bfr\bfr_char_images') -ErrorAction SilentlyContinue
Copy-Item $helper (Join-Path $rel 'BFR files\records') -Force
Remove-Item -Recurse -Force $tmp

# 3. The zip: the release folder as <name>\..., forward slashes (Windows PowerShell's own zips use
# backslashes, which other tools misread).
New-Item -ItemType Directory -Force $Dist | Out-Null
$zipPath = Join-Path $Dist "$name.zip"
Remove-Item $zipPath -Force -ErrorAction SilentlyContinue
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$zip = [IO.Compression.ZipFile]::Open($zipPath, 'Create')
try {
    Get-ChildItem $rel -Recurse -File | ForEach-Object {
        $entry = "$name/" + $_.FullName.Substring($rel.Length + 1).Replace('\', '/')
        [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $_.FullName, $entry, 'Optimal')
    }
} finally {
    $zip.Dispose()
}
Write-Host ("Zip: {0} ({1:N0} bytes)" -f $zipPath, (Get-Item $zipPath).Length)

# 4. The repository: the source, without the game's own files (the old CIA/CDC models' assets in chars\; the
# decompiled stock menus) or the test logs.
$git = Join-Path $Src 'github'
if (-not (Test-Path (Join-Path $git '.git'))) {
    New-Item -ItemType Directory -Force $git | Out-Null
    & git -C $git init -b main | Out-Host
}
Get-ChildItem $git -Force | Where-Object { $_.Name -ne '.git' } | Remove-Item -Recurse -Force
foreach ($d in 'scripts', 'ui', 'ui_mp', 'images', 'materials', 'vision', 'zone_source') {
    Copy-Item (Join-Path $Src $d) (Join-Path $git $d) -Recurse
}
foreach ($f in 'build.ps1', 'build.bat', 'test.bat', 'mod.json', 'rooms.json', 'bfr_keybinds.cfg', 'bfr_lan.ps1', 'BFR_records_helper.ps1', 'BFR_records_apps_script.gs', 'publish.ps1') {
    if (Test-Path (Join-Path $Src $f)) { Copy-Item (Join-Path $Src $f) $git }
}
New-Item -ItemType Directory -Force (Join-Path $git 'release'), (Join-Path $git 'tools') | Out-Null
Get-ChildItem $rel -Recurse -File | Where-Object { $_.Name -notlike 'mod.*' -and $_.Name -ne 'BFR_records_helper.ps1' -and $_.Extension -ne '.iwi' } | ForEach-Object {
    $to = Join-Path (Join-Path $git 'release') $_.FullName.Substring($rel.Length + 1)
    New-Item -ItemType Directory -Force (Split-Path $to) | Out-Null
    Copy-Item $_.FullName $to
}
Copy-Item (Join-Path $Src 'tools\collect_chars.py') (Join-Path $git 'tools') -ErrorAction SilentlyContinue
Copy-Item (Join-Path $Src 'tools\rooms.ps1') (Join-Path $git 'tools')
if (Test-Path (Join-Path $Src 'docs')) { Copy-Item (Join-Path $Src 'docs') (Join-Path $git 'docs') -Recurse }
[IO.File]::WriteAllText((Join-Path $git '.gitignore'), "chars/`r`ndist/`r`n*.log`r`n")
$readme = @"
# Bledder's First Rooms (BFR)

A Plutonium Black Ops II Zombies mod: first-room challenges with their own rules, splits, personal bests,
world records, Theater clips (BFR TV) and more.

**Download:** the latest zip is under [Releases](../../releases/latest). Extract it and run Install.bat
(close Plutonium first). From BETA v1.17 on, the game's main menu tells you when there's a new version and
installs it for you (UPDATES).

## Source
- ``scripts/zm`` the game scripts (BFR.gsc, BFR_church.gsc, BFR_look.csc)
- ``ui``, ``ui_mp`` the menus (Lua)
- ``BFR_records_helper.ps1`` the records helper (world records, clips, updates)
- ``BFR_records_apps_script.gs`` the records sheet's Apps Script
- ``rooms.json`` the list of rooms: the build writes it into the menu, the records script and helper and
  mod.zone, and checks the game scripts against it. Adding a room: [docs/ADDING_A_ROOM.md](docs/ADDING_A_ROOM.md)
- ``release`` Install.bat, README and the other files that go in the zip
- ``build.ps1`` builds the mod (needs OpenAssetTools' Linker).
- ``publish.ps1`` builds the zip and puts a version here.
"@
[IO.File]::WriteAllText((Join-Path $git 'README.md'), $readme)
# (Anything committed on GitHub itself since the last version, such as a merged pull request, goes under
# this version, so the push below doesn't get turned away. This folder's files are still what goes up:
# copy a pull request's changes in here before publishing, or this version puts them back as they were.)
if (-not $DryRun -and (& git -C $git remote)) {
    & git -C $git fetch -q origin main | Out-Host
    & git -C $git reset -q --soft FETCH_HEAD | Out-Host
}
& git -C $git add -A | Out-Host
& git -C $git -c user.name="$owner" -c user.email="$owner@users.noreply.github.com" commit -q -m "$version" | Out-Host

if ($DryRun) {
    Write-Host "Dry run: nothing sent. Repository folder: $git"
    exit
}

# 5. Up to GitHub: the repository (made the first time), then the release with the zip.
# (Not there yet the first time: gh says so on its error output, which Windows PowerShell would turn into a
# stopping error under 'Stop'. Asked with errors allowed, and only its exit code looked at.)
$ErrorActionPreference = 'Continue'
& $gh repo view $full 2>&1 | Out-Null
$exists = $LASTEXITCODE -eq 0
$ErrorActionPreference = 'Stop'
if (-not $exists) {
    & $gh repo create $full --public --description "Bledder's First Rooms: a Plutonium BO2 Zombies mod" --source $git --remote origin --push | Out-Host
} else {
    if (-not (& git -C $git remote)) { & git -C $git remote add origin "https://github.com/$full.git" }
    & git -C $git push -u origin main | Out-Host
}
$notes = Get-ChildItem $Src -Filter "BFR_Beta_v$number changelog*.txt" | Select-Object -First 1
$ghArgs = @('release', 'create', $tag, $zipPath, '--repo', $full, '--title', $version)
if ($notes) { $ghArgs += @('--notes-file', $notes.FullName) } else { $ghArgs += @('--notes', $version) }
& $gh @ghArgs | Out-Host
Write-Host "Done: https://github.com/$full/releases/tag/$tag"
