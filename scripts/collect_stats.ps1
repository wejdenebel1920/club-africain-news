param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [string]$ApiKey = "",
    [int]$TeamId = 1899,
    [string]$DateFrom = "2025-07-01",
    [switch]$ForceRefresh
)

$ErrorActionPreference = "Stop"
if ($PSVersionTable.PSVersion.Major -lt 6) {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
}

. (Join-Path $PSScriptRoot "cms_helper.ps1")

$DataDir = Join-Path $ProjectRoot "data"
if (-not (Test-Path $DataDir)) {
    New-Item -ItemType Directory -Path $DataDir -Force | Out-Null
}

# Resolve API Key: param -> env var -> config/secrets.json
if ([string]::IsNullOrWhiteSpace($ApiKey)) {
    $ApiKey = $env:BZZOIRO_API_KEY
}
if ([string]::IsNullOrWhiteSpace($ApiKey)) {
    $secretsPath = [System.IO.Path]::Combine($ProjectRoot, "config", "secrets.json")
    if (Test-Path $secretsPath) {
        $sec = Read-Utf8Json -Path $secretsPath
        if ($sec -and $sec.bzzoiroApiKey) {
            $ApiKey = [string]$sec.bzzoiroApiKey
        }
    }
}

if ([string]::IsNullOrWhiteSpace($ApiKey) -or $ApiKey -eq "VOTRE_CLE_API_BZZOIRO") {
    Write-Warning "Bzzoiro API key not configured (set BZZOIRO_API_KEY or config/secrets.json). Skipping stats sync."
    exit 0
}

$script:BaseUrl = "https://sports.bzzoiro.com/api/v2"
$script:ApiKey = $ApiKey.Trim()
$script:VenueCache = @{}

function Invoke-BzzoiroGet {
    param([string]$Url)
    try {
        $wc = New-Object System.Net.WebClient
        $wc.Encoding = [System.Text.Encoding]::UTF8
        $wc.Headers.Add("Authorization", "Token $($script:ApiKey)")
        $wc.Headers.Add("User-Agent", "ClubAfricainNewsBot/2.0")
        $bytes = $wc.DownloadData($Url)
        $raw = [System.Text.Encoding]::UTF8.GetString($bytes)
        if ([string]::IsNullOrWhiteSpace($raw)) { return $null }
        return ($raw | ConvertFrom-Json)
    } catch {
        return $null
    }
}

function Get-AllPages {
    param([string]$Url)
    $all = New-Object System.Collections.Generic.List[object]
    $next = $Url
    $guard = 0
    while ($next -and $guard -lt 25) {
        $guard++
        $res = Invoke-BzzoiroGet -Url $next
        if (-not $res) { break }
        if ($res.results) {
            foreach ($item in @($res.results)) {
                $all.Add($item)
            }
        }
        $next = $res.next
    }
    return $all
}

function Resolve-CompetitionName {
    param([int]$LeagueId, [hashtable]$LeagueMap)
    switch ($LeagueId) {
        47 { return "Ligue 1 tunisienne" }
        29 { return "Ligue des champions de la CAF" }
        48 { return "Coupe de Tunisie" }
        default {
            if ($LeagueMap.ContainsKey($LeagueId)) {
                return [string]$LeagueMap[$LeagueId]
            }
            return "Compétition #$LeagueId"
        }
    }
}

function Resolve-TeamLabel {
    param([string]$Name)
    if ($Name -eq "Espérance Sportive De Tunis") { return "Espérance de Tunis" }
    if ($Name -eq "Tout Puissant Mazembe") { return "TP Mazembe" }
    if ($Name -eq "Etoile Sportive Du Sahel") { return "Étoile du Sahel" }
    return $Name
}

