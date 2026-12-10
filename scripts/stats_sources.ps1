function Remove-Diacritics {
    param([string]$Text)
    if ([string]::IsNullOrWhiteSpace($Text)) { return "" }
    $norm = $Text.Normalize([System.Text.NormalizationForm]::FormD)
    $sb = New-Object System.Text.StringBuilder
    foreach ($ch in $norm.ToCharArray()) {
        if ([System.Globalization.CharUnicodeInfo]::GetUnicodeCategory($ch) -ne [System.Globalization.UnicodeCategory]::NonSpacingMark) {
            [void]$sb.Append($ch)
        }
    }
    return $sb.ToString().Normalize([System.Text.NormalizationForm]::FormC)
}

function Normalize-TeamToken {
    param([string]$Name)
    $clean = (Remove-Diacritics $Name).ToLowerInvariant()
    $clean = $clean -replace "[^a-z0-9]", ""
    if ($clean -match "clubafricain") { return "clubafricain" }
    if ($clean -match "esperance.*zarzis|eszarzis") { return "zarzis" }
    if ($clean -match "esperance") { return "esperance" }
    if ($clean -match "mazembe") { return "tpmazembe" }
    if ($clean -match "etoile.*sahel") { return "ess" }
    if ($clean -match "youngafricans") { return "youngafricans" }
    if ($clean -match "sakiet") { return "sakiet" }
    if ($clean -match "benguerdane") { return "benguerdane" }
    if ($clean -match "bizertin") { return "bizertin" }
    if ($clean -match "stadetunisien") { return "stadetunisien" }
    if ($clean -match "djoliba") { return "djoliba" }
    if ($clean -match "zamalek") { return "zamalek" }
    if ($clean -match "metlaoui") { return "metlaoui" }
    if ($clean -match "hammamsousse") { return "hammamsousse" }
    if ($clean -match "hammamlif") { return "hammamlif" }
    if ($clean -match "usmalger") { return "usmalger" }
    if ($clean -match "marsa") { return "marsa" }
    if ($clean -match "ahlybenghazi") { return "ahlybenghazi" }
    if ($clean -match "monastir") { return "monastir" }
    if ($clean -match "sfaxien|cssfaxien") { return "css" }
    if ($clean -match "beja|olympiquebeja") { return "beja" }
    if ($clean -match "soliman") { return "soliman" }
    if ($clean -match "omrane") { return "omrane" }
    if ($clean -match "kairouan") { return "kairouan" }
    if ($clean -match "gabes") { return "gabes" }
    return $clean
}

function Normalize-MatchKey {
    param([string]$DateStr, [string]$HomeTeam, [string]$AwayTeam)
    $h = Normalize-TeamToken $HomeTeam
    $a = Normalize-TeamToken $AwayTeam
    return "$DateStr|$h|$a"
}

function Resolve-DisplayTeamName {
    param([string]$Name)
    $tok = Normalize-TeamToken $Name
    switch ($tok) {
        "clubafricain" { return "Club Africain" }
        "esperance" { return "Espérance de Tunis" }
        "tpmazembe" { return "TP Mazembe" }
        "ess" { return "Étoile du Sahel" }
        "youngafricans" { return "Young Africans SC" }
        "sakiet" { return "PS Sakiet Eddaïer" }
        "benguerdane" { return "US Ben Guerdane" }
        "zarzis" { return "ES Zarzis" }
        "bizertin" { return "CA Bizertin" }
        "stadetunisien" { return "Stade Tunisien" }
        "djoliba" { return "Djoliba AC" }
        "zamalek" { return "Zamalek SC" }
        "metlaoui" { return "ES Metlaoui" }
        default { return $Name }
    }
}

function Invoke-PublicJsonGet {
    param([string]$Url, [hashtable]$Headers = @{})
    try {
        $wc = New-Object System.Net.WebClient
        $wc.Encoding = [System.Text.Encoding]::UTF8
        $wc.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36")
        $wc.Headers.Add("Accept", "application/json")
        foreach ($k in $Headers.Keys) {
            $wc.Headers.Add($k, $Headers[$k])
        }
        $bytes = $wc.DownloadData($Url)
        $raw = [System.Text.Encoding]::UTF8.GetString($bytes)
        if ([string]::IsNullOrWhiteSpace($raw)) { return @{ ok = $false; data = $null; error = "Empty response" } }
        return @{ ok = $true; data = ($raw | ConvertFrom-Json); error = $null }
    } catch {
        return @{ ok = $false; data = $null; error = $_.Exception.Message }
    }
}

