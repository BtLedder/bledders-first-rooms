# For the records helper (Install.bat copies this next to it): downloads ffmpeg (the "release essentials"
# build from gyan.dev, the Windows builds ffmpeg.org links to), checks it against the SHA-256 gyan.dev
# publishes next to it, and puts just ffmpeg.exe in storage\t6\BFR clips. With it, RENDER VIDEO in BFR TV
# saves an MP4 instead of an AVI. The helper runs this when DOWNLOAD FFMPEG is picked there (it's asked
# the first time a clip is rendered without it). -Part: where the download goes while it comes (the
# helper shows how far it's got from its size).
# Exit codes: 0 done, 1 failed (download or check), 2 already there.

param([string]$T6 = (Join-Path $env:LOCALAPPDATA 'Plutonium\storage\t6'), [string]$Part, [string]$Url = 'https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip')

$ErrorActionPreference = 'Stop'
$Dest = Join-Path $T6 'BFR clips'
$Exe = Join-Path $Dest 'ffmpeg.exe'

if (Test-Path $Exe) {
    exit 2
}

# (Windows PowerShell 5.1 doesn't use TLS 1.2 by default.)
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = 'SilentlyContinue'
$zip = Join-Path $env:TEMP ('bfr_ffmpeg_' + [Guid]::NewGuid().ToString('N') + '.zip')

if ($Part) {
    $zip = $Part
    New-Item -ItemType Directory -Force -Path (Split-Path $Part) | Out-Null
    Remove-Item -LiteralPath $Part -Force -ErrorAction SilentlyContinue
}

try {
    Write-Host '   Downloading ffmpeg (about 110 MB)...'
    # (Text, or bytes when the server calls it a download.)
    $sum = (Invoke-WebRequest -Uri "$Url.sha256" -UseBasicParsing -TimeoutSec 60).Content

    if ($sum -is [byte[]]) {
        $sum = [Text.Encoding]::ASCII.GetString($sum)
    }

    $want = "$sum".Trim().Split(' ')[0].ToLowerInvariant()

    if ($want -notmatch '^[0-9a-f]{64}$') {
        throw "no checksum"
    }

    Invoke-WebRequest -Uri $Url -OutFile $zip -UseBasicParsing -TimeoutSec 900
    $got = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLowerInvariant()

    if ($got -ne $want) {
        throw "the download doesn't match its checksum"
    }

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [IO.Compression.ZipFile]::OpenRead($zip)

    try {
        $entry = $archive.Entries | Where-Object { $_.FullName -match '/bin/ffmpeg\.exe$' } | Select-Object -First 1

        if (-not $entry) {
            throw "no ffmpeg.exe in the download"
        }

        New-Item -ItemType Directory -Force -Path $Dest | Out-Null
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, "$Exe.part", $true)
    } finally {
        $archive.Dispose()
    }

    Move-Item -LiteralPath "$Exe.part" -Destination $Exe -Force
    exit 0
} catch {
    Write-Host "   ffmpeg: $($_.Exception.Message)"
    Remove-Item -LiteralPath "$Exe.part" -Force -ErrorAction SilentlyContinue
    exit 1
} finally {
    Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue
}