function Normalize-MatchKey {
    param([string]$DateStr, [string]$HomeTeam, [string]$AwayTeam)
    $h = ($HomeTeam -replace "[^a-zA-Z0-9]", "").ToLowerInvariant()
    $a = ($AwayTeam -replace "[^a-zA-Z0-9]", "").ToLowerInvariant()
    if ($h -match "esperance") { $h = "esperance" }
    if ($a -match "esperance") { $a = "esperance" }
    if ($h -match "mazembe") { $h = "tpmazembe" }
    if ($a -match "mazembe") { $a = "tpmazembe" }
    if ($h -match "etoile.*sahel") { $h = "ess" }
    if ($a -match "etoile.*sahel") { $a = "ess" }
    return "$DateStr|$h|$a"
}

function Get-VenueLabel {
    param($VenueId)
    if ($null -eq $VenueId -or [string]::IsNullOrWhiteSpace([string]$VenueId)) { return $null }
    $vid = [int]$VenueId
    if ($script:VenueCache.ContainsKey($vid)) {
        return $script:VenueCache[$vid]
    }
    $v = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/venues/$vid/"
    if ($v -and $v.name) {
        $label = if ($v.city) { "$($v.name), $($v.city)" } else { [string]$v.name }
        $script:VenueCache[$vid] = $label
        return $label
    }
    $script:VenueCache[$vid] = $null
    return $null
}

function Format-StatVal {
    param($Val, [bool]$IsPercent = $false)
    if ($null -eq $Val) { return $null }
    if ($Val -is [PSCustomObject] -and $null -ne $Val.PSObject.Properties["value"]) {
        $pct = if ($null -ne $Val.pct) { " ($($Val.pct)%)" } else { "" }
        return "$($Val.value)/$($Val.total)$pct"
    }
    if ($IsPercent) {
        $num = [Math]::Round([double]$Val, 0)
        return "$num %"
    }
    return $Val
}

function Convert-BzzoiroStats {
    param($StatsPayload)
    $out = [ordered]@{}
    if (-not $StatsPayload -or -not $StatsPayload.stats) { return $out }
    $h = $StatsPayload.stats.home
    $a = $StatsPayload.stats.away
    if (-not $h -or -not $a) { return $out }

    $mappings = @(
        @{ key = "ball_possession"; label = "Possession"; pct = $true },
        @{ key = "expected_goals"; label = "Expected Goals (xG)"; pct = $false },
        @{ key = "total_shots"; label = "Tirs totaux"; pct = $false },
        @{ key = "shots_on_target"; label = "Tirs cadrés"; pct = $false },
        @{ key = "shots_off_target"; label = "Tirs non cadrés"; pct = $false },
        @{ key = "blocked_shots"; label = "Tirs contrés"; pct = $false },
        @{ key = "shots_inside_box"; label = "Tirs dans la surface"; pct = $false },
        @{ key = "shots_outside_box"; label = "Tirs hors surface"; pct = $false },
        @{ key = "big_chances"; label = "Grosses occasions"; pct = $false },
        @{ key = "corner_kicks"; label = "Corners"; pct = $false },
        @{ key = "offsides"; label = "Hors-jeu"; pct = $false },
        @{ key = "fouls"; label = "Fautes"; pct = $false },
        @{ key = "yellow_cards"; label = "Cartons jaunes"; pct = $false },
        @{ key = "red_cards"; label = "Cartons rouges"; pct = $false },
        @{ key = "total_saves"; label = "Arrêts des gardiens"; pct = $false },
        @{ key = "passes"; label = "Passes"; pct = $false },
        @{ key = "accurate_passes"; label = "Passes réussies"; pct = $false },
        @{ key = "pass_accuracy_pct"; label = "Précision des passes"; pct = $true },
        @{ key = "crosses"; label = "Centres"; pct = $false },
        @{ key = "duels"; label = "Duels gagnés (%)"; pct = $true },
        @{ key = "tackles"; label = "Tacles"; pct = $false }
    )

    foreach ($m in $mappings) {
        $hv = $h.PSObject.Properties[$m.key]
        $av = $a.PSObject.Properties[$m.key]
        if ($hv -and $av -and $null -ne $hv.Value -and $null -ne $av.Value) {
            $fh = Format-StatVal -Val $hv.Value -IsPercent $m.pct
            $fa = Format-StatVal -Val $av.Value -IsPercent $m.pct
            if ($null -ne $fh -and $null -ne $fa) {
                $out[$m.label] = @($fh, $fa)
            }
        }
    }
    return $out
}