function Map-PosShort {
    param([string]$PosName)
    $p = ([string]$PosName).ToLowerInvariant()
    if ($p -match "goalkeeper|gardien|^g$|^gk$") { return "G" }
    if ($p -match "defender|defenseur|défenseur|^d$") { return "D" }
    if ($p -match "midfielder|milieu|^m$") { return "M" }
    if ($p -match "forward|attacker|striker|attaquant|^f$") { return "F" }
    return ""
}

# ==============================================================================
# SOURCE 1: SOFASCORE (Primary)
# ==============================================================================
function Get-SofascoreMatches {
    $result = @{
        available = $false
        error = $null
        byKey = @{}
    }

    $search = Invoke-PublicJsonGet -Url "https://api.sofascore.com/api/v1/search/all?q=Club+Africain" -Headers @{ "Referer" = "https://www.sofascore.com/" }
    if (-not $search.ok) {
        $result.error = $search.error
        return $result
    }

    $teamId = $null
    foreach ($r in @($search.data.results)) {
        if ($r.type -eq "team" -and $r.entity -and ($r.entity.name -match "Club Africain")) {
            $teamId = [int]$r.entity.id
            break
        }
    }
    if (-not $teamId) {
        $result.error = "Club Africain introuvable sur Sofascore"
        return $result
    }

    $evRes = Invoke-PublicJsonGet -Url "https://api.sofascore.com/api/v1/team/$teamId/events/last/0" -Headers @{ "Referer" = "https://www.sofascore.com/" }
    if (-not $evRes.ok -or -not $evRes.data.events) {
        $result.error = $evRes.error
        return $result
    }

    $result.available = $true
    foreach ($ev in @($evRes.data.events)) {
        if ($ev.status.type -ne "finished") { continue }
        $evId = [int]$ev.id
        $dt = ([DateTimeOffset]::FromUnixTimeSeconds([long]$ev.startTimestamp)).ToOffset([TimeSpan]::FromHours(1))
        $dateShort = $dt.ToString("yyyy-MM-dd")
        $homeTeam = Resolve-DisplayTeamName ([string]$ev.homeTeam.name)
        $awayTeam = Resolve-DisplayTeamName ([string]$ev.awayTeam.name)
        $key = Normalize-MatchKey -DateStr $dateShort -HomeTeam $homeTeam -AwayTeam $awayTeam

        $result.byKey[$key] = [PSCustomObject]@{
            sofascore_id = $evId
            date = $dateShort
            event_date = $dt.ToString("o")
            competition = [string]$ev.tournament.name
            round_label = if ($ev.roundInfo -and $ev.roundInfo.round) { "Round $($ev.roundInfo.round)" } else { "" }
            home_team = $homeTeam
            away_team = $awayTeam
            is_ca_home = ([int]$ev.homeTeam.id -eq $teamId)
            score = "$($ev.homeScore.current)–$($ev.awayScore.current)"
            score_ht = if ($null -ne $ev.homeScore.period1 -and $null -ne $ev.awayScore.period1) { "$($ev.homeScore.period1)–$($ev.awayScore.period1)" } else { $null }
            slug = [string]$ev.slug
            customId = [string]$ev.customId
        }
    }
    return $result
}

