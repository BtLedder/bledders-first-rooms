# Bledder's First Rooms: rooms.json, the one list of the rooms, written into every file that lists them.
#
#   rooms.json  each room's id, names, map, menu words, pictures, default settings and zones (with their
#               splits files and best prefixes), the main rooms' order and the records page's maps.
#
# This writes the lines between each "rooms.json begin: <name>" and "rooms.json end: <name>" mark in:
#   ui\t6\mainlobby.lua           CoD.BFR.Rooms, CoD.BFR.MainRooms, CoD.BFR.RoomSettings
#   BFR_records_apps_script.gs    MAPS, COOP_ONLY, ROOM_MAPS (paste it into Apps Script after a change)
#   BFR_records_helper.ps1        $PBFiles, $RoomNames
#   zone_source\mod.zone          the rooms' material lines (every materials\bfr_<room>_*.json)
# and checks the game scripts (scripts\zm\*.gsc) agree with it: each room's fr_add_challenge and
# fr_add_zone (ids, names, maps, splits files, best prefixes, co-op only zones, default settings) and
# level.fr_main_rooms. It writes nothing if anything is wrong, and says what.
#
# build.ps1 runs it before every build. To run it on its own (say, after changing rooms.json, for the
# Apps Script):
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools\rooms.ps1 [-Check]
# -Check: only check, write nothing (fails if a file's lines aren't what rooms.json makes).
#
# Adding a room: see docs\ADDING_A_ROOM.md.