function Format-Minute {
    param($Min, $Added)
    if ($null -eq $Min) { return "?" }
    if ($null -ne $Added -and [int]$Added -gt 0) {
        return "$Min+$Added'"
    }
    return "$Min'"
}

function Convert-BzzoiroIncidents {
    param($IncidentsPayload, [string]$HomeTeam, [string]$AwayTeam)
    $eventsList = New-Object System.Collections.Generic.List[string]
    $scorersList = New-Object System.Collections.Generic.List[string]
    if (-not $IncidentsPayload -or -not $IncidentsPayload.incidents) {
        return @{ events = @(); scorer = "" }
    }

    $sorted = @($IncidentsPayload.incidents | Sort-Object @{Expression={ if ($null -ne $_.minute) { [int]$_.minute } else { 0 } }}, @{Expression={ if ($null -ne $_.added_time) { [int]$_.added_time } else { 0 } }})

    foreach ($inc in $sorted) {
        $minLabel = Format-Minute -Min $inc.minute -Added $inc.added_time
        $teamLabel = if ($inc.is_home -eq $true) { $HomeTeam } elseif ($inc.is_home -eq $false) { $AwayTeam } else { "" }
        $type = [string]$inc.type

        if ($type -eq "goal") {
            $player = if ($inc.player) { [string]$inc.player } else { "Inconnu" }
            $assist = if ($inc.assist1) { ", passe de $($inc.assist1)" } else { "" }
            $gt = switch ([string]$inc.goal_type) {
                "penalty" { " (Pén.)" }
                "ownGoal" { " (CSC)" }
                default { "" }
            }
            $eventsList.Add("$minLabel — But de $player$gt$assist ($teamLabel)")
            $scorersList.Add("$player ($minLabel)")
        }
        elseif ($type -eq "card") {
            $player = if ($inc.player) { [string]$inc.player } else { "Joueur" }
            $cLabel = switch ([string]$inc.card_type) {
                "red" { "Carton rouge" }
                "yellowRed" { "2e carton jaune (expulsion)" }
                default { "Carton jaune" }
            }
            $eventsList.Add("$minLabel — $cLabel : $player ($teamLabel)")
        }
        elseif ($type -eq "substitution") {
            $pin = if ($inc.player_in) { [string]$inc.player_in } else { "?" }
            $pout = if ($inc.player_out) { [string]$inc.player_out } else { "?" }
            $eventsList.Add("$minLabel — $pin remplace $pout ($teamLabel)")
        }
        elseif ($type -eq "period") {
            $txt = if ($inc.text) { [string]$inc.text } else { "Mi-temps" }
            if ($txt -eq "HT") {
                $eventsList.Add("$minLabel — Mi-temps ($($inc.home_score)–$($inc.away_score))")
            } elseif ($txt -eq "FT") {
                $eventsList.Add("$minLabel — Fin du match ($($inc.home_score)–$($inc.away_score))")
            }
        }
    }

    return @{
        events = $eventsList.ToArray()
        scorer = ($scorersList -join ", ")
    }
}

