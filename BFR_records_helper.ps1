# Bledder's First Room Challenges: world records helper.
#
# Game scripts can't reach the internet, so this does it for them. At game over the mod writes the run
# to scriptdata\firstrooms\wr_request.txt; this sends it to the records sheet (which saves it only if it
# was on the room's defaults all game) and writes the sheet's answer, the world record for that room,
# zone and player count, to wr_reply.txt for the game over screen.
#
# A run that couldn't be sent (this wasn't running, or no internet) isn't lost: the mod also writes each
# run worth keeping to its own run_<id>.txt, which stays until the sheet has taken it.
#
# When a run is the record, it also keeps that game's Theater demo, in storage\t6\BFR record demos (the
# game only keeps about 50 demos), and sends that film to the records sheet, so others can watch it from
# the Leaderboards. A film holds the game and your player name, nothing else. Every record's film is sent:
# it's the record's proof, so there's no setting to keep it back.
#
# It downloads the current records' films (the ones their players shared) into storage\t6\demos, named
# bfr_wr_<room>_<zone>_<n>p, for the Leaderboards' Watch button, and fetches one again if the game
# deletes it.
#
# It also writes Windows' list of sound devices to a file for the game's sound menu, so its labels are
# right whichever device is the Windows default. That stays on this PC.
#
# It also notes which room and zone each Theater film is (from film.txt, which the mod writes at the start
# of each game), so Theater shows the room's picture. That stays on this PC too.
#
# It also keeps your own best game in each room, zone and player count (world record or personal best)
# with its film, for the main menu's My Records page. That stays on this PC as well.
#
# It also keeps your Theater clips (the main menu's CLIPS page): their films stay on this PC unless you post
# a clip, which sends that clip's film to the records sheet for everyone to watch; it downloads someone
# else's clip when you pick it to watch.
#
# It only sends the runs, the record films and the clips you post, nothing else. While Black Ops 2 isn't
# open it sleeps, looking for the game every 10 seconds; while it's open it checks the file about once a
# second. install.bat sets it up (and, if you said yes, starts it with Windows). Run it with:
#   powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File BFR_records_helper.ps1
# Add -Once to answer a waiting request and stop (for testing). -Root and -WebAppUrl point it at a
# test folder (in place of storage\t6) and a test web app.

param([switch]$Once, [string]$Root, [string]$WebAppUrl, [switch]$Watch)

$ErrorActionPreference = 'Stop'

$WebApp = 'https://script.google.com/macros/s/AKfycbw13-FkHmbY6iU6sDReNgqvUWrh_cK68jHlwQuzk-E7NcP3XA-Y57Ff1b6crH-xD5KT0w/exec'

if ($WebAppUrl) {
    $WebApp = $WebAppUrl
}

# Where the game writes the mod's files: raw\scriptdata when the menu runs as a loose script, and (as
# far as is known) the mod's own folder when it runs as the zm_bfr mod. Each is watched; a reply goes
# next to its request.
$T6 = Join-Path $env:LOCALAPPDATA 'Plutonium\storage\t6'

if ($Root) {
    $T6 = $Root
}

# The choices made at install: discord_id (Discord pings, set by Discord pings.bat). (upload_films isn't
# read at the moment: a record's film is always sent.)
$Settings = Join-Path $PSScriptRoot 'settings.txt'
$Dirs = @(
    (Join-Path $T6 'raw\scriptdata\firstrooms'),
    (Join-Path $T6 'mods\zm_bfr\scriptdata\firstrooms'),
    (Join-Path $T6 'mods\zm_bfr\raw\scriptdata\firstrooms')
)
$Dir = $Dirs[0]
$Log = Join-Path $Dir 'wr_helper_log.txt'

# One copy at a time. (A test run on its own folder doesn't count.)
$mutexName = 'Local\BFR_records_helper'

if ($Root) {
    $mutexName += '_test'
}

# The watch (v1.192): the helper had stopped now and then with nothing in its log, and records, films and
# the in-game leaderboard stopped with it until the PC restarted. So a second, tiny copy of this script
# (-Watch, started by the helper, hidden) looks every 30 seconds for the helper (its "one copy" lock) and
# starts it again if it's gone, noting in the log when it was last seen (alive.txt). The helper starts the
# watch again if that's gone. Each is started on its own (through Windows' process service, not as the
# other's child), so one stopping doesn't take the other with it. A new version of this file (an update):
# the watch stops, and the new helper starts a new one.
$AliveFile = Join-Path $PSScriptRoot 'alive.txt'
$watchName = $mutexName + '_watch'
$PowerShellExe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'

function Start-Hidden([string]$arguments) {
    $line = "`"$PowerShellExe`" -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$PSCommandPath`" $arguments"
    $startup = New-CimInstance -ClassName Win32_ProcessStartup -ClientOnly -Property @{ ShowWindow = [uint16]0 }
    $r = Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = $line.Trim(); ProcessStartupInformation = $startup }
    return $r.ReturnValue
}

function Get-ExtraArgs {
    $more = ''

    if ($Root) {
        $more += " -Root `"$Root`""
    }

    if ($WebAppUrl) {
        $more += " -WebAppUrl `"$WebAppUrl`""
    }

    return $more
}

if ($Watch) {
    $watchMutex = New-Object System.Threading.Mutex($false, $watchName)

    if (-not $watchMutex.WaitOne(0)) {
        exit
    }

    $mine = (Get-Item -LiteralPath $PSCommandPath).LastWriteTimeUtc

    while ($true) {
        Start-Sleep -Seconds 30

        try {
            if ((Get-Item -LiteralPath $PSCommandPath).LastWriteTimeUtc -ne $mine) {
                # (A new version (an update): the new helper starts a new watch. If the new helper isn't
                # running a little later, this starts it first, then goes.)
                Start-Sleep -Seconds 20
                $held = $null

                if ([System.Threading.Mutex]::TryOpenExisting($mutexName, [ref]$held)) {
                    $held.Dispose()
                } else {
                    $result = ''

                    try {
                        $result = Start-Hidden (Get-ExtraArgs)
                    } catch {
                        $result = $_.Exception.Message
                    }

                    try {
                        Add-Content -Path $Log -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + "  watch: the new helper wasn't running after the update: started it ($result)")
                    } catch {
                    }
                }

                exit
            }
        } catch {
            exit
        }

        $held = $null

        if ([System.Threading.Mutex]::TryOpenExisting($mutexName, [ref]$held)) {
            $held.Dispose()
            continue
        }

        $seen = ''

        try {
            $seen = "$(Get-Content -LiteralPath $AliveFile -TotalCount 1)"
        } catch {
        }

        $result = ''

        try {
            $result = Start-Hidden (Get-ExtraArgs)
        } catch {
            $result = $_.Exception.Message
        }

        try {
            Add-Content -Path $Log -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + "  watch: the helper wasn't running (last seen $seen): started it again ($result)")
        } catch {
        }
    }
}

$mutex = New-Object System.Threading.Mutex($false, $mutexName)

if (-not $mutex.WaitOne(0)) {
    exit
}

# (Windows PowerShell 5.1 doesn't use TLS 1.2 by default, and Google needs it.)
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

function Write-Log([string]$text) {
    try {
        if ((Test-Path $Log) -and (Get-Item $Log).Length -gt 100KB) {
            Remove-Item $Log
        }

        Add-Content -Path $Log -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '  ' + $text)
    } catch {
    }
}

# The run from the request file's "key=value" lines.
function Read-Run([string]$path) {
    $run = @{}

    foreach ($line in [IO.File]::ReadAllLines($path)) {
        $i = $line.IndexOf('=')

        if ($i -gt 0) {
            $run[$line.Substring(0, $i)] = $line.Substring($i + 1)
        }
    }

    return $run
}

# The sheet's answer ("BFR|none" or "BFR|<1 if this run is the record>|<names>|<round>|<ms>"), or null.
# Google answers with a redirect to the real reply, which this follows.
function Send-Run($run) {
    $fields = @{
        room = $run.room
        roomname = $run.roomname
        map = $run.map
        zone = $run.zone
        players = $run.players
        names = ($run.names -replace '\|', '/')
        round = $run.round
        ms = $run.ms
    }

    # (From newer versions of the mod: the round the game started on, and the mod's version.)
    foreach ($k in 'start', 'version') {
        if ("$($run[$k])" -ne '') {
            $fields[$k] = $run[$k]
        }
    }

    $method = 'Get'

    if ($run.save -eq '1') {
        $method = 'Post'
    }

    $response = Invoke-WebRequest -Uri $WebApp -Method $method -Body $fields -UseBasicParsing -TimeoutSec 30
    $text = $response.Content

    if ($text -is [byte[]]) {
        $text = [Text.Encoding]::UTF8.GetString($text)
    }

    $text = "$text".Trim()

    if (-not $text.StartsWith('BFR|') -or $text -eq 'BFR|error') {
        Write-Log "unexpected answer: $($text.Substring(0, [Math]::Min(80, $text.Length)))"
        return $null
    }

    return $text
}

# Whether the sheet's answer asks for this run's film: its last field ("BFR|<record>|<names>|<round>|<ms>|
# <film wanted>"), or, from a sheet without that field, whether the run is the record. The film is wanted
# when no proven run beats this one.
function Test-FilmWanted([string]$answer) {
    $parts = $answer.Split('|')

    if ($parts.Count -ge 6) {
        # (The record's film is always wanted, whatever that field says.)
        return ($parts[5] -eq '1' -or $answer.StartsWith('BFR|1|'))
    }

    return $answer.StartsWith('BFR|1|')
}

# A run worth keeping (one to save on the sheet, or a new personal best) is also written by the game to
# its own file, run_<id>.txt, next to the request. The request is only good for its game over screen and
# the next game writes over it; the run file stays until the sheet has taken the run, so a record set
# while this wasn't running, or while the sheet couldn't be reached, is sent later (Send-PendingRuns).
function Get-RunFile([string]$dir, $run) {
    return Join-Path $dir ('run_' + ("$($run.id)" -replace '[^0-9A-Za-z_-]', '_') + '.txt')
}

function Write-RunFile([string]$path, $run, [DateTime]$time) {
    $lines = foreach ($k in 'id', 'room', 'roomname', 'map', 'zone', 'players', 'names', 'round', 'ms', 'save', 'pb', 'start', 'version') {
        "$k=$($run[$k])"
    }

    [IO.File]::WriteAllLines($path, $lines)
    (Get-Item -LiteralPath $path).LastWriteTime = $time
}

function Answer-Request([string]$dir) {
    $Request = Join-Path $dir 'wr_request.txt'
    $Reply = Join-Path $dir 'wr_reply.txt'

    if (-not (Test-Path $Request)) {
        return $false
    }

    # (Give the game a moment to finish writing it.)
    Start-Sleep -Milliseconds 200

    # Taken in one move, then read: the game can't write its next request in between and have it deleted
    # unread. (If the game still has it open, it's taken on the next look.)
    $taken = "$Request.taken"

    try {
        $requestTime = (Get-Item -LiteralPath $Request).LastWriteTime
        Move-Item -LiteralPath $Request -Destination $taken -Force -ErrorAction Stop
        $run = Read-Run $taken
        Remove-Item -LiteralPath $taken -ErrorAction SilentlyContinue
    } catch {
        return $false
    }

    if (-not $run.id -or -not $run.room) {
        Write-Log 'request without an id or room, skipped'
        return
    }

    # A new personal best (the game says so): yours to keep, with its film, for My Records.
    $mine = ($run.pb -eq '1')
    $save = ($run.save -eq '1')
    $runFile = Get-RunFile $dir $run

    # A request left from when this wasn't running is too late for its game over screen. A run worth
    # keeping still goes to the sheet, from its run file.
    if (((Get-Date) - $requestTime).TotalMinutes -gt 2) {
        if (($save -or $mine) -and -not (Test-Path -LiteralPath $runFile)) {
            Write-RunFile $runFile $run $requestTime
        }

        return
    }

    $answer = $null

    try {
        $answer = Send-Run $run
    } catch {
        Write-Log "couldn't reach the sheet: $($_.Exception.Message)"
    }

    # (The film being recorded: the round this game got to, and whether it's a record, for Theater.)
    $isRecord = ($answer -and $answer.StartsWith('BFR|1|'))

    try {
        Note-FilmRound $run $isRecord $mine
    } catch {
        Write-Log "film round: $($_.Exception.Message)"
    }

    # (A co-op game: its film goes to the other players, Shared films.)
    try {
        Queue-ShareFilm $run $requestTime
    } catch {
        Write-Log "shared film: $($_.Exception.Message)"
    }

    if (-not $answer) {
        # (It may be a record: its film is kept now, and the run is sent again later.)
        if ($save -or $mine) {
            Queue-RecordDemo $run $requestTime $false $mine
        }

        if ($save) {
            if (-not (Test-Path -LiteralPath $runFile)) {
                Write-RunFile $runFile $run $requestTime
            }

            Write-Log "$($run.roomname) / $($run.zone) / $($run.players)p round $($run.round): not sent yet, will try again"
        } else {
            Remove-Item -LiteralPath $runFile -ErrorAction SilentlyContinue
        }

        return
    }

    $record = $answer.StartsWith('BFR|1|')
    $wanted = Test-FilmWanted $answer

    if ($record -or $mine -or $wanted) {
        Queue-RecordDemo $run $requestTime $true ($record -or $mine) $wanted
    }

    Remove-Item -LiteralPath $runFile -ErrorAction SilentlyContinue
    [IO.File]::WriteAllText($Reply, "$($run.id)|$answer`n")
    Write-Log "$($run.roomname) / $($run.zone) / $($run.players)p round $($run.round) save=$($run.save): $answer"
    return $true
}

# The runs still waiting in their run files: ones from while this wasn't running, or that the sheet
# couldn't be reached for. Each is tried once a minute until the sheet answers (for up to 30 days), and
# its film is kept meanwhile. (A run under 40 seconds old is left to its request, which answers the game
# over screen.)
$RunTried = @{}

function Send-PendingRuns {
    foreach ($dir in $Dirs) {
        foreach ($file in (Get-ChildItem -Path $dir -Filter 'run_*.txt' -File -ErrorAction SilentlyContinue)) {
            $time = $file.LastWriteTime
            $age = (Get-Date) - $time

            if ($age.TotalSeconds -lt 40) {
                continue
            }

            if ($RunTried.ContainsKey($file.FullName) -and ((Get-Date) - $RunTried[$file.FullName]).TotalSeconds -lt 60) {
                continue
            }

            $RunTried[$file.FullName] = Get-Date
            $run = Read-Run $file.FullName

            if (-not $run.id -or -not $run.room) {
                Remove-Item -LiteralPath $file.FullName -ErrorAction SilentlyContinue
                continue
            }

            $mine = ($run.pb -eq '1')

            # (A personal best that isn't for the sheet: only its film to keep.)
            if ($run.save -ne '1') {
                if ($mine) {
                    Queue-RecordDemo $run $time $true $true
                }

                Remove-Item -LiteralPath $file.FullName -ErrorAction SilentlyContinue
                continue
            }

            if ($age.TotalDays -gt 30) {
                Write-Log "gave up sending $($run.roomname) / $($run.zone) round $($run.round) of $($time.ToString('yyyy-MM-dd'))"
                Remove-Item -LiteralPath $file.FullName -ErrorAction SilentlyContinue
                continue
            }

            $answer = $null

            try {
                $answer = Send-Run $run
            } catch {
                Write-Log "couldn't reach the sheet: $($_.Exception.Message)"
            }

            if (-not $answer) {
                Queue-RecordDemo $run $time $false $mine
                continue
            }

            $record = $answer.StartsWith('BFR|1|')
            $wanted = Test-FilmWanted $answer

            if ($record -or $mine -or $wanted) {
                Queue-RecordDemo $run $time $true ($record -or $mine) $wanted
            } else {
                Clear-RecordDemo $run
            }

            Remove-Item -LiteralPath $file.FullName -ErrorAction SilentlyContinue
            $RunTried.Remove($file.FullName)
            Write-Log "$($run.roomname) / $($run.zone) / $($run.players)p round $($run.round) sent late (played $($time.ToString('yyyy-MM-dd HH:mm'))): $answer"
            $script:BoardAt = (Get-Date) - $BoardEvery + [TimeSpan]::FromSeconds(5)
        }
    }
}

# Whether a run is still waiting to reach the sheet (its film isn't offered to the sheet before it).
function Test-RunWaiting([string]$id) {
    $name = 'run_' + ($id -replace '[^0-9A-Za-z_-]', '_') + '.txt'

    foreach ($dir in $Dirs) {
        if (Test-Path -LiteralPath (Join-Path $dir $name)) {
            return $true
        }
    }

    return $false
}

# The record's demo: the game finishes a demo (and writes its .json) only when that recording ends, so
# a record is noted in "pending" and its demo copied once it's done: the first one started before the
# record and finished after it. (Under 2 KB is one of the game's empty demos.) If the game closed without
# finishing one, as in a crash, the demo it was writing is taken as it stands.
$DemoDir = Join-Path $T6 'demos'
$RecordDemos = Join-Path $T6 'BFR record demos'
$RecordPending = Join-Path $RecordDemos 'pending'
$LastOpen = Get-Date

# The runs whose film has been asked for (the last 300 ids): a run can be asked for twice, when the sheet
# couldn't be reached and again once it answered, and its film is only kept once.
$QueuedIds = Join-Path $RecordDemos 'queued ids.txt'

function Test-Queued([string]$id) {
    return ((Test-Path $QueuedIds) -and (@([IO.File]::ReadAllLines($QueuedIds)) -contains $id))
}

function Add-Queued([string]$id) {
    $ids = @()

    if (Test-Path $QueuedIds) {
        $ids = @([IO.File]::ReadAllLines($QueuedIds) | Where-Object { $_ -and $_ -ne $id })
    }

    $ids = @($ids + $id | Select-Object -Last 300)
    New-Item -ItemType Directory -Force -Path $RecordDemos | Out-Null
    [IO.File]::WriteAllLines($QueuedIds, [string[]]$ids)
}

# $checked: the sheet has answered for this run. $mine: it goes on My Records (a new personal best, or the
# world record). $record: the sheet wants its film (no proven run beats it), so the film is sent.
function Queue-RecordDemo($run, [DateTime]$time, [bool]$checked, [bool]$mine = $false, [bool]$record = $false) {
    $id = "$($run.id)"
    $path = Join-Path $RecordPending (($id -replace '[^0-9A-Za-z_-]', '_') + '.json')
    $before = $null

    if (Test-Path -LiteralPath $path) {
        try {
            $before = [IO.File]::ReadAllText($path) | ConvertFrom-Json
        } catch {
        }
    }

    # (Its film is kept already: nothing more to do.)
    if (-not $before -and (Test-Queued $id)) {
        return
    }

    $wasMine = $false

    if ($before) {
        $wasMine = [bool]$before.mine
        $checked = $checked -or [bool]$before.checked
        $mine = $mine -or $wasMine
        $record = $record -or [bool]$before.record
    }

    if ($mine -and -not $wasMine) {
        $added = $true

        try {
            $added = [bool](Add-MyRecord $run $time)
        } catch {
            Write-Log "my records: $($_.Exception.Message)"
        }

        # (Not the record, and My Records already has a higher round for it: no film to keep.)
        if (-not $added) {
            $mine = $false

            if ($checked -and -not $record) {
                return
            }
        }
    }

    New-Item -ItemType Directory -Force -Path $RecordPending | Out-Null
    Add-Queued $id
    $note = @{
        record = $record
        id = "$($run.id)"
        time = $time.ToString('o')
        room = "$($run.room)"
        map = "$($run.map)"
        ms = "$($run.ms)"
        roomname = "$($run.roomname)"
        zone = "$($run.zone)"
        players = "$($run.players)"
        names = "$($run.names)"
        round = "$($run.round)"
        checked = $checked
        mine = $mine
    }
    [IO.File]::WriteAllText($path, ($note | ConvertTo-Json))

    if (-not $before) {
        Write-Log "record demo to keep: $($note.roomname) / $($note.zone) round $($note.round)"
    }
}

# A run sent late turned out to be neither the record nor a personal best: its film needn't be kept (if
# it hasn't been already).
function Clear-RecordDemo($run) {
    $path = Join-Path $RecordPending (("$($run.id)" -replace '[^0-9A-Za-z_-]', '_') + '.json')

    if (Test-Path -LiteralPath $path) {
        try {
            $note = [IO.File]::ReadAllText($path) | ConvertFrom-Json

            if (-not $note.mine) {
                Remove-Item -LiteralPath $path
            }
        } catch {
        }
    }
}

# Whether the game has finished a film: its .json has the film's length (the game writes the .json when
# recording starts, with no length, and again when it ends).
function Test-FilmFinished([string]$jsonPath) {
    if (-not (Test-Path -LiteralPath $jsonPath)) {
        return $false
    }

    try {
        return ([IO.File]::ReadAllText($jsonPath) -match '"length"\s*:\s*"[^"]')
    } catch {
        return $false
    }
}

# When a demo started, from its name (zclassic_zm_transit_11_5_2026_1_56.demo), or null.
function Get-DemoStart([string]$name) {
    if ($name -match '_(\d+)_(\d+)_(\d{4})_(\d+)_(\d+)\.demo$') {
        return Get-Date -Year $matches[3] -Month $matches[1] -Day $matches[2] -Hour $matches[4] -Minute $matches[5] -Second 0 -Millisecond 0
    }

    return $null
}

function Find-RecordDemo([DateTime]$time, [bool]$gameClosed) {
    $finished = $null
    $finishedAt = $null
    $unfinished = $null

    foreach ($demo in (Get-ChildItem -Path $DemoDir -Filter '*.demo' -File -ErrorAction SilentlyContinue)) {
        $start = Get-DemoStart $demo.Name

        if ($demo.Length -lt 2048 -or $null -eq $start -or $start -gt $time) {
            continue
        }

        $json = [IO.Path]::ChangeExtension($demo.FullName, '.json')

        if (Test-FilmFinished $json) {
            $end = (Get-Item $json).LastWriteTime

            if ($end -ge $time.AddSeconds(-5) -and ($null -eq $finished -or $end -lt $finishedAt)) {
                $finished = $demo
                $finishedAt = $end
            }
        } elseif ($gameClosed -and $demo.LastWriteTime -ge $time.AddSeconds(-30)) {
            # (Never finished: the game closed or crashed first. Its last piece can be from a little before
            # the record: the game writes a film in blocks.)
            $unfinished = $demo
        }
    }

    if ($finished) {
        return $finished
    }

    return $unfinished
}

function Save-RecordDemos([bool]$gameClosed) {
    foreach ($file in (Get-ChildItem -Path $RecordPending -Filter '*.json' -File -ErrorAction SilentlyContinue)) {
        $note = [IO.File]::ReadAllText($file.FullName) | ConvertFrom-Json
        $time = [DateTime]::Parse($note.time, $null, [Globalization.DateTimeStyles]::RoundtripKind)
        $demo = Find-RecordDemo $time $gameClosed

        if (-not $demo) {
            if (((Get-Date) - $time).TotalDays -gt 7) {
                Write-Log "no demo found for the record of $($note.time)"
                Remove-Item $file.FullName
            }

            continue
        }

        $label = "$($note.roomname) - $($note.zone) - $($note.players)p - Round $($note.round) - " + $time.ToString('yyyy-MM-dd HH-mm')

        if (-not $note.checked) {
            $label += ' (not checked)'
        }

        $folder = Join-Path $RecordDemos (($label -replace '[\\/:*?"<>|]', '_').Trim())
        New-Item -ItemType Directory -Force -Path $folder | Out-Null

        # (Keeping the demo's own name, so copying it back to the demos folder puts it back in Theater.)
        foreach ($extension in '.demo', '.json', '.data') {
            $from = [IO.Path]::ChangeExtension($demo.FullName, $extension)

            if (Test-Path $from) {
                Copy-Item -LiteralPath $from -Destination $folder -Force
            }
        }

        $text = "$($note.roomname) / $($note.zone) / $($note.players) players`r`nRound $($note.round)`r`n$($note.names)`r`nSet $($time.ToString('yyyy-MM-dd HH:mm:ss'))`r`n"
        [IO.File]::WriteAllText((Join-Path $folder 'record.txt'), $text)
        Remove-Item $file.FullName
        Write-Log "record demo kept: $($demo.Name) in $label"

        if ($note.mine) {
            try {
                Set-MyRecordFilm "$($note.id)" (Split-Path $folder -Leaf) $demo.Name
            } catch {
                Write-Log "my records: $($_.Exception.Message)"
            }
        }

        # A world record's film goes to the sheet, for the Leaderboards (unless settings.txt says
        # no choice in it: the film is the record's proof). One the sheet hasn't answered for yet is offered too, once its run is sent:
        # the sheet takes a film only if its run is the record.
        if ($note.room -and "$($note.ms)" -ne '' -and ($note.record -or -not $note.checked)) {
            Queue-FilmUpload $note (Join-Path $folder $demo.Name)
        }
    }
}

