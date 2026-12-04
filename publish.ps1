# Puts a BFR version on GitHub: the release zip (what Install.bat comes in) as a GitHub Release, and the
# source as the repository. This folder is a clone of the repository (git pull brings in merged pull
# requests). The in-game updater (BFR_records_helper.ps1, "Updates") reads that repository's latest
# release, so the repository has to be public.
#
# Needs GitHub CLI (gh), signed in once:  gh auth login --web
# Then:  powershell -NoProfile -ExecutionPolicy Bypass -File publish.ps1 [-Repo bledders-first-rooms] [-DryRun]
# -DryRun: builds the zip and commits the version here, nothing sent.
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

# 0. Anything merged on GitHub since (a pull request) comes in first, so it's in this build and the push
# below isn't turned away. (This folder is a clone of the repository: git pull, as by hand.)
if (-not $DryRun) {
    & git -C $Src pull --ff-only origin main | Out-Host
    if ($LASTEXITCODE -ne 0) { throw 'git pull failed (see above): sort it out here, then publish again.' }
}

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

# 4. The repository: this folder is a clone of it (.gitignore leaves out what's only kept here: backups,
# chars, dist, the release vX folders, the changelogs). The release folder's files go in as release\ (not
# mod.*, the helper or the textures: those are built), then whatever changed is committed as this version.
$repoRelease = Join-Path $Src 'release'
Remove-Item -Recurse -Force $repoRelease -ErrorAction SilentlyContinue
Get-ChildItem $rel -Recurse -File | Where-Object { $_.Name -notlike 'mod.*' -and $_.Name -ne 'BFR_records_helper.ps1' -and $_.Extension -ne '.iwi' } | ForEach-Object {
    $to = Join-Path $repoRelease $_.FullName.Substring($rel.Length + 1)
    New-Item -ItemType Directory -Force (Split-Path $to) | Out-Null
    Copy-Item $_.FullName $to
}
& git -C $Src add -A | Out-Host
# (Nothing changed since the last commit: git says so and the version goes up as it is.)
& git -C $Src -c user.name="$owner" -c user.email="$owner@users.noreply.github.com" commit -q -m "$version" | Out-Host

if ($DryRun) {
    Write-Host "Dry run: nothing sent. Committed here (undo with  git reset HEAD~1  if you don't want it)."
    exit
}

# 5. Up to GitHub: the repository, then the release with the zip.
& git -C $Src push origin main | Out-Host
if ($LASTEXITCODE -ne 0) { throw 'git push was turned away: run  git pull  here, then publish again.' }
$notes = Get-ChildItem $Src -Filter "BFR_Beta_v$number changelog*.txt" | Select-Object -First 1
$ghArgs = @('release', 'create', $tag, $zipPath, '--repo', $full, '--title', $version)
if ($notes) { $ghArgs += @('--notes-file', $notes.FullName) } else { $ghArgs += @('--notes', $version) }
& $gh @ghArgs | Out-Host
Write-Host "Done: https://github.com/$full/releases/tag/$tag"