function Convert-BzzoiroLineupsAndPlayers {
    param($LineupsPayload, $PlayerStatsPayload, [string]$HomeTeam, [string]$AwayTeam)
    $playerLookup = @{}
    $lineupsSummary = $null

    if ($LineupsPayload -and $LineupsPayload.lineups) {
        $sides = @("home", "away")
        $luObj = [ordered]@{}
        foreach ($side in $sides) {
            $sData = $LineupsPayload.lineups.$side
            if (-not $sData) { continue }
            $teamLabel = if ($side -eq "home") { $HomeTeam } else { $AwayTeam }
            $starters = @()
            foreach ($p in @($sData.players)) {
                $playerId = [int]$p.id
                $playerLookup[$playerId] = [PSCustomObject]@{
                    name = [string]$p.name
                    position = [string]$p.position
                    jersey_number = $p.jersey_number
                    captain = [bool]$p.captain
                    is_starter = $true
                    team = $teamLabel
                }
                $starters += [PSCustomObject]@{
                    id = $playerId
                    name = [string]$p.name
                    position = [string]$p.position
                    jersey_number = $p.jersey_number
                    captain = [bool]$p.captain
                }
            }
            $subs = @()
            foreach ($p in @($sData.substitutes)) {
                $playerId = [int]$p.id
                $playerLookup[$playerId] = [PSCustomObject]@{
                    name = [string]$p.name
                    position = [string]$p.position
                    jersey_number = $p.jersey_number
                    captain = [bool]$p.captain
                    is_starter = $false
                    team = $teamLabel
                }
                $subs += [PSCustomObject]@{
                    id = $playerId
                    name = [string]$p.name
                    position = [string]$p.position
                    jersey_number = $p.jersey_number
                    captain = [bool]$p.captain
                }
            }
            $luObj[$side] = [PSCustomObject]@{
                team = $teamLabel
                formation = [string]$sData.formation
                starters = $starters
                substitutes = $subs
            }
        }
        if ($LineupsPayload.unavailable_players) {
            $luObj["unavailable"] = $LineupsPayload.unavailable_players
        }
        $lineupsSummary = [PSCustomObject]$luObj
    }

    $pStatsOut = New-Object System.Collections.Generic.List[object]
    if ($PlayerStatsPayload -and $PlayerStatsPayload.player_stats) {
        $homeTeamId = if ($LineupsPayload -and $LineupsPayload.lineups -and $LineupsPayload.lineups.home) { [int]$LineupsPayload.lineups.home.team_id } else { 0 }
        foreach ($ps in @($PlayerStatsPayload.player_stats)) {
            $playerId = [int]$ps.player_id
            $info = if ($playerLookup.ContainsKey($playerId)) { $playerLookup[$playerId] } else { $null }
            $teamName = if ($info) { $info.team } elseif ($homeTeamId -gt 0 -and [int]$ps.team_id -eq $homeTeamId) { $HomeTeam } elseif ([int]$ps.team_id -eq $TeamId) { "Club Africain" } else { if ($HomeTeam -eq "Club Africain") { $AwayTeam } else { $HomeTeam } }
            $pName = if ($info) { $info.name } else { "Joueur #$playerId" }
            $rawRating = if ($null -ne $ps.rating) { [double]$ps.rating } elseif ($null -ne $ps.bsd_rating) { [double]$ps.bsd_rating } else { $null }
            if ($null -eq $rawRating -and [int]($ps.minutes_played) -eq 0) { continue }

            $ratingStr = if ($null -ne $rawRating) { ([Math]::Round($rawRating, 1)).ToString("0.0", [System.Globalization.CultureInfo]::InvariantCulture) } else { $null }
            $pStatsOut.Add([PSCustomObject]@{
                player_id = $playerId
                team = $teamName
                name = $pName
                position = if ($info) { $info.position } else { "" }
                jersey_number = if ($info) { $info.jersey_number } else { $null }
                captain = if ($info) { $info.captain } else { $false }
                is_starter = if ($info) { $info.is_starter } else { $false }
                minutes_played = [int]$ps.minutes_played
                rating = $ratingStr
                rating_num = $rawRating
                rating_source = "Bzzoiro Sports Data"
                goals = [int]$ps.goals
                assists = [int]$ps.goal_assist
                xg = if ($null -ne $ps.expected_goals) { [Math]::Round([double]$ps.expected_goals, 2) } else { $null }
                shots = [int]$ps.total_shots
                shots_on_target = [int]$ps.shots_on_target
                key_pass = [int]$ps.key_pass
                accurate_pass = [int]$ps.accurate_pass
                total_pass = [int]$ps.total_pass
                saves = [int]$ps.saves
                yellow_card = [int]$ps.yellow_card
                red_card = [int]$ps.red_card
            })
        }
    }

    return @{
        lineups = $lineupsSummary
        player_stats = $pStatsOut.ToArray()
    }
}

