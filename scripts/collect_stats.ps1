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
. (Join-Path $PSScriptRoot "stats_sources.ps1")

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

$HasBzzoiro = (-not [string]::IsNullOrWhiteSpace($ApiKey) -and $ApiKey -ne "VOTRE_CLE_API_BZZOIRO")
if (-not $HasBzzoiro) {
    Write-Warning "Bzzoiro API key not configured; running Sofascore + 365Scores sync only."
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
    return (Resolve-DisplayTeamName -Name $Name)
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

Write-Host "Syncing Club Africain stats (Sofascore -> 365Scores -> Bzzoiro fallback)..."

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
        if (-not $em.bzzoiro_id -and -not $em.bzzoiro_synced -and -not $em.multi_synced) {
            $CuratedOnly.Add($em)
        }
    }
}

# 2. Primary Source: Sofascore
$SofaResult = Get-SofascoreMatches
if ($SofaResult.available) {
    Write-Host "Sofascore: $($SofaResult.byKey.Count) finished matches indexed."
} else {
    Write-Host "Sofascore indisponible ($($SofaResult.error)) -> bascule automatique vers 365Scores et Bzzoiro."
}

# 3. Fallback #1: 365Scores
$Scores365ByKey = Get-365ScoresCatalog -CompetitorId 8239
Write-Host "365Scores: $($Scores365ByKey.Count) finished matches indexed."

# 4. Fallback #2: Bzzoiro hub endpoints
$LeagueMap = @{}
$FormData = if ($ExistingData) { $ExistingData.form } else { $null }
$Ligue1Standings = if ($ExistingData -and $ExistingData.standings) { $ExistingData.standings.ligue1 } else { $null }
$CafClStandings = if ($ExistingData -and $ExistingData.standings) { $ExistingData.standings.cafCl } else { $null }
$CaScorers = if ($ExistingData -and $ExistingData.leaders) { [PSCustomObject]@{ leaders = $ExistingData.leaders.ca_scorers } } else { $null }
$CaAssists = if ($ExistingData -and $ExistingData.leaders) { [PSCustomObject]@{ leaders = $ExistingData.leaders.ca_assists } } else { $null }
$CaYellows = if ($ExistingData -and $ExistingData.leaders) { [PSCustomObject]@{ leaders = $ExistingData.leaders.ca_yellowcards } } else { $null }
$Ligue1TopScorers = if ($ExistingData -and $ExistingData.leaders) { [PSCustomObject]@{ leaders = $ExistingData.leaders.ligue1_scorers } } else { $null }
$SquadData = if ($ExistingData) { [PSCustomObject]@{ players = $ExistingData.squad } } else { $null }
$LiveData = $null
$CafGroupName = if ($CafClStandings) { $CafClStandings.ca_group } else { $null }
$AllEvents = @()

if ($HasBzzoiro) {
    foreach ($lg in (Get-AllPages -Url "$($script:BaseUrl)/leagues/?limit=100")) {
        $LeagueMap[[int]$lg.id] = [string]$lg.name
    }
    $FormData = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/teams/$TeamId/form/?last=10"
    $Ligue1Standings = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/leagues/47/standings/"
    $CafClStandings = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/leagues/29/standings/"
    $CaScorers = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/leagues/47/top/scorers/?team_id=$TeamId&limit=15"
    $CaAssists = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/leagues/47/top/assists/?team_id=$TeamId&limit=15"
    $CaYellows = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/leagues/47/top/yellowcards/?team_id=$TeamId&limit=15"
    $Ligue1TopScorers = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/leagues/47/top/scorers/?limit=10"
    $SquadData = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/teams/$TeamId/squad/"
    $LiveData = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/live/?team_id=$TeamId"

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

    $AllEvents = Get-AllPages -Url "$($script:BaseUrl)/events/?team_id=$TeamId&date_from=$DateFrom&limit=100"
    Write-Host "Bzzoiro: fetched $($AllEvents.Count) Club Africain events since $DateFrom."
}

$UpcomingList = New-Object System.Collections.Generic.List[object]
$FinishedList = New-Object System.Collections.Generic.List[object]
$MatchedKeys = @{}
$DetailFetches = 0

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