function Get-SofascoreMatchDetail {
    param($Meta)
    $evId = [int]$Meta.sofascore_id
    $homeTeam = $Meta.home_team
    $awayTeam = $Meta.away_team
    $headers = @{ "Referer" = "https://www.sofascore.com/" }

    $statsOut = [ordered]@{}
    $xgPair = $null
    $stRes = Invoke-PublicJsonGet -Url "https://api.sofascore.com/api/v1/event/$evId/statistics" -Headers $headers
    if ($stRes.ok -and $stRes.data.statistics) {
        $allPeriod = @($stRes.data.statistics | Where-Object { $_.period -eq "ALL" }) | Select-Object -First 1
        if ($allPeriod -and $allPeriod.groups) {
            $labelMap = @{
                "Ball possession" = "Possession"
                "Expected goals" = "Expected Goals (xG)"
                "Total shots" = "Tirs totaux"
                "Shots on target" = "Tirs cadrés"
                "Shots off target" = "Tirs non cadrés"
                "Blocked shots" = "Tirs contrés"
                "Big chances" = "Grosses occasions"
                "Corner kicks" = "Corners"
                "Offsides" = "Hors-jeu"
                "Fouls" = "Fautes"
                "Yellow cards" = "Cartons jaunes"
                "Red cards" = "Cartons rouges"
                "Goalkeeper saves" = "Arrêts des gardiens"
                "Passes" = "Passes"
                "Accurate passes" = "Passes réussies"
                "Free kicks" = "Coups francs"
                "Tackles" = "Tacles"
            }
            foreach ($grp in @($allPeriod.groups)) {
                foreach ($item in @($grp.statisticsItems)) {
                    $lbl = if ($labelMap.ContainsKey([string]$item.name)) { $labelMap[[string]$item.name] } else { [string]$item.name }
                    $statsOut[$lbl] = @([string]$item.home, [string]$item.away)
                    if ([string]$item.name -eq "Expected goals" -and $null -ne $item.homeValue -and $null -ne $item.awayValue) {
                        $xgPair = @([Math]::Round([double]$item.homeValue, 2), [Math]::Round([double]$item.awayValue, 2))
                    }
                }
            }
        }
    }

    $eventsList = New-Object System.Collections.Generic.List[string]
    $scorersList = New-Object System.Collections.Generic.List[string]
    $incRes = Invoke-PublicJsonGet -Url "https://api.sofascore.com/api/v1/event/$evId/incidents" -Headers $headers
    if ($incRes.ok -and $incRes.data.incidents) {
        $sortedInc = @($incRes.data.incidents | Sort-Object @{Expression={ if ($null -ne $_.time) { [int]$_.time } else { 0 } }})
        foreach ($inc in $sortedInc) {
            $min = if ($null -ne $inc.addedTime -and [int]$inc.addedTime -gt 0) { "$($inc.time)+$($inc.addedTime)'" } else { "$($inc.time)'" }
            $teamLbl = if ($inc.isHome -eq $true) { $homeTeam } elseif ($inc.isHome -eq $false) { $awayTeam } else { "" }
            switch ([string]$inc.incidentType) {
                "goal" {
                    $pName = if ($inc.player) { [string]$inc.player.name } else { "Inconnu" }
                    $assist = if ($inc.assist1) { ", passe de $($inc.assist1.name)" } else { "" }
                    $eventsList.Add("$min — But de $pName$assist ($teamLbl)")
                    $scorersList.Add("$pName ($min)")
                }
                "card" {
                    $pName = if ($inc.player) { [string]$inc.player.name } else { "Joueur" }
                    $cLbl = if ($inc.incidentClass -eq "red") { "Carton rouge" } else { "Carton jaune" }
                    $eventsList.Add("$min — $cLbl : $pName ($teamLbl)")
                }
                "substitution" {
                    $pin = if ($inc.playerIn) { [string]$inc.playerIn.name } else { "?" }
                    $pout = if ($inc.playerOut) { [string]$inc.playerOut.name } else { "?" }
                    $eventsList.Add("$min — $pin remplace $pout ($teamLbl)")
                }
            }
        }
    }

    $luObj = $null
    $pStatsOut = New-Object System.Collections.Generic.List[object]
    $luRes = Invoke-PublicJsonGet -Url "https://api.sofascore.com/api/v1/event/$evId/lineups" -Headers $headers
    if ($luRes.ok -and $luRes.data) {
        $sidesObj = [ordered]@{}
        foreach ($side in @("home", "away")) {
            $sData = $luRes.data.$side
            if (-not $sData -or -not $sData.players) { continue }
            $tLbl = if ($side -eq "home") { $homeTeam } else { $awayTeam }
            $starters = @()
            $subs = @()
            foreach ($entry in @($sData.players)) {
                $pl = $entry.player
                if (-not $pl) { continue }
                $isSub = [bool]$entry.substitute
                $posShort = Map-PosShort ([string]$entry.position)
                $chip = [PSCustomObject]@{
                    id = [int]$pl.id
                    name = [string]$pl.name
                    position = $posShort
                    jersey_number = $entry.shirtNumber
                    captain = [bool]$entry.captain
                }
                if ($isSub) { $subs += $chip } else { $starters += $chip }

                $st = $entry.statistics
                $mins = if ($st -and $null -ne $st.minutesPlayed) { [int]$st.minutesPlayed } else { 0 }
                $rawRat = if ($st -and $null -ne $st.rating) { [double]$st.rating } else { $null }
                if ($null -eq $rawRat -and $mins -eq 0) { continue }
                $ratStr = if ($null -ne $rawRat) { ([Math]::Round($rawRat, 1)).ToString("0.0", [System.Globalization.CultureInfo]::InvariantCulture) } else { $null }
                $pStatsOut.Add([PSCustomObject]@{
                    player_id = [int]$pl.id
                    team = $tLbl
                    name = [string]$pl.name
                    position = $posShort
                    jersey_number = $entry.shirtNumber
                    captain = [bool]$entry.captain
                    is_starter = (-not $isSub)
                    minutes_played = $mins
                    rating = $ratStr
                    rating_num = $rawRat
                    rating_source = if ($null -ne $rawRat) { "Sofascore" } else { $null }
                    goals = if ($st -and $null -ne $st.goals) { [int]$st.goals } else { 0 }
                    assists = if ($st -and $null -ne $st.goalAssist) { [int]$st.goalAssist } else { 0 }
                    shots = if ($st -and $null -ne $st.totalShots) { [int]$st.totalShots } else { 0 }
                    shots_on_target = if ($st -and $null -ne $st.onTargetScoringAttempt) { [int]$st.onTargetScoringAttempt } else { 0 }
                    key_pass = if ($st -and $null -ne $st.keyPass) { [int]$st.keyPass } else { 0 }
                    accurate_pass = if ($st -and $null -ne $st.accuratePass) { [int]$st.accuratePass } else { 0 }
                    total_pass = if ($st -and $null -ne $st.totalPass) { [int]$st.totalPass } else { 0 }
                    saves = if ($st -and $null -ne $st.saves) { [int]$st.saves } else { 0 }
                    yellow_card = 0
                    red_card = 0
                })
            }
            $sidesObj[$side] = [PSCustomObject]@{
                team = $tLbl
                formation = [string]$sData.formation
                starters = $starters
                substitutes = $subs
            }
        }
        if ($sidesObj.Count -gt 0) { $luObj = [PSCustomObject]$sidesObj }
    }

    $sofaUrl = if ($Meta.slug -and $Meta.customId) { "https://www.sofascore.com/football/match/$($Meta.slug)/$($Meta.customId)#id:$evId" } else { "https://www.sofascore.com/" }
    return [PSCustomObject]@{
        source = "Sofascore"
        url = $sofaUrl
        xg = $xgPair
        stats = $statsOut
        events = $eventsList.ToArray()
        scorer = ($scorersList -join ", ")
        lineups = $luObj
        player_stats = $pStatsOut.ToArray()
    }
}