Write-Host "Syncing Club Africain stats from Bzzoiro Sports Data v2..."

# 1. Existing matches.json (preserve curated entries & cache)
$MatchesPath = Join-Path $DataDir "matches.json"
$ExistingData = Read-Utf8Json -Path $MatchesPath
$ExistingByBzzId = @{}
$ExistingByKey = @{}
$CuratedOnly = New-Object System.Collections.Generic.List[object]

if ($ExistingData -and $ExistingData.matches) {
    foreach ($em in @($ExistingData.matches)) {
        if ($em.bzzoiro_id) {
            $ExistingByBzzId[[int]$em.bzzoiro_id] = $em
        }
        $key = Normalize-MatchKey -DateStr ([string]$em.date) -HomeTeam ([string]$em.home_team) -AwayTeam ([string]$em.away_team)
        $ExistingByKey[$key] = $em
        if (-not $em.bzzoiro_id -and -not $em.bzzoiro_synced) {
            $CuratedOnly.Add($em)
        }
    }
}

# 2. Leagues lookup
$LeagueMap = @{}
foreach ($lg in (Get-AllPages -Url "$($script:BaseUrl)/leagues/?limit=100")) {
    $LeagueMap[[int]$lg.id] = [string]$lg.name
}

# 3. Core Club Africain hub endpoints
$FormData = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/teams/$TeamId/form/?last=10"
$Ligue1Standings = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/leagues/47/standings/"
$CafClStandings = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/leagues/29/standings/"
$CaScorers = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/leagues/47/top/scorers/?team_id=$TeamId&limit=15"
$CaAssists = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/leagues/47/top/assists/?team_id=$TeamId&limit=15"
$CaYellows = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/leagues/47/top/yellowcards/?team_id=$TeamId&limit=15"
$Ligue1TopScorers = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/leagues/47/top/scorers/?limit=10"
$SquadData = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/teams/$TeamId/squad/"
$LiveData = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/live/?team_id=$TeamId"

# Identify Club Africain's CAF CL group
$CafGroupName = $null
if ($CafClStandings -and $CafClStandings.groups) {
    foreach ($prop in $CafClStandings.groups.PSObject.Properties) {
        foreach ($row in @($prop.Value)) {
            if ([int]$row.team_id -eq $TeamId) {
                $CafGroupName = $prop.Name
                break
            }
        }
        if ($CafGroupName) { break }
    }
}

# 4. All CA events since $DateFrom
$AllEvents = Get-AllPages -Url "$($script:BaseUrl)/events/?team_id=$TeamId&date_from=$DateFrom&limit=100"
Write-Host "Fetched $($AllEvents.Count) Club Africain events since $DateFrom."

$UpcomingList = New-Object System.Collections.Generic.List[object]
$FinishedList = New-Object System.Collections.Generic.List[object]
$MatchedCuratedKeys = @{}
$DetailFetches = 0