# ---- My Records ----
# Your own best game in each room, zone and player count, with its film: the list is in
# BFR record demos\my records.json, each film in its own folder there (as record demos are kept). A new
# best replaces the old one and its film. The films are also put in the demos folder as
# bfr_my_<room>_<zone>_<n>p (and put back if the game deletes them: it keeps about 50), so the menu's My
# Records page can play them; the page reads bfrmyrecordsdata.lua in the mod's ui\t6 folder.
$MyList = Join-Path $RecordDemos 'my records.json'
$MyLua = Join-Path $T6 'mods\zm_bfr\ui\t6\bfrmyrecordsdata.lua'
$MyAt = [DateTime]::MinValue
$MyFields = @('id', 'time', 'room', 'roomname', 'zone', 'players', 'names', 'round', 'ms', 'folder', 'demo')

function Read-MyRecords {
    $list = @{}

    if (Test-Path $MyList) {
        $data = [IO.File]::ReadAllText($MyList) | ConvertFrom-Json

        foreach ($p in $data.PSObject.Properties) {
            $entry = @{}

            foreach ($f in $MyFields) {
                $entry[$f] = "$($p.Value.$f)"
            }

            # (Beta 1.1: the Garage's Backlot is the Alley everywhere, old records too.)
            $name = $p.Name

            if ($entry.room -eq 'garage' -and $entry.zone -eq 'Backlot') {
                $entry.zone = 'Alley'
                $name = "garage|Alley|$($entry.players)"
            }

            $list[$name] = $entry
        }
    }

    return $list
}

function Save-MyRecords($list) {
    New-Item -ItemType Directory -Force -Path $RecordDemos | Out-Null
    [IO.File]::WriteAllText($MyList, ($list | ConvertTo-Json))
}

function Get-MyFilmName($entry) {
    $zone = ("$($entry.zone)".ToLowerInvariant() -replace '[^a-z0-9]', '')
    $room = ("$($entry.room)".ToLowerInvariant() -replace '[^a-z0-9]', '')
    return "bfr_my_${room}_${zone}_$([int]$entry.players)p"
}