param(
    [switch]$Check
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot

# (Latin-1 in and out, as build.ps1's Sync-Version: every byte of a file comes back as it was. The lines
# written are plain ASCII, checked below, so a UTF-8 file stays UTF-8.)
$Latin1 = [Text.Encoding]::GetEncoding(28591)

$Problems = New-Object System.Collections.Generic.List[string]

function Problem([string]$text) {
    $Problems.Add($text)
}

function Read-Text([string]$file) {
    return [IO.File]::ReadAllText((Join-Path $Root $file), $Latin1)
}

$Data = [IO.File]::ReadAllText((Join-Path $Root 'rooms.json'), [Text.Encoding]::UTF8) | ConvertFrom-Json
$Rooms = @($Data.rooms)

function Has($object, [string]$name) {
    return $null -ne $object.PSObject.Properties[$name]
}

function Room-ById([string]$id) {
    foreach ($room in $Rooms) {
        if ($room.id -eq $id) {
            return $room
        }
    }

    return $null
}

# ------------------------------------------------------------------
#  Checks on rooms.json itself
# ------------------------------------------------------------------

$seenIds = @{}
$seenSplits = @{}
$seenBest = @{}

foreach ($room in $Rooms) {
    $id = "$($room.id)"

    if ($id -notmatch '^[a-z][a-z0-9_]*$') {
        Problem "rooms.json: room id '$id' should be lowercase letters, digits and _"
    }

    if ($seenIds.ContainsKey($id)) {
        Problem "rooms.json: room '$id' is listed twice"
    }

    $seenIds[$id] = $true

    foreach ($key in @('name', 'menuName', 'mapkey', 'map', 'loc', 'group', 'gametype', 'desc', 'listImage', 'settings', 'zones')) {
        if (-not (Has $room $key)) {
            Problem "rooms.json: room '$id' has no $key"
        }
    }

    $zones = @($room.zones)

    # (The first zone is Default, unless the room's script names it with ch.zone_off_name: the
    # Trenches' "Gen 2". Checked against the script below.)
    if ($zones.Count -lt 1) {
        Problem "rooms.json: room '$id' has no zones"
    }

    $zoneNames = @{}

    foreach ($zone in $zones) {
        foreach ($key in @('name', 'splits', 'best', 'image')) {
            if (-not (Has $zone $key)) {
                Problem "rooms.json: room '$id', zone '$($zone.name)' has no $key"
            }
        }

        if ($zoneNames.ContainsKey("$($zone.name)")) {
            Problem "rooms.json: room '$id' has zone '$($zone.name)' twice"
        }

        $zoneNames["$($zone.name)"] = $true

        # (A splits file or best prefix used twice would mix two zones' personal bests.)
        if ($seenSplits.ContainsKey("$($zone.splits)")) {
            Problem "rooms.json: splits file '$($zone.splits)' is used by $($seenSplits["$($zone.splits)"]) and $id / $($zone.name)"
        }

        $seenSplits["$($zone.splits)"] = "$id / $($zone.name)"

        if ($seenBest.ContainsKey("$($zone.best)")) {
            Problem "rooms.json: best prefix '$($zone.best)' is used by $($seenBest["$($zone.best)"]) and $id / $($zone.name)"
        }

        $seenBest["$($zone.best)"] = "$id / $($zone.name)"
    }

    # Each picture: its material (materials\<name>.json) and its image (images\<name>.iwi).
    $pictures = @($room.listImage) + @($zones | ForEach-Object { $_.image })

    foreach ($picture in $pictures) {
        if (-not (Test-Path (Join-Path $Root "materials/$picture.json"))) {
            Problem "rooms.json: room '$id': materials\$picture.json is missing"
        }

        if (-not (Test-Path (Join-Path $Root "images/$picture.iwi"))) {
            Problem "rooms.json: room '$id': images\$picture.iwi is missing"
        }
    }
}

$mainSeen = @{}

foreach ($id in @($Data.mainRooms)) {
    if (-not $seenIds.ContainsKey("$id")) {
        Problem "rooms.json: mainRooms has '$id', which isn't a room"
    }

    if ($mainSeen.ContainsKey("$id")) {
        Problem "rooms.json: mainRooms has '$id' twice"
    }

    $mainSeen["$id"] = $true
}

# (The in-game Room page has 12 rows: BFR.gsc's menu, "challenges".)
if (@($Data.mainRooms).Count -gt 12) {
    Problem "rooms.json: $(@($Data.mainRooms).Count) main rooms, but the in-game Room page shows 12: it needs to scroll first"
}

# Every room on exactly one records map, and that map is its own.
$onMap = @{}

foreach ($map in @($Data.maps)) {
    foreach ($id in @($map.rooms)) {
        $room = Room-ById "$id"

        if ($null -eq $room) {
            Problem "rooms.json: map '$($map.name)' lists '$id', which isn't a room"
            continue
        }

        if ($onMap.ContainsKey("$id")) {
            Problem "rooms.json: room '$id' is on two maps"
        }

        $onMap["$id"] = $true

        if ($room.mapkey -ne $map.key) {
            Problem "rooms.json: room '$id' (mapkey $($room.mapkey)) is listed under map '$($map.name)' ($($map.key))"
        }
    }
}

foreach ($room in $Rooms) {
    if (-not $onMap.ContainsKey("$($room.id)")) {
        Problem "rooms.json: room '$($room.id)' isn't in any map's rooms (maps: the records page's order)"
    }
}

# ------------------------------------------------------------------
#  The lines each file gets
# ------------------------------------------------------------------

function Lua-String([string]$text) {
    return '"' + $text.Replace('\', '\\').Replace('"', '\"').Replace("`r", '').Replace("`n", '\n') + '"'
}

function Js-String([string]$text) {
    return "'" + $text.Replace('\', '\\').Replace("'", "\'") + "'"
}

function Ps-String([string]$text) {
    return "'" + $text.Replace("'", "''") + "'"
}

function Zone-List($room) {
    return @($room.zones | ForEach-Object { "$($_.name)" })
}

# The records page's zone order: Default, the zones listed with it (Double Side), then the rest.
function Records-Zones($room) {
    $zones = @($room.zones)
    $first = @($zones[0]) + @($zones | Select-Object -Skip 1 | Where-Object { $_.withDefault -eq $true })
    $rest = @($zones | Select-Object -Skip 1 | Where-Object { $_.withDefault -ne $true })
    return @(($first + $rest) | ForEach-Object { "$($_.name)" })
}

function Lua-Rooms {
    $lines = @('CoD.BFR.Rooms = {')
    $count = $Rooms.Count

    for ($i = 0; $i -lt $count; $i++) {
        $room = $Rooms[$i]
        $image = $room.listImage

        if (Has $room 'image') {
            $image = $room.image
        }

        $parts = @("id = $(Lua-String $room.id)")

        if ($room.isNew -eq $true) {
            $parts += 'isNew = true'
        }

        $parts += "zones = $(Lua-String ((Zone-List $room) -join ', '))"
        $parts += "image = $(Lua-String $image)"
        $parts += "listImage = $(Lua-String $room.listImage)"
        $parts += "zoneImages = { $((@($room.zones | ForEach-Object { Lua-String $_.image })) -join ', ') }"
        $parts += "name = $(Lua-String $room.menuName)"

        foreach ($key in @('mapkey', 'map', 'loc', 'group', 'gametype', 'desc')) {
            $parts += "$key = $(Lua-String $room.$key)"
        }

        $end = ' },'

        if ($i -eq $count - 1) {
            $end = ' }'
        }

        $lines += "`t{ " + ($parts -join ', ') + $end
    }

    $lines += '}'
    return $lines
}

function Lua-MainRooms {
    return @('CoD.BFR.MainRooms = { ' + ((@($Data.mainRooms) | ForEach-Object { Lua-String $_ }) -join ', ') + ' }')
}

# A table by zone number (0 = Default), for the zones that have the key: { [1] = 0, [2] = 0 }.
function Lua-ByZone($room, [string]$key, [switch]$Flag) {
    $zones = @($room.zones)
    $parts = @()

    for ($z = 0; $z -lt $zones.Count; $z++) {
        if ($Flag) {
            if ($zones[$z].$key -eq $true) {
                $parts += "[$z] = true"
            }
        } elseif (Has $zones[$z] $key) {
            $parts += "[$z] = $($zones[$z].$key)"
        }
    }

    if ($parts.Count -eq 0) {
        return $null
    }

    return '{ ' + ($parts -join ', ') + ' }'
}

function Lua-Value($value) {
    if ($value -is [bool]) {
        if ($value) {
            return 'true'
        }

        return 'false'
    }

    if ($value -is [string]) {
        return Lua-String $value
    }

    return "$value"
}

function Lua-RoomSettings {
    $lines = @('CoD.BFR.RoomSettings = {')
    $count = $Rooms.Count

    for ($i = 0; $i -lt $count; $i++) {
        $room = $Rooms[$i]
        $s = $room.settings
        $parts = @()

        foreach ($key in @('round', 'health', 'walkers', 'magic', 'magicSetting')) {
            if (Has $s $key) {
                $parts += "$key = $(Lua-Value $s.$key)"
            }
        }

        $walkers = Lua-ByZone $room 'walkers'

        if ($walkers) {
            $parts += "zoneWalkers = $walkers"
        }

        foreach ($key in @('power', 'powerLabel', 'powerHint')) {
            if (Has $s $key) {
                $parts += "$key = $(Lua-Value $s.$key)"
            }
        }

        $byZone = @(
            @('zoneHealth', (Lua-ByZone $room 'health')),
            @('noPower', (Lua-ByZone $room 'noPower' -Flag)),
            @('coop', (Lua-ByZone $room 'coopOnly' -Flag))
        )

        foreach ($pair in $byZone) {
            if ($pair[1]) {
                $parts += "$($pair[0]) = $($pair[1])"
            }
        }

        $end = ' },'

        if ($i -eq $count - 1) {
            $end = ' }'
        }

        $lines += "`t$($room.id) = { " + ($parts -join ', ') + $end
    }

    $lines += '}'
    return $lines
}

function Apps-Maps {
    $lines = @('const MAPS = [')

    foreach ($map in @($Data.maps)) {
        $lines += "  { name: $(Js-String $map.name), colour: $(Js-String $map.colour), rooms: ["

        foreach ($id in @($map.rooms)) {
            $room = Room-ById "$id"
            $zones = (Records-Zones $room | ForEach-Object { Js-String $_ }) -join ', '
            $lines += "    [$(Js-String $room.id), $(Js-String $room.name), [$zones]],"
        }

        $lines += '  ] },'
    }

    $lines += '];'
    return $lines
}

function Apps-CoopOnly {
    $parts = @()

    foreach ($room in $Rooms) {
        $coop = @($room.zones | Where-Object { $_.coopOnly -eq $true } | ForEach-Object { Js-String $_.name })

        if ($coop.Count -gt 0) {
            $parts += "$($room.id): [$($coop -join ', ')]"
        }
    }

    return @('const COOP_ONLY = { ' + ($parts -join ', ') + ' };')
}

function Apps-RoomMaps {
    $lines = @('const ROOM_MAPS = {')

    foreach ($room in $Rooms) {
        $lines += "  $($room.id): $(Js-String $room.map),"
    }

    $lines += '};'
    return $lines
}

function Helper-PBFiles {
    $lines = @('$PBFiles = @{')

    foreach ($room in $Rooms) {
        foreach ($zone in @($room.zones)) {
            $file = Ps-String ("$($zone.splits)".Replace('/', '\'))
            $lines += "    $(Ps-String "$($room.id)|$($zone.name)") = $file"

            if (Has $zone 'oldNames') {
                foreach ($old in @($zone.oldNames)) {
                    $lines += "    $(Ps-String "$($room.id)|$old") = $file  # (the $($zone.name)'s old name)"
                }
            }
        }
    }

    $lines += '}'
    return $lines
}

function Helper-RoomNames {
    $lines = @('$RoomNames = @{')

    foreach ($room in $Rooms) {
        $zones = (Zone-List $room | ForEach-Object { Ps-String $_ }) -join ', '
        $lines += "    $($room.id) = @($(Ps-String $room.name), @($zones))"
    }

    $lines += '}'
    return $lines
}

# Each room's pictures: its zones', its list picture, then any other materials\bfr_<room>_*.json (the
# Featured page's).
function Zone-Materials {
    $lines = @()
    $listed = @{}

    foreach ($room in $Rooms) {
        $names = @($room.zones | ForEach-Object { "$($_.image)" }) + @("$($room.listImage)")
        $prefix = "bfr_$($room.id)_"
        $others = @(Get-ChildItem -Path (Join-Path $Root 'materials') -Filter "$prefix*.json" | ForEach-Object { $_.BaseName } | Sort-Object)
        $names += $others

        foreach ($name in $names) {
            if (-not $listed.ContainsKey($name)) {
                $listed[$name] = $true
                $lines += "material,$name"
            }
        }
    }

    return $lines
}

# ------------------------------------------------------------------
#  The game scripts: checked against rooms.json, never written
# ------------------------------------------------------------------

function Check-Gsc {
    $found = @{}

    foreach ($file in Get-ChildItem -Path (Join-Path $Root 'scripts/zm') -Filter '*.gsc') {
        $text = [IO.File]::ReadAllText($file.FullName, $Latin1).Replace("`r`n", "`n")
        $calls = [regex]::Matches($text, 'fr_add_challenge\( "([^"]*)", "([^"]*)", "([^"]*)", "([^"]*)", "([^"]*)", "([^"]*)", "([^"]*)", "([^"]*)" \)')

        foreach ($call in $calls) {
            $id = $call.Groups[1].Value

            # Its lines: to the next fr_add_challenge or the end of the function.
            $start = $call.Index + $call.Length
            $end = $text.Length
            $next = $text.IndexOf('fr_add_challenge( "', $start)

            if ($next -ge 0) {
                $end = $next
            }

            $close = $text.IndexOf("`n}", $start)

            if ($close -ge 0 -and $close -lt $end) {
                $end = $close
            }

            $seg = $text.Substring($start, $end - $start)
            $found[$id] = $true
            $room = Room-ById $id
            $where = "$($file.Name) ($id)"

            if ($null -eq $room) {
                Problem "$where`: fr_add_challenge for '$id', which isn't in rooms.json"
                continue
            }

            $mapName = $null

            foreach ($map in @($Data.maps)) {
                if ($map.key -eq $room.mapkey) {
                    $mapName = $map.name
                }
            }

            $want = @($room.name, $room.mapkey, $mapName, $room.map, $room.loc, $room.group, $room.gametype)
            $labels = @('name', 'mapkey', 'map name (rooms.json maps)', 'map', 'loc', 'group', 'gametype')

            for ($k = 0; $k -lt $want.Count; $k++) {
                $have = $call.Groups[$k + 2].Value

                if ($have -ne "$($want[$k])") {
                    Problem "$where`: fr_add_challenge's $($labels[$k]) is '$have', rooms.json has '$($want[$k])'"
                }
            }

            $zones = @($room.zones)

            # Default: ch.splits_file and ch.best_prefix.
            $splits = [regex]::Match($seg, 'ch\.splits_file = "([^"]*)";').Groups[1].Value
            $best = [regex]::Match($seg, 'ch\.best_prefix = "([^"]*)";').Groups[1].Value

            $offName = [regex]::Match($seg, 'ch\.zone_off_name = "([^"]*)";').Groups[1].Value

            if ($offName -eq '') {
                $offName = 'Default'
            }

            if ($offName -ne $zones[0].name) {
                Problem "$where`: no zone is called '$offName' in the script (ch.zone_off_name), rooms.json has '$($zones[0].name)'"
            }

            if ($splits -ne $zones[0].splits) {
                Problem "$where`: Default's splits file is '$splits', rooms.json has '$($zones[0].splits)'"
            }

            if ($best -ne $zones[0].best) {
                Problem "$where`: Default's best prefix is '$best', rooms.json has '$($zones[0].best)'"
            }

            # The zones: ch.zones[n] = fr_add_zone( name, desc, splits_file, best_prefix ) is rooms.json's zone n + 1.
            $gscZones = [regex]::Matches($seg, 'ch\.zones\[(\d+)\] = (?:scripts\\zm\\bfr::)?fr_add_zone\( "([^"]*)", "(?:[^"\\]|\\.)*", "([^"]*)", "([^"]*)" \)')

            if ($gscZones.Count -ne $zones.Count - 1) {
                Problem "$where`: $($gscZones.Count) zones besides Default, rooms.json has $($zones.Count - 1)"
            }

            foreach ($gz in $gscZones) {
                $n = [int]$gz.Groups[1].Value
                $zone = $zones[$n + 1]

                if ($null -eq $zone) {
                    continue
                }

                $zw = "$where zone $($n + 1)"

                if ($gz.Groups[2].Value -ne $zone.name) {
                    Problem "$zw`: named '$($gz.Groups[2].Value)', rooms.json has '$($zone.name)'"
                }

                if ($gz.Groups[3].Value -ne $zone.splits) {
                    Problem "$zw`: splits file '$($gz.Groups[3].Value)', rooms.json has '$($zone.splits)'"
                }

                if ($gz.Groups[4].Value -ne $zone.best) {
                    Problem "$zw`: best prefix '$($gz.Groups[4].Value)', rooms.json has '$($zone.best)'"
                }

                $coop = $seg -match ('ch\.zones\[' + $n + '\]\.min_players = 2;')

                if ($coop -ne ($zone.coopOnly -eq $true)) {
                    Problem "$zw`: co-op only in the script is $coop, in rooms.json $($zone.coopOnly -eq $true)"
                }

                $withDefault = $seg -match ('ch\.zones\[' + $n + '\]\.with_default = 1;')

                if ($withDefault -ne ($zone.withDefault -eq $true)) {
                    Problem "$zw`: with_default in the script is $withDefault, in rooms.json $($zone.withDefault -eq $true)"
                }
            }

            # The default settings the main menu shows (round, health, walkers, magic), as the game starts them.
            $s = $room.settings
            $gscDefault = @{}

            foreach ($m in [regex]::Matches($seg, 'ch\.defaults\["(\w+)"\] = (-?\d+);')) {
                $gscDefault[$m.Groups[1].Value] = [int]$m.Groups[2].Value
            }

            foreach ($key in @('round', 'health', 'walkers', 'magic')) {
                $json = 1

                if (Has $s $key) {
                    $json = [int]$s.$key
                } elseif ($key -ne 'magic') {
                    continue
                }

                $have = 1

                if ($gscDefault.ContainsKey($key)) {
                    $have = $gscDefault[$key]
                }

                if ($have -ne $json) {
                    Problem "$where`: default $key is $have in the script, $json in rooms.json"
                }

                if ($key -eq 'health' -or $key -eq 'walkers') {
                    for ($z = 1; $z -lt $zones.Count; $z++) {
                        $zoneHave = $have
                        $m = [regex]::Match($seg, 'ch\.zones\[' + ($z - 1) + '\]\.defaults\["' + $key + '"\] = (-?\d+);')

                        if ($m.Success) {
                            $zoneHave = [int]$m.Groups[1].Value
                        }

                        $zoneJson = $json

                        if (Has $zones[$z] $key) {
                            $zoneJson = [int]$zones[$z].$key
                        }

                        if ($zoneHave -ne $zoneJson) {
                            Problem "$where zone $z ($($zones[$z].name))`: default $key is $zoneHave in the script, $zoneJson in rooms.json"
                        }
                    }
                }
            }
        }
    }

    foreach ($room in $Rooms) {
        if (-not $found.ContainsKey("$($room.id)")) {
            Problem "scripts\zm: no fr_add_challenge for '$($room.id)' (rooms.json has it)"
        }
    }

    # level.fr_main_rooms: the in-game Room page's rooms (its own order), the same rooms as mainRooms.
    $bfr = (Read-Text 'scripts/zm/BFR.gsc')
    $line = [regex]::Match($bfr, 'level\.fr_main_rooms = array\( ([^)]*) \);')

    if (-not $line.Success) {
        Problem 'scripts\zm\BFR.gsc: level.fr_main_rooms not found'
    } else {
        $gscMain = @([regex]::Matches($line.Groups[1].Value, '"([^"]*)"') | ForEach-Object { $_.Groups[1].Value } | Sort-Object)
        $jsonMain = @(@($Data.mainRooms) | ForEach-Object { "$_" } | Sort-Object)

        if (($gscMain -join ',') -ne ($jsonMain -join ',')) {
            Problem "scripts\zm\BFR.gsc: level.fr_main_rooms has $($gscMain -join ', '); rooms.json's mainRooms has $($jsonMain -join ', ')"
        }
    }
}

Check-Gsc

# ------------------------------------------------------------------
#  Writing
# ------------------------------------------------------------------

$Blocks = @(
    @{ file = 'ui/t6/mainlobby.lua'; mark = '--'; name = 'Rooms'; lines = (Lua-Rooms) },
    @{ file = 'ui/t6/mainlobby.lua'; mark = '--'; name = 'MainRooms'; lines = (Lua-MainRooms) },
    @{ file = 'ui/t6/mainlobby.lua'; mark = '--'; name = 'RoomSettings'; lines = (Lua-RoomSettings) },
    @{ file = 'BFR_records_apps_script.gs'; mark = '//'; name = 'MAPS'; lines = (Apps-Maps) },
    @{ file = 'BFR_records_apps_script.gs'; mark = '//'; name = 'COOP_ONLY'; lines = (Apps-CoopOnly) },
    @{ file = 'BFR_records_apps_script.gs'; mark = '//'; name = 'ROOM_MAPS'; lines = (Apps-RoomMaps) },
    @{ file = 'BFR_records_helper.ps1'; mark = '#'; name = 'PBFiles'; lines = (Helper-PBFiles) },
    @{ file = 'BFR_records_helper.ps1'; mark = '#'; name = 'RoomNames'; lines = (Helper-RoomNames) },
    @{ file = 'zone_source/mod.zone'; mark = '//'; name = 'materials'; lines = (Zone-Materials) }
)

# (Written as plain ASCII into files read as Latin-1: anything else would come out wrong.)
foreach ($block in $Blocks) {
    foreach ($line in $block.lines) {
        if ($line -match '[^\x09\x20-\x7e]') {
            Problem "rooms.json: '$line' (for $($block.file)) has a character that isn't plain ASCII"
        }
    }
}

$Texts = @{}

foreach ($block in $Blocks) {
    $file = $block.file

    if (-not $Texts.ContainsKey($file)) {
        $Texts[$file] = Read-Text $file
    }

    $text = $Texts[$file]

    # (The file's own line ends: a Windows checkout may have CRLF.)
    $nl = "`n"

    if ($text.Contains("`r`n")) {
        $nl = "`r`n"
    }

    $begin = "$($block.mark) rooms.json begin: $($block.name)"
    $endMark = "$($block.mark) rooms.json end: $($block.name)"
    $pattern = '(?m)^' + [regex]::Escape($begin) + '(?!\w)[^\r\n]*\r?\n[\s\S]*?^' + [regex]::Escape($endMark) + '(?!\w)[^\r\n]*(?=\r?$)'
    $hits = [regex]::Matches($text, $pattern)

    if ($hits.Count -ne 1) {
        Problem "$file`: the '$begin' ... '$endMark' lines weren't found exactly once"
        continue
    }

    $old = $hits[0].Value
    $firstLine = $old.Substring(0, $old.IndexOf("`n") + 1)
    $lastLine = $old.Substring($old.LastIndexOf("`n") + 1)
    $new = $firstLine + (($block.lines -join $nl) + $nl) + $lastLine

    if ($new -ne $old) {
        $Texts[$file] = $text.Substring(0, $hits[0].Index) + $new + $text.Substring($hits[0].Index + $old.Length)
    }
}

# Every material in materials\ is in mod.zone (a picture left out isn't in the game).
$zone = $Texts['zone_source/mod.zone']

foreach ($material in Get-ChildItem -Path (Join-Path $Root 'materials') -Filter '*.json') {
    if ($zone -notmatch ('(?m)^material,' + [regex]::Escape($material.BaseName) + '\r?$')) {
        Problem "zone_source\mod.zone: no material line for materials\$($material.Name)"
    }
}

if ($Problems.Count -gt 0) {
    Write-Host 'rooms.json: nothing written, as:'

    foreach ($p in $Problems) {
        Write-Host "  $p"
    }

    throw "rooms.json: $($Problems.Count) problem(s), listed above"
}

$stale = @()

foreach ($file in $Texts.Keys) {
    $path = Join-Path $Root $file

    if ([IO.File]::ReadAllText($path, $Latin1) -ne $Texts[$file]) {
        $stale += $file

        if (-not $Check) {
            [IO.File]::WriteAllText($path, $Texts[$file], $Latin1)
            Write-Host "Rooms written into $file"
        }
    }
}

if ($Check -and $stale.Count -gt 0) {
    throw "rooms.json: not yet written into $($stale -join ', ') (run tools\rooms.ps1)"
}