foreach ($ev in $AllEvents) {
    $evId = [int]$ev.id
    $status = [string]$ev.status
    $dateIso = [string]$ev.event_date
    $dateShort = if ($dateIso.Length -ge 10) { $dateIso.Substring(0, 10) } else { "" }
    $homeTeam = Resolve-TeamLabel ([string]$ev.home_team)
    $awayTeam = Resolve-TeamLabel ([string]$ev.away_team)
    $isCaHome = ([int]$ev.home_team_id -eq $TeamId)
    $opponent = if ($isCaHome) { $awayTeam } else { $homeTeam }
    $compName = Resolve-CompetitionName -LeagueId ([int]$ev.league_id) -LeagueMap $LeagueMap

    if ($status -in @("notstarted", "postponed", "delayed")) {
        $isRecentPostponed = $false
        if ($status -ne "notstarted" -and $dateShort) {
            try {
                $dtEv = [DateTime]::Parse($dateShort)
                if ($dtEv -lt (Get-Date).AddDays(-7)) { continue }
                $isRecentPostponed = $true
            } catch { continue }
        }
        $pred = $null
        if ($status -eq "notstarted") {
            $pred = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$evId/prediction/"
        }
        $venueName = Get-VenueLabel -VenueId $ev.venue_id
        $UpcomingList.Add([PSCustomObject]@{
            bzzoiro_id = $evId
            date = $dateShort
            event_date = $dateIso
            status = $status
            competition = $compName
            league_id = [int]$ev.league_id
            round_label = [string]$ev.round_label
            home_team = $homeTeam
            away_team = $awayTeam
            is_ca_home = $isCaHome
            opponent = $opponent
            venue = $venueName
            head_to_head = $ev.head_to_head
            prediction = if ($pred) {
                [PSCustomObject]@{
                    markets = $pred.markets
                    recommendations = $pred.recommendations
                    model = $pred.model
                }
            } else { $null }
        })
        continue
    }

    if ($status -eq "cancelled" -or $status -eq "canceled") {
        continue
    }

    # Finished or Live match
    $matchKey = Normalize-MatchKey -DateStr $dateShort -HomeTeam $homeTeam -AwayTeam $awayTeam
    $MatchedCuratedKeys[$matchKey] = $true

    $existing = $null
    if ($ExistingByBzzId.ContainsKey($evId)) {
        $existing = $ExistingByBzzId[$evId]
    } elseif ($ExistingByKey.ContainsKey($matchKey)) {
        $existing = $ExistingByKey[$matchKey]
    }

    $scoreStr = if ($null -ne $ev.home_score -and $null -ne $ev.away_score) { "$($ev.home_score)–$($ev.away_score)" } else { "—" }

    # Reuse cached finished match if already synced and score unchanged (unless ForceRefresh)
    if (-not $ForceRefresh -and $existing -and $existing.bzzoiro_synced -eq $true -and $status -eq "finished" -and [string]$existing.score -eq $scoreStr) {
        $FinishedList.Add($existing)
        continue
    }

    # Preserve manually-curated match if it has rich custom sources, while enriching missing fields from Bzzoiro
    $isManualCurated = ($existing -and -not $existing.bzzoiro_synced -and $existing.sources -and @($existing.sources).Count -gt 0)

    $avail = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$evId/availability/"
    $DetailFetches++

    $statsPayload = $null
    $incPayload = $null
    $luPayload = $null
    $psPayload = $null

    if ($avail -and $avail.available) {
        if ($avail.available.stats) { $statsPayload = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$evId/stats/" }
        if ($avail.available.incidents) { $incPayload = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$evId/incidents/" }
        if ($avail.available.lineups) { $luPayload = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$evId/lineups/" }
        if ($avail.available.player_stats) { $psPayload = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$evId/player-stats/" }
    } else {
        $statsPayload = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$evId/stats/"
        $incPayload = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$evId/incidents/"
        $luPayload = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$evId/lineups/"
        $psPayload = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$evId/player-stats/"
    }

    $convStats = Convert-BzzoiroStats -StatsPayload $statsPayload
    $convInc = Convert-BzzoiroIncidents -IncidentsPayload $incPayload -HomeTeam $homeTeam -AwayTeam $awayTeam
    $convPlayers = Convert-BzzoiroLineupsAndPlayers -LineupsPayload $luPayload -PlayerStatsPayload $psPayload -HomeTeam $homeTeam -AwayTeam $awayTeam
    $venueName = Get-VenueLabel -VenueId $ev.venue_id

    $xgPair = $null
    if ($statsPayload -and $statsPayload.stats -and $statsPayload.stats.home -and $null -ne $statsPayload.stats.home.expected_goals) {
        $xgPair = @([Math]::Round([double]$statsPayload.stats.home.expected_goals, 2), [Math]::Round([double]$statsPayload.stats.away.expected_goals, 2))
    }

    if ($isManualCurated) {
        # Keep curated fields intact and attach Bzzoiro enrichment
        $cloned = $existing | ConvertTo-Json -Depth 12 | ConvertFrom-Json
        Add-Member -InputObject $cloned -MemberType NoteProperty -Name "bzzoiro_id" -Value $evId -Force
        Add-Member -InputObject $cloned -MemberType NoteProperty -Name "bzzoiro_synced" -Value $true -Force
        Add-Member -InputObject $cloned -MemberType NoteProperty -Name "round_label" -Value ([string]$ev.round_label) -Force
        Add-Member -InputObject $cloned -MemberType NoteProperty -Name "status" -Value $status -Force
        if ($xgPair) { Add-Member -InputObject $cloned -MemberType NoteProperty -Name "xg" -Value $xgPair -Force }
        if ($convPlayers.lineups) { Add-Member -InputObject $cloned -MemberType NoteProperty -Name "lineups" -Value $convPlayers.lineups -Force }
        if ((@($cloned.player_stats).Count -eq 0) -and $convPlayers.player_stats.Count -gt 0) {
            Add-Member -InputObject $cloned -MemberType NoteProperty -Name "player_stats" -Value $convPlayers.player_stats -Force
            Add-Member -InputObject $cloned -MemberType NoteProperty -Name "player_stats_note" -Value "Notes et statistiques individuelles synchronisées via Bzzoiro Sports Data." -Force
        }
        $FinishedList.Add($cloned)
    } else {
        $hasStats = ($convStats.Count -gt 0)
        $hasPlayers = ($convPlayers.player_stats.Count -gt 0)
        $statusLabel = if ($status -ne "finished") {
            "En direct"
        } elseif ($hasStats -and $hasPlayers) {
            "Statistiques & notes disponibles"
        } elseif ($hasStats -or $convInc.events.Count -gt 0) {
            "Statistiques disponibles"
        } else {
            "Score officiel"
        }

        $FinishedList.Add([PSCustomObject]@{
            bzzoiro_id = $evId
            bzzoiro_synced = ($status -eq "finished")
            date = $dateShort
            event_date = $dateIso
            status = $status
            competition = $compName
            league_id = [int]$ev.league_id
            round_label = [string]$ev.round_label
            home_team = $homeTeam
            away_team = $awayTeam
            is_ca_home = $isCaHome
            opponent = $opponent
            score = $scoreStr
            score_ht = if ($null -ne $ev.home_score_ht -and $null -ne $ev.away_score_ht) { "$($ev.home_score_ht)–$($ev.away_score_ht)" } else { $null }
            xg = $xgPair
            status_label = $statusLabel
            verification_status = "api_verified"
            venue = $venueName
            scorer = $convInc.scorer
            stats = $convStats
            events = $convInc.events
            lineups = $convPlayers.lineups
            player_stats = $convPlayers.player_stats
            player_stats_note = if ($hasPlayers) { "Notes et statistiques détaillées issues de Bzzoiro Sports Data API v2." } else { "Les notes individuelles détaillées ne sont pas disponibles pour cette rencontre." }
            source_label = "Bzzoiro Sports Data (API v2)"
            source_note = if ($hasStats) { "Données synchronisées automatiquement depuis Bzzoiro Sports Data." } else { "Résultat et fiche de match synchronisés via Bzzoiro Sports Data." }
            sources = @("https://sports.bzzoiro.com/docs/v2/")
        })
    }
}

# Include any purely manual historical matches not matched by Bzzoiro
foreach ($cm in $CuratedOnly) {
    $mk = Normalize-MatchKey -DateStr ([string]$cm.date) -HomeTeam ([string]$cm.home_team) -AwayTeam ([string]$cm.away_team)
    if (-not $MatchedCuratedKeys.ContainsKey($mk)) {
        $FinishedList.Add($cm)
    }
}

function To-JsonArray {
    param($Items)
    $list = New-Object System.Collections.ArrayList
    if ($null -ne $Items) {
        foreach ($x in @($Items)) {
            if ($null -ne $x) { [void]$list.Add($x) }
        }
    }
    return ,$list
}

$SortedMatches = @($FinishedList | Sort-Object @{Expression="date";Descending=$true})
$SortedUpcoming = @($UpcomingList | Sort-Object @{Expression="event_date";Descending=$false})

$liveArr = To-JsonArray $(if ($LiveData -and $LiveData.events) { $LiveData.events } else { $null })
$caScorersArr = To-JsonArray $(if ($CaScorers -and $CaScorers.leaders) { $CaScorers.leaders } else { $null })
$caAssistsArr = To-JsonArray $(if ($CaAssists -and $CaAssists.leaders) { $CaAssists.leaders } else { $null })
$caYellowsArr = To-JsonArray $(if ($CaYellows -and $CaYellows.leaders) { $CaYellows.leaders } else { $null })
$l1ScorersArr = To-JsonArray $(if ($Ligue1TopScorers -and $Ligue1TopScorers.leaders) { $Ligue1TopScorers.leaders } else { $null })
$squadArr = To-JsonArray $(if ($SquadData -and $SquadData.players) { $SquadData.players } else { $null })
$staffPath = [System.IO.Path]::Combine($ProjectRoot, "config", "staff.json")
$staffArr = To-JsonArray $(if (Test-Path $staffPath) { Read-Utf8Json -Path $staffPath } else { $null })

$Payload = [PSCustomObject]@{
    generatedAt = (Get-Date).ToString("o")
    source = "Bzzoiro Sports Data API v2"
    team = [PSCustomObject]@{
        id = $TeamId
        name = "Club Africain"
        country = "Tunisia"
    }
    notice = "Statistiques, classements, effectif et prédictions synchronisés automatiquement via Bzzoiro Sports Data (API v2) et recoupés avec nos archives."
    live = $liveArr
    form = $FormData
    standings = [PSCustomObject]@{
        ligue1 = $Ligue1Standings
        cafCl = if ($CafClStandings) {
            [PSCustomObject]@{
                league_id = $CafClStandings.league_id
                season = $CafClStandings.season
                ca_group = $CafGroupName
                groups = $CafClStandings.groups
                zones = $CafClStandings.zones
            }
        } else { $null }
    }
    leaders = [PSCustomObject]@{
        ca_scorers = $caScorersArr
        ca_assists = $caAssistsArr
        ca_yellowcards = $caYellowsArr
        ligue1_scorers = $l1ScorersArr
    }
    squad = $squadArr
    technical_staff = $staffArr
    upcoming = (To-JsonArray $SortedUpcoming)
    matches = (To-JsonArray $SortedMatches)
}

Write-Utf8Json -Path $MatchesPath -Object $Payload -Depth 12 -Compress
Sync-MatchesBundle -ProjectRoot $ProjectRoot

Write-Host "Stats sync complete: $($SortedMatches.Count) matches archived, $($SortedUpcoming.Count) upcoming, $($Payload.squad.Count) squad players ($DetailFetches API detail fetches)."