# A kept folder of an entry, only if it really is one of the folders in BFR record demos.
function Remove-MyFolder($entry) {
    $name = "$($entry.folder)"

    if ($name -and $name.IndexOfAny([char[]]'\/') -lt 0 -and $name -notin 'pending', 'uploads') {
        $path = Join-Path $RecordDemos $name

        if (Test-Path -LiteralPath $path -PathType Container) {
            Remove-Item -LiteralPath $path -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

function Remove-MyFilm($entry) {
    $path = Join-Path $DemoDir ((Get-MyFilmName $entry) + '.demo')
    Remove-Item -LiteralPath $path -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath ([IO.Path]::ChangeExtension($path, '.json')) -ErrorAction SilentlyContinue
}

# This run is your new best for its room, zone and player count (its film is added once it's saved).
function Add-MyRecord($run, [DateTime]$time) {
    $list = Read-MyRecords
    $key = "$($run.room)|$($run.zone)|$($run.players)"

    # (Never a lower round over a higher one: a world record can be below your own best, when your best
    # never reached the sheet. A tie keeps the first, as records do.)
    if ($list.ContainsKey($key) -and [int]$list[$key].round -ge [int]$run.round) {
        return $false
    }

    if ($list.ContainsKey($key)) {
        Remove-MyFolder $list[$key]
        Remove-MyFilm $list[$key]
    }

    $list[$key] = @{
        id = "$($run.id)"
        time = $time.ToString('o')
        room = "$($run.room)"
        roomname = "$($run.roomname)"
        zone = "$($run.zone)"
        players = "$($run.players)"
        names = "$($run.names)"
        round = "$($run.round)"
        ms = "$($run.ms)"
        folder = ''
        demo = ''
    }
    Save-MyRecords $list
    Write-Log "my records: $($run.roomname) / $($run.zone) / $($run.players)p round $($run.round)"
    Write-MyRecordsLua
    return $true
}

function Set-MyRecordFilm([string]$id, [string]$folder, [string]$demo) {
    $list = Read-MyRecords

    foreach ($key in @($list.Keys)) {
        if ($list[$key].id -eq $id) {
            $list[$key].folder = $folder
            $list[$key].demo = $demo
            Remove-MyFilm $list[$key]
            Save-MyRecords $list
            Sync-MyFilms
            Write-MyRecordsLua
            return
        }
    }
}

# Each entry's film into the demos folder under its My Records name, if it isn't there (or is another).
function Sync-MyFilms {
    $list = Read-MyRecords

    foreach ($entry in $list.Values) {
        if (-not $entry.folder -or -not $entry.demo) {
            continue
        }

        $from = Join-Path (Join-Path $RecordDemos $entry.folder) $entry.demo
        $to = Join-Path $DemoDir ((Get-MyFilmName $entry) + '.demo')

        if (-not (Test-Path -LiteralPath $from)) {
            continue
        }

        if ((Test-Path -LiteralPath $to) -and (Get-Item -LiteralPath $to).Length -eq (Get-Item -LiteralPath $from).Length) {
            continue
        }

        New-Item -ItemType Directory -Force -Path $DemoDir | Out-Null
        $fromJson = [IO.Path]::ChangeExtension($from, '.json')

        # (The film first, then its .json, which is what lists it in Theater.)
        Copy-Item -LiteralPath $from -Destination $to -Force

        if (Test-Path -LiteralPath $fromJson) {
            Copy-Item -LiteralPath $fromJson -Destination ([IO.Path]::ChangeExtension($to, '.json')) -Force
        }
    }
}

# What the sheet last answered for each run's film (the last 300), so a film it refused for good isn't
# offered again.
$FilmAnswers = Join-Path $RecordDemos 'film answers.txt'

function Get-FilmAnswer([string]$id) {
    if (Test-Path $FilmAnswers) {
        foreach ($line in [IO.File]::ReadAllLines($FilmAnswers)) {
            if ($line.StartsWith("$id=")) {
                return $line.Substring($id.Length + 1)
            }
        }
    }

    return ''
}

function Set-FilmAnswer([string]$id, [string]$answer) {
    $lines = @()

    if (Test-Path $FilmAnswers) {
        $lines = @([IO.File]::ReadAllLines($FilmAnswers) | Where-Object { $_ -and -not $_.StartsWith("$id=") })
    }

    $lines = @($lines + "$id=$answer" | Select-Object -Last 300)
    New-Item -ItemType Directory -Force -Path $RecordDemos | Out-Null
    [IO.File]::WriteAllLines($FilmAnswers, [string[]]$lines)
}

# A record of yours that the records page shows without its film (the upload was lost, the film was
# deleted from the sheet, or the run only became the record later): its film is sent again, from the
# copy kept here. At most once an hour for each.
$RepairTried = @{}

function Repair-RecordFilms {
    if (-not $script:BoardData) {
        return
    }

    foreach ($entry in (Read-MyRecords).Values) {
        if (-not $entry.folder -or -not $entry.demo -or "$($entry.ms)" -eq '' -or -not $entry.id) {
            continue
        }

        if ($RepairTried.ContainsKey($entry.id) -and ((Get-Date) - $RepairTried[$entry.id]).TotalMinutes -lt 60) {
            continue
        }

        # (The sheet has already said no to this film for good: not a film of that run, or too old.)
        if ((Get-FilmAnswer $entry.id) -match '^BFR\|film\|(bad|old)') {
            continue
        }

        $cell = Get-BoardCell $entry

        if ($null -eq $cell -or "$($cell.round)" -ne $entry.round -or "$($cell.names)" -ne ($entry.names -replace '\|', '/') -or $null -ne $cell.film) {
            continue
        }

        $demo = Join-Path (Join-Path $RecordDemos $entry.folder) $entry.demo

        if (-not (Test-Path -LiteralPath $demo) -or (Test-RunWaiting $entry.id)) {
            continue
        }

        $RepairTried[$entry.id] = Get-Date
        Queue-FilmUpload $entry $demo
        Write-Log "record film missing on the sheet for $($entry.roomname) / $($entry.zone) round $($entry.round): sending it again"
    }
}

# The records page's cell for an entry's room, zone and player count, or null.
function Get-BoardCell($entry) {
    foreach ($map in $script:BoardData.maps) {
        foreach ($room in $map.rooms) {
            if ("$($room.id)" -ne $entry.room) {
                continue
            }

            foreach ($row in $room.rows) {
                if ("$($row.zone)" -eq $entry.zone) {
                    return @($row.cells)[[int]$entry.players - 1]
                }
            }
        }
    }

    return $null
}

# Whether an entry is the world record right now, by the records page (the same round and names).
function Test-MyWorldRecord($entry) {
    if (-not $script:BoardData) {
        return $false
    }

    foreach ($map in $script:BoardData.maps) {
        foreach ($room in $map.rooms) {
            if ("$($room.id)" -ne $entry.room) {
                continue
            }

            foreach ($row in $room.rows) {
                if ("$($row.zone)" -ne $entry.zone) {
                    continue
                }

                $cell = @($row.cells)[[int]$entry.players - 1]

                if ($null -ne $cell -and "$($cell.round)" -eq $entry.round -and "$($cell.names)" -eq ($entry.names -replace '\|', '/')) {
                    return $true
                }
            }
        }
    }

    return $false
}

function Write-MyRecordsLua {
    if (-not (Test-Path (Join-Path $T6 'mods\zm_bfr'))) {
        return
    }

    $list = Read-MyRecords
    $lua = New-Object Text.StringBuilder
    [void]$lua.AppendLine('-- Your own best games, for the main menu''s My Records. Written by BFR_records_helper.ps1.')
    [void]$lua.AppendLine('CoD.BFRMyRecordsData = {')
    [void]$lua.AppendLine("`trecords = {")

    foreach ($entry in ($list.Values | Sort-Object { $_.time } -Descending)) {
        $time = [DateTime]::Parse($entry.time, $null, [Globalization.DateTimeStyles]::RoundtripKind)
        $film = ''
        $filmName = Get-MyFilmName $entry

        if (Test-Path (Join-Path $DemoDir "$filmName.demo")) {
            $film = ", film = $(Lua-String $filmName)"
        }

        $wr = 'false'

        if (Test-MyWorldRecord $entry) {
            $wr = 'true'
        }

        [void]$lua.AppendLine("`t`t{ room = $(Lua-String $entry.room), name = $(Lua-String $entry.roomname), zone = $(Lua-String $entry.zone), players = $([int]$entry.players), round = $([int]$entry.round), names = $(Lua-String $entry.names), date = $(Lua-String $time.ToString('MMM d, yyyy')), wr = $wr$film },")
    }

    [void]$lua.AppendLine("`t}")
    [void]$lua.AppendLine('}')
    $text = $lua.ToString()

    if ((Test-Path $MyLua) -and [IO.File]::ReadAllText($MyLua) -eq $text) {
        return
    }

    New-Item -ItemType Directory -Force -Path (Split-Path $MyLua) | Out-Null
    $tmp = "$MyLua.tmp"
    [IO.File]::WriteAllText($tmp, $text, (New-Object Text.UTF8Encoding($false)))

    if (Test-Path $MyLua) {
        [IO.File]::Replace($tmp, $MyLua, [NullString]::Value)
    } else {
        [IO.File]::Move($tmp, $MyLua)
    }
}

# ---- Record films ----

function Get-Setting([string]$name) {
    if (-not (Test-Path $Settings)) {
        return ''
    }

    foreach ($line in [IO.File]::ReadAllLines($Settings)) {
        $i = $line.IndexOf('=')

        if ($i -gt 0 -and $line.Substring(0, $i).Trim() -eq $name) {
            return $line.Substring($i + 1).Trim().ToLowerInvariant()
        }
    }

    return ''
}

# The biggest film sent or taken (as the sheet's FILM_MAX).
$FilmMax = 25MB

# Whether the bytes are laid out as a Theater film: chunks of [u32 compressed size, u32 size, the
# compressed data], then an 8-byte tail. (The game reads these files, so a downloaded one is checked
# before it goes in the demos folder.)
function Test-Film([byte[]]$bytes) {
    $n = $bytes.Length

    if ($n -lt 2048 -or $n -gt $FilmMax) {
        return $false
    }

    $o = 0
    $chunks = 0

    while ($o + 8 -le $n - 8) {
        $comp = [BitConverter]::ToUInt32($bytes, $o)
        $raw = [BitConverter]::ToUInt32($bytes, $o + 4)

        if ($comp -lt 1 -or $raw -lt 1 -or $raw -gt 4MB -or ($o + 8 + $comp) -gt ($n - 8)) {
            return $false
        }

        $o += 8 + [int64]$comp
        $chunks++
    }

    return ($chunks -gt 0 -and $o -eq $n - 8)
}

# A film's .json with only the game's own fields (as the sheet's filmJson_), or null if it isn't one.
# (bfrparts: a montage's clips' lengths in seconds, "6.20,6.25,...", put in by Step-Montages.)
$FilmJsonKeys = @('date', 'gamemodegroup', 'gametype', 'length', 'location', 'map', 'mod', 'revision', 'server', 'timestamp', 'bfrparts')

function Get-CleanFilmJson([string]$text) {
    try {
        $data = $text | ConvertFrom-Json
    } catch {
        return $null
    }

    if ($null -eq $data -or -not ($data.map -is [string])) {
        return $null
    }

    $clean = [ordered]@{}

    foreach ($k in $FilmJsonKeys) {
        if ($null -ne $data.$k) {
            $v = "$($data.$k)"
            $clean[$k] = $v.Substring(0, [Math]::Min(100, $v.Length))
        }
    }

    return ($clean | ConvertTo-Json -Compress)
}

# Films waiting to be sent: a note each in BFR record demos\uploads, tried until the sheet answers (every
# 5 minutes while it can't be reached, for up to a week).
$UploadDir = Join-Path $RecordDemos 'uploads'
$UploadEvery = [TimeSpan]::FromMinutes(5)
$UploadTried = @{}

function Queue-FilmUpload($note, [string]$demoPath) {
    New-Item -ItemType Directory -Force -Path $UploadDir | Out-Null
    $upload = @{
        id = "$($note.id)"
        time = "$($note.time)"
        room = "$($note.room)"
        map = "$($note.map)"
        roomname = "$($note.roomname)"
        zone = "$($note.zone)"
        players = "$($note.players)"
        names = "$($note.names)"
        round = "$($note.round)"
        ms = "$($note.ms)"
        demo = $demoPath
    }
    $name = ($upload.id -replace '[^0-9A-Za-z_-]', '_') + '.json'
    [IO.File]::WriteAllText((Join-Path $UploadDir $name), ($upload | ConvertTo-Json))
}

function Send-FilmUploads {
    foreach ($file in (Get-ChildItem -Path $UploadDir -Filter '*.json' -File -ErrorAction SilentlyContinue)) {
        if ($UploadTried.ContainsKey($file.Name) -and ((Get-Date) - $UploadTried[$file.Name]) -lt $UploadEvery) {
            continue
        }

        $u = [IO.File]::ReadAllText($file.FullName) | ConvertFrom-Json

        # (Its run first: the sheet only takes the film of a run it has.)
        if (Test-RunWaiting "$($u.id)") {
            continue
        }

        $UploadTried[$file.Name] = Get-Date
        $time = [DateTime]::Parse($u.time, $null, [Globalization.DateTimeStyles]::RoundtripKind)
        $jsonPath = [IO.Path]::ChangeExtension($u.demo, '.json')

        if (-not (Test-Path -LiteralPath $u.demo)) {
            Remove-Item $file.FullName
            continue
        }

        $bytes = [IO.File]::ReadAllBytes($u.demo)
        $json = $null

        if (Test-Path -LiteralPath $jsonPath) {
            $json = Get-CleanFilmJson ([IO.File]::ReadAllText($jsonPath))
        }

        if (-not (Test-Film $bytes) -or -not $json) {
            Write-Log "film upload: $([IO.Path]::GetFileName($u.demo)) isn't a whole film (or is too big), not sent"
            Remove-Item $file.FullName
            continue
        }

        $fields = @{
            action = 'film'
            room = $u.room
            roomname = $u.roomname
            map = $u.map
            zone = $u.zone
            players = $u.players
            names = ($u.names -replace '\|', '/')
            round = $u.round
            ms = $u.ms
            demo = [Convert]::ToBase64String($bytes)
            json = $json
        }

        try {
            $response = Invoke-WebRequest -Uri $WebApp -Method Post -Body $fields -UseBasicParsing -TimeoutSec 180
            $text = $response.Content

            if ($text -is [byte[]]) {
                $text = [Text.Encoding]::UTF8.GetString($text)
            }

            $text = "$text".Trim()
        } catch {
            $text = ''
            Write-Log "film upload: couldn't reach the sheet: $($_.Exception.Message)"
        }

        # Any answer from the sheet is final (taken, already has it, not the record, too old, not a film).
        if ($text.StartsWith('BFR|film|')) {
            Set-FilmAnswer "$($u.id)" $text
            Write-Log "film upload: $($u.roomname) / $($u.zone) / $($u.players)p round $($u.round): $text"
            Remove-Item $file.FullName
            $script:BoardAt = (Get-Date) - $BoardEvery + [TimeSpan]::FromSeconds(5)
        } elseif (((Get-Date) - $time).TotalDays -gt 7) {
            Write-Log "film upload: gave up on $($u.roomname) / $($u.zone) round $($u.round)"
            Remove-Item $file.FullName
        } elseif ($text) {
            Write-Log "film upload: unexpected answer: $($text.Substring(0, [Math]::Min(80, $text.Length)))"
        }
    }
}

# ---- Shared films ----
#
# In co-op only the host's game records a film. So at the game over of every co-op game, the
# host's helper notes it (BFR record demos\share out, a note each), and once the game has finished the film
# sends it to the records sheet (POST action=share) with everyone's names. The other players' helpers ask
# the sheet for films shared with their game name (bfr_self_name) and put each in their demos folder under
# the host's own film name, so it's in Theater like a game they hosted; then they tell the sheet they have
# it, and once everyone has, the sheet deletes it (7 days at most). The sheet's side: Shared films in
# BFR_records_apps_script.gs.
$ShareDir = Join-Path $RecordDemos 'share out'
$ShareTried = @{}
$ShareAt = [DateTime]::MinValue
$ShareFailed = @{}

function Queue-ShareFilm($run, [DateTime]$time) {
    [long]$ms = 0
    [int]$round = 0
    [int]$players = 0

    # (Only a game over has the time played; the start-of-game lookups don't.)
    if (-not [long]::TryParse("$($run.ms)", [ref]$ms) -or $ms -le 0 -or -not [int]::TryParse("$($run.round)", [ref]$round) -or $round -lt 1) {
        return
    }

    if (-not [int]::TryParse("$($run.players)", [ref]$players) -or $players -lt 2) {
        return
    }

    New-Item -ItemType Directory -Force -Path $ShareDir | Out-Null
    $note = @{
        id = "$($run.id)"
        time = $time.ToString('o')
        room = "$($run.room)"
        roomname = "$($run.roomname)"
        zone = "$($run.zone)"
        players = "$players"
        names = "$($run.names)"
        round = "$round"
    }
    $name = ("$($run.id)" -replace '[^0-9A-Za-z_-]', '_') + '.json'
    [IO.File]::WriteAllText((Join-Path $ShareDir $name), ($note | ConvertTo-Json))
    Write-Log "shared film: $($run.roomname) / $($run.zone) / $($players)p round $round to go to the other players"
}

# The host's side: each noted game's film to the sheet, once the game has finished it.
function Send-SharedFilms([bool]$gameClosed) {
    foreach ($file in (Get-ChildItem -Path $ShareDir -Filter '*.json' -File -ErrorAction SilentlyContinue)) {
        if ($ShareTried.ContainsKey($file.Name) -and ((Get-Date) - $ShareTried[$file.Name]) -lt $UploadEvery) {
            continue
        }

        $note = [IO.File]::ReadAllText($file.FullName) | ConvertFrom-Json
        $time = [DateTime]::Parse($note.time, $null, [Globalization.DateTimeStyles]::RoundtripKind)

        if (((Get-Date) - $time).TotalDays -gt 7) {
            Write-Log "shared film: gave up on $($note.roomname) / $($note.zone) round $($note.round)"
            Remove-Item $file.FullName
            continue
        }

        $demo = Find-RecordDemo $time $gameClosed

        if (-not $demo) {
            continue
        }

        $ShareTried[$file.Name] = Get-Date
        $jsonPath = [IO.Path]::ChangeExtension($demo.FullName, '.json')
        $bytes = [IO.File]::ReadAllBytes($demo.FullName)
        $json = $null

        if (Test-Path -LiteralPath $jsonPath) {
            $json = Get-CleanFilmJson ([IO.File]::ReadAllText($jsonPath))
        }

        if (-not (Test-Film $bytes) -or -not $json) {
            Write-Log "shared film: $($demo.Name) isn't a whole film (or is too big), not sent"
            Remove-Item $file.FullName
            continue
        }

        $fields = @{
            action = 'share'
            id = "$($note.id)"
            host = Get-SelfName
            names = "$($note.names)"
            room = "$($note.room)"
            roomname = "$($note.roomname)"
            zone = "$($note.zone)"
            players = "$($note.players)"
            round = "$($note.round)"
            film = [IO.Path]::GetFileNameWithoutExtension($demo.Name)
            demo = [Convert]::ToBase64String($bytes)
            json = $json
        }

        try {
            $response = Invoke-WebRequest -Uri $WebApp -Method Post -Body $fields -UseBasicParsing -TimeoutSec 180
            $text = $response.Content

            if ($text -is [byte[]]) {
                $text = [Text.Encoding]::UTF8.GetString($text)
            }

            $text = "$text".Trim()
        } catch {
            $text = ''
            Write-Log "shared film: couldn't reach the sheet: $($_.Exception.Message)"
        }

        # (Any answer from the sheet is final: shared, already shared, no one to share it with, not a film.)
        if ($text.StartsWith('BFR|share|') -and $text -ne 'BFR|share|error') {
            Write-Log "shared film: $($demo.Name) ($($note.roomname) / $($note.zone) round $($note.round)): $text"
            Remove-Item $file.FullName
        } elseif ($text) {
            Write-Log "shared film: unexpected answer: $($text.Substring(0, [Math]::Min(80, $text.Length)))"
        }
    }
}

# Everyone else's side: films shared with this player, into the demos folder. Asked at start, every
# 2 minutes while the game is open and every 15 while it's closed.
function Get-SharedFilms([bool]$open) {
    $every = 15

    if ($open) {
        $every = 2
    }

    if ($script:ShareAt -ne [DateTime]::MinValue -and ((Get-Date) - $script:ShareAt).TotalMinutes -lt $every) {
        return
    }

    $script:ShareAt = Get-Date
    $me = Get-SelfName

    if (-not $me) {
        return
    }

    $who = [uri]::EscapeDataString($me)
    $response = Invoke-WebRequest -Uri "$WebApp`?shared=$who" -UseBasicParsing -TimeoutSec 60
    $text = $response.Content

    if ($text -is [byte[]]) {
        $text = [Text.Encoding]::UTF8.GetString($text)
    }

    $changed = $false
    $downloaded = 0

    foreach ($line in "$text".Trim().Split("`n")) {
        $parts = $line.Trim().Split('|')

        if ($parts.Count -lt 8 -or $parts[0] -ne 'BFRSHARE') {
            continue
        }

        $id = $parts[1]
        $film = $parts[2]

        # (Not again for 10 minutes after a failed try.)
        if ($ShareFailed.ContainsKey($id) -and ((Get-Date) - $ShareFailed[$id]).TotalMinutes -lt 10) {
            continue
        }

        if ($film -notmatch '^[a-z]+_zm_[a-z]+_\d+_\d+_\d{4}_\d+_\d+$') {
            continue
        }

        $path = Join-Path $DemoDir "$film.demo"

        # (One of that name already there, this PC's own: it's left, and the sheet's told it's had.)
        if (-not (Test-Path -LiteralPath $path)) {
            # (While the game's open, one a look, so a game over isn't kept waiting: the rest next time.)
            if ($open -and $downloaded -ge 1) {
                break
            }

            $downloaded++
            $got = Invoke-WebRequest -Uri "$WebApp`?sharefilm=$([uri]::EscapeDataString($id))&who=$who" -UseBasicParsing -TimeoutSec 180
            $body = $got.Content

            if ($body -is [byte[]]) {
                $body = [Text.Encoding]::UTF8.GetString($body)
            }

            $f = "$body".Trim().Split('|')

            if ($f.Count -ne 5 -or $f[0] -ne 'BFRFILM' -or $f[1] -ne $film) {
                $ShareFailed[$id] = Get-Date
                Write-Log "shared film: couldn't get $film"
                continue
            }

            $bytes = [Convert]::FromBase64String($f[3])
            $json = Get-CleanFilmJson ([Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($f[4])))

            if (-not (Test-Film $bytes) -or -not $json) {
                $ShareFailed[$id] = Get-Date
                Write-Log "shared film: $film isn't a whole film, not kept"
                continue
            }

            New-Item -ItemType Directory -Force -Path $DemoDir | Out-Null
            [IO.File]::WriteAllText([IO.Path]::ChangeExtension($path, '.json'), $json)
            [IO.File]::WriteAllBytes($path, $bytes)

            # (Its room, zone and round for the Theater list, as a film recorded here.)
            $films = Read-Films
            $films[$film] = @{ room = "$($parts[3])"; zone = -1; zonename = "$($parts[4])"; round = [int]$parts[6]; rec = 0 }
            New-Item -ItemType Directory -Force -Path $RecordDemos | Out-Null
            [IO.File]::WriteAllText($FilmsList, ($films | ConvertTo-Json))
            $changed = $true
            Write-Log "shared film: $film from $($parts[7]) ($($parts[3]) / $($parts[4]) / $($parts[5])p round $($parts[6])) is in Theater"
        }

        $fields = @{ action = 'sharegot'; id = $id; who = $me }
        [void](Invoke-WebRequest -Uri $WebApp -Method Post -Body $fields -UseBasicParsing -TimeoutSec 60)
    }

    if ($changed) {
        Write-FilmsLua
    }
}

# The current records' films, downloaded into the demos folder as bfr_wr_<room>_<zone>_<n>p.demo (+ .json)
# for the Leaderboards' Watch, after each look at the records page. Which version each one is goes in
# BFR record demos\record films.json; a new record's film replaces the old one, a film that's no longer
# a record's is deleted, and one the game deleted (it keeps about 50 films) is fetched again.
$RecordFilms = Join-Path $RecordDemos 'record films.json'
# (bfr_wrm_: a record's montage, kept and downloaded the same way.)
$FilmNamePattern = '^bfr_wrm?_[a-z0-9]+_[a-z0-9]+_\d+p$'
$FilmFailed = @{}

function Read-RecordFilms {
    $have = @{}

    if (Test-Path $RecordFilms) {
        $data = [IO.File]::ReadAllText($RecordFilms) | ConvertFrom-Json

        foreach ($p in $data.PSObject.Properties) {
            $have[$p.Name] = "$($p.Value)"
        }
    }

    return $have
}

# The films the records page lists: name -> version.
function Get-WantedFilms($data) {
    $wanted = @{}

    foreach ($map in $data.maps) {
        foreach ($room in $map.rooms) {
            foreach ($row in $room.rows) {
                foreach ($cell in $row.cells) {
                    if ($null -ne $cell -and $null -ne $cell.film -and "$($cell.film.name)" -match $FilmNamePattern) {
                        $wanted["$($cell.film.name)"] = "$($cell.film.v)"
                    }

                    if ($null -ne $cell -and $null -ne $cell.montage -and "$($cell.montage.name)" -match '^bfr_wrm_') {
                        $wanted["$($cell.montage.name)"] = "$($cell.montage.v)"
                    }
                }
            }
        }
    }

    return $wanted
}

function Get-RecordFilm([string]$name) {
    $response = Invoke-WebRequest -Uri "$WebApp`?film=$name" -UseBasicParsing -TimeoutSec 120
    $text = $response.Content

    if ($text -is [byte[]]) {
        $text = [Text.Encoding]::UTF8.GetString($text)
    }

    $parts = "$text".Trim().Split('|')

    if ($parts.Count -ne 5 -or $parts[0] -ne 'BFRFILM' -or $parts[1] -ne $name) {
        return $null
    }

    $bytes = [Convert]::FromBase64String($parts[3])
    $json = Get-CleanFilmJson ([Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($parts[4])))

    if (-not (Test-Film $bytes) -or -not $json) {
        Write-Log "record film $name isn't a whole film, not kept"
        return $null
    }

    return @{ v = $parts[2]; bytes = $bytes; json = $json }
}

# $most: how many to download this time (a few while the game is open, so a game over isn't kept waiting).
function Sync-RecordFilms($data, [int]$most) {
    $wanted = Get-WantedFilms $data
    $have = Read-RecordFilms
    $changed = $false
    New-Item -ItemType Directory -Force -Path $DemoDir | Out-Null

    # (Films no longer a record's, or no longer shared.)
    foreach ($demo in (Get-ChildItem -Path $DemoDir -Filter 'bfr_wr*.demo' -File -ErrorAction SilentlyContinue)) {
        $name = [IO.Path]::GetFileNameWithoutExtension($demo.Name)

        if ($name -match $FilmNamePattern -and -not $wanted.ContainsKey($name)) {
            Remove-Item -LiteralPath $demo.FullName -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath ([IO.Path]::ChangeExtension($demo.FullName, '.json')) -ErrorAction SilentlyContinue
            Write-Log "record film $name removed (no longer the record's)"
        }
    }

    foreach ($name in @($have.Keys)) {
        if (-not $wanted.ContainsKey($name)) {
            $have.Remove($name)
            $changed = $true
        }
    }

    foreach ($name in ($wanted.Keys | Sort-Object)) {
        $path = Join-Path $DemoDir "$name.demo"

        if ((Test-Path $path) -and $have[$name] -eq $wanted[$name]) {
            continue
        }

        if ($most -le 0) {
            break
        }

        # (Not again for 10 minutes after a failed try.)
        if ($FilmFailed.ContainsKey($name) -and ((Get-Date) - $FilmFailed[$name]).TotalMinutes -lt 10) {
            continue
        }

        $most--

        try {
            $film = Get-RecordFilm $name
        } catch {
            $film = $null
            Write-Log "record film ${name}: $($_.Exception.Message)"
        }

        if (-not $film) {
            $FilmFailed[$name] = Get-Date
            continue
        }

        # (The film first, swapped in whole, then its .json, which is what lists it in Theater.)
        $tmp = "$path.tmp"
        [IO.File]::WriteAllBytes($tmp, $film.bytes)
        Remove-Item -LiteralPath $path -ErrorAction SilentlyContinue
        [IO.File]::Move($tmp, $path)
        [IO.File]::WriteAllText([IO.Path]::ChangeExtension($path, '.json'), $film.json, (New-Object Text.UTF8Encoding($false)))
        $have[$name] = $film.v
        $changed = $true

        if ($wanted[$name] -ne $film.v) {
            Write-Log "record film $name is version $($film.v), the page said $($wanted[$name])"
        }

        Write-Log "record film $name downloaded ($($film.bytes.Length) bytes)"
    }

    if ($changed) {
        New-Item -ItemType Directory -Force -Path $RecordDemos | Out-Null
        [IO.File]::WriteAllText($RecordFilms, ($have | ConvertTo-Json))
    }
}

# The main menu's Leaderboards: the records, as a Lua file in the mod's ui\t6 folder that the menu
# reads each time it opens (the menu can't reach the internet either). The records come from the
# records page, which carries them as JSON inside Google's wrapper. Your personal bests go in it too,
# from the mod's own files ("<players>p_pb_round <round>" lines in each zone's splits file).
$Board = Join-Path $T6 'mods\zm_bfr\ui\t6\bfrrecordsdata.lua'
$BoardEvery = [TimeSpan]::FromMinutes(1)
$BoardAt = [DateTime]::MinValue
$PBEvery = [TimeSpan]::FromSeconds(5)
$PBAt = [DateTime]::MinValue
$BoardData = $null
$BoardTime = ''
$BoardFetches = 0

# Each room's zones' splits files, as BFR.gsc's ch.splits_file / fr_add_zone have them.
# rooms.json begin: PBFiles (tools\rooms.ps1 writes these lines from rooms.json: change that, not them)
$PBFiles = @{
    'shaft|Default' = 'shaft\splits.txt'
    'topbarn|Default' = 'topbarn\splits.txt'
    'corridor|Default' = 'corridor\splits.txt'
    'corridor|M14 Side' = 'corridor\splits_zone_a.txt'
    'corridor|Olympia Side' = 'corridor\splits_zone_b.txt'
    'candy|Default' = 'candy\splits.txt'
    'candy|M14 Side' = 'candy\splits_zone_a.txt'
    'candy|Olympia Side' = 'candy\splits_zone_b.txt'
    'candy|Both Sides' = 'candy\splits_zone_c.txt'
    'candy|Double Side' = 'candy\splits_zone_d.txt'
    'church|Default' = 'church\splits.txt'
    'church|M14 Side' = 'church\splits_zone_a.txt'
    'church|Olympia Side' = 'church\splits_zone_b.txt'
    'church|Double Side' = 'church\splits_zone_c.txt'
    'diner|Default' = 'diner\barriers_zone_a.txt'
    'diner|Roof' = 'diner\splits_zone_b.txt'
    'diner|Both Sides' = 'diner\barriers_both.txt'
    'garage|Default' = 'garage\splits_zone_a.txt'
    'garage|Alley' = 'garage\splits_zone_b.txt'
    'garage|Backlot' = 'garage\splits_zone_b.txt'  # (the Alley's old name)
    'garage|Both Sides' = 'garage\splits.txt'
    'warehouse|Default' = 'warehouse\splits.txt'
    'warehouse|M14 Side' = 'warehouse\splits_zone_a.txt'
    'warehouse|Olympia Side' = 'warehouse\splits_zone_b.txt'
    'warehouse|Double Side' = 'warehouse\splits_zone_c.txt'
    'cellblock|Default' = 'cellblock\splits_zone_a.txt'
    'cdstreet|Default' = 'cdstreet\splits_zone_c.txt'
    'cdstreet|M14 Side' = 'cdstreet\splits_zone_a.txt'
    'cdstreet|Olympia Side' = 'cdstreet\splits_zone_b.txt'
    'yellowhouse|Default' = 'yellowhouse\splits.txt'
    'yellowhouse|Whole House' = 'yellowhouse\splits_zone_a.txt'
    'driveway|Default' = 'driveway\splits.txt'
    'driveway|House Only' = 'driveway\splits_zone_a.txt'
    'driveway|Driveway' = 'driveway\splits_zone_b.txt'
    'trenches|Default' = 'trenches\splits.txt'
    'trenches|Gen 3 Trench' = 'trenches\splits_zone_a.txt'
}
# rooms.json end: PBFiles

# The personal best rounds for 1-4 players ('false' for none), the best of the two places the game
# keeps the files (the loose script's and the mod's).
function Get-PB([string]$room, [string]$zone) {
    $best = @('false', 'false', 'false', 'false')
    $file = $PBFiles["$room|$zone"]

    if (-not $file) {
        return $best
    }

    foreach ($base in @((Join-Path $T6 'raw\scriptdata'), (Join-Path $T6 'mods\zm_bfr\scriptdata'))) {
        $path = Join-Path $base $file

        if (-not (Test-Path $path)) {
            continue
        }

        foreach ($line in [IO.File]::ReadAllLines($path)) {
            if ($line -match '^([1-4])p_pb_round (\d+)') {
                $p = [int]$matches[1] - 1
                $round = [int]$matches[2]

                if ($best[$p] -eq 'false' -or $round -gt [int]$best[$p]) {
                    $best[$p] = "$round"
                }
            }
        }
    }

    return $best
}

# JavaScript / JSON string escapes (backslash x, u, n, quote and so on).
function Unescape-Js([string]$s) {
    return [regex]::Replace($s, '\\(x[0-9a-fA-F]{2}|u[0-9a-fA-F]{4}|.)', {
        param($m)
        $c = $m.Groups[1].Value

        switch -CaseSensitive ($c[0]) {
            'x' { return [string][char][Convert]::ToInt32($c.Substring(1), 16) }
            'u' { return [string][char][Convert]::ToInt32($c.Substring(1), 16) }
            'n' { return "`n" }
            'r' { return "`r" }
            't' { return "`t" }
            default { return $c }
        }
    })
}

function Lua-String($s) {
    $s = "$s" -replace '\\', '\\' -replace '"', '\"' -replace "`r?`n", ' '
    return '"' + $s + '"'
}

# -Fetch: the records from the page again; without it, just the personal bests again (from the files).
function Update-Board([switch]$Fetch, [int]$Films = 100) {
    if (-not (Test-Path (Join-Path $T6 'mods\zm_bfr'))) {
        return
    }

    if ($Fetch -or -not $script:BoardData) {
        $before = $script:BoardFetches
        Fetch-Board

        # (Only after a good look at the page, so a failed one never deletes the films.)
        if ($script:BoardData -and $script:BoardFetches -ne $before) {
            try {
                Sync-RecordFilms $script:BoardData $Films
            } catch {
                Write-Log "record films: $($_.Exception.Message)"
            }

            # (My Records marks which of yours are the world record now, from the page just read.)
            try {
                Write-MyRecordsLua
                Repair-RecordFilms
            } catch {
                Write-Log "my records: $($_.Exception.Message)"
            }

            # (And which of yours someone took, for the main menu's ticker.)
            try {
                Update-Taken
            } catch {
                Write-Log "records taken: $($_.Exception.Message)"
            }
        }
    }

    if ($script:BoardData) {
        Write-Board $script:BoardData

        try {
            Write-GameBoard $script:BoardData
        } catch {
            Write-Log "in-game leaderboard: $($_.Exception.Message)"
        }
    }
}

# The in-game menu's Leaderboard page: the same records as plain text in the mod's scriptdata\firstrooms
# (the game's scripts can read files there, not Lua). A line per room and zone:
# "<room id>|<zone>|<round 1p>|<names 1p>|...|<round 4p>|<names 4p>" (round 0 = none yet, -1 = co-op only;
# names "-" for none).
function Write-GameBoard($data) {
    $lines = @()

    foreach ($map in $data.maps) {
        foreach ($room in $map.rooms) {
            foreach ($row in $room.rows) {
                $parts = @("$($room.id)", "$($row.zone)")

                for ($p = 0; $p -lt 4; $p++) {
                    $cell = $null

                    if ($row.cells -and $row.cells.Count -gt $p) {
                        $cell = $row.cells[$p]
                    }

                    # (Never an empty field: the game's strtok skips them. "-" for no names.)
                    if ($null -eq $cell) {
                        $parts += '0', '-'
                    } elseif ($cell.coop) {
                        $parts += '-1', '-'
                    } else {
                        $names = ("$($cell.names)" -replace '[|\r\n]', ' ').Trim()

                        if (-not $names) {
                            $names = '-'
                        }

                        $parts += "$([int]$cell.round)", $names
                    }
                }

                $lines += ($parts -join '|')
            }
        }
    }

    $text = ($lines -join "`n") + "`n"
    $path = Join-Path $T6 'mods\zm_bfr\scriptdata\firstrooms\leaderboard.txt'

    if ((Test-Path $path) -and [IO.File]::ReadAllText($path) -eq $text) {
        return
    }

    New-Item -ItemType Directory -Force -Path (Split-Path $path) | Out-Null
    $tmp = "$path.tmp"
    [IO.File]::WriteAllText($tmp, $text, (New-Object Text.UTF8Encoding($false)))

    if (Test-Path $path) {
        [IO.File]::Replace($tmp, $path, [NullString]::Value)
    } else {
        [IO.File]::Move($tmp, $path)
    }
}

function Fetch-Board {
    $response = Invoke-WebRequest -Uri $WebApp -UseBasicParsing -TimeoutSec 30
    $text = $response.Content

    if ($text -is [byte[]]) {
        $text = [Text.Encoding]::UTF8.GetString($text)
    }

    $start = $text.IndexOf('var DATA \x3d ')
    $end = $text.IndexOf(';\\n\\nif (!DATA)')

    if ($start -lt 0 -or $end -lt $start) {
        Write-Log 'leaderboard: no records found on the page'
        return
    }

    $start += 'var DATA \x3d '.Length
    $json = Unescape-Js (Unescape-Js $text.Substring($start, $end - $start))
    $script:BoardData = $json | ConvertFrom-Json
    $script:BoardTime = Get-Date -Format 'MMM d, h:mm tt'
    $script:BoardFetches++
}

# How long ago a record was set, short: "now", "25m", "3h", "2d", and past two months its date.
function Get-Ago([string]$iso) {
    $when = [DateTime]::MinValue

    if (-not [DateTime]::TryParse($iso, $null, [Globalization.DateTimeStyles]::RoundtripKind, [ref]$when)) {
        return ''
    }

    $age = (Get-Date).ToUniversalTime() - $when.ToUniversalTime()

    if ($age.TotalMinutes -lt 1) { return 'now' }
    if ($age.TotalHours -lt 1) { return "$([int][Math]::Floor($age.TotalMinutes))m" }
    if ($age.TotalDays -lt 1) { return "$([int][Math]::Floor($age.TotalHours))h" }
    if ($age.TotalDays -lt 60) { return "$([int][Math]::Floor($age.TotalDays))d" }

    return $when.ToLocalTime().ToString('MMM d')
}

function Write-Board($data) {
    $lua = New-Object Text.StringBuilder
    [void]$lua.AppendLine('-- The BFR world records for the main menu''s Leaderboards. Written by BFR_records_helper.ps1.')
    [void]$lua.AppendLine('CoD.BFRRecordsData = {')
    [void]$lua.AppendLine("`tupdated = $(Lua-String $script:BoardTime),")
    # (How many records there are and how many players hold one, for the main menu's Recent Records.)
    [void]$lua.AppendLine("`tcount = $([int]$data.count), holders = $([int]$data.holders),")
    [void]$lua.AppendLine("`trooms = {")

    foreach ($map in $data.maps) {
        foreach ($room in $map.rooms) {
            [void]$lua.AppendLine("`t`t{ id = $(Lua-String $room.id), name = $(Lua-String $room.name), map = $(Lua-String $map.name), rows = {")

            foreach ($row in $room.rows) {
                $cells = @()

                foreach ($cell in $row.cells) {
                    if ($null -eq $cell) {
                        $cells += 'false'
                    } elseif ($cell.coop) {
                        $cells += '{ coop = true }'
                    } else {
                        # (A film only once it's in the demos folder, so Watch always has one to play.)
                        $film = ''
                        $filmName = "$($cell.film.name)"

                        if ($null -ne $cell.film -and $filmName -match $FilmNamePattern -and (Test-Path (Join-Path $DemoDir "$filmName.demo"))) {
                            $film = ", film = $(Lua-String $filmName)"
                        }

                        # (Its montage, once it's in the demos folder too.)
                        $mName = "$($cell.montage.name)"

                        if ($null -ne $cell.montage -and $mName -match '^bfr_wrm_[a-z0-9]+_[a-z0-9]+_\d+p$' -and (Test-Path (Join-Path $DemoDir "$mName.demo"))) {
                            $film += ", montage = $(Lua-String $mName), montitle = $(Lua-String (Get-CleanClipText $cell.montage.title)), monby = $(Lua-String (Get-CleanClipText $cell.montage.author))"
                        }

                        # (Unverified: the sheet is still waiting for its film.)
                        if ($cell.pending) {
                            $film += ', pending = true'
                        }

                        # (When it was set, in your time: "Nov 22, 2026".)
                        $when = [DateTime]::MinValue

                        if ([DateTime]::TryParse("$($cell.date)", $null, [Globalization.DateTimeStyles]::RoundtripKind, [ref]$when) -and $when.Year -gt 2000) {
                            $film += ", date = $(Lua-String $when.ToLocalTime().ToString('MMM d, yyyy', [Globalization.CultureInfo]::InvariantCulture))"
                        }

                        # (The top runs for RECORD INFO: each team's best, the record first, "Nov 22" dates.)
                        if ($cell.top) {
                            $tops = @()

                            foreach ($t in @($cell.top)) {
                                $d = ''
                                $tw = [DateTime]::MinValue

                                if ([DateTime]::TryParse("$($t.date)", $null, [Globalization.DateTimeStyles]::RoundtripKind, [ref]$tw) -and $tw.Year -gt 2000) {
                                    $d = $tw.ToLocalTime().ToString('MMM d', [Globalization.CultureInfo]::InvariantCulture)
                                }

                                $tops += "{ round = $([int]$t.round), names = $(Lua-String $t.names), date = $(Lua-String $d) }"
                            }

                            $film += ", top = { $($tops -join ', ') }"
                        }

                        $cells += "{ round = $([int]$cell.round), names = $(Lua-String $cell.names)$film }"
                    }
                }

                $pb = Get-PB $room.id $row.zone
                [void]$lua.AppendLine("`t`t`t{ zone = $(Lua-String $row.zone), cells = { $($cells -join ', ') }, pb = { $($pb -join ', ') } },")
            }

            [void]$lua.AppendLine("`t`t} },")
        }
    }

    [void]$lua.AppendLine("`t},")

    # The latest records, for the main menu's Recent Records (the page's own list, newest first).
    [void]$lua.AppendLine("`trecent = {")

    foreach ($r in @($data.recent)) {
        if ($null -eq $r -or -not $r.round) {
            continue
        }

        [void]$lua.AppendLine("`t`t{ room = $(Lua-String $r.room), zone = $(Lua-String $r.zone), players = $([int]$r.players), round = $([int]$r.round), names = $(Lua-String $r.names), ago = $(Lua-String (Get-Ago "$($r.date)")) },")
    }

    [void]$lua.AppendLine("`t},")

    # PLAY's FEATURED list, from the sheet's Featured tab (room id, zone name, its words if typed). None
    # from the sheet: none here, and the menu shows its own built-in list.
    if ($null -ne $data.featured) {
        [void]$lua.AppendLine("`tfeatured = {")

        foreach ($f in @($data.featured)) {
            if ($null -eq $f -or "$($f.room)" -notmatch '^[a-z0-9_]+$' -or -not "$($f.zone)") {
                continue
            }

            # (Plain text the game's font has: no ^ colour codes, one line, 200 letters at most.)
            $words = ''
            $desc = ("$($f.desc)" -replace '[‘’]', "'" -replace '[“”]', '"' -replace '[–—]', '-' -replace '[^\x20-\x7E]', ' ' -replace '\^', '' -replace '\s+', ' ').Trim()

            if ($desc.Length -gt 200) {
                $desc = $desc.Substring(0, 200).Trim()
            }

            if ($desc) {
                $words = ", desc = $(Lua-String $desc)"
            }

            [void]$lua.AppendLine("`t`t{ id = $(Lua-String $f.room), zone = $(Lua-String (Get-CleanClipText "$($f.zone)"))$words },")
        }

        [void]$lua.AppendLine("`t},")
    }

    [void]$lua.AppendLine('}')

    # Only when something changed (its time counts: a fresh look at the page), written whole and swapped
    # in in one go, so the menu never finds the file missing or half written.
    $text = $lua.ToString()

    if ((Test-Path $Board) -and [IO.File]::ReadAllText($Board) -eq $text) {
        return
    }

    New-Item -ItemType Directory -Force -Path (Split-Path $Board) | Out-Null
    $tmp = "$Board.tmp"
    [IO.File]::WriteAllText($tmp, $text, (New-Object Text.UTF8Encoding($false)))

    if (Test-Path $Board) {
        [IO.File]::Replace($tmp, $Board, [NullString]::Value)
    } else {
        [IO.File]::Move($tmp, $Board)
    }
}

# Theater: each film's room and zone, so the Theater list shows the room's own picture. At the start of
# each game the mod writes firstrooms\film.txt ("room <id>", "zone <n>", "demo <the film's name, if the
# game says>"); this ties it to the film being recorded and keeps the list in BFR record demos\films.json,
# written out for the menu as bfrfilmsdata.lua in the mod's ui\t6 folder. (A film holding several games
# gets the last one's.)
$FilmsList = Join-Path $RecordDemos 'films.json'
$FilmsLua = Join-Path $T6 'mods\zm_bfr\ui\t6\bfrfilmsdata.lua'
$FilmsAt = [DateTime]::MinValue

# The film being recorded now: the one the game named, or the newest one not finished yet (no .json).
function Find-CurrentFilm([string]$named) {
    $named = "$named".Trim() -replace '\.demo$', ''

    if ($named -and (Test-Path (Join-Path $DemoDir "$named.demo"))) {
        return $named
    }

    $best = $null
    $bestStart = $null

    foreach ($demo in (Get-ChildItem -Path $DemoDir -Filter '*.demo' -File -ErrorAction SilentlyContinue)) {
        $start = Get-DemoStart $demo.Name

        if ($null -eq $start -or $start -gt (Get-Date).AddMinutes(1)) {
            continue
        }

        if (Test-FilmFinished ([IO.Path]::ChangeExtension($demo.FullName, '.json'))) {
            continue
        }

        if ($null -eq $best -or $start -gt $bestStart) {
            $best = $demo
            $bestStart = $start
        }
    }

    if ($best) {
        return [IO.Path]::GetFileNameWithoutExtension($best.Name)
    }

    return $null
}

function Read-Films {
    $films = @{}

    if (Test-Path $FilmsList) {
        $data = [IO.File]::ReadAllText($FilmsList) | ConvertFrom-Json

        foreach ($p in $data.PSObject.Properties) {
            $films[$p.Name] = $p.Value
        }
    }

    return $films
}

function Note-Film([string]$dir) {
    $note = Join-Path $dir 'film.txt'

    if (-not (Test-Path $note)) {
        return
    }

    $age = (Get-Date) - (Get-Item $note).LastWriteTime
    Start-Sleep -Milliseconds 200
    $values = @{}

    foreach ($line in [IO.File]::ReadAllLines($note)) {
        $i = $line.IndexOf(' ')

        if ($i -gt 0) {
            $values[$line.Substring(0, $i)] = $line.Substring($i + 1)
        } elseif ($line) {
            $values[$line] = ''
        }
    }

    Remove-Item $note -ErrorAction SilentlyContinue

    # (Left from when this wasn't running: the film it was is over and can't be told apart.)
    if ($age.TotalMinutes -gt 2 -or -not $values.room) {
        return
    }

    $film = Find-CurrentFilm $values.demo

    if (-not $film) {
        Write-Log "film: none being recorded for $($values.room) zone $($values.zone)"
        return
    }

    $films = Read-Films
    $films[$film] = @{ room = "$($values.room)"; zone = [int]$values.zone }
    New-Item -ItemType Directory -Force -Path $RecordDemos | Out-Null
    [IO.File]::WriteAllText($FilmsList, ($films | ConvertTo-Json))
    Write-Log "film: $film is $($values.room) zone $($values.zone)"
    Write-FilmsLua
}

# At game over (the game's request, with the time played: the start-of-game lookups have none): the
# round on the film being recorded, and rec 2 for a world record, 1 for a personal best. A film with no
# room yet gets this run's (its zone by name).
function Note-FilmRound($run, [bool]$isRecord, [bool]$mine) {
    [long]$ms = 0
    [int]$round = 0

    if (-not [long]::TryParse("$($run.ms)", [ref]$ms) -or $ms -le 0 -or -not [int]::TryParse("$($run.round)", [ref]$round) -or $round -lt 1) {
        return
    }

    $film = Find-CurrentFilm ''

    if (-not $film) {
        return
    }

    $films = Read-Films
    $f = $films[$film]

    if ($null -eq $f) {
        $f = @{ room = "$($run.room)"; zone = -1; zonename = "$($run.zone)" }
    } else {
        $f = @{ room = "$($f.room)"; zone = [int]$f.zone; zonename = "$($f.zonename)" }
    }

    $rec = 0

    if ($isRecord) {
        $rec = 2
    } elseif ($mine) {
        $rec = 1
    }

    $f.round = $round
    $f.rec = $rec
    $films[$film] = $f
    New-Item -ItemType Directory -Force -Path $RecordDemos | Out-Null
    [IO.File]::WriteAllText($FilmsList, ($films | ConvertTo-Json))
    Write-Log "film: $film got to round $round (rec $rec)"
    Write-FilmsLua
}

# The list for the menu, without films the game has since deleted.
function Write-FilmsLua {
    if (-not (Test-Path (Join-Path $T6 'mods\zm_bfr'))) {
        return
    }

    $films = Read-Films
    $lua = New-Object Text.StringBuilder
    [void]$lua.AppendLine('-- Each Theater film''s room and zone, for the Theater list''s picture. Written by BFR_records_helper.ps1.')
    [void]$lua.AppendLine('CoD.BFRFilmsData = {')

    foreach ($name in ($films.Keys | Sort-Object)) {
        if (-not (Test-Path (Join-Path $DemoDir "$name.demo"))) {
            continue
        }

        $f = $films[$name]
        $more = ''

        if ("$($f.zonename)") {
            $more += ", zonename = $(Lua-String "$($f.zonename)")"
        }

        if ([int]$f.round -gt 0) {
            $more += ", round = $([int]$f.round), rec = $([int]$f.rec)"
        }

        [void]$lua.AppendLine("`t[$(Lua-String $name)] = { room = $(Lua-String $f.room), zone = $([int]$f.zone)$more },")
    }

    [void]$lua.AppendLine('}')
    $text = $lua.ToString()

    if ((Test-Path $FilmsLua) -and [IO.File]::ReadAllText($FilmsLua) -eq $text) {
        return
    }

    New-Item -ItemType Directory -Force -Path (Split-Path $FilmsLua) | Out-Null
    $tmp = "$FilmsLua.tmp"
    [IO.File]::WriteAllText($tmp, $text, (New-Object Text.UTF8Encoding($false)))

    if (Test-Path $FilmsLua) {
        [IO.File]::Replace($tmp, $FilmsLua, [NullString]::Value)
    } else {
        [IO.File]::Move($tmp, $FilmsLua)
    }
}

# The sound menu (hardwareprofileleftrightselector.lua): Windows' active output devices in Windows' order,
# and its default, named as the game names them.
$SoundFile = Join-Path $T6 'mods\zm_bfr\ui\t6\bfrsounddata.lua'
$SoundEvery = [TimeSpan]::FromSeconds(5)
$SoundAt = [DateTime]::MinValue

function Get-SoundDevices {
    if (-not ('BfrAudio' -as [type])) {
        Add-Type -TypeDefinition @"
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")] class BfrEnumeratorCo {}
[Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IBfrEnumerator {
  int EnumAudioEndpoints(int flow, int mask, out IBfrCollection c);
  int GetDefaultAudioEndpoint(int flow, int role, out IBfrDevice d);
}
[Guid("0BD7A1BE-7A1A-44DB-8397-CC5392387B5E"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IBfrCollection { int GetCount(out int n); int Item(int i, out IBfrDevice d); }
[Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IBfrDevice {
  int Activate(ref Guid iid, int ctx, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o);
  int OpenPropertyStore(int a, out IntPtr s);
  int GetId([MarshalAs(UnmanagedType.LPWStr)] out string id);
}
public static class BfrAudio {
  // The default first, then every active output in Windows' order.
  public static string[] Ids() {
    var r = new List<string>();
    var en = (IBfrEnumerator)new BfrEnumeratorCo();
    IBfrDevice d; string id;
    en.GetDefaultAudioEndpoint(0, 0, out d); d.GetId(out id); r.Add(id);
    IBfrCollection c; en.EnumAudioEndpoints(0, 1, out c);
    int n; c.GetCount(out n);
    for (int i = 0; i < n; i++) { c.Item(i, out d); d.GetId(out id); r.Add(id); }
    return r.ToArray();
  }
}
"@
    }

    $names = foreach ($id in [BfrAudio]::Ids()) {
        $guid = $id.Substring($id.LastIndexOf('{'))
        $p = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render\$guid\Properties"
        '{0} ({1})' -f $p.'{a45c254e-df1c-4efd-8020-67d146a850e0},2', $p.'{b3f8fa53-0004-438e-9003-51a46e139bfc},6'
    }

    return ,@($names)
}

function Update-Sound {
    $names = Get-SoundDevices
    $lua = New-Object Text.StringBuilder
    [void]$lua.AppendLine('-- Windows'' sound devices, for the sound menu. Written by BFR_records_helper.ps1.')
    [void]$lua.AppendLine('CoD.BFRSoundData = {')
    [void]$lua.AppendLine("`tdefault = $(Lua-String $names[0]),")
    [void]$lua.AppendLine("`tdevices = {")

    for ($i = 1; $i -lt $names.Count; $i++) {
        [void]$lua.AppendLine("`t`t$(Lua-String $names[$i]),")
    }

    [void]$lua.AppendLine("`t}")
    [void]$lua.AppendLine('}')
    $text = $lua.ToString()

    if ((Test-Path $SoundFile) -and [IO.File]::ReadAllText($SoundFile) -eq $text) {
        return
    }

    New-Item -ItemType Directory -Force -Path (Split-Path $SoundFile) | Out-Null
    [IO.File]::WriteAllText($SoundFile, $text, (New-Object Text.UTF8Encoding($false)))
}

New-Item -ItemType Directory -Force -Path $Dir | Out-Null

# The heartbeat: firstrooms\helper_alive.txt rewritten with the time every few seconds while the game is
# open, so the game can tell this is running all game (fr_wr_offline_watch: "Records are offline" when it
# stops changing for a minute, "Records are back online" when it changes again). Only in the folders that
# are there.
$BeatAt = [DateTime]::MinValue

# ---- Clips ----
#
# Theater clips (the main menu's CLIPS page). A clip is a part of a film: which film, and where in it the
# clip starts and ends, in seconds. In a film, saving a clip in the game's Keep Clip popup puts it in the
# dvar bfr_clip_save, and the CLIPS page asks for things (post, take down, rename, delete, download) in
# bfr_clip_cmd; both are written to players\bfr_clips.cfg, read here. Each is "stamp;...", done once.
# Your clips: BFR clips\my clips.json, their films kept in BFR clips\films (the game only keeps about 50
# films) and put back in the demos folder if the game deletes them. A posted clip's film goes to the
# records sheet, where everyone's clips are listed; one someone picks to watch is downloaded into the
# demos folder as bfr_clip_<id>. The menu's list: mods\zm_bfr\ui\t6\bfrclipsdata.lua.

$ClipsDir = Join-Path $T6 'BFR clips'
$ClipFilmDir = Join-Path $ClipsDir 'films'
$MyClipsFile = Join-Path $ClipsDir 'my clips.json'
$EveryoneFile = Join-Path $ClipsDir 'everyone.json'
$ClipStampsFile = Join-Path $ClipsDir 'done.txt'
$ClipCfg = Join-Path $T6 'players\bfr_clips.cfg'
$ClipsLua = Join-Path $T6 'mods\zm_bfr\ui\t6\bfrclipsdata.lua'
$ClipCfgAt = [DateTime]::MinValue
$EveryoneAt = [DateTime]::MinValue
$EveryoneEvery = [TimeSpan]::FromMinutes(2)
$EveryoneOnline = $null
$ClipNamePattern = '^[A-Za-z0-9_]+$'

# rooms.json begin: RoomNames (tools\rooms.ps1 writes these lines from rooms.json: change that, not them)
$RoomNames = @{
    shaft = @('Shaft', @('Default'))
    topbarn = @('Top Barn', @('Default'))
    corridor = @('Corridor', @('Default', 'M14 Side', 'Olympia Side'))
    candy = @('Candy Shop', @('Default', 'M14 Side', 'Olympia Side', 'Both Sides', 'Double Side'))
    church = @('Church', @('Default', 'M14 Side', 'Olympia Side', 'Double Side'))
    diner = @('Diner', @('Default', 'Roof', 'Both Sides'))
    garage = @('Garage', @('Default', 'Alley', 'Both Sides'))
    warehouse = @('Warehouse', @('Default', 'M14 Side', 'Olympia Side', 'Double Side'))
    cellblock = @('Mob - M14 Side', @('Default'))
    cdstreet = @('C-D Street', @('Default', 'M14 Side', 'Olympia Side'))
    yellowhouse = @('Yellow House', @('Default', 'Whole House'))
    driveway = @('Green House', @('Default', 'House Only', 'Driveway'))
    trenches = @('Trenches', @('Default', 'Gen 3 Trench'))
}
# rooms.json end: RoomNames
$MapNames = @{
    zm_transit = 'TranZit'; zm_highrise = 'Die Rise'; zm_buried = 'Buried'; zm_prison = 'Mob of the Dead'
    zm_nuked = 'Nuketown'; zm_tomb = 'Origins'
}

# A clip's name or a player's: letters, numbers, spaces and a little punctuation, 40 at most.
function Get-CleanClipText([string]$text) {
    $t = ("$text" -replace "[^A-Za-z0-9 \-_!\?\.,'#\(\)&]", '').Trim()

    if ($t.Length -gt 40) {
        $t = $t.Substring(0, 40).Trim()
    }

    return $t
}

function Get-ClipLength([double]$secs) {
    $s = [int][Math]::Round($secs)
    $h = [int][Math]::Floor($s / 3600)
    $m = [int][Math]::Floor(($s % 3600) / 60)

    if ($h -gt 0) {
        return ('{0}:{1:00}:{2:00}' -f $h, $m, ($s % 60))
    }

    return ('{0}:{1:00}' -f $m, ($s % 60))
}

function Read-MyClips {
    if (-not (Test-Path $MyClipsFile)) {
        return @()
    }

    $data = [IO.File]::ReadAllText($MyClipsFile) | ConvertFrom-Json
    return @($data)
}

function Save-MyClips($clips) {
    New-Item -ItemType Directory -Force -Path $ClipsDir | Out-Null
    $text = ConvertTo-Json -InputObject @($clips) -Depth 4
    [IO.File]::WriteAllText($MyClipsFile, $text)
}

function Test-ClipStampDone([string]$stamp) {
    if (-not (Test-Path $ClipStampsFile)) {
        return $false
    }

    return ([IO.File]::ReadAllLines($ClipStampsFile) -contains $stamp)
}

function Add-ClipStamp([string]$stamp) {
    New-Item -ItemType Directory -Force -Path $ClipsDir | Out-Null
    $lines = @()

    if (Test-Path $ClipStampsFile) {
        $lines = @([IO.File]::ReadAllLines($ClipStampsFile))
    }

    # (The last 200 are plenty: each is a click or a save.)
    $lines = @($lines + $stamp | Select-Object -Last 200)
    [IO.File]::WriteAllLines($ClipStampsFile, [string[]]$lines)
}

# The room and zone a film is (from the films list Theater's pictures use), else its map.
function Get-FilmPlace([string]$film) {
    $place = @{ room = ''; zone = ''; map = '' }
    $films = Read-Films

    # (A record film's name says its room and zone: bfr_wr_ or bfr_my_<room>_<zone>_<n>p.)
    if ($film -match '^bfr_(?:wr|my)_([a-z0-9]+)_([a-z0-9]+)_\d+p$') {
        $r = $RoomNames[$Matches[1]]
        $slug = $Matches[2]

        if ($r) {
            $place.room = $r[0]

            foreach ($z in $r[1]) {
                if (($z.ToLower() -replace '[^a-z0-9]', '') -eq $slug) {
                    $place.zone = $z
                }
            }
        }
    } elseif ($films.ContainsKey($film)) {
        $f = $films[$film]
        $r = $RoomNames["$($f.room)"]

        if ($r) {
            $place.room = $r[0]
            $z = [int]$f.zone

            if ($z -ge 0 -and $z -lt $r[1].Count) {
                $place.zone = $r[1][$z]
            }
        }
    }

    $json = Join-Path $ClipFilmDir "$film.json"

    if (-not (Test-Path $json)) {
        $json = Join-Path $DemoDir "$film.json"
    }

    if (Test-Path $json) {
        try {
            $map = "$(([IO.File]::ReadAllText($json) | ConvertFrom-Json).map)"
            $place.map = $MapNames[$map]

            if (-not $place.map) {
                $place.map = $map
            }
        } catch {
        }
    }

    return $place
}

# A film kept for clips: copied out of the demos folder once (with its .json).
function Save-ClipFilm([string]$film) {
    $src = Join-Path $DemoDir "$film.demo"
    $dst = Join-Path $ClipFilmDir "$film.demo"

    if (Test-Path $dst) {
        return $true
    }

    if (-not (Test-Path $src)) {
        return $false
    }

    $json = [IO.Path]::ChangeExtension($src, '.json')

    if (-not (Test-Film ([IO.File]::ReadAllBytes($src))) -or -not (Test-Path $json)) {
        return $false
    }

    New-Item -ItemType Directory -Force -Path $ClipFilmDir | Out-Null
    Copy-Item -LiteralPath $json -Destination (Join-Path $ClipFilmDir "$film.json") -Force
    Copy-Item -LiteralPath $src -Destination $dst -Force
    return $true
}

function New-ClipId {
    $chars = 'abcdefghijkmnpqrstuvwxyz23456789'
    $r = New-Object Random
    $tail = -join (1..4 | ForEach-Object { $chars[$r.Next($chars.Length)] })
    return 'c' + (Get-Date).ToString('yyMMddHHmmss') + $tail
}

# "stamp;film;start;end;title" from a film's Keep Clip popup.
function Add-NewClip([string]$value) {
    $p = $value.Split(';')

    if ($p.Count -lt 4) {
        return
    }

    # ("stamp;film;montage;seconds;title": a montage, see Add-Montage.)
    if ($p[2] -eq 'montage') {
        Add-Montage $p
        return
    }

    $film = $p[1]
    $start = 0.0
    $finish = 0.0

    # ("start|ms": the game has also written the clips kept so far as its clip file, this one last, ms
    # long: it's cut out of that as a film of its own, see Step-ClipCut.)
    $startText = "$($p[2])"
    [int]$cutMs = 0
    $bar = $startText.IndexOf('|')

    if ($bar -ge 0) {
        [void][int]::TryParse($startText.Substring($bar + 1), [ref]$cutMs)
        $startText = $startText.Substring(0, $bar)
    }

    if ($film -notmatch $ClipNamePattern -or -not [double]::TryParse($startText, [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture, [ref]$start) -or -not [double]::TryParse($p[3], [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture, [ref]$finish) -or $finish -le $start) {
        Write-Log "clip: not saved, the film or times were wrong ($value)"
        return
    }

    $title = ''

    if ($p.Count -ge 5) {
        $title = Get-CleanClipText (($p[4..($p.Count - 1)]) -join ';')
    }

    if ($cutMs -gt 0) {
        $asked = $script:ClipCfgAt

        if ($asked -eq [DateTime]::MinValue -or $asked -gt (Get-Date)) {
            $asked = Get-Date
        }

        [void]$PendingMontages.Add([pscustomobject]@{ kind = 'cut'; film = $film; start = $start; finish = $finish; ms = $cutMs; title = $title; at = Get-Date; asked = $asked })
        Write-Log "clip: waiting for ${film}_c from the game"
        Step-Montages
        return
    }

    Save-FilmClip $film $start $finish $title
}

# A clip kept as a stretch of its film (start to finish s): older clips, and the fallback when one can't be
# cut out as a film of its own.
function Save-FilmClip([string]$film, [double]$start, [double]$finish, [string]$title) {
    # (A clip of someone's clip: its film is a downloaded bfr_clip_ one, kept the same way.)
    if (-not (Save-ClipFilm $film)) {
        Write-Log "clip: not saved, film $film isn't in the demos folder"
        return
    }

    $place = Get-FilmPlace $film
    $clips = @(Read-MyClips)

    if (-not $title) {
        $base = $place.room

        if (-not $base) {
            $base = $place.map
        }

        if (-not $base) {
            $base = 'Clip'
        }

        $title = "$base clip $($clips.Count + 1)"
    }

    $clip = [ordered]@{
        id = New-ClipId
        title = $title
        film = $film
        start = [Math]::Round($start, 1)
        finish = [Math]::Round($finish, 1)
        room = $place.room
        zone = $place.zone
        map = $place.map
        made = (Get-Date).ToString('o')
        posted = $false
        key = [Guid]::NewGuid().ToString('N')
        work = ''
    }
    Save-MyClips (@($clips) + [pscustomobject]$clip)
    Write-Log "clip: saved $($clip.id) '$title' from $film, $start to $finish s"
}

# ---- Montages ----
#
# A montage is the game's own clip file: in a film, the clips kept with Record are joined and saved by the
# game (Esc, Save Montage) as a short film of their own, demos\<film>_c.demo, which plays straight through,
# cutting from one clip to the next. The film's save ("stamp;film;montage;seconds;title") is waited on here
# until the game has written that file (a minute at most), then the file is moved into My Clips as a clip
# of its own film, bfr_mtg_<id>, from 0 to its end (the game writes each save over the last one, so it's
# moved straight away). A montage made from a world record's film (bfr_wr_ or bfr_my_) can go on that
# record (POST TO RECORD): the sheet keeps one montage per record, and the Leaderboards' Watch box has
# WATCH MONTAGE for it (downloaded as bfr_wrm_<room>_<zone>_<n>p, as the record's film is). The sheet ties
# a record's montage to this helper's own key (like key.txt), so only the player who put it there can
# replace it or take it off (a new record clears it).
$PendingMontages = New-Object System.Collections.ArrayList
$MontageWait = [TimeSpan]::FromSeconds(60)
$MontageFetchAt = [DateTime]::MinValue

function Add-Montage($p) {
    $film = "$($p[1])"
    [double]$secs = 0

    # ("seconds|each clip's seconds": the clips' lengths, for skipping from clip to clip.)
    $parts = ''
    $len = "$($p[3])"
    $bar = $len.IndexOf('|')

    if ($bar -ge 0) {
        $parts = $len.Substring($bar + 1)
        $len = $len.Substring(0, $bar)

        if ($parts -notmatch '^[0-9]+(\.[0-9]+)?(,[0-9]+(\.[0-9]+)?){0,49}$') {
            $parts = ''
        }
    }

    if ($film -notmatch $ClipNamePattern -or -not [double]::TryParse($len, [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture, [ref]$secs)) {
        Write-Log "montage: not saved, the film or length was wrong ($($p -join ';'))"
        return
    }

    $title = ''

    if ($p.Count -ge 5) {
        $title = Get-CleanClipText (($p[4..($p.Count - 1)]) -join ';')
    }

    # (asked: when the game asked, the time it wrote bfr_clips.cfg, as this may read it late; the game's
    # file is written then too. at: when this started waiting.)
    $asked = $script:ClipCfgAt

    if ($asked -eq [DateTime]::MinValue -or $asked -gt (Get-Date)) {
        $asked = Get-Date
    }

    [void]$PendingMontages.Add([pscustomobject]@{ film = $film; secs = $secs; title = $title; parts = $parts; at = Get-Date; asked = $asked })
    Write-Log "montage: waiting for ${film}_c from the game"
    Step-Montages
}

# Each montage the game has written by now: moved into My Clips.
function Step-Montages {
    foreach ($m in @($PendingMontages)) {
        if ($m.kind -eq 'cut') {
            Step-ClipCut $m
            continue
        }

        $src = Join-Path $DemoDir "$($m.film)_c.demo"
        $srcJson = [IO.Path]::ChangeExtension($src, '.json')

        if ((Test-Path -LiteralPath $src) -and (Get-Item -LiteralPath $src).LastWriteTime -ge $m.asked.AddSeconds(-30) -and (Test-FilmFinished $srcJson)) {
            $bytes = $null

            try {
                $bytes = [IO.File]::ReadAllBytes($src)
            } catch {
                # (Still being written: next time.)
                continue
            }

            $PendingMontages.Remove($m)

            if (-not (Test-Film $bytes)) {
                Write-Log "montage: $($m.film)_c isn't a whole film, not kept"
                continue
            }

            $id = New-ClipId
            $name = "bfr_mtg_$id"
            New-Item -ItemType Directory -Force -Path $ClipFilmDir | Out-Null
            $json = [IO.File]::ReadAllText($srcJson)

            # (The clips' lengths go in the film's .json: they travel with it, to Everyone's and a record.)
            if ($m.parts -and $json -notmatch '"bfrparts"') {
                $json = [regex]::Replace($json, '\}\s*$', ",`"bfrparts`":`"$($m.parts)`"}")
            }

            [IO.File]::WriteAllBytes((Join-Path $ClipFilmDir "$name.demo"), $bytes)
            [IO.File]::WriteAllText((Join-Path $ClipFilmDir "$name.json"), $json, (New-Object Text.UTF8Encoding($false)))
            Copy-Item -LiteralPath (Join-Path $ClipFilmDir "$name.json") -Destination (Join-Path $DemoDir "$name.json") -Force
            Copy-Item -LiteralPath (Join-Path $ClipFilmDir "$name.demo") -Destination (Join-Path $DemoDir "$name.demo") -Force
            Remove-Item -LiteralPath $src, $srcJson -ErrorAction SilentlyContinue

            # (Its length: the .json's, else what the film said.)
            $secs = $m.secs

            if ($json -match '"length"\s*:\s*"(\d+)H (\d+)M (\d+)S"') {
                $secs = [int]$Matches[1] * 3600 + [int]$Matches[2] * 60 + [int]$Matches[3]
            }

            if ($secs -le 0) {
                $secs = 1
            }

            $place = Get-FilmPlace $m.film
            $clips = @(Read-MyClips)
            $title = $m.title

            if (-not $title) {
                $base = $place.room

                if (-not $base) {
                    $base = $place.map
                }

                if (-not $base) {
                    $base = 'Film'
                }

                $count = @($clips | Where-Object { $_.montage }).Count
                $title = "$base montage $($count + 1)"
            }

            $clip = [ordered]@{
                id = $id
                title = $title
                film = $name
                start = 0
                finish = [Math]::Round([double]$secs, 1)
                room = $place.room
                zone = $place.zone
                map = $place.map
                made = (Get-Date).ToString('o')
                posted = $false
                key = [Guid]::NewGuid().ToString('N')
                work = ''
                montage = $true
                source = $m.film
                onrecord = $false
            }
            Save-MyClips (@($clips) + [pscustomobject]$clip)
            Write-Log "montage: saved $id '$title' from $($m.film) ($secs s)"
        } elseif (((Get-Date) - $m.at) -gt $MontageWait) {
            $PendingMontages.Remove($m)
            Write-Log "montage: the game didn't write $($m.film)_c, not saved"
        }
    }
}

# ---- Clips as films of their own ----
#
# Keep Clip has the game write every clip kept in the film so far as its clip file (demos\<film>_c). That
# file is: a header chunk, then each clip as a block that starts with a whole snapshot (4-byte separator
# chunks between them), a 1-byte end chunk, a closing chunk (the length in ms at byte 8, then the game's
# names and the stamp) and 8 bytes (the closing chunk's size + 8, then 13). The newest clip is the last
# block: header + that block + end + closing (its own length) is a film of just that clip, which plays from
# its start with no skipping. (Worked out 2026-11-22 from files of one clip and of two.)

function Expand-RawDeflate([byte[]]$b, [int]$off, [int]$len) {
    $in = New-Object IO.MemoryStream($b, $off, $len)
    $ds = New-Object IO.Compression.DeflateStream($in, [IO.Compression.CompressionMode]::Decompress)
    $out = New-Object IO.MemoryStream
    $ds.CopyTo($out)
    $ds.Dispose()
    return ,$out.ToArray()
}

function Compress-RawDeflate([byte[]]$b) {
    $out = New-Object IO.MemoryStream
    $ds = New-Object IO.Compression.DeflateStream($out, [IO.Compression.CompressionMode]::Compress, $true)
    $ds.Write($b, 0, $b.Length)
    $ds.Dispose()
    return ,$out.ToArray()
}

# The last clip of a game's clip file as a film of its own (ms long), or $null if the file isn't as above.
function New-ClipCut([byte[]]$bytes, [int]$ms) {
    $n = $bytes.Length
    $o = 0
    $list = New-Object System.Collections.ArrayList

    while ($o + 8 -le $n - 8) {
        $comp = [BitConverter]::ToUInt32($bytes, $o)
        $raw = [BitConverter]::ToUInt32($bytes, $o + 4)

        if ($comp -lt 1 -or ($o + 8 + $comp) -gt ($n - 8)) {
            return $null
        }

        [void]$list.Add(@{ at = $o; comp = [int]$comp; raw = [int]$raw })
        $o += 8 + [int]$comp
    }

    if ($o -ne $n - 8 -or $list.Count -lt 4) {
        return $null
    }

    $close = $list[$list.Count - 1]
    $end = $list[$list.Count - 2]

    if ($end.raw -ne 1) {
        return $null
    }

    # (The last clip is every chunk after the last 4-byte separator, up to the end chunk. A long clip is
    # more than one chunk: its starting snapshot, then the rest. Keeping only the last chunk lost the
    # snapshot and the game couldn't play it: found 2026-11-25 on a 26 s clip.)
    $first = 1

    for ($i = $list.Count - 3; $i -ge 1; $i--) {
        if ($list[$i].raw -eq 4) {
            $first = $i + 1
            break
        }
    }

    # (A clip file with no separator can start with its header chunk twice: the copy isn't part of the
    # clip. Kept, the game hung on Synchronizing: found 2026-11-26.)
    while ($first -le $list.Count - 3 -and $list[$first].comp -eq $list[0].comp -and $list[$first].raw -eq $list[0].raw) {
        $same = $true

        for ($k = 0; $k -lt 8 + $list[0].comp; $k++) {
            if ($bytes[$list[0].at + $k] -ne $bytes[$list[$first].at + $k]) {
                $same = $false
                break
            }
        }

        if (-not $same) {
            break
        }

        $first++
    }

    if ($first -gt $list.Count - 3 -or $list[$first].raw -le 64) {
        return $null
    }

    $blockAt = $list[$first].at
    $blockLen = $end.at - $blockAt

    $t = Expand-RawDeflate $bytes ($close.at + 8) $close.comp

    if ($t.Length -ne $close.raw -or $t.Length -lt 12) {
        return $null
    }

    [Array]::Copy([BitConverter]::GetBytes([uint32]$ms), 0, $t, 8, 4)
    $tc = Compress-RawDeflate $t
    $out = New-Object IO.MemoryStream
    $out.Write($bytes, 0, $list[1].at)
    $out.Write($bytes, $blockAt, $blockLen)
    $out.Write($bytes, $end.at, 8 + $end.comp)
    $out.Write([BitConverter]::GetBytes([uint32]$tc.Length), 0, 4)
    $out.Write([BitConverter]::GetBytes([uint32]$t.Length), 0, 4)
    $out.Write($tc, 0, $tc.Length)
    $out.Write([BitConverter]::GetBytes([uint32]($tc.Length + 8)), 0, 4)
    $out.Write($bytes, $n - 4, 4)
    return ,$out.ToArray()
}

# A clip waiting for the game's clip file: cut out into My Clips as bfr_cut_<id> (from 0 to its end; where
# it came from kept too, for the marks on that film's timelines). If it can't be cut, or the file doesn't
# come: kept as a stretch of its film, as before.
function Step-ClipCut($m) {
    $src = Join-Path $DemoDir "$($m.film)_c.demo"
    $srcJson = [IO.Path]::ChangeExtension($src, '.json')

    if ((Test-Path -LiteralPath $src) -and (Get-Item -LiteralPath $src).LastWriteTime -ge $m.asked.AddSeconds(-30) -and (Test-FilmFinished $srcJson)) {
        $bytes = $null

        try {
            $bytes = [IO.File]::ReadAllBytes($src)
        } catch {
            # (Still being written: next time.)
            return
        }

        $PendingMontages.Remove($m)
        $cut = $null

        try {
            $cut = New-ClipCut $bytes ([int]$m.ms)
        } catch {
            Write-Log "clip cut: $($_.Exception.Message)"
        }

        if ($null -eq $cut -or -not (Test-Film $cut)) {
            Write-Log "clip: couldn't cut it out of $($m.film)_c, kept as a stretch of its film"
            Save-FilmClip $m.film $m.start $m.finish $m.title
            return
        }

        $id = New-ClipId
        $name = "bfr_cut_$id"
        $secs = [Math]::Max(1, [int][Math]::Floor($m.ms / 1000))
        $json = [IO.File]::ReadAllText($srcJson)
        $json = [regex]::Replace($json, '"length"\s*:\s*"[^"]*"', "`"length`":`"0H $([int][Math]::Floor($secs / 60))M $($secs % 60)S`"")
        New-Item -ItemType Directory -Force -Path $ClipFilmDir | Out-Null
        [IO.File]::WriteAllBytes((Join-Path $ClipFilmDir "$name.demo"), $cut)
        [IO.File]::WriteAllText((Join-Path $ClipFilmDir "$name.json"), $json, (New-Object Text.UTF8Encoding($false)))
        Copy-Item -LiteralPath (Join-Path $ClipFilmDir "$name.json") -Destination (Join-Path $DemoDir "$name.json") -Force
        Copy-Item -LiteralPath (Join-Path $ClipFilmDir "$name.demo") -Destination (Join-Path $DemoDir "$name.demo") -Force
        Remove-Item -LiteralPath $src, $srcJson -ErrorAction SilentlyContinue
        $place = Get-FilmPlace $m.film
        $clips = @(Read-MyClips)
        $title = $m.title

        if (-not $title) {
            $base = $place.room

            if (-not $base) {
                $base = $place.map
            }

            if (-not $base) {
                $base = 'Clip'
            }

            $title = "$base clip $($clips.Count + 1)"
        }

        $clip = [ordered]@{
            id = $id
            title = $title
            film = $name
            start = 0
            finish = [Math]::Round($m.ms / 1000.0, 1)
            room = $place.room
            zone = $place.zone
            map = $place.map
            made = (Get-Date).ToString('o')
            posted = $false
            key = [Guid]::NewGuid().ToString('N')
            work = ''
            src = $m.film
            ss = [Math]::Round([double]$m.start, 1)
            sf = [Math]::Round([double]$m.finish, 1)
        }
        Save-MyClips (@($clips) + [pscustomobject]$clip)
        Write-Log "clip: saved $id '$title' as a film of its own ($($cut.Length) bytes), from $($m.film) $($m.start) to $($m.finish) s"
    } elseif (((Get-Date) - $m.at) -gt $MontageWait) {
        $PendingMontages.Remove($m)
        Write-Log "clip: the game didn't write $($m.film)_c, kept as a stretch of its film"
        Save-FilmClip $m.film $m.start $m.finish $m.title
    }
}

# The record a montage's film is of, from the records page last read: @{ room (id); roomName; zone;
# players; round; names; montage (the id of the record's montage now, '' for none) }, or $null (not a
# record's film, or no record there). (Whether the player is in its names is checked in the menu.)
function Get-MontageRecord($clip) {
    if (-not $clip.montage -or "$($clip.source)" -notmatch '^bfr_(?:wr|my)_([a-z0-9]+)_([a-z0-9]+)_(\d+)p$') {
        return $null
    }

    # (Just started: the records page isn't read yet. Tried once in 2 minutes, in case it can't be.)
    if (-not $script:BoardData -and ((Get-Date) - $script:MontageFetchAt).TotalMinutes -ge 2) {
        $script:MontageFetchAt = Get-Date
        $m = $Matches.Clone()

        try {
            Fetch-Board
        } catch {
        }

        $Matches = $m
    }

    if (-not $script:BoardData) {
        return $null
    }

    $roomId = $Matches[1]
    $slug = $Matches[2]
    $players = [int]$Matches[3]

    foreach ($map in $script:BoardData.maps) {
        foreach ($room in $map.rooms) {
            if ("$($room.id)" -ne $roomId) {
                continue
            }

            foreach ($row in $room.rows) {
                if ((("$($row.zone)").ToLower() -replace '[^a-z0-9]', '') -ne $slug -or -not $row.cells -or $row.cells.Count -lt $players) {
                    continue
                }

                $cell = $row.cells[$players - 1]

                if ($null -eq $cell -or $cell.coop -or -not $cell.round) {
                    return $null
                }

                $on = ''

                if ($null -ne $cell.montage) {
                    $on = "$($cell.montage.id)"
                }

                return @{ room = $roomId; roomName = "$($room.name)"; zone = "$($row.zone)"; players = $players; round = [int]$cell.round; names = "$($cell.names)"; montage = $on }
            }
        }
    }

    return $null
}

# "stamp;verb;id;more" from the CLIPS page.
function Do-ClipCommand([string]$value) {
    $p = $value.Split(';')

    if ($p.Count -lt 3) {
        return
    }

    $verb = $p[1]
    $id = $p[2]
    $more = ''

    if ($p.Count -ge 4) {
        $more = ($p[3..($p.Count - 1)]) -join ';'
    }

    if ($id -notmatch $ClipNamePattern) {
        return
    }

    # (The main menu's Updates.)
    if ($verb -eq 'checkupdate') {
        Check-Update
        Write-UpdateLua
        return
    }

    if ($verb -eq 'getupdate') {
        Start-UpdateDownload
        Write-UpdateLua
        return
    }

    # (CLOSE GAME, v1.191: the game quits once this says "closing"; the update goes in as soon as it's
    # closed, and the player opens the game again themselves. The game isn't started again any more: it
    # didn't come back for some (the user, v1.191). restartupdate is the v1.17-v1.19 menus' RESTART NOW:
    # the same now.)
    if ($verb -eq 'closeupdate' -or $verb -eq 'restartupdate') {
        if ($script:Update.state -eq 'ready') {
            $script:Update.state = 'closing'
            Write-Log "update: the game's closing to put $($script:Update.latest) in"
        }

        Write-UpdateLua
        return
    }

    if ($verb -eq 'getffmpeg') {
        Start-FfmpegGet
        return
    }

    if ($verb -eq 'noffmpeg') {
        New-Item -ItemType Directory -Force -Path $ClipsDir | Out-Null
        [IO.File]::WriteAllText($FfmpegNotNow, "NOT NOW was picked on the CLIPS page's ffmpeg question: RENDER VIDEO doesn't ask again.")
        return
    }

    if ($verb -eq 'get') {
        Get-EveryoneClip $id
        return
    }

    if ($verb -eq 'like') {
        Send-ClipLike $id ($more -ne '0')
        return
    }

    if ($verb -eq 'render') {
        Start-Render $id $more $script:ClipCfgAt
        return
    }

    if ($verb -eq 'renderend') {
        if ($script:Render -and $script:Render.id -eq $id) {
            $script:Render.ending = $true
        }

        return
    }

    if ($verb -eq 'openvideos') {
        New-Item -ItemType Directory -Force -Path $VideoDir | Out-Null
        Start-Process explorer.exe -ArgumentList "`"$VideoDir`""
        return
    }

    $clips = @(Read-MyClips)
    $clip = $clips | Where-Object { $_.id -eq $id } | Select-Object -First 1

    if (-not $clip) {
        Write-Log "clip: no clip $id to $verb"
        return
    }

    switch ($verb) {
        'post' {
            $clip.work = 'post'
            $name = Get-CleanClipText $more

            if ($name) {
                $clip | Add-Member -NotePropertyName author -NotePropertyValue $name -Force
            }
        }
        'unpost' {
            $clip.work = 'unpost'
        }
        'record' {
            $rec = Get-MontageRecord $clip

            if (-not $rec) {
                Write-Log "montage: $id isn't of a record's film now, not posted to it"
            } else {
                $clip.work = 'record'
                $clip | Add-Member -NotePropertyName rec -NotePropertyValue ([pscustomobject]$rec) -Force
                $name = Get-CleanClipText $more

                if ($name) {
                    $clip | Add-Member -NotePropertyName author -NotePropertyValue $name -Force
                }
            }
        }
        'unrecord' {
            if ($clip.rec) {
                $clip.work = 'unrecord'
            }
        }
        'rename' {
            $title = Get-CleanClipText $more

            if ($title) {
                $clip.title = $title

                if ($clip.posted) {
                    $clip.work = 'retitle'
                }
            }
        }
        'delete' {
            if ($clip.posted -or $clip.onrecord) {
                # (Taken down first; then it goes.)
                $clip.work = 'delete'
            } else {
                $clips = @($clips | Where-Object { $_.id -ne $id })
                Remove-UnusedClipFilms $clips
            }
        }
    }

    Save-MyClips $clips
    Send-ClipWork
}

# A kept film no clip uses any more: deleted.
function Remove-UnusedClipFilms($clips) {
    $used = @{}

    foreach ($c in $clips) {
        $used["$($c.film)"] = $true
    }

    foreach ($f in (Get-ChildItem -Path $ClipFilmDir -Filter '*.demo' -File -ErrorAction SilentlyContinue)) {
        $name = [IO.Path]::GetFileNameWithoutExtension($f.Name)

        if (-not $used.ContainsKey($name)) {
            Remove-Item -LiteralPath $f.FullName -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath ([IO.Path]::ChangeExtension($f.FullName, '.json')) -ErrorAction SilentlyContinue
        }
    }

    # (A montage's or a clip's own film, made here, goes from the demos folder too; a stretch of a film is
    # the game's own.)
    foreach ($f in @(Get-ChildItem -Path $DemoDir -Filter 'bfr_mtg_*.demo' -File -ErrorAction SilentlyContinue) + @(Get-ChildItem -Path $DemoDir -Filter 'bfr_cut_*.demo' -File -ErrorAction SilentlyContinue)) {
        $name = [IO.Path]::GetFileNameWithoutExtension($f.Name)

        if ($name -match $ClipNamePattern -and -not $used.ContainsKey($name)) {
            Remove-Item -LiteralPath $f.FullName -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath ([IO.Path]::ChangeExtension($f.FullName, '.json')) -ErrorAction SilentlyContinue
        }
    }
}

function Send-ClipRequest($fields) {
    try {
        $response = Invoke-WebRequest -Uri $WebApp -Method Post -Body $fields -UseBasicParsing -TimeoutSec 180
        $text = $response.Content

        if ($text -is [byte[]]) {
            $text = [Text.Encoding]::UTF8.GetString($text)
        }

        return "$text".Trim()
    } catch {
        Write-Log "clips: couldn't reach the sheet: $($_.Exception.Message)"
        return ''
    }
}

# Posts, take-downs, renames and deletes waiting on the sheet (tried again every minute until it answers).
$ClipWorkTried = @{}

function Send-ClipWork {
    $clips = @(Read-MyClips)
    $changed = $false

    foreach ($clip in $clips) {
        if (-not $clip.work) {
            continue
        }

        if ($ClipWorkTried.ContainsKey($clip.id) -and ((Get-Date) - $ClipWorkTried[$clip.id]).TotalSeconds -lt 60) {
            continue
        }

        $ClipWorkTried[$clip.id] = Get-Date

        if ($clip.work -eq 'post') {
            $demo = Join-Path $ClipFilmDir "$($clip.film).demo"
            $json = Join-Path $ClipFilmDir "$($clip.film).json"

            if (-not (Test-Path $demo) -or -not (Test-Path $json)) {
                $clip.work = ''
                $changed = $true
                continue
            }

            $clean = Get-CleanFilmJson ([IO.File]::ReadAllText($json))
            $bytes = [IO.File]::ReadAllBytes($demo)

            if (-not $clean -or -not (Test-Film $bytes)) {
                Write-Log "clip post: $($clip.film) isn't a whole film, not sent"
                $clip.work = ''
                $changed = $true
                continue
            }

            $author = "$($clip.author)"

            if (-not $author) {
                $author = 'Someone'
            }

            $text = Send-ClipRequest @{
                action = 'clip'; id = $clip.id; key = $clip.key; title = $clip.title; author = $author
                room = $clip.room; zone = $clip.zone; map = $clip.map
                start = "$($clip.start)"; finish = "$($clip.finish)"
                demo = [Convert]::ToBase64String($bytes); json = $clean
                # (A clip that's a film of its own: the film it's from and where, for the marks on that film.)
                sts = $(if ($clip.src) { Get-FilmStamp "$($clip.src)" } else { '' }); ss = "$($clip.ss)"; sf = "$($clip.sf)"
                # (A montage: the Clips Feed's Montages side.)
                montage = $(if ($clip.montage) { '1' } else { '' })
            }

            # (A records sheet not updated for clips yet answers as for a run it can't read.)
            if ($text -eq 'BFR|error') {
                $clip.work = ''
                $changed = $true
                Write-Log "clip post: the records sheet doesn't take clips yet (its script needs updating)"
            } elseif ($text -eq 'BFR|clip|ok') {
                $clip.posted = $true
                $clip.work = ''
                $changed = $true
                $script:EveryoneAt = [DateTime]::MinValue
                Write-Log "clip post: $($clip.id) posted"
            } elseif ($text.StartsWith('BFR|clip|')) {
                $clip.work = ''
                $changed = $true
                Write-Log "clip post: $($clip.id): $text"
            }
        } elseif ($clip.work -eq 'record') {
            $demo = Join-Path $ClipFilmDir "$($clip.film).demo"
            $json = Join-Path $ClipFilmDir "$($clip.film).json"
            $rec = $clip.rec

            if (-not $rec -or -not (Test-Path $demo) -or -not (Test-Path $json)) {
                $clip.work = ''
                $changed = $true
                continue
            }

            $clean = Get-CleanFilmJson ([IO.File]::ReadAllText($json))
            $bytes = [IO.File]::ReadAllBytes($demo)

            if (-not $clean -or -not (Test-Film $bytes)) {
                Write-Log "montage to record: $($clip.film) isn't a whole film, not sent"
                $clip.work = ''
                $changed = $true
                continue
            }

            $author = "$($clip.author)"

            if (-not $author) {
                $author = 'Someone'
            }

            $text = Send-ClipRequest @{
                action = 'montage'; id = $clip.id; key = (Get-LikeKey); title = $clip.title; author = $author
                room = "$($rec.room)"; zone = "$($rec.zone)"; players = "$($rec.players)"; round = "$($rec.round)"; names = "$($rec.names)"
                demo = [Convert]::ToBase64String($bytes); json = $clean
            }

            # (A records sheet not updated for montages yet answers as for a run it can't read.)
            if ($text -eq 'BFR|error') {
                $clip.work = ''
                $changed = $true
                Write-Log "montage to record: the records sheet doesn't take montages yet (its script needs updating)"
            } elseif ($text -eq 'BFR|montage|ok') {
                $clip.onrecord = $true
                $clip.work = ''
                $changed = $true
                $script:BoardAt = [DateTime]::MinValue
                Write-Log "montage to record: $($clip.id) is on $($rec.roomName) / $($rec.zone) / $($rec.players)p"
            } elseif ($text.StartsWith('BFR|montage|')) {
                $clip.work = ''
                $changed = $true
                Write-Log "montage to record: $($clip.id): $text"
            }
        } elseif ($clip.work -eq 'unrecord') {
            $rec = $clip.rec
            $text = Send-ClipRequest @{ action = 'unmontage'; id = $clip.id; key = (Get-LikeKey); room = "$($rec.room)"; zone = "$($rec.zone)"; players = "$($rec.players)" }

            if ($text -eq 'BFR|error' -or $text.StartsWith('BFR|montage|')) {
                Write-Log "montage off record: $($clip.id): $text"
                $clip.onrecord = $false
                $clip.work = ''
                $changed = $true
                $script:BoardAt = [DateTime]::MinValue
            }
        } elseif ($clip.work -eq 'unpost' -or $clip.work -eq 'delete' -or $clip.work -eq 'retitle') {
            # (A montage deleted comes off its record too; one that was never posted is gone then.)
            if ($clip.work -eq 'delete' -and $clip.onrecord -and $clip.rec) {
                $rec = $clip.rec
                $off = Send-ClipRequest @{ action = 'unmontage'; id = $clip.id; key = (Get-LikeKey); room = "$($rec.room)"; zone = "$($rec.zone)"; players = "$($rec.players)" }
                Write-Log "montage off record (deleted): $($clip.id): $off"
                $clip.onrecord = $false
                $changed = $true
            }

            if ($clip.work -eq 'delete' -and -not $clip.posted) {
                $clip.work = 'gone'
                $changed = $true
                continue
            }

            $action = 'unclip'
            $extra = @{}

            if ($clip.work -eq 'retitle') {
                $action = 'retitle'
                $extra.title = $clip.title
            }

            $fields = @{ action = $action; id = $clip.id; key = $clip.key } + $extra
            $text = Send-ClipRequest $fields

            if ($text -eq 'BFR|error') {
                $text = 'BFR|clip|ok'
            }

            if ($text.StartsWith('BFR|clip|')) {
                Write-Log "clip $($clip.work): $($clip.id): $text"

                if ($clip.work -ne 'retitle') {
                    $clip.posted = $false
                }

                if ($clip.work -eq 'delete') {
                    $clip.work = 'gone'
                } else {
                    $clip.work = ''
                }

                $changed = $true
                $script:EveryoneAt = [DateTime]::MinValue
            }
        }
    }

    if ($changed) {
        $kept = @($clips | Where-Object { $_.work -ne 'gone' })
        Save-MyClips $kept
        Remove-UnusedClipFilms $kept
    }
}

# Everyone's clips, from the sheet: "BFRCLIPS|<json list>".
# This install's key for likes (a random one, made once): the sheet keeps a hash of it per like, so a
# player likes a clip once.
function Get-LikeKey {
    $file = Join-Path $ClipsDir 'like key.txt'

    if (Test-Path $file) {
        $key = "$([IO.File]::ReadAllText($file))".Trim()

        if ($key -match '^[a-f0-9]{32}$') {
            return $key
        }
    }

    New-Item -ItemType Directory -Force -Path $ClipsDir | Out-Null
    $key = [Guid]::NewGuid().ToString('N')
    [IO.File]::WriteAllText($file, $key)
    return $key
}

# A like (or taking it back) on someone's clip: sent now, and the list changed to match.
function Send-ClipLike([string]$id, [bool]$on) {
    $text = ''

    try {
        $on01 = '0'

        if ($on) {
            $on01 = '1'
        }

        $response = Invoke-WebRequest -Uri $WebApp -Method Post -UseBasicParsing -TimeoutSec 60 -Body @{ action = 'like'; id = $id; who = (Get-LikeKey); on = $on01 }
        $text = $response.Content

        if ($text -is [byte[]]) {
            $text = [Text.Encoding]::UTF8.GetString($text)
        }
    } catch {
        Write-Log "clip like: $($_.Exception.Message)"
        return
    }

    $p = "$text".Trim().Split('|')

    if ($p.Count -lt 4 -or $p[0] -ne 'BFR' -or $p[1] -ne 'like') {
        Write-Log "clip like: $text"
        return
    }

    $list = @(Read-EveryoneClips)

    foreach ($c in $list) {
        if ("$($c.id)" -eq $id) {
            $c | Add-Member -NotePropertyName likes -NotePropertyValue ([int]$p[2]) -Force
            $c | Add-Member -NotePropertyName liked -NotePropertyValue ($p[3] -eq '1') -Force
        }
    }

    [IO.File]::WriteAllText($EveryoneFile, (ConvertTo-Json -InputObject $list -Depth 4))
}

function Fetch-EveryoneClips {
    try {
        $response = Invoke-WebRequest -Uri "$WebApp`?clips=list&who=$(Get-LikeKey)" -UseBasicParsing -TimeoutSec 60
        $text = $response.Content

        if ($text -is [byte[]]) {
            $text = [Text.Encoding]::UTF8.GetString($text)
        }

        $text = "$text".Trim()

        if (-not $text.StartsWith('BFRCLIPS|')) {
            $script:EveryoneOnline = $false
            return
        }

        # (Assigned first: ConvertFrom-Json hands a list on as one item, which @() would wrap again.)
        $data = $text.Substring(9) | ConvertFrom-Json
        $list = @($data)
        New-Item -ItemType Directory -Force -Path $ClipsDir | Out-Null
        [IO.File]::WriteAllText($EveryoneFile, (ConvertTo-Json -InputObject $list -Depth 4))
        $script:EveryoneOnline = $true
    } catch {
        $script:EveryoneOnline = $false
    }
}

function Read-EveryoneClips {
    if (-not (Test-Path $EveryoneFile)) {
        return @()
    }

    $data = [IO.File]::ReadAllText($EveryoneFile) | ConvertFrom-Json
    return @($data)
}

# Someone's clip, downloaded into the demos folder as bfr_clip_<id> (checked as a film first).
function Get-EveryoneClip([string]$id) {
    $name = "bfr_clip_$id"

    if (Test-Path (Join-Path $DemoDir "$name.demo")) {
        return
    }

    try {
        $response = Invoke-WebRequest -Uri "$WebApp`?clip=$id" -UseBasicParsing -TimeoutSec 120
        $text = $response.Content

        if ($text -is [byte[]]) {
            $text = [Text.Encoding]::UTF8.GetString($text)
        }

        $parts = "$text".Trim().Split('|')
    } catch {
        Write-Log "clip download: couldn't reach the sheet: $($_.Exception.Message)"
        return
    }

    if ($parts.Count -ne 4 -or $parts[0] -ne 'BFRCLIP' -or $parts[1] -ne $id) {
        Write-Log "clip download: $id isn't there"
        return
    }

    $bytes = [Convert]::FromBase64String($parts[2])
    $json = Get-CleanFilmJson ([Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($parts[3])))

    if (-not (Test-Film $bytes) -or -not $json) {
        Write-Log "clip download: $id isn't a whole film, not kept"
        return
    }

    [IO.File]::WriteAllText((Join-Path $DemoDir "$name.json"), $json)
    [IO.File]::WriteAllBytes((Join-Path $DemoDir "$name.demo"), $bytes)
    Write-Log "clip download: $id"
}

# Your clips' films, back in the demos folder if the game deleted them.
function Sync-ClipFilms {
    foreach ($clip in (Read-MyClips)) {
        $demo = Join-Path $DemoDir "$($clip.film).demo"
        $kept = Join-Path $ClipFilmDir "$($clip.film).demo"

        if (-not (Test-Path $demo) -and (Test-Path $kept)) {
            Copy-Item -LiteralPath ([IO.Path]::ChangeExtension($kept, '.json')) -Destination ([IO.Path]::ChangeExtension($demo, '.json')) -Force -ErrorAction SilentlyContinue
            Copy-Item -LiteralPath $kept -Destination $demo -Force
        }
    }
}

# What the bfr_clips.cfg file asks for, once each.
function Read-ClipConfig {
    if (-not (Test-Path $ClipCfg)) {
        return
    }

    $at = (Get-Item $ClipCfg).LastWriteTime

    if ($at -eq $script:ClipCfgAt) {
        return
    }

    $script:ClipCfgAt = $at
    Start-Sleep -Milliseconds 100

    # (The game keeps the last 8 of each in slots, bfr_clip_save1..8 and bfr_clip_cmd1..8, so two sent
    # close together aren't lost. Each is done once, by its stamp, oldest first.)
    $todo = @()

    foreach ($line in [IO.File]::ReadAllLines($ClipCfg)) {
        if ($line -match '^seta (bfr_clip_save|bfr_clip_cmd)\d* "(.*)"\s*$') {
            $value = $Matches[2]
            $stamp = $value.Split(';')[0]

            if (-not $stamp -or (Test-ClipStampDone $stamp)) {
                continue
            }

            [double]$time = 0
            [void][double]::TryParse(($stamp -split 'x')[0], [ref]$time)
            $todo += [pscustomobject]@{ Kind = $Matches[1]; Value = $value; Stamp = $stamp; Time = $time }
        }
    }

    foreach ($t in @($todo | Sort-Object Time)) {
        if (Test-ClipStampDone $t.Stamp) {
            continue
        }

        Add-ClipStamp $t.Stamp

        try {
            if ($t.Kind -eq 'bfr_clip_save') {
                Add-NewClip $t.Value
            } else {
                Do-ClipCommand $t.Value
            }
        } catch {
            Write-Log "clips: $($_.Exception.Message)"
        }
    }
}

function Get-ClipDate([string]$iso) {
    try {
        return ([DateTime]::Parse($iso, $null, [Globalization.DateTimeStyles]::RoundtripKind)).ToLocalTime().ToString('MMM d', [Globalization.CultureInfo]::InvariantCulture)
    } catch {
        return ''
    }
}

# A film's recording stamp (its .json's "timestamp": the same in every copy of that film, whatever it's
# called), from the demos folder or the kept films, or ''. Kept by file and time, so each is read once.
$FilmStamps = @{}

function Get-FilmStamp([string]$film) {
    if (-not $film -or $film -notmatch $ClipNamePattern) {
        return ''
    }

    foreach ($dir in @($DemoDir, $ClipFilmDir)) {
        $path = Join-Path $dir "$film.json"

        if (-not (Test-Path $path)) {
            continue
        }

        $key = "$path|$((Get-Item $path).LastWriteTimeUtc.Ticks)"

        if (-not $script:FilmStamps.ContainsKey($key)) {
            $stamp = ''

            try {
                $stamp = "$(([IO.File]::ReadAllText($path) | ConvertFrom-Json).timestamp)"
            } catch {
            }

            $script:FilmStamps[$key] = $stamp
        }

        if ($script:FilmStamps[$key]) {
            return $script:FilmStamps[$key]
        }
    }

    return ''
}

# The menu's list. (Rewritten only when it changes; "updated" tells the page to redraw.)
function Write-ClipsLua {
    if (-not (Test-Path (Join-Path $T6 'mods\zm_bfr'))) {
        return
    }

    $mine = @(Read-MyClips | Sort-Object { "$($_.made)" } -Descending)
    $everyone = @(Read-EveryoneClips | Sort-Object { "$($_.date)" } -Descending)
    $ids = @{}
    $body = New-Object Text.StringBuilder
    [void]$body.AppendLine("`tmine = {")

    foreach ($c in $mine) {
        $ids["$($c.id)"] = $c
        $ready = (Test-Path (Join-Path $DemoDir "$($c.film).demo")) -or (Test-Path (Join-Path $ClipFilmDir "$($c.film).demo"))
        $work = ''

        switch ("$($c.work)") {
            'post' { $work = 'Posting...' }
            'unpost' { $work = 'Taking down...' }
            'record' { $work = 'Posting to the record...' }
            'unrecord' { $work = 'Taking off the record...' }
            'retitle' { $work = 'Renaming...' }
            'delete' { $work = 'Deleting...' }
        }

        # (A montage: and the record it's of, if its film is a record's: POST TO RECORD.)
        $more = ''

        if ($c.montage) {
            $more = ', montage = true'
            $rec = Get-MontageRecord $c

            if ($rec) {
                $on = ($rec.montage -eq "$($c.id)")
                $more += ", rec = $(Lua-String "$($rec.roomName) / $($rec.zone) / $($rec.players)p"), recnames = $(Lua-String $rec.names), onrecord = $($on.ToString().ToLower())"
            }
        }

        # (A clip that's a film of its own: where it came from, for the marks on that film.)
        if ($c.src) {
            $more += ", mfilm = $(Lua-String "$($c.src)"), mts = $(Lua-String (Get-FilmStamp "$($c.src)")), ms = $([double]$c.ss), mf = $([double]$c.sf)"
        }

        [void]$body.AppendLine("`t`t{ id = $(Lua-String $c.id), title = $(Lua-String $c.title), film = $(Lua-String $c.film), ts = $(Lua-String (Get-FilmStamp "$($c.film)")), start = $([double]$c.start), finish = $([double]$c.finish), room = $(Lua-String $c.room), zone = $(Lua-String $c.zone), map = $(Lua-String $c.map), length = $(Lua-String (Get-ClipLength ([double]$c.finish - [double]$c.start))), date = $(Lua-String (Get-ClipDate "$($c.made)")), posted = $(([bool]$c.posted).ToString().ToLower()), ready = $($ready.ToString().ToLower()), working = $(Lua-String $work)$more },")
    }

    [void]$body.AppendLine("`t},")
    [void]$body.AppendLine("`teveryone = {")

    foreach ($c in $everyone) {
        if ("$($c.id)" -notmatch $ClipNamePattern) {
            continue
        }

        # (Yours: played from your own copy of the film.)
        $own = $ids["$($c.id)"]
        $film = "bfr_clip_$($c.id)"
        $ready = Test-Path (Join-Path $DemoDir "$film.demo")

        if ($own) {
            $film = "$($own.film)"
            $ready = Test-Path (Join-Path $DemoDir "$film.demo")
        }

        # (Which film it's from: the sheet's stamp, or the downloaded copy's.)
        $ts = "$($c.ts)"

        if ($ts -notmatch '^[0-9]{1,12}$') {
            $ts = Get-FilmStamp $film
        }

        $when = 0

        try {
            $when = [long]([DateTime]::Parse("$($c.date)", $null, [Globalization.DateTimeStyles]::RoundtripKind).ToUniversalTime() - [DateTime]'1970-01-01').TotalSeconds
        } catch {
        }

        $mark = ''

        if ("$($c.sts)" -match '^[0-9]{1,12}$' -and $null -ne $c.ss -and $null -ne $c.sf) {
            $mark = ", mts = $(Lua-String "$($c.sts)"), ms = $([double]$c.ss), mf = $([double]$c.sf)"
        }

        # (A montage: the sheet says so, or it's one of yours that is.)
        if ($c.montage -or ($own -and $own.montage)) {
            $mark += ', montage = true'
        }

        [void]$body.AppendLine("`t`t{ id = $(Lua-String $c.id), title = $(Lua-String (Get-CleanClipText $c.title)), author = $(Lua-String (Get-CleanClipText $c.author)), film = $(Lua-String $film), ts = $(Lua-String $ts), start = $([double]$c.start), finish = $([double]$c.finish), room = $(Lua-String $c.room), zone = $(Lua-String $c.zone), map = $(Lua-String $c.map), length = $(Lua-String (Get-ClipLength ([double]$c.finish - [double]$c.start))), date = $(Lua-String (Get-ClipDate "$($c.date)")), ready = $($ready.ToString().ToLower()), likes = $([int]$c.likes), liked = $(([bool]$c.liked).ToString().ToLower()), week = $(([bool]$c.week).ToString().ToLower()), when = $when$mark },")
    }

    [void]$body.AppendLine("`t},")
    $online = 'nil'

    if ($null -ne $EveryoneOnline) {
        $online = ([bool]$EveryoneOnline).ToString().ToLower()
    }

    [void]$body.AppendLine("`tonline = $online,")

    # (Every film in the demos folder with its stamp: the film being watched finds its clips by it.)
    [void]$body.AppendLine("`tfilms = {")

    foreach ($f in (Get-ChildItem -Path $DemoDir -Filter '*.json' -File -ErrorAction SilentlyContinue)) {
        $name = [IO.Path]::GetFileNameWithoutExtension($f.Name)
        $ts = Get-FilmStamp $name

        if ($ts -match '^[0-9]{1,12}$') {
            [void]$body.AppendLine("`t`t[$(Lua-String $name)] = $(Lua-String $ts),")
        }
    }

    [void]$body.AppendLine("`t},")

    # (Each montage film's clips' lengths, from its .json: watching it, Esc skips from clip to clip.)
    [void]$body.AppendLine("`tparts = {")

    foreach ($f in (Get-ChildItem -Path $DemoDir -Filter '*.json' -File -ErrorAction SilentlyContinue)) {
        $name = [IO.Path]::GetFileNameWithoutExtension($f.Name)

        if ($name -notmatch '^bfr_(mtg|wrm|clip)_') {
            continue
        }

        $text = ''

        try {
            $text = [IO.File]::ReadAllText($f.FullName)
        } catch {
            continue
        }

        if ($text -match '"bfrparts"\s*:\s*"([0-9.,]+)"') {
            [void]$body.AppendLine("`t`t[$(Lua-String $name)] = $(Lua-String $Matches[1]),")
        }
    }

    [void]$body.AppendLine("`t},")

    if ($script:RenderNote) {
        $n = $script:RenderNote
        [void]$body.AppendLine("`trender = { title = $(Lua-String $n.title), state = $(Lua-String $n.state), done = $([int]$n.done), total = $([int]$n.total), file = $(Lua-String $n.file) },")
    }

    # (ffmpeg for MP4s: there, downloading (with how many MB so far), or not.)
    $ff = Get-FfmpegState
    $mb = 0

    if ($ff -eq 'getting' -and (Test-Path -LiteralPath $FfmpegPart)) {
        $mb = [int][Math]::Floor((Get-Item -LiteralPath $FfmpegPart).Length / 1MB)
    }

    [void]$body.AppendLine("`tffmpeg = $(Lua-String $ff), ffmpegmb = $mb,")
    $inner = $body.ToString()
    $stamp = [BitConverter]::ToString((New-Object Security.Cryptography.MD5CryptoServiceProvider).ComputeHash([Text.Encoding]::UTF8.GetBytes($inner))).Replace('-', '').Substring(0, 12)
    $text = "-- The CLIPS page's list: your clips and everyone's. Written by BFR_records_helper.ps1.`r`nCoD.BFRClipsData = {`r`n`tupdated = $(Lua-String $stamp),`r`n$inner}`r`n"

    if ((Test-Path $ClipsLua) -and [IO.File]::ReadAllText($ClipsLua) -eq $text) {
        return
    }

    New-Item -ItemType Directory -Force -Path (Split-Path $ClipsLua) | Out-Null
    $tmp = "$ClipsLua.tmp"
    [IO.File]::WriteAllText($tmp, $text, (New-Object Text.UTF8Encoding($false)))

    if (Test-Path $ClipsLua) {
        [IO.File]::Replace($tmp, $ClipsLua, [NullString]::Value)
    } else {
        [IO.File]::Move($tmp, $ClipsLua)
    }
}

# ---- Clips: rendering a clip to a video ----
#
# RENDER VIDEO in CLIPS plays the clip with the game's clock fixed (fixedtime_float: each frame moves the
# film on exactly 1/fps of a second, however long the frame takes), the HUD off, and a screenshot every
# frame (bfrfilmseek.lua). Each frame comes out twice (a screenshot is of the last frame drawn): the
# second is dropped. The helper turns the screenshots (big .tga files in the mod's screenshots folder)
# into JPEGs as they come, deletes them, and at the end puts the JPEGs into a video in BFR clips\videos:
# an MP4 if ffmpeg is there (on the PATH, or ffmpeg.exe in BFR clips), else a Motion-JPEG AVI. No sound.

$ShotDir = Join-Path $T6 'mods\zm_bfr\screenshots'
$VideoDir = Join-Path $ClipsDir 'videos'
$RenderDir = Join-Path $ClipsDir 'rendering'
$Render = $null
$RenderNote = $null
$RenderWidth = 0  # (0: the game's own size, whatever it plays at: 2560x1440 at 1440p. Was 1920 wide for MP4s.)

if (-not ('BfrRender' -as [type])) {
    Add-Type -AssemblyName System.Drawing
    Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.IO; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public static class BfrRender {
    // A whole, uncompressed 24/32-bit TGA (the game's screenshot), or null if it isn't all written yet.
    public static byte[] ReadTga(string path) {
        byte[] b;
        try {
            using (var f = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete)) {
                b = new byte[f.Length];
                int got = 0;
                while (got < b.Length) { int n = f.Read(b, got, b.Length - got); if (n <= 0) break; got += n; }
                if (got < b.Length) return null;
            }
        } catch (IOException) { return null; }
        if (b.Length < 18 || b[2] != 2 || (b[16] != 24 && b[16] != 32)) return null;
        long need = 18 + b[0] + (long)(b[12] | (b[13] << 8)) * (b[14] | (b[15] << 8)) * (b[16] / 8);
        return b.Length >= need ? b : null;
    }
    // A fingerprint of the picture: the same frame twice gives the same one.
    public static ulong Print(byte[] b) {
        ulong h = 1469598103934665603UL;
        int start = 18 + b[0];
        int step = Math.Max(1, (b.Length - start) / 65536);
        for (int i = start; i < b.Length; i += step) { h ^= b[i]; h *= 1099511628211UL; }
        return h;
    }
    public static Bitmap Picture(byte[] b) {
        int w = b[12] | (b[13] << 8), h = b[14] | (b[15] << 8), px = b[16] / 8, start = 18 + b[0];
        bool top = (b[17] & 0x20) != 0;
        var bmp = new Bitmap(w, h, PixelFormat.Format24bppRgb);
        var data = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.WriteOnly, PixelFormat.Format24bppRgb);
        byte[] row = new byte[data.Stride];
        for (int y = 0; y < h; y++) {
            int src = start + (top ? y : (h - 1 - y)) * w * px;
            if (px == 3) Buffer.BlockCopy(b, src, row, 0, w * 3);
            else for (int x = 0; x < w; x++) { row[x * 3] = b[src + x * 4]; row[x * 3 + 1] = b[src + x * 4 + 1]; row[x * 3 + 2] = b[src + x * 4 + 2]; }
            Marshal.Copy(row, 0, data.Scan0 + y * data.Stride, data.Stride);
        }
        bmp.UnlockBits(data);
        return bmp;
    }
    // The frame as a JPEG, no wider than width; gives its size as w, h.
    public static void SaveJpeg(byte[] tga, string path, int width, long quality, out int w, out int h) {
        using (var src = Picture(tga)) {
            Bitmap use = src;
            if (width > 0 && src.Width > width) {
                use = new Bitmap(width, (int)Math.Round((double)src.Height * width / src.Width / 2) * 2, PixelFormat.Format24bppRgb);
                using (var g = Graphics.FromImage(use)) {
                    g.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic;
                    g.DrawImage(src, 0, 0, use.Width, use.Height);
                }
            }
            var enc = Array.Find(ImageCodecInfo.GetImageEncoders(), c => c.MimeType == "image/jpeg");
            var ps = new EncoderParameters(1);
            ps.Param[0] = new EncoderParameter(System.Drawing.Imaging.Encoder.Quality, quality);
            use.Save(path, enc, ps);
            w = use.Width; h = use.Height;
            if (use != src) use.Dispose();
        }
    }
    // The frame as a PNG (nothing lost), no wider than width (0: as it is).
    public static void SavePng(byte[] tga, string path, int width, out int w, out int h) {
        using (var src = Picture(tga)) {
            Bitmap use = src;
            if (width > 0 && src.Width > width) {
                use = new Bitmap(width, (int)Math.Round((double)src.Height * width / src.Width / 2) * 2, PixelFormat.Format24bppRgb);
                using (var g = Graphics.FromImage(use)) {
                    g.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic;
                    g.DrawImage(src, 0, 0, use.Width, use.Height);
                }
            }
            use.Save(path, ImageFormat.Png);
            w = use.Width; h = use.Height;
            if (use != src) use.Dispose();
        }
    }
    // A PNG frame as a JPEG (for the AVI made without ffmpeg).
    public static void PngToJpeg(string png, string jpg, long quality) {
        using (var b = new Bitmap(png)) {
            var enc = Array.Find(ImageCodecInfo.GetImageEncoders(), c => c.MimeType == "image/jpeg");
            var ps = new EncoderParameters(1);
            ps.Param[0] = new EncoderParameter(System.Drawing.Imaging.Encoder.Quality, quality);
            b.Save(jpg, enc, ps);
        }
    }
    static void Four(BinaryWriter o, string s) { o.Write(System.Text.Encoding.ASCII.GetBytes(s)); }
    // The JPEGs as a Motion-JPEG AVI at fps.
    public static void WriteAvi(string[] frames, int fps, int w, int h, string path) {
        int n = frames.Length;
        var sizes = new int[n];
        int biggest = 0;
        for (int i = 0; i < n; i++) { sizes[i] = (int)new FileInfo(frames[i]).Length; biggest = Math.Max(biggest, sizes[i]); }
        using (var o = new BinaryWriter(File.Create(path))) {
            Four(o, "RIFF"); long riffAt = o.BaseStream.Position; o.Write(0); Four(o, "AVI ");
            Four(o, "LIST"); o.Write(4 + 8 + 56 + 12 + 8 + 56 + 8 + 40); Four(o, "hdrl");
            Four(o, "avih"); o.Write(56);
            o.Write(1000000 / fps); o.Write(biggest * fps); o.Write(0); o.Write(0x10); o.Write(n); o.Write(0); o.Write(1);
            o.Write(biggest); o.Write(w); o.Write(h); o.Write(0); o.Write(0); o.Write(0); o.Write(0);
            Four(o, "LIST"); o.Write(4 + 8 + 56 + 8 + 40); Four(o, "strl");
            Four(o, "strh"); o.Write(56); Four(o, "vids"); Four(o, "MJPG"); o.Write(0); o.Write((short)0); o.Write((short)0);
            o.Write(0); o.Write(1); o.Write(fps); o.Write(0); o.Write(n); o.Write(biggest); o.Write(-1); o.Write(0);
            o.Write((short)0); o.Write((short)0); o.Write((short)w); o.Write((short)h);
            Four(o, "strf"); o.Write(40); o.Write(40); o.Write(w); o.Write(h); o.Write((short)1); o.Write((short)24);
            Four(o, "MJPG"); o.Write(w * h * 3); o.Write(0); o.Write(0); o.Write(0); o.Write(0);
            Four(o, "LIST"); long moviAt = o.BaseStream.Position; o.Write(0); long moviStart = o.BaseStream.Position; Four(o, "movi");
            var offsets = new int[n];
            for (int i = 0; i < n; i++) {
                offsets[i] = (int)(o.BaseStream.Position - moviStart);
                Four(o, "00dc"); o.Write(sizes[i]); o.Write(File.ReadAllBytes(frames[i]));
                if ((sizes[i] & 1) == 1) o.Write((byte)0);
            }
            long moviEnd = o.BaseStream.Position;
            Four(o, "idx1"); o.Write(n * 16);
            for (int i = 0; i < n; i++) { Four(o, "00dc"); o.Write(0x10); o.Write(offsets[i]); o.Write(sizes[i]); }
            long end = o.BaseStream.Position;
            o.Seek((int)moviAt, SeekOrigin.Begin); o.Write((int)(moviEnd - moviStart));
            o.Seek((int)riffAt, SeekOrigin.Begin); o.Write((int)(end - 8));
        }
    }
}
'@
}

# ffmpeg isn't asked about at install any more: the first time RENDER VIDEO is picked without it (and
# when MP4 is picked without it), the CLIPS page asks, and DOWNLOAD FFMPEG has this run get_ffmpeg.ps1
# (next to this script: Install.bat copies it in) in the background. NOT NOW is remembered in
# "ffmpeg not now.txt". The page reads where it's got to (Get-FfmpegState) from bfrclipsdata.lua.
$FfmpegGet = $null
$FfmpegNotNow = Join-Path $ClipsDir 'ffmpeg not now.txt'
$FfmpegPart = Join-Path $ClipsDir 'ffmpeg download.part'

function Start-FfmpegGet {
    if (Find-Ffmpeg) {
        return
    }

    if ($script:FfmpegGet -is [Diagnostics.Process] -and -not $script:FfmpegGet.HasExited) {
        return
    }

    $script:FfmpegGet = $null
    $get = Join-Path $PSScriptRoot 'get_ffmpeg.ps1'

    if (-not (Test-Path -LiteralPath $get)) {
        Write-Log "ffmpeg: no get_ffmpeg.ps1 next to the helper"
        $script:FfmpegGet = 'failed'
        return
    }

    $ps = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $list = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$get`" -T6 `"$T6`" -Part `"$FfmpegPart`""
    $proc = Start-Process -FilePath $ps -ArgumentList $list -WindowStyle Hidden -PassThru
    [void]$proc.Handle  # (kept, so its exit code can be read once it's done)
    $script:FfmpegGet = $proc
    Remove-Item -LiteralPath $FfmpegNotNow -Force -ErrorAction SilentlyContinue
    Write-Log "ffmpeg: downloading (get_ffmpeg.ps1, process $($proc.Id))"
}

# "yes" (there), "getting" (downloading), "failed" (the last try didn't get it), "declined" (NOT NOW) or
# "no" (not there, not asked yet).
function Get-FfmpegState {
    if (Find-Ffmpeg) {
        $script:FfmpegGet = $null
        return 'yes'
    }

    if ($script:FfmpegGet -is [Diagnostics.Process]) {
        if (-not $script:FfmpegGet.HasExited) {
            return 'getting'
        }

        Write-Log "ffmpeg: the download stopped without it (exit $($script:FfmpegGet.ExitCode))"
        $script:FfmpegGet = 'failed'
    }

    if ($script:FfmpegGet -eq 'failed') {
        return 'failed'
    }

    if (Test-Path -LiteralPath $FfmpegNotNow) {
        return 'declined'
    }

    return 'no'
}

function Find-Ffmpeg {
    $own = Join-Path $ClipsDir 'ffmpeg.exe'

    if (Test-Path $own) {
        return $own
    }

    $cmd = Get-Command ffmpeg -ErrorAction SilentlyContinue | Select-Object -First 1

    if ($cmd) {
        return $cmd.Source
    }

    return $null
}

# render;<clip id>;<fps;start;finish;title>: the film is about to start sending frames (sent a moment
# before, while it waits paused).
function Start-Render([string]$id, [string]$more, [DateTime]$since) {
    $p = $more.Split(';')
    $fps = 30
    # (The frame rate, and the format picked in RENDER VIDEO after a colon: mp4 (the default), avi, or png
    # for an image sequence.)
    $format = 'mp4'
    $rate = $p[0]

    if ($rate -match '^(\d+):(mp4|avi|png)$') {
        $rate = $Matches[1]
        $format = $Matches[2]
    }

    if (-not ($p.Count -ge 1 -and [int]::TryParse($rate, [ref]$fps) -and $fps -ge 10 -and $fps -le 120)) {
        $fps = 30
    }

    [double]$start = 0
    [double]$finish = 0
    $inv = [Globalization.CultureInfo]::InvariantCulture

    if ($p.Count -ge 3) {
        [void][double]::TryParse($p[1], [Globalization.NumberStyles]::Float, $inv, [ref]$start)
        [void][double]::TryParse($p[2], [Globalization.NumberStyles]::Float, $inv, [ref]$finish)
    }

    $title = 'Clip'

    if ($p.Count -ge 4) {
        $t = Get-CleanClipText (($p[3..($p.Count - 1)]) -join ';')

        if ($t) {
            $title = $t
        }
    }

    if ($script:Render) {
        Finish-Render
    }

    Protect-Screenshots $since.AddSeconds(-1)
    $dir = Join-Path $RenderDir $id
    Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $script:Render = @{
        id = $id; fps = $fps; format = $format; title = $title; dir = $dir; since = $since.AddSeconds(-1)
        most = [int][Math]::Ceiling([Math]::Max(0.1, $finish - $start) * $fps) + 1
        frames = 0; last = $null; ending = $false; lastFrameAt = Get-Date; w = 0; h = 0
    }
    $script:RenderNote = @{ title = $title; state = 'rendering'; done = 0; total = $script:Render.most; file = '' }
    Write-RenderWaiting 0
    Write-Log "render: $title ($id) at $fps fps as $format, $($script:Render.most) frames"
}

# The screenshots waiting, oldest first, for up to $seconds: turned into JPEGs (the second of each pair
# dropped, and any past the clip's end). Gives the number handled.
function Step-Render([double]$seconds) {
    $r = $script:Render

    if (-not $r) {
        return 0
    }

    $clock = [Diagnostics.Stopwatch]::StartNew()
    $handled = 0
    $shots = @()

    if (Test-Path $ShotDir) {
        $shots = @(Get-ChildItem -LiteralPath $ShotDir -Filter '*.tga' -File -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTime -ge $r.since } | Sort-Object LastWriteTime, Name)
    }

    foreach ($shot in $shots) {
        if ($clock.Elapsed.TotalSeconds -gt $seconds) {
            break
        }

        $bytes = [BfrRender]::ReadTga($shot.FullName)

        if ($null -eq $bytes) {
            # (Still being written: next time.)
            break
        }

        $print = [BfrRender]::Print($bytes)

        if ($r.frames -lt $r.most -and $print -ne $r.last) {
            $r.frames++
            $w = 0
            $h = 0
            # (MP4: JPEGs as before. AVI and an image sequence: PNGs at the game's own size, nothing lost.)
            if ($r.format -eq 'mp4') {
                [BfrRender]::SaveJpeg($bytes, (Join-Path $r.dir ('frame{0:D5}.jpg' -f $r.frames)), $RenderWidth, 92, [ref]$w, [ref]$h)
            } else {
                [BfrRender]::SavePng($bytes, (Join-Path $r.dir ('frame{0:D5}.png' -f $r.frames)), 0, [ref]$w, [ref]$h)
            }
            $r.w = $w
            $r.h = $h
        }

        $r.last = $print
        Remove-Item -LiteralPath $shot.FullName -Force -ErrorAction SilentlyContinue
        $r.lastFrameAt = Get-Date
        $handled++
    }

    $script:RenderNote.done = $r.frames
    Write-RenderWaiting ($shots.Count - $handled)

    # Done: told so and nothing left, or nothing new for a minute (the film was left).
    $quiet = ((Get-Date) - $r.lastFrameAt).TotalSeconds

    if (($r.ending -and $handled -eq 0 -and $quiet -gt 2) -or $quiet -gt 60) {
        Finish-Render
    }

    return $handled
}

# How many screenshots wait to be turned into frames, for the film (bfrfilmseek.lua pauses above 40).
# It also names the clip being rendered: the film starts sending frames once it sees that (so your own
# screenshots are out of the way first).
function Write-RenderWaiting([int]$n) {
    $file = Join-Path $T6 'mods\zm_bfr\ui\t6\bfrrenderdata.lua'
    $id = ''

    if ($script:Render) {
        $id = "$($script:Render.id)"
    }

    $text = "CoD.BFRRenderData = { id = `"$id`", waiting = $n }`r`n"

    if ($script:RenderDataLast -eq $text -and (Test-Path $file)) {
        return
    }

    $script:RenderDataLast = $text

    try {
        [IO.File]::WriteAllText($file, $text)
    } catch {
        # (The game may be reading it: next time.)
    }
}

# Your own screenshots, out of the way while a clip renders: the game numbers its screenshots from 0000
# again each time it starts, so it would write over them (and the frames are deleted as they're used).
# They go in a folder inside the screenshots folder, and come back when the render ends (or when the
# helper next starts, if it stopped in the middle).
$KeptShots = Join-Path $ShotDir 'kept during a render'

function Protect-Screenshots([DateTime]$before) {
    if (-not (Test-Path $ShotDir)) {
        return
    }

    # (Only ones from before the render: any newer are its frames, there already if the helper was slow.)
    foreach ($f in @(Get-ChildItem -LiteralPath $ShotDir -File -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -lt $before })) {
        New-Item -ItemType Directory -Force -Path $KeptShots | Out-Null
        $to = Join-Path $KeptShots $f.Name

        if (Test-Path -LiteralPath $to) {
            $to = Join-Path $KeptShots ("$($f.BaseName) $([Guid]::NewGuid().ToString('N').Substring(0, 6))$($f.Extension)")
        }

        Move-Item -LiteralPath $f.FullName -Destination $to -ErrorAction SilentlyContinue
    }
}

function Restore-Screenshots {
    if (-not (Test-Path -LiteralPath $KeptShots)) {
        return
    }

    foreach ($f in @(Get-ChildItem -LiteralPath $KeptShots -File -ErrorAction SilentlyContinue)) {
        $to = Join-Path $ShotDir $f.Name

        # (A name the game has used since: kept under another one, never written over.)
        if (Test-Path -LiteralPath $to) {
            $to = Join-Path $ShotDir ("$($f.BaseName) (kept)$($f.Extension)")
        }

        if (-not (Test-Path -LiteralPath $to)) {
            Move-Item -LiteralPath $f.FullName -Destination $to -ErrorAction SilentlyContinue
        }
    }

    if (-not (Get-ChildItem -LiteralPath $KeptShots -ErrorAction SilentlyContinue)) {
        Remove-Item -LiteralPath $KeptShots -Force -ErrorAction SilentlyContinue
    }
}

function Finish-Render {
    $r = $script:Render
    $script:Render = $null
    Write-RenderWaiting 0

    if (-not $r) {
        return
    }

    # (Frames that came after the clip's end, or weren't read: not wanted. Then yours come back.)
    Get-ChildItem -LiteralPath $ShotDir -Filter '*.tga' -File -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -ge $r.since } | Remove-Item -Force -ErrorAction SilentlyContinue
    Restore-Screenshots

    $ext = 'jpg'

    if ($r.format -ne 'mp4') {
        $ext = 'png'
    }

    $frames = @(Get-ChildItem -LiteralPath $r.dir -Filter "frame*.$ext" -File | Sort-Object Name | ForEach-Object { $_.FullName })

    if ($frames.Count -lt 2) {
        $script:RenderNote.state = 'failed'
        Write-Log "render: $($r.title): no frames came"
        Remove-Item -LiteralPath $r.dir -Recurse -Force -ErrorAction SilentlyContinue
        return
    }

    $script:RenderNote.state = 'saving'
    Write-ClipsLua
    New-Item -ItemType Directory -Force -Path $VideoDir | Out-Null
    $name = "$($r.title) - $((Get-Date).ToString('yyyy-MM-dd HH.mm.ss'))"
    $ffmpeg = Find-Ffmpeg
    $out = $null

    try {
        if ($r.format -eq 'png') {
            # An image sequence: the frames' folder itself, moved in with the videos.
            $out = Join-Path $VideoDir "$name (frames, $($r.fps) fps)"
            Move-Item -LiteralPath $r.dir -Destination $out
        } elseif ($r.format -eq 'avi' -and $ffmpeg) {
            # AVI: Motion-JPEG at the top quality, each frame whole (easy to cut in an editor).
            $out = Join-Path $VideoDir "$name.avi"
            $list = @('-y', '-loglevel', 'error', '-framerate', "$($r.fps)", '-i', (Join-Path $r.dir 'frame%05d.png'),
                '-c:v', 'mjpeg', '-q:v', '2', '-pix_fmt', 'yuvj422p', $out)
            $quoted = $list | ForEach-Object { if ("$_" -match '\s') { "`"$_`"" } else { "$_" } }
            $proc = Start-Process -FilePath $ffmpeg -ArgumentList $quoted -NoNewWindow -Wait -PassThru

            if ($proc.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $out)) {
                throw "ffmpeg stopped ($($proc.ExitCode))"
            }
        } elseif ($r.format -eq 'avi') {
            # (No ffmpeg: the PNGs as top-quality JPEGs, in the helper's own Motion-JPEG AVI.)
            $jpgs = @()

            foreach ($f in $frames) {
                $j = [IO.Path]::ChangeExtension($f, '.jpg')
                [BfrRender]::PngToJpeg($f, $j, 100)
                $jpgs += $j
            }

            $out = Join-Path $VideoDir "$name.avi"
            [BfrRender]::WriteAvi([string[]]$jpgs, [int]$r.fps, [int]$r.w, [int]$r.h, $out)
        } elseif ($ffmpeg) {
            $out = Join-Path $VideoDir "$name.mp4"
            $list = @('-y', '-loglevel', 'error', '-framerate', "$($r.fps)", '-i', (Join-Path $r.dir 'frame%05d.jpg'),
                '-vf', 'scale=trunc(iw/2)*2:trunc(ih/2)*2:in_range=pc:out_range=tv,format=yuv420p', '-color_range', 'tv',
                '-c:v', 'libx264', '-preset', 'slow', '-crf', '16', '-movflags', '+faststart', $out)
            $quoted = $list | ForEach-Object { if ("$_" -match '\s') { "`"$_`"" } else { "$_" } }
            $proc = Start-Process -FilePath $ffmpeg -ArgumentList $quoted -NoNewWindow -Wait -PassThru

            if ($proc.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $out)) {
                throw "ffmpeg stopped ($($proc.ExitCode))"
            }
        } else {
            $out = Join-Path $VideoDir "$name.avi"
            [BfrRender]::WriteAvi([string[]]$frames, [int]$r.fps, [int]$r.w, [int]$r.h, $out)
        }

        $script:RenderNote.state = 'done'
        $script:RenderNote.file = [IO.Path]::GetFileName($out)
        Write-Log "render: $($r.title): $($frames.Count) frames, $out"
    } catch {
        $script:RenderNote.state = 'failed'
        Write-Log "render: $($r.title): $($_.Exception.Message)"
    }

    Remove-Item -LiteralPath $r.dir -Recurse -Force -ErrorAction SilentlyContinue
}

# ---- Records taken from you ----
#
# Each time the records page is read: which of your own records (My Records) are the world record now.
# One that was and isn't any more, with someone else's names on it, was taken: it goes in the list the
# main menu scrolls across its bottom (bfrtakendata.lua) for a week.

$HeldFile = Join-Path $RecordDemos 'held records.json'
$TakenFile = Join-Path $RecordDemos 'records taken.json'
$TakenLua = Join-Path $T6 'mods\zm_bfr\ui\t6\bfrtakendata.lua'
$TakenDays = 7

function Read-JsonFile([string]$path) {
    if (-not (Test-Path $path)) {
        return $null
    }

    try {
        return ([IO.File]::ReadAllText($path) | ConvertFrom-Json)
    } catch {
        return $null
    }
}

# Whether your game name is one of a record's names ("A, B, C" or "A/B/C"; colour codes and case ignored).
function Test-SelfIn([string]$names) {
    $self = (Get-SelfName) -replace '\^\d', ''

    if (-not $self) {
        return $false
    }

    foreach ($n in ($names -split '[/,]')) {
        if (($n -replace '\^\d', '').Trim() -eq $self.Trim()) {
            return $true
        }
    }

    return $false
}

function Update-Taken {
    if (-not $script:BoardData) {
        return
    }

    $mine = Read-MyRecords
    $first = -not (Test-Path $HeldFile)
    $held = @{}
    $old = Read-JsonFile $HeldFile

    if ($old) {
        foreach ($p in $old.PSObject.Properties) {
            $held[$p.Name] = $p.Value
        }
    }

    $events = @()
    $saved = Read-JsonFile $TakenFile

    if ($saved) {
        $events = @($saved)
    }

    $changed = $false

    foreach ($key in @($mine.Keys)) {
        $entry = $mine[$key]

        if (Test-MyWorldRecord $entry) {
            if (-not $held.ContainsKey($key) -or "$($held[$key].round)" -ne "$($entry.round)") {
                $held[$key] = @{ round = "$($entry.round)"; names = "$($entry.names)" }
                $changed = $true
            }

            # (Yours again: a note that someone took it is gone.)
            $count = $events.Count
            $events = @($events | Where-Object { -not ("$($_.room)" -eq "$($entry.roomname)" -and "$($_.zone)" -eq "$($entry.zone)" -and [int]$_.players -eq [int]$entry.players) })

            if ($events.Count -ne $count) {
                Write-Log "record taken back: $($entry.roomname) / $($entry.zone) / $($entry.players)p, its note is gone"
            }

            continue
        }

        if (-not $held.ContainsKey($key)) {
            continue
        }

        $was = $held[$key]
        $held.Remove($key)
        $changed = $true
        $cell = Get-BoardCell $entry
        $mineNames = ("$($was.names)" -replace '\|', '/')

        if ($null -eq $cell -or -not "$($cell.names)" -or "$($cell.names)" -eq $mineNames -or [int]"$($cell.round)" -lt [int]"$($was.round)") {
            continue
        }

        # (You're on the team that has it now: not taken from you, the user, v1.192.)
        if (Test-SelfIn "$($cell.names)") {
            Write-Log "record beaten with you in it: $($entry.roomname) / $($entry.zone) / $($entry.players)p by $($cell.names), round $($cell.round), no note"
            continue
        }

        $events = @([pscustomobject]@{
            time = (Get-Date).ToUniversalTime().ToString('o')
            room = "$($entry.roomname)"
            zone = "$($entry.zone)"
            players = [int]$entry.players
            by = "$($cell.names)"
            round = [int]"$($cell.round)"
            mine = [int]"$($was.round)"
        }) + $events
        Write-Log "record taken: $($entry.roomname) / $($entry.zone) / $($entry.players)p by $($cell.names), round $($cell.round)"
    }

    if ($changed -or $first) {
        New-Item -ItemType Directory -Force -Path $RecordDemos | Out-Null
        [IO.File]::WriteAllText($HeldFile, ($held | ConvertTo-Json -Depth 3))
    }

    # (Notes from before v1.192 for a record you're in: gone.)
    $events = @($events | Where-Object { -not (Test-SelfIn "$($_.by)") })

    # (The last 20, two weeks at most.)
    $from = (Get-Date).ToUniversalTime().AddDays(-14)
    $events = @($events | Where-Object { [DateTime]::Parse("$($_.time)", $null, [Globalization.DateTimeStyles]::RoundtripKind) -gt $from } | Select-Object -First 20)
    [IO.File]::WriteAllText($TakenFile, (ConvertTo-Json -InputObject $events -Depth 3))
    Write-TakenLua $events
}

function Write-TakenLua($events) {
    if (-not (Test-Path (Join-Path $T6 'mods\zm_bfr'))) {
        return
    }

    $from = (Get-Date).ToUniversalTime().AddDays(-$TakenDays)
    $lua = New-Object Text.StringBuilder
    [void]$lua.AppendLine('-- Your records someone took in the last week, for the main menu''s ticker. Written by BFR_records_helper.ps1.')
    [void]$lua.AppendLine('CoD.BFRTakenData = {')
    [void]$lua.AppendLine("`titems = {")

    foreach ($e in @($events)) {
        $when = [DateTime]::Parse("$($e.time)", $null, [Globalization.DateTimeStyles]::RoundtripKind)

        if ($when -lt $from) {
            continue
        }

        $who = "$($e.by)" -replace '/', ' & '
        $size = 'solo'

        if ([int]$e.players -gt 1) {
            $size = "$([int]$e.players)-player"
        }

        $text = "$who took your $($e.room) / $($e.zone) $size record: Round $($e.round) (yours was Round $($e.mine))"
        [void]$lua.AppendLine("`t`t{ text = $(Lua-String $text), ago = $(Lua-String (Get-Ago "$($e.time)")) },")
    }

    [void]$lua.AppendLine("`t}")
    [void]$lua.AppendLine('}')
    $text = $lua.ToString()

    if ((Test-Path $TakenLua) -and [IO.File]::ReadAllText($TakenLua) -eq $text) {
        return
    }

    New-Item -ItemType Directory -Force -Path (Split-Path $TakenLua) | Out-Null
    [IO.File]::WriteAllText($TakenLua, $text, (New-Object Text.UTF8Encoding($false)))
}

# ---- Discord pings ----
#
# A player who wants a ping when their world record is taken sets their Discord user ID with Discord
# pings.bat (settings.txt: discord_id=...). The main menu tells this helper the player's game name
# (bfr_clips.cfg: bfr_self_name), and the pair goes to the records sheet's Discord tab (action=discord),
# under this PC's key so no one else can change it. Sent again only when one of them changes; an empty ID
# takes the name off. (The sheet then pings them, solo or co-op, when one of their records is beaten.)
$DiscordSent = Join-Path $PSScriptRoot 'discord sent.txt'
$script:DiscordTriedAt = [DateTime]::MinValue

function Get-SettingValue([string]$name) {
    if (-not (Test-Path $Settings)) {
        return ''
    }

    foreach ($line in [IO.File]::ReadAllLines($Settings)) {
        if ($line -match ('^\s*' + [regex]::Escape($name) + '\s*=\s*(.*)$')) {
            return $Matches[1].Trim()
        }
    }

    return ''
}

function Get-SelfName {
    if (-not (Test-Path $ClipCfg)) {
        return ''
    }

    foreach ($line in [IO.File]::ReadAllLines($ClipCfg)) {
        if ($line -match '^seta bfr_self_name "(.*)"\s*$') {
            return $Matches[1].Trim()
        }
    }

    return ''
}

function Step-DiscordLink {
    $id = Get-SettingValue 'discord_id'

    if ($id -and $id -notmatch '^\d{15,21}$') {
        return
    }

    $name = Get-SelfName

    if (-not $name) {
        return
    }

    $want = "$name|$id"
    $sent = ''

    if (Test-Path $DiscordSent) {
        $sent = "$([IO.File]::ReadAllText($DiscordSent))".Trim()
    }

    # (Nothing new; or never linked and nothing to link.)
    if ($want -eq $sent -or (-not $id -and -not $sent)) {
        return
    }

    if (((Get-Date) - $script:DiscordTriedAt).TotalMinutes -lt 5) {
        return
    }

    $script:DiscordTriedAt = Get-Date
    $text = Send-ClipRequest @{ action = 'discord'; name = $name; id = $id; key = (Get-LikeKey) }

    if ($text -eq 'BFR|discord|ok') {
        [IO.File]::WriteAllText($DiscordSent, $want)

        if ($id) {
            Write-Log "discord: pings on for $name"
        } else {
            Write-Log "discord: pings off for $name"
        }
    } elseif ($text -eq 'BFR|discord|taken') {
        # (Not tried again until the name or ID changes.)
        [IO.File]::WriteAllText($DiscordSent, $want)
        Write-Log "discord: $name is linked from another PC already; ask Bledder to change it on the records sheet's Discord tab"
    } elseif ($text) {
        Write-Log "discord: the records sheet answered '$text' (its script may need updating)"
    }
}

# Each turn of the loop: the config file, waiting work, and (every 2 minutes while the game's open, and
# soon after a post) everyone's list; then the menu's list.
function Update-Clips([bool]$open) {
    Read-ClipConfig

    try {
        Step-DiscordLink
    } catch {
        Write-Log "discord: $($_.Exception.Message)"
    }

    if ($PendingMontages.Count -gt 0) {
        Step-Montages
    }

    if ($open) {
        Send-ClipWork

        if (((Get-Date) - $script:EveryoneAt) -gt $EveryoneEvery) {
            $script:EveryoneAt = Get-Date
            Fetch-EveryoneClips
        }

        Sync-ClipFilms
    }

    Write-ClipsLua
}

function Write-Heartbeat {
    $text = (Get-Date).Ticks.ToString()

    foreach ($d in $Dirs) {
        if (Test-Path -LiteralPath $d) {
            try {
                [IO.File]::WriteAllText((Join-Path $d 'helper_alive.txt'), $text)
            } catch {
                # (The game may be reading it: the next one will do.)
            }
        }
    }
}

# ---- Updates (BETA v1.17 on) ----
#
# New versions are GitHub releases of the mod ($UpdateRepo): a release's zip is the same package Install.bat
# comes in. The helper looks at the latest release when it starts, every few hours while the game is open,
# and when the main menu's Updates asks it to (verb checkupdate); the main menu reads where things are from
# bfrupdatedata.lua. DOWNLOAD (verb getupdate) fetches the zip in the background (checked against the
# SHA-256 GitHub lists for it, where it lists one) and unpacks it to "BFR update". The new files can't go in
# while the game has the mod open, so they're put in as soon as Black Ops 2 closes: the mod (mod.ff, mod.iwd,
# mod.json), its LAN launcher, the helper itself and ffmpeg's downloader. Then the new helper is started
# and this one stops. Your saves, key binds and settings aren't touched.

$UpdateRepo = 'BtLedder/bledders-first-rooms'  # (publish.ps1 writes the GitHub repository in: owner/name)
$UpdateDir = Join-Path $T6 'BFR update'
$UpdateLua = Join-Path $T6 'mods\zm_bfr\ui\t6\bfrupdatedata.lua'
$UpdateEvery = [TimeSpan]::FromHours(3)
$UpdateAt = [DateTime]::MinValue
$UpdateWasOpen = $false
$UpdateTask = $null
$Update = @{ state = 'none'; latest = ''; notes = @(); zip = ''; size = 0; sha = ''; page = ''; checked = ''; why = '' }

if ($env:BFR_UPDATE_REPO) {
    $UpdateRepo = $env:BFR_UPDATE_REPO  # (testing: another repo, or a stand-in server's "http://host/api" with -UpdateApi)
}

function Get-ModVersion {
    try {
        return "$((Get-Content (Join-Path $T6 'mods\zm_bfr\mod.json') -Raw | ConvertFrom-Json).version)"
    } catch {
        return ''
    }
}

# Whether version a ("BETA v1.2") is newer than b ("BETA v1.17"). BFR versions are decimals (each 0.1 a
# new map, the hundredths fixes): 1.17 < 1.2 < 1.21 < 1.3, so 1.2 is 1.20 here, not a 2 against a 17.
function Test-NewerVersion([string]$a, [string]$b) {
    $ma = [regex]::Match($a, '\d+(\.\d+)?')
    $mb = [regex]::Match($b, '\d+(\.\d+)?')

    if (-not $ma.Success) {
        return $false
    }

    if (-not $mb.Success) {
        return $true
    }

    $p = [decimal]::Parse($ma.Value, [Globalization.CultureInfo]::InvariantCulture)
    $q = [decimal]::Parse($mb.Value, [Globalization.CultureInfo]::InvariantCulture)
    return $p -gt $q
}

function Get-UpdateApi {
    if ($env:BFR_UPDATE_API) {
        return $env:BFR_UPDATE_API
    }

    return "https://api.github.com/repos/$UpdateRepo/releases/latest"
}

# What the UPDATES popup shows of a release's notes (its changelog): the short lines between the title and
# the first section (a summary written for it), else the sections' headings (the lines in capitals).
function Get-UpdateSummary([string]$body, [string]$name) {
    $lines = @($body -split "`r?`n" | ForEach-Object { $_.Trim() })
    $i = 0

    while ($i -lt $lines.Count -and -not $lines[$i]) { $i++ }

    # (The title: "BFR BETA v1.17".)
    if ($i -lt $lines.Count -and $name -and $lines[$i] -like "*$name*") { $i++ }

    while ($i -lt $lines.Count -and -not $lines[$i]) { $i++ }

    $heading = { param($l) $l -and $l -notmatch '^[-*]' -and $l -cmatch '[A-Z]' -and $l -ceq $l.ToUpperInvariant() }
    $summary = @()

    while ($i -lt $lines.Count -and $lines[$i] -and -not (& $heading $lines[$i])) {
        $summary += $lines[$i]
        $i++
    }

    if ($summary.Count -eq 0) {
        $summary = @($lines | Where-Object { & $heading $_ })
    }

    return @($summary | Select-Object -First 14)
}

function Check-Update {
    $script:UpdateAt = Get-Date

    if ($script:Update.state -eq 'downloading' -or $script:Update.state -eq 'ready' -or $script:Update.state -eq 'restarting' -or $script:Update.state -eq 'closing') {
        return
    }

    if ($UpdateRepo -notmatch '^[\w.-]+/[\w.-]+$' -and -not $env:BFR_UPDATE_API) {
        return
    }

    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $script:Update.checked = (Get-Date).ToString('MMM d, h:mm tt', [Globalization.CultureInfo]::InvariantCulture)

    try {
        $r = Invoke-WebRequest -Uri (Get-UpdateApi) -UseBasicParsing -TimeoutSec 30 -Headers @{ 'User-Agent' = 'BFR-records-helper'; 'Accept' = 'application/vnd.github+json' }
        $rel = $r.Content | ConvertFrom-Json
    } catch {
        $script:Update.state = 'offline'
        Write-Log "update: couldn't check ($($_.Exception.Message))"
        return
    }

    $name = "$($rel.name)"

    if (-not $name) {
        $name = "$($rel.tag_name)"
    }

    $asset = @($rel.assets | Where-Object { "$($_.name)" -like '*.zip' }) | Select-Object -First 1
    $script:Update.latest = $name
    $script:Update.page = "$($rel.html_url)"
    $script:Update.notes = @(Get-UpdateSummary "$($rel.body)" $name)
    $script:Update.zip = ''
    $script:Update.sha = ''

    if ($asset) {
        $script:Update.zip = "$($asset.browser_download_url)"
        $script:Update.size = [long]$asset.size

        if ("$($asset.digest)" -match '^sha256:([0-9a-f]{64})$') {
            $script:Update.sha = $Matches[1]
        }
    }

    $mine = Get-ModVersion

    if ($asset -and (Test-NewerVersion $name $mine)) {
        if ($script:Update.state -ne 'available') {
            Write-Log "update: $name is out (this PC has $mine)"
        }

        $script:Update.state = 'available'
    } else {
        $script:Update.state = 'uptodate'
    }
}

function Start-UpdateDownload {
    if (($script:Update.state -ne 'available' -and $script:Update.state -ne 'failed') -or -not $script:Update.zip) {
        return
    }

    New-Item -ItemType Directory -Force -Path $UpdateDir | Out-Null
    $part = Join-Path $UpdateDir 'download.zip.part'
    Remove-Item -LiteralPath $part -Force -ErrorAction SilentlyContinue
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $wc = New-Object Net.WebClient
    $wc.Headers.Add('User-Agent', 'BFR-records-helper')
    $script:UpdateTask = $wc.DownloadFileTaskAsync($script:Update.zip, $part)
    $script:Update.state = 'downloading'
    Write-Log "update: downloading $($script:Update.latest)"
}

# The download finished: checked and unpacked, ready to go in when the game closes.
function Finish-UpdateDownload {
    $part = Join-Path $UpdateDir 'download.zip.part'
    $task = $script:UpdateTask
    $script:UpdateTask = $null

    try {
        if ($task.IsFaulted -or $task.IsCanceled -or -not (Test-Path -LiteralPath $part)) {
            throw 'the download failed'
        }

        if ($script:Update.size -gt 0 -and (Get-Item -LiteralPath $part).Length -ne $script:Update.size) {
            throw "the download is the wrong size"
        }

        if ($script:Update.sha -and (Get-FileHash -LiteralPath $part -Algorithm SHA256).Hash.ToLowerInvariant() -ne $script:Update.sha) {
            throw "the download doesn't match its checksum"
        }

        $new = Join-Path $UpdateDir 'new'
        Remove-Item -LiteralPath $new -Recurse -Force -ErrorAction SilentlyContinue
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [IO.Compression.ZipFile]::ExtractToDirectory($part, $new)
        $mod = Get-ChildItem -LiteralPath $new -Recurse -Filter 'mod.iwd' | Where-Object { $_.Directory.Name -eq 'zm_bfr' } | Select-Object -First 1

        if (-not $mod -or -not (Test-Path (Join-Path $mod.Directory.FullName 'mod.ff'))) {
            throw "the download has no mod in it"
        }

        Set-Content -LiteralPath (Join-Path $UpdateDir 'ready.txt') -Value $script:Update.latest
        $script:Update.state = 'ready'
        Write-Log "update: $($script:Update.latest) downloaded; it goes in when the game closes"
    } catch {
        $script:Update.state = 'failed'
        $script:Update.why = "$($_.Exception.Message)"
        Write-Log "update: $($_.Exception.Message)"
    } finally {
        Remove-Item -LiteralPath $part -Force -ErrorAction SilentlyContinue
    }
}

# RESTART NOW: how the game was started (its command line, read while it's still running), to start it
# the same way once the update is in: online through Plutonium's launcher or LAN, with the mod. Kept in
# memory only, never written anywhere (it can hold the launcher's sign-in).
$Relaunch = $null
$RelaunchAt = [DateTime]::MinValue

function Get-GameLaunch {
    try {
        $p = Get-CimInstance Win32_Process -Filter "Name='plutonium-bootstrapper-win32.exe'" -ErrorAction Stop | Select-Object -First 1

        if ($p -and "$($p.CommandLine)" -and "$($p.ExecutablePath)") {
            $line = "$($p.CommandLine)"

            # (Started without the mod and loaded from the Mods menu: start it with the mod this time.)
            if ($line -notmatch 'fs_game') {
                $line += ' +set fs_game "mods/zm_bfr"'
            }

            return @{ line = $line; dir = (Split-Path (Split-Path "$($p.ExecutablePath)")) }
        }
    } catch {
        Write-Log "update: couldn't read how the game was started ($($_.Exception.Message))"
    }

    return $null
}

# After RESTART NOW: the game again, as it was started; or, if that couldn't be read, Plutonium's launcher.
function Start-GameAgain {
    $r = $script:Relaunch
    $script:Relaunch = $null
    $script:RelaunchAt = [DateTime]::MinValue

    try {
        if ($r) {
            $lan = $r.line -match '(^|\s)-lan(\s|$)'
            $res = Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = $r.line; CurrentDirectory = $r.dir }
            Write-Log "update: game started again (lan $lan, result $($res.ReturnValue))"

            # (v1.19: is it really running? A player's game didn't come back after RESTART NOW: started from
            # Plutonium's launcher signed in online, the game can close again straight away without the
            # launcher. Looked for at 8 s and again at 16 s; if it's gone, Plutonium's launcher is opened so
            # Play is one click.)
            $up = $false

            if ($res -and $res.ReturnValue -eq 0) {
                Start-Sleep -Seconds 8

                if (Get-Process -Name 'plutonium-bootstrapper-win32', 't6zm*' -ErrorAction SilentlyContinue) {
                    Start-Sleep -Seconds 8
                    $up = [bool](Get-Process -Name 'plutonium-bootstrapper-win32', 't6zm*' -ErrorAction SilentlyContinue)
                }
            }

            if ($up) {
                return
            }

            Write-Log 'update: the game didn''t stay open after starting again: opening Plutonium''s launcher instead'
        }

        $launcher = Join-Path $env:LOCALAPPDATA 'Plutonium\bin\plutonium-launcher-win32.exe'

        if (Test-Path -LiteralPath $launcher) {
            Start-Process -FilePath $launcher -WorkingDirectory (Join-Path $env:LOCALAPPDATA 'Plutonium')
            Write-Log "update: Plutonium's launcher opened"
        }
    } catch {
        Write-Log "update: couldn't start the game again ($($_.Exception.Message))"
    }
}

# The game's closed: the new files in, then the new helper started and this one stopped (and after
# RESTART NOW, the game started again).
function Apply-Update {
    $new = Join-Path $UpdateDir 'new'
    $mod = Get-ChildItem -LiteralPath $new -Recurse -Filter 'mod.iwd' -ErrorAction SilentlyContinue | Where-Object { $_.Directory.Name -eq 'zm_bfr' } | Select-Object -First 1

    if (-not $mod) {
        $script:Update.state = 'failed'

        if ($script:RelaunchAt -ne [DateTime]::MinValue) {
            Start-GameAgain
        }

        return
    }

    # (Only if it's newer than what's in: a newer version may have been installed by hand since it was
    # downloaded. Then the download just goes.)
    $newVersion = ''

    try {
        $newVersion = "$((Get-Content -LiteralPath (Join-Path $mod.Directory.FullName 'mod.json') -Raw | ConvertFrom-Json).version)"
    } catch {
    }

    if ($newVersion -and -not (Test-NewerVersion $newVersion (Get-ModVersion))) {
        Write-Log "update: $newVersion isn't newer than the $(Get-ModVersion) that's in: not put in"
        Remove-Item -LiteralPath $UpdateDir -Recurse -Force -ErrorAction SilentlyContinue
        $script:Update.state = 'uptodate'
        Write-UpdateLua

        if ($script:RelaunchAt -ne [DateTime]::MinValue) {
            Start-GameAgain
        }

        return
    }

    $files = $mod.Directory.Parent.FullName  # ("BFR files")
    $modDir = Join-Path $T6 'mods\zm_bfr'

    try {
        foreach ($f in 'mod.ff', 'mod.iwd', 'mod.json') {
            Copy-Item -LiteralPath (Join-Path $mod.Directory.FullName $f) -Destination $modDir -Force
        }

        if (Test-Path (Join-Path $files 'bfr_lan.ps1')) {
            Copy-Item -LiteralPath (Join-Path $files 'bfr_lan.ps1') -Destination $modDir -Force
        }

        foreach ($f in 'get_ffmpeg.ps1', 'discord_pings.ps1') {
            if (Test-Path (Join-Path $files $f)) {
                Copy-Item -LiteralPath (Join-Path $files $f) -Destination $PSScriptRoot -Force
            }
        }

        $helper = Join-Path $files 'records\BFR_records_helper.ps1'
        $restart = $false

        if ((Test-Path $helper) -and -not $Root) {
            Copy-Item -LiteralPath $helper -Destination $PSCommandPath -Force
            $restart = $true
        }
    } catch {
        # (Still locked, most likely: tried again next time round. After RESTART NOW, the game isn't kept
        # waiting more than half a minute: then it starts again, and the update goes in when it closes.)
        Write-Log "update: couldn't put it in yet ($($_.Exception.Message))"

        if ($script:RelaunchAt -ne [DateTime]::MinValue -and ((Get-Date) - $script:RelaunchAt).TotalSeconds -gt 30) {
            $script:Update.state = 'ready'
            Start-GameAgain
        }

        return
    }

    Write-Log "update: $($script:Update.latest) is in"
    Remove-CharImages
    Remove-Item -LiteralPath $UpdateDir -Recurse -Force -ErrorAction SilentlyContinue
    $script:Update.state = 'uptodate'
    Write-UpdateLua

    if ($script:RelaunchAt -ne [DateTime]::MinValue) {
        Start-GameAgain
    }

    # (v1.2: the new helper didn't start after the v1.2 update (the user, 2026-12-02): Windows' process
    # service gave no new PowerShell and nothing checked. Now its answer is checked, it's tried three times,
    # then started straight from here; and the watch starts it too if it's still not running.)
    if ($restart) {
        $script:mutex.ReleaseMutex()
        $ok = $false

        for ($i = 0; $i -lt 3 -and -not $ok; $i++) {
            $rv = ''

            try {
                $rv = "$(Start-Hidden (Get-ExtraArgs))"
            } catch {
                $rv = $_.Exception.Message
            }

            $ok = $rv -eq '0'

            if (-not $ok) {
                Write-Log "update: the new helper didn't start ($rv)"
                Start-Sleep -Seconds 1
            }
        }

        if (-not $ok) {
            try {
                Start-Process -FilePath $PowerShellExe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$PSCommandPath`"$(Get-ExtraArgs)" -WindowStyle Hidden
                $ok = $true
            } catch {
                Write-Log "update: couldn't start the new helper ($($_.Exception.Message))"
            }
        }

        if ($ok) {
            Write-Log 'update: new helper starting'
        }

        exit
    }
}

# The CIA and CDC models' textures (Graphics > Character, v1.17-v1.19, gone since): those versions kept them
# in mods\zm_bfr\bfr_char_images and put a copy of each in storage\t6\images where there was no file of that
# name. Those copies come out again, but only ones still exactly the same as BFR's (a player's own custom
# outfit stays), then the folder. Anything that can't go yet (the game has it open) is tried at the next start.
function Remove-CharImages {
    $from = Join-Path $T6 'mods\zm_bfr\bfr_char_images'

    if (-not (Test-Path -LiteralPath $from)) {
        return
    }

    $to = Join-Path $T6 'images'
    $removed = 0
    $left = 0

    foreach ($f in Get-ChildItem -LiteralPath $from -Filter '*.iwi' -File) {
        $copy = Join-Path $to $f.Name

        try {
            if ((Test-Path -LiteralPath $copy) -and (Get-FileHash -LiteralPath $copy).Hash -eq (Get-FileHash -LiteralPath $f.FullName).Hash) {
                Remove-Item -LiteralPath $copy -Force -ErrorAction Stop
                $removed++
            }
        } catch {
            $left++
            Write-Log "old character textures: $($_.Exception.Message)"
        }
    }

    if ($left -eq 0) {
        Remove-Item -LiteralPath $from -Recurse -Force -ErrorAction SilentlyContinue
    }

    Write-Log "old character textures: $removed taken out of storage\t6\images, $left left for next time"
}

function Write-UpdateLua {
    if (-not (Test-Path (Join-Path $T6 'mods\zm_bfr'))) {
        return
    }

    $u = $script:Update
    $notes = ($u.notes | ForEach-Object { Lua-String $_ }) -join ', '
    $mb = [Math]::Round($u.size / 1MB)
    $got = 0

    if ($u.state -eq 'downloading' -and (Test-Path -LiteralPath (Join-Path $UpdateDir 'download.zip.part'))) {
        $got = [Math]::Floor((Get-Item -LiteralPath (Join-Path $UpdateDir 'download.zip.part')).Length / 1MB)
    }

    $text = "-- Updates for the main menu. Written by BFR_records_helper.ps1.`r`nCoD.BFRUpdateData = {`r`n`tstate = $(Lua-String $u.state), current = $(Lua-String (Get-ModVersion)), latest = $(Lua-String $u.latest), checked = $(Lua-String $u.checked),`r`n`tmb = $mb, got = $got, why = $(Lua-String $u.why), page = $(Lua-String $u.page),`r`n`tnotes = { $notes }`r`n}`r`n"

    if ((Test-Path $UpdateLua) -and [IO.File]::ReadAllText($UpdateLua) -eq $text) {
        return
    }

    try {
        [IO.File]::WriteAllText($UpdateLua, $text, (New-Object Text.UTF8Encoding($false)))
    } catch {
    }
}

function Step-Update([bool]$open) {
    if ($script:UpdateTask -and $script:UpdateTask.IsCompleted) {
        Finish-UpdateDownload
    }

    # (A download left from before the helper restarted: still to go in.)
    if ($script:Update.state -eq 'none' -and (Test-Path (Join-Path $UpdateDir 'ready.txt'))) {
        $script:Update.state = 'ready'
        $script:Update.latest = "$(Get-Content (Join-Path $UpdateDir 'ready.txt') -TotalCount 1)"
    }

    if (($script:Update.state -eq 'ready' -or $script:Update.state -eq 'restarting' -or $script:Update.state -eq 'closing') -and -not $open) {
        Apply-Update
    }

    # (A look at the latest release when the helper starts, each time the game opens, so the main menu
    # has it straight away, and every few hours while it's open.)
    $justOpened = $open -and -not $script:UpdateWasOpen
    $script:UpdateWasOpen = $open

    if ($script:UpdateAt -eq [DateTime]::MinValue -or $justOpened -or ($open -and ((Get-Date) - $script:UpdateAt) -gt $UpdateEvery)) {
        Check-Update
    }

    Write-UpdateLua
}

Remove-Item -LiteralPath $RenderDir -Recurse -Force -ErrorAction SilentlyContinue
Restore-Screenshots

try {
    Remove-CharImages
} catch {
    Write-Log "old character textures: $($_.Exception.Message)"
}

# (v1.192: when it starts, what started it, and when it stops, in the log: it had stopped now and then with
# nothing there. alive.txt has the time it was last running, for the watch.)
$AliveAt = [DateTime]::MinValue
$WatchAt = [DateTime]::MinValue

if (-not $Once) {
    $from = ''

    try {
        $pp = (Get-CimInstance Win32_Process -Filter "ProcessId=$PID").ParentProcessId
        $from = "$pp $((Get-Process -Id $pp -ErrorAction SilentlyContinue).ProcessName)"
    } catch {
    }

    Write-Log "helper started (pid $PID, from $from)"
}

function Step-Watch {
    if ($Once) {
        return
    }

    if (((Get-Date) - $script:AliveAt).TotalSeconds -ge 20) {
        $script:AliveAt = Get-Date

        try {
            [IO.File]::WriteAllText($AliveFile, (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))
        } catch {
        }
    }

    if (((Get-Date) - $script:WatchAt).TotalSeconds -ge 60) {
        $script:WatchAt = Get-Date
        $w = $null

        if ([System.Threading.Mutex]::TryOpenExisting($watchName, [ref]$w)) {
            $w.Dispose()
        } else {
            $r = Start-Hidden ((Get-ExtraArgs) + ' -Watch')

            if ($r -ne 0) {
                Write-Log "watch: couldn't start it ($r)"
            }
        }
    }
}

try {
do {
    try {
        Step-Watch
    } catch {
        Write-Log "watch: $($_.Exception.Message)"
    }

    if ($Render) {
        $busy = 0

        try {
            Read-ClipConfig
            $busy = Step-Render 1.5
            Write-ClipsLua
        } catch {
            Write-Log "render: $($_.Exception.Message)"
        }

        if (-not $Once -and $busy -eq 0) {
            Start-Sleep -Milliseconds 200
        }

        continue
    }

    $answered = $false

    try {
        if (((Get-Date) - $BeatAt).TotalSeconds -ge 3 -and (Get-Process -Name 'plutonium-bootstrapper-win32' -ErrorAction SilentlyContinue)) {
            $BeatAt = Get-Date
            Write-Heartbeat
        }
    } catch {
        Write-Log "heartbeat: $($_.Exception.Message)"
    }

    try {
        foreach ($d in $Dirs) {
            if (Answer-Request $d) {
                $answered = $true
            }
        }
    } catch {
        Write-Log "error: $($_.Exception.Message)"
    }

    try {
        Send-PendingRuns
    } catch {
        Write-Log "pending runs: $($_.Exception.Message)"
    }

    # The leaderboard: at start; while the game is open, the records page every minute (and 5 seconds
    # after a run is sent) and the personal best files every 5 seconds.
    if ($answered) {
        $BoardAt = (Get-Date) - $BoardEvery + [TimeSpan]::FromSeconds(5)
    }

    $open = [bool](Get-Process -Name 'plutonium-bootstrapper-win32' -ErrorAction SilentlyContinue)

    if ($open) {
        $LastOpen = Get-Date
    }

    try {
        if (((Get-Date) - $SoundAt) -gt $SoundEvery) {
            $SoundAt = Get-Date
            Update-Sound
        }
    } catch {
        Write-Log "sound devices: $($_.Exception.Message)"
    }

    try {
        Save-RecordDemos ((-not $open) -and ((Get-Date) - $LastOpen).TotalSeconds -gt 30)
    } catch {
        Write-Log "record demo: $($_.Exception.Message)"
    }

    try {
        Send-FilmUploads
    } catch {
        Write-Log "film upload: $($_.Exception.Message)"
    }

    try {
        Send-SharedFilms ((-not $open) -and ((Get-Date) - $LastOpen).TotalSeconds -gt 30)
    } catch {
        Write-Log "shared film: $($_.Exception.Message)"
    }

    try {
        Get-SharedFilms $open
    } catch {
        Write-Log "shared films: $($_.Exception.Message)"
    }

    try {
        # (A test run on its own folder counts as the game being open.)
        Update-Clips ($open -or [bool]$Root)
    } catch {
        Write-Log "clips: $($_.Exception.Message)"
    }

    try {
        Step-Update $open
    } catch {
        Write-Log "update: $($_.Exception.Message)"
    }

    try {
        if ($MyAt -eq [DateTime]::MinValue -or ($open -and ((Get-Date) - $MyAt).TotalSeconds -gt 5)) {
            $MyAt = Get-Date
            Sync-MyFilms
            Write-MyRecordsLua
        }
    } catch {
        Write-Log "my records: $($_.Exception.Message)"
    }

    try {
        foreach ($d in $Dirs) {
            Note-Film $d
        }

        if ($FilmsAt -eq [DateTime]::MinValue -or ($open -and ((Get-Date) - $FilmsAt).TotalMinutes -gt 1)) {
            $FilmsAt = Get-Date
            Write-FilmsLua
        }
    } catch {
        Write-Log "films: $($_.Exception.Message)"
    }

    try {
        if (($BoardAt -eq [DateTime]::MinValue -or $open) -and ((Get-Date) - $BoardAt) -gt $BoardEvery) {
            $BoardAt = Get-Date
            $PBAt = Get-Date
            # (Two films at a time while the game is open, so a game over isn't kept waiting.)
            if ($open) {
                Update-Board -Fetch -Films 2
            } else {
                Update-Board -Fetch
            }
        } elseif ($open -and ((Get-Date) - $PBAt) -gt $PBEvery) {
            $PBAt = Get-Date
            Update-Board
        }
    } catch {
        Write-Log "leaderboard: $($_.Exception.Message)"
    }

    if (-not $Once) {
        # (Plutonium's Black Ops 2 runs as plutonium-bootstrapper-win32. After CLOSE GAME, every half second
        # until the update's in, so it's in before the game can be opened again.)
        if ($script:Update.state -eq 'closing') {
            Start-Sleep -Milliseconds 500
        } elseif (Get-Process -Name 'plutonium-bootstrapper-win32' -ErrorAction SilentlyContinue) {
            Start-Sleep -Seconds 1
        } else {
            Start-Sleep -Seconds 10
        }
    }
} while (-not $Once)
} catch {
    Write-Log "helper stopped by an error: $($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))"
    throw
} finally {
    if (-not $Once) {
        Write-Log "helper stopping (pid $PID)"
    }
}