# ==============================================================================
# SOURCE 2: 365SCORES (Fallback #1 when Sofascore unavailable / missing)
# ==============================================================================
function Get-365ScoresCatalog {
    param([int]$CompetitorId = 8239)
    $byKey = @{}
    $url = "https://webws.365scores.com/web/games/results/?appTypeId=5&langId=1&timezoneName=Africa/Tunis&competitors=$CompetitorId"
    $pages = 0
    while ($url -and $pages -lt 2) {
        $pages++
        $res = Invoke-PublicJsonGet -Url $url
        if (-not $res.ok -or -not $res.data.games) { break }
        foreach ($g in @($res.data.games)) {
            if ($g.statusText -ne "Ended") { continue }
            if ($null -eq $g.homeCompetitor.score -or [double]$g.homeCompetitor.score -lt 0 -or $null -eq $g.awayCompetitor.score -or [double]$g.awayCompetitor.score -lt 0) { continue }
            $dtStr = [string]$g.startTime
            $dateShort = if ($dtStr.Length -ge 10) { $dtStr.Substring(0, 10) } else { "" }
            $homeTeam = Resolve-DisplayTeamName ([string]$g.homeCompetitor.name)
            $awayTeam = Resolve-DisplayTeamName ([string]$g.awayCompetitor.name)
            $key = Normalize-MatchKey -DateStr $dateShort -HomeTeam $homeTeam -AwayTeam $awayTeam
            if (-not $byKey.ContainsKey($key)) {
                $hSc = if ($null -ne $g.homeCompetitor.score -and [double]$g.homeCompetitor.score -ge 0) { [int]$g.homeCompetitor.score } else { 0 }
                $aSc = if ($null -ne $g.awayCompetitor.score -and [double]$g.awayCompetitor.score -ge 0) { [int]$g.awayCompetitor.score } else { 0 }
                $compName = [string]$g.competitionDisplayName
                if ($compName -match "Ligue 1|Ligue I|Tunisia.*1") { $compName = "Ligue 1 tunisienne" }
                elseif ($compName -match "CAF Champions League") { $compName = "Ligue des champions de la CAF" }
                elseif ($compName -match "Tunisia Cup|Coupe") { $compName = "Coupe de Tunisie" }

                $byKey[$key] = [PSCustomObject]@{
                    game_id = [int]$g.id
                    date = $dateShort
                    event_date = $dtStr
                    competition = $compName
                    round_label = if ($g.roundNum) { "Journée $($g.roundNum)" } else { "" }
                    home_team = $homeTeam
                    away_team = $awayTeam
                    is_ca_home = ([int]$g.homeCompetitor.id -eq $CompetitorId)
                    home_comp_id = [int]$g.homeCompetitor.id
                    away_comp_id = [int]$g.awayCompetitor.id
                    score = "$hSc–$aSc"
                    has_stats = [bool]$g.hasStats
                    has_lineups = [bool]$g.hasLineups
                }
            }
        }
        $prev = $res.data.paging.previousPage
        if ($prev) {
            if ($prev -match "^http") { $url = $prev } else { $url = "https://webws.365scores.com$prev" }
        } else {
            $url = $null
        }
    }
    return $byKey
}