function Merge-MatchEnrichment {
    param(
        [string]$MatchKey,
        [int]$BzzId = 0,
        [string]$DateShort,
        [string]$DateIso,
        [string]$Status,
        [string]$CompName,
        [int]$LeagueId = 0,
        [string]$RoundLabel = "",
        [string]$HomeTeam,
        [string]$AwayTeam,
        [bool]$IsCaHome,
        [string]$Opponent,
        [string]$ScoreStr,
        $ExistingMatch = $null,
        $BzzEvent = $null
    )

    $isManualCurated = ($ExistingMatch -and $ExistingMatch.sources -and @($ExistingMatch.sources).Count -gt 0 -and -not $ExistingMatch.bzzoiro_synced -and -not $ExistingMatch.multi_synced)

    # Check cache if already fully enriched (has stats AND player_stats, or already checked with multi_synced)
    $existingStatsCount = if ($ExistingMatch -and $ExistingMatch.stats) { ($ExistingMatch.stats.PSObject.Properties | Measure-Object).Count } else { 0 }
    $existingPlayersCount = if ($ExistingMatch -and $ExistingMatch.player_stats) { @($ExistingMatch.player_stats | Where-Object { $null -ne $_ }).Count } else { 0 }
    $existingRatedCount = if ($ExistingMatch -and $ExistingMatch.player_stats) { @($ExistingMatch.player_stats | Where-Object { $null -ne $_ -and $null -ne $_.rating }).Count } else { 0 }
    if (-not $ForceRefresh -and $ExistingMatch -and $ExistingMatch.multi_synced -eq $true -and $Status -eq "finished" -and [string]$ExistingMatch.score -eq $ScoreStr) {
        if ($existingRatedCount -gt 0 -or ($existingPlayersCount -gt 0 -and -not $SofaResult.byKey.ContainsKey($MatchKey)) -or (-not $SofaResult.byKey.ContainsKey($MatchKey) -and -not $Scores365ByKey.ContainsKey($MatchKey))) {
            return $ExistingMatch
        }
    }

    # --- Step A: Try Sofascore FIRST ---
    $sofaDetail = $null
    if ($SofaResult.available -and $SofaResult.byKey.ContainsKey($MatchKey)) {
        $sofaDetail = Get-SofascoreMatchDetail -Meta $SofaResult.byKey[$MatchKey]
        $script:DetailFetches++
    }

    # --- Step B: Fallback to 365Scores if Sofascore not found or incomplete ---
    $s365Detail = $null
    $need365 = ($null -eq $sofaDetail) -or (($sofaDetail.stats.Count -eq 0) -or (@($sofaDetail.player_stats).Count -eq 0))
    if ($need365 -and $Scores365ByKey.ContainsKey($MatchKey)) {
        $s365Meta = $Scores365ByKey[$MatchKey]
        if ($s365Meta.has_stats -or $s365Meta.has_lineups) {
            $s365Detail = Get-365ScoresMatchDetail -Meta $s365Meta
            $script:DetailFetches++
        }
    }

    # --- Step C: Fallback to Bzzoiro if still missing stats/players/lineups ---
    $bzzStats = [ordered]@{}
    $bzzInc = @{ events = @(); scorer = "" }
    $bzzPlayers = @{ lineups = $null; player_stats = @() }
    $bzzXg = $null
    $bzzVenue = $null

    $hasEnoughStats = (($sofaDetail -and $sofaDetail.stats.Count -gt 0) -or ($s365Detail -and $s365Detail.stats.Count -gt 0))
    $hasEnoughPlayers = (($sofaDetail -and @($sofaDetail.player_stats).Count -gt 0) -or ($s365Detail -and @($s365Detail.player_stats).Count -gt 0))

    if ($HasBzzoiro -and $BzzId -gt 0 -and (-not $hasEnoughStats -or -not $hasEnoughPlayers)) {
        $avail = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$BzzId/availability/"
        $script:DetailFetches++
        $statsPayload = $null; $incPayload = $null; $luPayload = $null; $psPayload = $null
        if ($avail -and $avail.available) {
            if ($avail.available.stats) { $statsPayload = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$BzzId/stats/" }
            if ($avail.available.incidents) { $incPayload = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$BzzId/incidents/" }
            if ($avail.available.lineups) { $luPayload = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$BzzId/lineups/" }
            if ($avail.available.player_stats) { $psPayload = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$BzzId/player-stats/" }
        } else {
            $statsPayload = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$BzzId/stats/"
            $incPayload = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$BzzId/incidents/"
            $luPayload = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$BzzId/lineups/"
            $psPayload = Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$BzzId/player-stats/"
        }
        $bzzStats = Convert-BzzoiroStats -StatsPayload $statsPayload
        $bzzInc = Convert-BzzoiroIncidents -IncidentsPayload $incPayload -HomeTeam $HomeTeam -AwayTeam $AwayTeam
        $bzzPlayers = Convert-BzzoiroLineupsAndPlayers -LineupsPayload $luPayload -PlayerStatsPayload $psPayload -HomeTeam $HomeTeam -AwayTeam $AwayTeam
        if ($statsPayload -and $statsPayload.stats -and $statsPayload.stats.home -and $null -ne $statsPayload.stats.home.expected_goals) {
            $bzzXg = @([Math]::Round([double]$statsPayload.stats.home.expected_goals, 2), [Math]::Round([double]$statsPayload.stats.away.expected_goals, 2))
        }
    }
    if ($HasBzzoiro -and $BzzEvent -and $BzzEvent.venue_id) {
        $bzzVenue = Get-VenueLabel -VenueId $BzzEvent.venue_id
    }

    # --- Combine priority: Sofascore -> 365Scores -> Bzzoiro ---
    $finalStats = if ($sofaDetail -and $sofaDetail.stats.Count -gt 0) { $sofaDetail.stats }
                  elseif ($s365Detail -and $s365Detail.stats.Count -gt 0) { $s365Detail.stats }
                  else { $bzzStats }

    $finalEvents = if ($sofaDetail -and @($sofaDetail.events).Count -gt 0) { $sofaDetail.events }
                   elseif ($s365Detail -and @($s365Detail.events).Count -gt 0) { $s365Detail.events }
                   else { $bzzInc.events }

    $finalScorer = if ($sofaDetail -and $sofaDetail.scorer) { $sofaDetail.scorer }
                   elseif ($s365Detail -and $s365Detail.scorer) { $s365Detail.scorer }
                   else { $bzzInc.scorer }

    $finalLineups = if ($sofaDetail -and $sofaDetail.lineups) { $sofaDetail.lineups }
                    elseif ($s365Detail -and $s365Detail.lineups) { $s365Detail.lineups }
                    else { $bzzPlayers.lineups }

    $finalPlayers = if ($sofaDetail -and @($sofaDetail.player_stats).Count -gt 0) { $sofaDetail.player_stats }
                    elseif ($s365Detail -and @($s365Detail.player_stats).Count -gt 0) { $s365Detail.player_stats }
                    else { $bzzPlayers.player_stats }

    # Preserve existing richer stats/ratings if the new source lacks ratings (e.g. Flashscore Ligue 1 derby ratings)
    $newRatedCount = @($finalPlayers | Where-Object { $null -ne $_ -and $null -ne $_.rating }).Count
    $keptExistingRatings = $false
    if ($ExistingMatch -and $existingRatedCount -gt 0 -and $newRatedCount -eq 0) {
        $finalPlayers = $ExistingMatch.player_stats
        $keptExistingRatings = $true
    }
    if ($ExistingMatch -and $existingStatsCount -gt $finalStats.Count -and $finalStats.Count -eq 0) {
        $finalStats = $ExistingMatch.stats
    }

    $finalXg = if ($sofaDetail -and $sofaDetail.xg) { $sofaDetail.xg }
               elseif ($s365Detail -and $s365Detail.xg) { $s365Detail.xg }
               else { $bzzXg }

    $finalVenue = if ($s365Detail -and $s365Detail.venue) { $s365Detail.venue }
                  elseif ($bzzVenue) { $bzzVenue }
                  elseif ($ExistingMatch -and $ExistingMatch.venue) { [string]$ExistingMatch.venue }
                  else { $null }

    $finalHt = if ($BzzEvent -and $null -ne $BzzEvent.home_score_ht -and $null -ne $BzzEvent.away_score_ht) { "$($BzzEvent.home_score_ht)–$($BzzEvent.away_score_ht)" }
               elseif ($s365Detail -and $s365Detail.score_ht) { $s365Detail.score_ht }
               elseif ($ExistingMatch -and $ExistingMatch.score_ht) { [string]$ExistingMatch.score_ht }
               else { $null }

    if ($isManualCurated) {
        $cloned = $ExistingMatch | ConvertTo-Json -Depth 12 | ConvertFrom-Json
        if ($BzzId -gt 0) { Add-Member -InputObject $cloned -MemberType NoteProperty -Name "bzzoiro_id" -Value $BzzId -Force }
        Add-Member -InputObject $cloned -MemberType NoteProperty -Name "bzzoiro_synced" -Value $true -Force
        Add-Member -InputObject $cloned -MemberType NoteProperty -Name "multi_synced" -Value $true -Force
        if ($RoundLabel) { Add-Member -InputObject $cloned -MemberType NoteProperty -Name "round_label" -Value $RoundLabel -Force }
        Add-Member -InputObject $cloned -MemberType NoteProperty -Name "status" -Value $Status -Force
        if ($finalXg -and -not $cloned.xg) { Add-Member -InputObject $cloned -MemberType NoteProperty -Name "xg" -Value $finalXg -Force }
        if ($finalLineups -and -not $cloned.lineups) { Add-Member -InputObject $cloned -MemberType NoteProperty -Name "lineups" -Value $finalLineups -Force }
        if ((@($cloned.player_stats).Count -eq 0) -and @($finalPlayers).Count -gt 0) {
            Add-Member -InputObject $cloned -MemberType NoteProperty -Name "player_stats" -Value $finalPlayers -Force
            $pSrc = if ($sofaDetail -and @($sofaDetail.player_stats).Count -gt 0) { "Sofascore" } elseif ($s365Detail -and @($s365Detail.player_stats).Count -gt 0) { "365Scores" } else { "Bzzoiro Sports Data" }
            Add-Member -InputObject $cloned -MemberType NoteProperty -Name "player_stats_note" -Value "Notes et statistiques individuelles synchronisées via $pSrc." -Force
        }
        return $cloned
    }

    $usedSources = New-Object System.Collections.Generic.List[string]
    $sourceUrls = New-Object System.Collections.Generic.List[string]
    if ($sofaDetail -and ($sofaDetail.stats.Count -gt 0 -or @($sofaDetail.player_stats).Count -gt 0)) {
        $usedSources.Add("Sofascore")
        $sourceUrls.Add($sofaDetail.url)
    }
    if ($s365Detail -and ($s365Detail.stats.Count -gt 0 -or @($s365Detail.player_stats).Count -gt 0)) {
        $usedSources.Add("365Scores")
        $sourceUrls.Add($s365Detail.url)
    }
    if ($HasBzzoiro -and $BzzId -gt 0 -and ($bzzStats.Count -gt 0 -or $usedSources.Count -eq 0)) {
        $usedSources.Add("Bzzoiro Sports Data (API v2)")
        $sourceUrls.Add("https://sports.bzzoiro.com/docs/v2/")
    }
    if ($usedSources.Count -eq 0) { $usedSources.Add("Archives Club Africain") }

    $hasStats = ($finalStats.Count -gt 0)
    $cleanPlayersArr = To-JsonArray $finalPlayers
    $cleanEventsArr = To-JsonArray $finalEvents
    if ($keptExistingRatings -and $ExistingMatch.source_label) {
        $usedSources.Insert(0, [string]$ExistingMatch.source_label)
        foreach ($es in @($ExistingMatch.sources)) {
            if ($es -and -not ($sourceUrls -contains $es)) { $sourceUrls.Add([string]$es) }
        }
    }
    $cleanSourcesArr = To-JsonArray $sourceUrls
    $hasPlayers = ($cleanPlayersArr.Count -gt 0)
    $hasRatedPlayers = (@($cleanPlayersArr | Where-Object { $null -ne $_.rating }).Count -gt 0)

    $statusLabel = if ($Status -ne "finished") {
        "En direct"
    } elseif ($hasStats -and $hasRatedPlayers) {
        "Statistiques & notes disponibles"
    } elseif ($hasStats -or $hasPlayers -or $cleanEventsArr.Count -gt 0) {
        "Statistiques disponibles"
    } else {
        "Score officiel"
    }

    return [PSCustomObject]@{
        bzzoiro_id = if ($BzzId -gt 0) { $BzzId } else { $null }
        bzzoiro_synced = ($BzzId -gt 0 -and $Status -eq "finished")
        multi_synced = ($Status -eq "finished")
        date = $DateShort
        event_date = $DateIso
        status = $Status
        competition = $CompName
        league_id = $LeagueId
        round_label = $RoundLabel
        home_team = $HomeTeam
        away_team = $AwayTeam
        is_ca_home = $IsCaHome
        opponent = $Opponent
        score = $ScoreStr
        score_ht = $finalHt
        xg = $finalXg
        status_label = $statusLabel
        verification_status = "api_verified"
        venue = $finalVenue
        scorer = $finalScorer
        stats = $finalStats
        events = $cleanEventsArr
        lineups = $finalLineups
        player_stats = $cleanPlayersArr
        player_stats_note = if ($keptExistingRatings -and $ExistingMatch.player_stats_note) { [string]$ExistingMatch.player_stats_note } elseif ($hasRatedPlayers) { "Notes et statistiques des joueurs issues de $($usedSources -join ' & ')." } elseif ($hasPlayers) { "Compositions et temps de jeu collectés via $($usedSources -join ' & ') ; notes chiffrées indisponibles pour cette rencontre." } else { "Les statistiques individuelles détaillées ne sont pas disponibles pour cette rencontre." }
        source_label = ($usedSources -join " ; ")
        source_note = if ($SofaResult.available) { "Collecte prioritaire depuis Sofascore, complétée au besoin par les autres sources." } else { "Sofascore indisponible automatiquement ; données collectées via $($usedSources -join ' & ')." }
        sources = $cleanSourcesArr
    }
}

# Process Bzzoiro events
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
    $matchKey = Normalize-MatchKey -DateStr $dateShort -HomeTeam $homeTeam -AwayTeam $awayTeam

    if ($status -in @("notstarted", "postponed", "delayed")) {
        # Skip if already finished in Sofascore or 365Scores!
        if ($SofaResult.byKey.ContainsKey($matchKey) -or $Scores365ByKey.ContainsKey($matchKey)) {
            continue
        }
        if ($status -ne "notstarted" -and $dateShort) {
            try {
                $dtEv = [DateTime]::Parse($dateShort)
                if ($dtEv -lt (Get-Date).AddDays(-7)) { continue }
            } catch { continue }
        }
        $pred = if ($status -eq "notstarted") { Invoke-BzzoiroGet -Url "$($script:BaseUrl)/events/$evId/prediction/" } else { $null }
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

    if ($status -eq "cancelled" -or $status -eq "canceled") { continue }

    $MatchedKeys[$matchKey] = $true
    $existing = if ($ExistingByBzzId.ContainsKey($evId)) { $ExistingByBzzId[$evId] } elseif ($ExistingByKey.ContainsKey($matchKey)) { $ExistingByKey[$matchKey] } else { $null }
    $scoreStr = if ($null -ne $ev.home_score -and $null -ne $ev.away_score) { "$($ev.home_score)–$($ev.away_score)" } else { "—" }

    $enriched = Merge-MatchEnrichment -MatchKey $matchKey -BzzId $evId -DateShort $dateShort -DateIso $dateIso -Status $status -CompName $compName -LeagueId ([int]$ev.league_id) -RoundLabel ([string]$ev.round_label) -HomeTeam $homeTeam -AwayTeam $awayTeam -IsCaHome $isCaHome -Opponent $opponent -ScoreStr $scoreStr -ExistingMatch $existing -BzzEvent $ev
    $FinishedList.Add($enriched)
}

# Include finished matches from Sofascore or 365Scores not yet marked finished in Bzzoiro (e.g., 2026-12-09 ESS vs CA)
foreach ($srcMap in @($SofaResult.byKey, $Scores365ByKey)) {
    foreach ($mk in $srcMap.Keys) {
        if ($MatchedKeys.ContainsKey($mk)) { continue }
        $meta = $srcMap[$mk]
        $MatchedKeys[$mk] = $true
        $existing = if ($ExistingByKey.ContainsKey($mk)) { $ExistingByKey[$mk] } else { $null }
        $opp = if ($meta.is_ca_home) { $meta.away_team } else { $meta.home_team }
        $enriched = Merge-MatchEnrichment -MatchKey $mk -BzzId 0 -DateShort $meta.date -DateIso $meta.event_date -Status "finished" -CompName $meta.competition -LeagueId 0 -RoundLabel $meta.round_label -HomeTeam $meta.home_team -AwayTeam $meta.away_team -IsCaHome ([bool]$meta.is_ca_home) -Opponent $opp -ScoreStr $meta.score -ExistingMatch $existing -BzzEvent $null
        $FinishedList.Add($enriched)
    }
}

# Include any purely manual historical matches not matched
foreach ($cm in $CuratedOnly) {
    $mk = Normalize-MatchKey -DateStr ([string]$cm.date) -HomeTeam ([string]$cm.home_team) -AwayTeam ([string]$cm.away_team)
    if (-not $MatchedKeys.ContainsKey($mk)) {
        $FinishedList.Add($cm)
    }
}

# Finished sorting and assembly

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
    source = "Sofascore (prioritaire) -> 365Scores -> Bzzoiro Sports Data API v2"
    team = [PSCustomObject]@{
        id = $TeamId
        name = "Club Africain"
        country = "Tunisia"
    }
    notice = "Statistiques des matchs et des joueurs collectées en priorité sur Sofascore, puis complétées via 365Scores, Bzzoiro Sports Data (API v2) et nos archives."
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