function Parse-365MemberStat {
    param($StatsArr, [string]$StatName)
    foreach ($s in @($StatsArr)) {
        if ([string]$s.name -eq $StatName) { return [string]$s.value }
    }
    return $null
}

function Get-365ScoresMatchDetail {
    param($Meta)
    $gid = [int]$Meta.game_id
    $homeTeam = $Meta.home_team
    $awayTeam = $Meta.away_team
    $homeCompId = [int]$Meta.home_comp_id
    $awayCompId = [int]$Meta.away_comp_id

    $gameRes = Invoke-PublicJsonGet -Url "https://webws.365scores.com/web/game/?appTypeId=5&langId=1&gameId=$gid"
    $g = if ($gameRes.ok) { $gameRes.data.game } else { $null }
    if (-not $g) { return $null }

    # 1. Team Statistics
    $statsOut = [ordered]@{}
    $xgPair = $null
    $stRes = Invoke-PublicJsonGet -Url "https://webws.365scores.com/web/game/stats/?appTypeId=5&langId=1&games=$gid"
    if ($stRes.ok -and $stRes.data.statistics) {
        $labelMap = @{
            "Possession" = "Possession"
            "Expected Goals" = "Expected Goals (xG)"
            "Total Shots" = "Tirs totaux"
            "Shots On Target" = "Tirs cadrés"
            "Shots Off Target" = "Tirs non cadrés"
            "Shots Blocked" = "Tirs contrés"
            "Big Chances Created" = "Grosses occasions"
            "Corners" = "Corners"
            "Offsides" = "Hors-jeu"
            "Fouls" = "Fautes"
            "Yellow Cards" = "Cartons jaunes"
            "Red Cards" = "Cartons rouges"
            "Goalkeeper Saves" = "Arrêts des gardiens"
            "Passes Completed" = "Passes réussies"
            "Free Kicks" = "Coups francs"
            "Attacks" = "Attaques"
            "Hit Woodwork" = "Poteaux / barres"
        }
        $grouped = [ordered]@{}
        foreach ($item in @($stRes.data.statistics)) {
            $rawName = [string]$item.name
            if (-not $labelMap.ContainsKey($rawName)) { continue }
            $lbl = $labelMap[$rawName]
            if (-not $grouped.Contains($lbl)) {
                $grouped[$lbl] = @{ home = $null; away = $null }
            }
            if ([int]$item.competitorId -eq $homeCompId) {
                $grouped[$lbl].home = [string]$item.value
            } elseif ([int]$item.competitorId -eq $awayCompId) {
                $grouped[$lbl].away = [string]$item.value
            }
        }
        foreach ($lbl in $grouped.Keys) {
            $hv = $grouped[$lbl].home
            $av = $grouped[$lbl].away
            if ($null -ne $hv -and $null -ne $av) {
                $statsOut[$lbl] = @($hv, $av)
                if ($lbl -eq "Expected Goals (xG)") {
                    try {
                        $xgPair = @([Math]::Round([double]$hv, 2), [Math]::Round([double]$av, 2))
                    } catch {}
                }
            }
        }
    }

    # 2. Member lookup table
    $memberMap = @{}
    foreach ($mb in @($g.members)) {
        $memberMap[[int]$mb.id] = $mb
    }

    # 3. Events
    $eventsList = New-Object System.Collections.Generic.List[string]
    $scorersList = New-Object System.Collections.Generic.List[string]
    $sortedEvents = @($g.events | Sort-Object @{Expression={ if ($null -ne $_.gameTime) { [double]$_.gameTime } else { 0 } }}, @{Expression={ if ($null -ne $_.order) { [int]$_.order } else { 0 } }})
    foreach ($ev in $sortedEvents) {
        $min = if ($ev.gameTimeDisplay) { [string]$ev.gameTimeDisplay } elseif ($null -ne $ev.gameTime) { "$([int]$ev.gameTime)'" } else { "?" }
        $tLbl = if ([int]$ev.competitorId -eq $homeCompId) { $homeTeam } elseif ([int]$ev.competitorId -eq $awayCompId) { $awayTeam } else { "" }
        $pInfo = if ($ev.playerId -and $memberMap.ContainsKey([int]$ev.playerId)) { $memberMap[[int]$ev.playerId] } else { $null }
        $pName = if ($pInfo) { [string]$pInfo.name } else { "Joueur" }
        $etype = [string]$ev.eventType.name
        $subType = [string]$ev.eventType.subTypeName

        if ($etype -eq "Goal") {
            $tag = if ($subType -match "Penalty") { " (Pén.)" } elseif ($subType -match "Own") { " (CSC)" } else { "" }
            $eventsList.Add("$min — But de $pName$tag ($tLbl)")
            $scorersList.Add("$pName ($min)")
        } elseif ($etype -eq "Yellow Card") {
            $eventsList.Add("$min — Carton jaune : $pName ($tLbl)")
        } elseif ($etype -eq "Red Card" -or $etype -eq "Second Yellow") {
            $cLbl = if ($etype -eq "Second Yellow") { "2e carton jaune (expulsion)" } else { "Carton rouge" }
            $eventsList.Add("$min — $cLbl : $pName ($tLbl)")
        } elseif ($etype -eq "Substitution") {
            $outId = if ($ev.extraPlayers -and @($ev.extraPlayers).Count -gt 0) { [int]$ev.extraPlayers[0] } else { 0 }
            $outName = if ($outId -gt 0 -and $memberMap.ContainsKey($outId)) { [string]$memberMap[$outId].name } else { "?" }
            $eventsList.Add("$min — $pName remplace $outName ($tLbl)")
        } elseif ($etype -eq "Woodwork") {
            $eventsList.Add("$min — Tir sur le montant : $pName ($tLbl)")
        }
    }

    # 4. Lineups & Player Stats / Ratings
    $sidesObj = [ordered]@{}
    $pStatsOut = New-Object System.Collections.Generic.List[object]
    foreach ($sidePair in @(
        @{ side = "home"; comp = $g.homeCompetitor; team = $homeTeam },
        @{ side = "away"; comp = $g.awayCompetitor; team = $awayTeam }
    )) {
        $comp = $sidePair.comp
        $tLbl = $sidePair.team
        if (-not $comp -or -not $comp.lineups -or -not $comp.lineups.members) { continue }

        $starters = @()
        $subs = @()
        foreach ($lm in @($comp.lineups.members)) {
            $plId = [int]$lm.id
            $mb = if ($memberMap.ContainsKey($plId)) { $memberMap[$plId] } else { $null }
            $pName = if ($mb -and $mb.name) { [string]$mb.name } else { "Joueur #$plId" }
            $jersey = if ($mb -and $null -ne $mb.jerseyNumber) { [int]$mb.jerseyNumber } else { $null }
            $posShort = Map-PosShort ([string]$lm.position.name)
            $isStarter = ([string]$lm.statusText -eq "Starting" -or [int]$lm.status -eq 1)

            $chip = [PSCustomObject]@{
                id = $plId
                name = $pName
                position = $posShort
                jersey_number = $jersey
                captain = $false
            }
            if ($isStarter) { $starters += $chip } else { $subs += $chip }

            $minRaw = Parse-365MemberStat -StatsArr $lm.stats -StatName "Minutes"
            $mins = if ($minRaw -match "(\d+)") { [int]$Matches[1] } elseif ($isStarter) { 90 } else { 0 }
            $rawRank = if ($null -ne $lm.ranking -and [double]$lm.ranking -gt 0) { [double]$lm.ranking } else { $null }

            if (-not $isStarter -and $mins -eq 0 -and $null -eq $rawRank) { continue }

            $goalsVal = Parse-365MemberStat -StatsArr $lm.stats -StatName "Goals"
            $assistsVal = Parse-365MemberStat -StatsArr $lm.stats -StatName "Assists"
            $shotsVal = Parse-365MemberStat -StatsArr $lm.stats -StatName "Total Shots"
            $sotVal = Parse-365MemberStat -StatsArr $lm.stats -StatName "Shots On Target"
            $kpVal = Parse-365MemberStat -StatsArr $lm.stats -StatName "Key Passes"
            $savesVal = Parse-365MemberStat -StatsArr $lm.stats -StatName "Goalkeeper Saves"
            $passRaw = Parse-365MemberStat -StatsArr $lm.stats -StatName "Passes Completed"

            $accPass = 0; $totPass = 0
            if ($passRaw -match "(\d+)/(\d+)") {
                $accPass = [int]$Matches[1]
                $totPass = [int]$Matches[2]
            }

            $ratStr = if ($null -ne $rawRank) { ([Math]::Round($rawRank, 1)).ToString("0.0", [System.Globalization.CultureInfo]::InvariantCulture) } else { $null }
            $pStatsOut.Add([PSCustomObject]@{
                player_id = $plId
                team = $tLbl
                name = $pName
                position = $posShort
                jersey_number = $jersey
                captain = $false
                is_starter = $isStarter
                minutes_played = $mins
                rating = $ratStr
                rating_num = $rawRank
                rating_source = if ($null -ne $rawRank) { "365Scores" } else { $null }
                goals = if ($goalsVal -match "^\d+$") { [int]$goalsVal } else { 0 }
                assists = if ($assistsVal -match "^\d+$") { [int]$assistsVal } else { 0 }
                shots = if ($shotsVal -match "^\d+$") { [int]$shotsVal } else { 0 }
                shots_on_target = if ($sotVal -match "^\d+$") { [int]$sotVal } else { 0 }
                key_pass = if ($kpVal -match "^\d+$") { [int]$kpVal } else { 0 }
                accurate_pass = $accPass
                total_pass = $totPass
                saves = if ($savesVal -match "^\d+$") { [int]$savesVal } else { 0 }
                yellow_card = 0
                red_card = 0
            })
        }

        $sidesObj[$sidePair.side] = [PSCustomObject]@{
            team = $tLbl
            formation = [string]$comp.lineups.formation
            starters = $starters
            substitutes = $subs
        }
    }

    $venueName = if ($g.venue -and $g.venue.name) { [string]$g.venue.name } else { $null }
    $scoreHt = $null
    if ($g.stages) {
        $htStage = @($g.stages | Where-Object { $_.shortName -eq "HT" -or $_.name -match "1st Half" }) | Select-Object -First 1
        if ($htStage -and $null -ne $htStage.homeCompetitorScore -and $null -ne $htStage.awayCompetitorScore) {
            $scoreHt = "$([int]$htStage.homeCompetitorScore)–$([int]$htStage.awayCompetitorScore)"
        }
    }

    return [PSCustomObject]@{
        source = "365Scores"
        url = "https://www.365scores.com/football/match/$gid"
        venue = $venueName
        score_ht = $scoreHt
        xg = $xgPair
        stats = $statsOut
        events = $eventsList.ToArray()
        scorer = ($scorersList -join ", ")
        lineups = if ($sidesObj.Count -gt 0) { [PSCustomObject]$sidesObj } else { $null }
        player_stats = $pStatsOut.ToArray()
    }
}
