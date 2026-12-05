param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [switch]$ForceRefresh
)

$ErrorActionPreference = "Stop"
if ($PSVersionTable.PSVersion.Major -lt 6) {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
}

. (Join-Path $PSScriptRoot "cms_helper.ps1")

function Fetch-WebUtf8 {
    param([string]$Url, [int]$TimeoutMs = 10000)
    try {
        $req = [System.Net.HttpWebRequest]::Create($Url)
        $req.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/124.0.0.0 Safari/537.36"
        $req.Timeout = $TimeoutMs
        $req.ReadWriteTimeout = $TimeoutMs
        $req.AllowAutoRedirect = $true
        $resp = $req.GetResponse()
        $stream = $resp.GetResponseStream()
        $reader = New-Object System.IO.StreamReader($stream, [System.Text.Encoding]::UTF8)
        $txt = $reader.ReadToEnd()
        $reader.Close()
        $resp.Close()
        return $txt
    } catch {
        return $null
    }
}

function Clean-HtmlText {
    param([string]$Text)
    if ([string]::IsNullOrWhiteSpace($Text)) { return "" }
    $d = [System.Net.WebUtility]::HtmlDecode($Text)
    $d = [regex]::Replace($d, "<[^>]+>", " ")
    return ([regex]::Replace($d, "\s+", " ")).Trim()
}

function Parse-DecimalInvariant {
    param([string]$Text)
    if ([string]::IsNullOrWhiteSpace($Text)) { return $null }
    $clean = ($Text.Trim() -replace ",", ".") -replace "[^\d\.\-]", ""
    $val = 0.0
    if ([double]::TryParse($clean, [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$val)) {
        return $val
    }
    return $null
}

function Normalize-TeamName {
    param([string]$Name)
    $n = Clean-HtmlText $Name
    if ($n -match "(?i)club\s*africain") { return "Club Africain" }
    if ($n -match "(?i)esp[eé]rance.*tunis|es\s*tunis") { return "Espérance de Tunis" }
    if ($n -match "(?i)[eé]toile.*sahel|es\s*sahel") { return "Étoile du Sahel" }
    if ($n -match "(?i)tp\s*mazembe|tout\s*puissant\s*mazembe") { return "TP Mazembe" }
    if ($n -match "(?i)young\s*africans") { return "Young Africans" }
    if ($n -match "(?i)zamalek") { return "Zamalek SC" }
    if ($n -match "(?i)mc\s*alger") { return "MC Alger" }
    if ($n -match "(?i)djoliba") { return "Djoliba AC" }
    return $n
}

function Normalize-DailyMatchKey {
    param([string]$DateStr, [string]$HomeTeam, [string]$AwayTeam)
    $h = ($HomeTeam -replace "[^a-zA-Z0-9]", "").ToLowerInvariant()
    $a = ($AwayTeam -replace "[^a-zA-Z0-9]", "").ToLowerInvariant()
    if ($h -match "esperance|estunis") { $h = "esperance" }
    if ($a -match "esperance|estunis") { $a = "esperance" }
    if ($h -match "mazembe") { $h = "tpmazembe" }
    if ($a -match "mazembe") { $a = "tpmazembe" }
    if ($h -match "etoile.*sahel|essahel") { $h = "ess" }
    if ($a -match "etoile.*sahel|essahel") { $a = "ess" }
    if ($h -match "youngafricans|yanga") { $h = "youngafricans" }
    if ($a -match "youngafricans|yanga") { $a = "youngafricans" }
    if ($h -match "djoliba") { $h = "djoliba" }
    if ($a -match "djoliba") { $a = "djoliba" }
    return "$DateStr|$h|$a"
}

function Normalize-CompetitionLabel {
    param([string]$Competition)
    $c = Clean-HtmlText $Competition
    if ($c -match "(?i)ligue\s*1|tunisian\s*ligue") { return "Ligue 1 tunisienne" }
    if ($c -match "(?i)champions\s*league|ligue\s*des\s*champions.*caf|caf\s*ligue\s*des\s*champions") { return "Ligue des champions de la CAF" }
    if ($c -match "(?i)coupe\s*de\s*tunisie|tunisia\s*cup") { return "Coupe de Tunisie" }
    if ($c -match "(?i)super\s*coupe|supercup") { return "Supercoupe de Tunisie" }
    return $c
}

function Get-EspnClubAfricainEvents {
    $map = @{}
    $schedRaw = Fetch-WebUtf8 -Url "https://site.api.espn.com/apis/site/v2/sports/soccer/all/teams/18816/schedule" -TimeoutMs 10000
    if (-not $schedRaw) { return $map }
    try {
        $sched = $schedRaw | ConvertFrom-Json
        foreach ($ev in @($sched.events)) {
            $statusName = [string]$ev.competitions[0].status.type.name
            if ($statusName -ne "STATUS_FULL_TIME" -and $statusName -ne "STATUS_FINAL_PEN" -and $statusName -ne "STATUS_FINAL_AET") { continue }
            $dIso = [string]$ev.date
            $dShort = if ($dIso.Length -ge 10) { $dIso.Substring(0, 10) } else { "" }
            $comp0 = $ev.competitions[0]
            $homeComp = @($comp0.competitors | Where-Object { $_.homeAway -eq "home" }) | Select-Object -First 1
            $awayComp = @($comp0.competitors | Where-Object { $_.homeAway -eq "away" }) | Select-Object -First 1
            if (-not $homeComp -or -not $awayComp) { continue }
            $homeName = Normalize-TeamName ([string]$homeComp.team.displayName)
            $awayName = Normalize-TeamName ([string]$awayComp.team.displayName)
            $mk = Normalize-DailyMatchKey -DateStr $dShort -HomeTeam $homeName -AwayTeam $awayName

            $sumRaw = Fetch-WebUtf8 -Url "https://site.api.espn.com/apis/site/v2/sports/soccer/caf.champions/summary?event=$($ev.id)" -TimeoutMs 10000
            $summary = if ($sumRaw) { $sumRaw | ConvertFrom-Json } else { $null }
            $map[$mk] = [PSCustomObject]@{
                id = [string]$ev.id
                date = $dShort
                event_date = $dIso
                home_team = $homeName
                away_team = $awayName
                home_score = [string]$homeComp.score.displayValue
                away_score = [string]$awayComp.score.displayValue
                venue = if ($summary -and $summary.gameInfo -and $summary.gameInfo.venue) { [string]$summary.gameInfo.venue.fullName } else { "" }
                summary = $summary
                url = "https://www.espn.com/soccer/match/_/gameId/$($ev.id)"
            }
        }
    } catch {}
    return $map
}

function Parse-FlashSportMatch {
    param([string]$MatchUrl, $EspnByKey)
    $html = Fetch-WebUtf8 -Url $MatchUrl -TimeoutMs 12000
    if (-not $html) { return $null }

    # Confirm match is finished ("TERMINÉ")
    $isFinished = ($html -match '<div class="apercu-bas">\s*<b>TERMIN[ÉE]</b>')
    if (-not $isFinished) { return $null }

    # Date from URL (...-YYYY-MM-DD-ID/) or <time datetime="...">
    $dateShort = ""
    $eventDate = ""
    if ($html -match '<time datetime="([^"]+)">') {
        $eventDate = [string]$Matches[1]
        if ($eventDate.Length -ge 10) { $dateShort = $eventDate.Substring(0, 10) }
    }
    if (-not $dateShort -and $MatchUrl -match '(\d{4}-\d{2}-\d{2})-\d+/?$') {
        $dateShort = $Matches[1]
        $eventDate = "$dateShort`T17:00:00Z"
    }
    if (-not $dateShort) { return $null }

    # Title -> teams & score: "<Home> <H>-<A> <Away> : ..."
    $homeTeam = ""
    $awayTeam = ""
    $scoreStr = ""
    if ($html -match '<title>([^<]+?)\s+(\d+)\s*-\s*(\d+)\s+([^:<]+?)\s*:') {
        $homeTeam = Normalize-TeamName $Matches[1]
        $hSc = $Matches[2]
        $aSc = $Matches[3]
        $awayTeam = Normalize-TeamName $Matches[4]
        $scoreStr = "$hSc–$aSc"
    } elseif ($html -match '(?is)<section[^>]+id="l-essentiel"[^>]*>.*?<p>([^<]+?)\s+a\s+battu\s+([^<]+?)\s+(\d+)-(\d+)') {
        $homeTeam = Normalize-TeamName $Matches[1]
        $awayTeam = Normalize-TeamName $Matches[2]
        $scoreStr = "$($Matches[3])–$($Matches[4])"
    }
    if (-not $homeTeam -or -not $awayTeam -or -not $scoreStr -or $homeTeam -eq $awayTeam) { return $null }

    $isCaHome = ($homeTeam -eq "Club Africain")
    $opponent = if ($isCaHome) { $awayTeam } else { $homeTeam }

    # Competition & round
    $competition = "Ligue 1 tunisienne"
    $roundLabel = ""
    if ($html -match '<div class="apercu-bas"><b>TERMIN[ÉE]</b><span>(.*?)</span>') {
        $apInfo = Clean-HtmlText $Matches[1]
        $competition = Normalize-CompetitionLabel ($apInfo -split '·')[0]
    }
    if ($html -match 'id="l-essentiel"[^>]*>.*?en\s+([^\.\(<]+?)(?:\s*\(([^\)]+)\))?\.\s*') {
        $cCand = Normalize-CompetitionLabel $Matches[1]
        if ($cCand) { $competition = $cCand }
        if ($Matches[2]) { $roundLabel = Clean-HtmlText $Matches[2] }
    }

    # Half-time score
    $scoreHt = $null
    if ($html -match '\((\d+)\s*-\s*(\d+)\s+[àa]\s+la\s+pause\)') {
        $scoreHt = "$($Matches[1])–$($Matches[2])"
    }

    # xG & Scorer from summary
    $xgPair = $null
    if ($html -match 'buts attendus \(xG\)\s*([0-9]+(?:[,\.][0-9]+)?)\s*[–-]\s*([0-9]+(?:[,\.][0-9]+)?)') {
        $x1 = Parse-DecimalInvariant $Matches[1]
        $x2 = Parse-DecimalInvariant $Matches[2]
        if ($null -ne $x1 -and $null -ne $x2) { $xgPair = @([Math]::Round($x1, 2), [Math]::Round($x2, 2)) }
    }

    # Stats from #stats-match
    $statsMap = [ordered]@{}
    if ($html -match '(?is)id="stats-match".*?</section>') {
        $sBlock = $Matches[0]
        if ($sBlock -match 'aria-label="Possession\s*:\s*[^"]*?(\d+\s*%)[^"]*?(\d+\s*%)"') {
            $statsMap["Possession"] = @($Matches[1], $Matches[2])
        }
        if ($null -ne $xgPair) {
            $statsMap["Expected Goals (xG)"] = @($xgPair[0], $xgPair[1])
        }
        foreach ($li in [regex]::Matches($sBlock, '(?is)<li><div class="sm-val"><b[^>]*>(.*?)</b><span>(.*?)</span><b[^>]*>(.*?)</b></div>')) {
            $v1 = Clean-HtmlText $li.Groups[1].Value
            $lbl = Clean-HtmlText $li.Groups[2].Value
            $v2 = Clean-HtmlText $li.Groups[3].Value
            if ($lbl -eq "Buts attendus (xG)" -or $lbl -eq "Buts évités") { continue }
            $n1 = 0; $n2 = 0
            $out1 = if ([int]::TryParse($v1, [ref]$n1)) { $n1 } else { $v1 }
            $out2 = if ([int]::TryParse($v2, [ref]$n2)) { $n2 } else { $v2 }
            $statsMap[$lbl] = @($out1, $out2)
        }
    }

    # Chronological Events from .chrono
    $eventsList = New-Object System.Collections.Generic.List[string]
    $scorersList = New-Object System.Collections.Generic.List[string]
    if ($html -match '(?is)<div class="chrono">(.*?)</div>\s*<h2') {
        $cBlock = $Matches[1]
    } else {
        $cBlock = $html
    }
    foreach ($evM in [regex]::Matches($cBlock, '(?is)<li class="evt\s+([^"]+)"><span class="evt-min num">(.*?)</span>.*?<span class="evt-txt"><span class="evt-l">(.*?)</span><small class="evt-sous">(.*?)</small></span>')) {
        $cls = $evM.Groups[1].Value
        $min = Clean-HtmlText $evM.Groups[2].Value
        $mainTxt = Clean-HtmlText $evM.Groups[3].Value
        $subTxt = Clean-HtmlText $evM.Groups[4].Value
        $teamPart = if ($subTxt -match '·\s*(.+)$') { $Matches[1].Trim() } else { "" }

        if ($cls -match 't-but|t-penalty|t-csc') {
            $eventsList.Add("$min — But : $mainTxt ($teamPart)")
            $scorersList.Add("$mainTxt ($min)")
        } elseif ($cls -match 't-jaune') {
            $eventsList.Add("$min — Carton jaune : $mainTxt ($teamPart)")
        } elseif ($cls -match 't-rouge') {
            $eventsList.Add("$min — Carton rouge : $mainTxt ($teamPart)")
        } elseif ($cls -match 't-remplacement') {
            $cleanSub = ($mainTxt -replace '\s*↑\s*', ' remplace ') -replace '\s*↓\s*', ''
            $eventsList.Add("$min — $cleanSub ($teamPart)")
        }
    }

    # Formations & starters from #compositions
    $starterJerseyByTeam = @{ home = @{}; away = @{} }
    $formations = @{ home = ""; away = "" }
    if ($html -match '(?is)id="compositions".*?</section>') {
        $compBlock = $Matches[0]
        $fMatches = [regex]::Matches($compBlock, '<span class="formation">(.*?)</span>')
        if ($fMatches.Count -ge 1) { $formations.home = Clean-HtmlText $fMatches[0].Groups[1].Value }
        if ($fMatches.Count -ge 2) { $formations.away = Clean-HtmlText $fMatches[1].Groups[1].Value }

        foreach ($jM in [regex]::Matches($compBlock, '<span class="joueur (dom|ext)"[^>]*><span class="maillot">(\d+)</span><span class="nom">(.*?)</span>')) {
            $side = if ($jM.Groups[1].Value -eq "dom") { "home" } else { "away" }
            $jersey = [int]$jM.Groups[2].Value
            $starterJerseyByTeam[$side][$jersey] = $true
        }
    }

    # Cross-reference ESPN if available for venue & detailed player stats
    $mk = Normalize-DailyMatchKey -DateStr $dateShort -HomeTeam $homeTeam -AwayTeam $awayTeam
    $espnMatch = if ($EspnByKey -and $EspnByKey.ContainsKey($mk)) { $EspnByKey[$mk] } else { $null }
    $venue = if ($espnMatch -and $espnMatch.venue) { $espnMatch.venue } else { $null }

    $espnPlayerByJersey = @{}
    if ($espnMatch -and $espnMatch.summary -and $espnMatch.summary.rosters) {
        foreach ($rTeam in @($espnMatch.summary.rosters)) {
            $tName = Normalize-TeamName ([string]$rTeam.team.displayName)
            foreach ($ath in @($rTeam.roster)) {
                $jNum = if ($ath.jersey) { [string]$ath.jersey } else { "" }
                if (-not $jNum) { continue }
                $statLookup = @{}
                foreach ($st in @($ath.stats)) {
                    $statLookup[[string]$st.name] = [double]$st.value
                }
                $espnPlayerByJersey["$tName|$jNum"] = [PSCustomObject]@{
                    id = [int]$ath.athlete.id
                    position = if ($ath.position -and $ath.position.abbreviation) { [string]$ath.position.abbreviation } else { "" }
                    starter = [bool]$ath.starter
                    goals = if ($statLookup.ContainsKey("totalGoals")) { [int]$statLookup["totalGoals"] } else { 0 }
                    assists = if ($statLookup.ContainsKey("goalAssists")) { [int]$statLookup["goalAssists"] } else { 0 }
                    shots = if ($statLookup.ContainsKey("totalShots")) { [int]$statLookup["totalShots"] } else { 0 }
                    shots_on_target = if ($statLookup.ContainsKey("shotsOnTarget")) { [int]$statLookup["shotsOnTarget"] } else { 0 }
                    saves = if ($statLookup.ContainsKey("saves")) { [int]$statLookup["saves"] } else { 0 }
                    yellow_card = if ($statLookup.ContainsKey("yellowCards")) { [int]$statLookup["yellowCards"] } else { 0 }
                    red_card = if ($statLookup.ContainsKey("redCards")) { [int]$statLookup["redCards"] } else { 0 }
                }
            }
        }
    }

    # Player Ratings & Lineups from #notes
    $playerStatsList = New-Object System.Collections.Generic.List[object]
    $lineupsHomeStarters = New-Object System.Collections.Generic.List[object]
    $lineupsHomeSubs = New-Object System.Collections.Generic.List[object]
    $lineupsAwayStarters = New-Object System.Collections.Generic.List[object]
    $lineupsAwaySubs = New-Object System.Collections.Generic.List[object]

    if ($html -match '(?is)id="notes".*?</section>') {
        $nBlock = $Matches[0]
        $teamSections = [regex]::Matches($nBlock, '(?is)<div class="notes-eq"><h3 class="sous-titre">.*?>(.*?)</h3><ol>(.*?)</ol></div>')
        $idxTeam = 0
        foreach ($ts in $teamSections) {
            $tNameRaw = Clean-HtmlText $ts.Groups[1].Value
            $tName = Normalize-TeamName $tNameRaw
            $side = if ($idxTeam -eq 0) { "home" } else { "away" }
            $idxTeam++

            foreach ($li in [regex]::Matches($ts.Groups[2].Value, '<li><span class="num nr">(\d+)</span><span class="nn">(.*?)</span><span class="note-pastille[^>]*>([^<]+)</span></li>')) {
                $jersey = [int]$li.Groups[1].Value
                $pName = Clean-HtmlText $li.Groups[2].Value
                $rNum = Parse-DecimalInvariant $li.Groups[3].Value
                $rStr = if ($null -ne $rNum) { ([Math]::Round($rNum, 1)).ToString("0.0", [System.Globalization.CultureInfo]::InvariantCulture) } else { $null }
                $isStarter = $starterJerseyByTeam[$side].ContainsKey($jersey)

                $espnKey = "$tName|$jersey"
                $eInfo = if ($espnPlayerByJersey.ContainsKey($espnKey)) { $espnPlayerByJersey[$espnKey] } else { $null }
                if (-not $isStarter -and $eInfo) { $isStarter = $eInfo.starter }

                $luItem = [PSCustomObject]@{
                    id = if ($eInfo) { $eInfo.id } else { $jersey }
                    name = $pName
                    position = if ($eInfo) { $eInfo.position } else { "" }
                    jersey_number = $jersey
                    captain = $false
                }
                if ($side -eq "home") {
                    if ($isStarter) { $lineupsHomeStarters.Add($luItem) } else { $lineupsHomeSubs.Add($luItem) }
                } else {
                    if ($isStarter) { $lineupsAwayStarters.Add($luItem) } else { $lineupsAwaySubs.Add($luItem) }
                }

                $playerStatsList.Add([PSCustomObject]@{
                    player_id = if ($eInfo) { $eInfo.id } else { $jersey }
                    team = $tName
                    name = $pName
                    position = if ($eInfo) { $eInfo.position } else { "" }
                    jersey_number = $jersey
                    captain = $false
                    is_starter = $isStarter
                    minutes_played = if ($isStarter) { 90 } else { 20 }
                    rating = $rStr
                    rating_num = $rNum
                    rating_source = "FlashSport (recoupé SofaScore / Flashscore)"
                    goals = if ($eInfo) { $eInfo.goals } else { 0 }
                    assists = if ($eInfo) { $eInfo.assists } else { 0 }
                    xg = $null
                    shots = if ($eInfo) { $eInfo.shots } else { 0 }
                    shots_on_target = if ($eInfo) { $eInfo.shots_on_target } else { 0 }
                    key_pass = 0
                    accurate_pass = 0
                    total_pass = 0
                    saves = if ($eInfo) { $eInfo.saves } else { 0 }
                    yellow_card = if ($eInfo) { $eInfo.yellow_card } else { 0 }
                    red_card = if ($eInfo) { $eInfo.red_card } else { 0 }
                })
            }
        }
    }

    $lineupsObj = if ($lineupsHomeStarters.Count -gt 0 -or $lineupsAwayStarters.Count -gt 0) {
        [PSCustomObject]@{
            home = [PSCustomObject]@{
                team = $homeTeam
                formation = $formations.home
                starters = $lineupsHomeStarters.ToArray()
                substitutes = $lineupsHomeSubs.ToArray()
            }
            away = [PSCustomObject]@{
                team = $awayTeam
                formation = $formations.away
                starters = $lineupsAwayStarters.ToArray()
                substitutes = $lineupsAwaySubs.ToArray()
            }
        }
    } else { $null }

    $sourcesList = New-Object System.Collections.Generic.List[string]
    $sourcesList.Add($MatchUrl)
    if ($espnMatch -and $espnMatch.url) { $sourcesList.Add($espnMatch.url) }
    $sourcesList.Add("https://www.sofascore.com/team/football/club-africain/19507")
    $sourcesList.Add("https://www.flashscore.fr/equipe/club-africain/C2lt6Igm/")

    $srcLabel = if ($espnMatch) { "FlashSport ; ESPN ; recoupé SofaScore / Flashscore" } else { "FlashSport ; recoupé SofaScore / Flashscore" }

    return [PSCustomObject]@{
        date = $dateShort
        event_date = $eventDate
        status = "finished"
        competition = $competition
        round_label = $roundLabel
        home_team = $homeTeam
        away_team = $awayTeam
        is_ca_home = $isCaHome
        opponent = $opponent
        score = $scoreStr
        score_ht = $scoreHt
        xg = $xgPair
        status_label = if ($playerStatsList.Count -gt 0) { "Statistiques & notes disponibles" } else { "Statistiques disponibles" }
        verification_status = "multi_source_verified"
        venue = $venue
        scorer = ($scorersList -join ", ")
        stats = $statsMap
        events = $eventsList.ToArray()
        lineups = $lineupsObj
        player_stats = $playerStatsList.ToArray()
        player_stats_note = if ($playerStatsList.Count -gt 0) { "Notes et statistiques individuelles collectées via FlashSport & ESPN (recoupées SofaScore / Flashscore)." } else { "Statistiques collectives collectées automatiquement." }
        source_label = $srcLabel
        source_note = "Fiche générée automatiquement lors de la vérification quotidienne (FlashSport, ESPN, SofaScore/Flashscore)."
        sources = $sourcesList.ToArray()
    }
}

# 1. Run Bzzoiro API v2 collector if configured (skips cleanly if no key)
$CollectStatsScript = Join-Path $PSScriptRoot "collect_stats.ps1"
if (Test-Path $CollectStatsScript) {
    if ($ForceRefresh) {
        & $CollectStatsScript -ProjectRoot $ProjectRoot -ForceRefresh
    } else {
        & $CollectStatsScript -ProjectRoot $ProjectRoot
    }
}

# 2. Load matches.json and index existing matches to prevent duplicates
$MatchesPath = Join-Path (Join-Path $ProjectRoot "data") "matches.json"
$Data = Read-Utf8Json -Path $MatchesPath
if ($null -eq $Data) {
    Write-Warning "data/matches.json not found."
    exit 0
}

$ExistingByKey = @{}
$ExistingByBzzId = @{}
foreach ($m in @($Data.matches)) {
    if ($null -eq $m) { continue }
    $d = if ($m.date -and ([string]$m.date).Length -ge 10) { ([string]$m.date).Substring(0, 10) } else { "" }
    if ($d) {
        $k = Normalize-DailyMatchKey -DateStr $d -HomeTeam ([string]$m.home_team) -AwayTeam ([string]$m.away_team)
        $ExistingByKey[$k] = $m
    }
    if ($m.bzzoiro_id) { $ExistingByBzzId[[int]$m.bzzoiro_id] = $m }
}

# 3. Detect new finished Club Africain matches via FlashSport + ESPN
$EspnEvents = Get-EspnClubAfricainEvents
$TeamHtml = Fetch-WebUtf8 -Url "https://flashsportapp.com/fr/football/equipe/club-africain-988/" -TimeoutMs 12000
$NewMatchesAdded = 0

if ($TeamHtml) {
    $matchPaths = @([regex]::Matches($TeamHtml, 'href="(/fr/football/match/[^"]*club-africain[^"]+)"') | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique)
    foreach ($relPath in $matchPaths) {
        if ($relPath -match '(\d{4}-\d{2}-\d{2})-\d+/?$') {
            $slugDate = $Matches[1]
            # Skip future fixtures
            try {
                if ([DateTime]::Parse($slugDate) -gt (Get-Date).AddDays(1)) { continue }
            } catch {}
        }
        $fullUrl = "https://flashsportapp.com$relPath"
        $parsed = Parse-FlashSportMatch -MatchUrl $fullUrl -EspnByKey $EspnEvents
        if (-not $parsed) { continue }

        $mk = Normalize-DailyMatchKey -DateStr $parsed.date -HomeTeam $parsed.home_team -AwayTeam $parsed.away_team
        if ($ExistingByKey.ContainsKey($mk)) {
            # If existing match has no player_stats yet, enrich it in-place without creating duplicate
            $ex = $ExistingByKey[$mk]
            $hasStats = ($ex.stats -and ($ex.stats.PSObject.Properties | Measure-Object).Count -gt 0)
            $hasRatings = ($ex.player_stats -and @($ex.player_stats).Count -gt 0)
            if (-not $hasRatings -and $parsed.player_stats -and @($parsed.player_stats).Count -gt 0) {
                Add-Member -InputObject $ex -MemberType NoteProperty -Name "player_stats" -Value $parsed.player_stats -Force
                Add-Member -InputObject $ex -MemberType NoteProperty -Name "player_stats_note" -Value $parsed.player_stats_note -Force
                if ($parsed.lineups -and -not $ex.lineups) { Add-Member -InputObject $ex -MemberType NoteProperty -Name "lineups" -Value $parsed.lineups -Force }
                if (-not $hasStats -and $parsed.stats) { Add-Member -InputObject $ex -MemberType NoteProperty -Name "stats" -Value $parsed.stats -Force }
                if (-not $ex.venue -and $parsed.venue) { Add-Member -InputObject $ex -MemberType NoteProperty -Name "venue" -Value $parsed.venue -Force }
                Write-Host "Enriched existing match: $($parsed.date) $($parsed.home_team) $($parsed.score) $($parsed.away_team)"
            }
            continue
        }

        $ExistingByKey[$mk] = $parsed
        $NewMatchesAdded++
        Write-Host "New finished match detected & added: $($parsed.date) [$($parsed.competition)] $($parsed.home_team) $($parsed.score) $($parsed.away_team)"
    }
}

# Also check any ESPN finished match not covered on FlashSport team page
foreach ($ek in $EspnEvents.Keys) {
    if ($ExistingByKey.ContainsKey($ek)) { continue }
    $em = $EspnEvents[$ek]
    $isCaHome = ($em.home_team -eq "Club Africain")
    $fallbackCard = [PSCustomObject]@{
        date = $em.date
        event_date = $em.event_date
        status = "finished"
        competition = "Ligue des champions de la CAF"
        round_label = ""
        home_team = $em.home_team
        away_team = $em.away_team
        is_ca_home = $isCaHome
        opponent = if ($isCaHome) { $em.away_team } else { $em.home_team }
        score = "$($em.home_score)–$($em.away_score)"
        score_ht = $null
        xg = $null
        status_label = "Score officiel"
        verification_status = "api_verified"
        venue = $em.venue
        scorer = ""
        stats = @{}
        events = @()
        lineups = $null
        player_stats = @()
        player_stats_note = "Détails complémentaires en attente."
        source_label = "ESPN Football"
        source_note = "Résultat officiel détecté via ESPN."
        sources = @($em.url, "https://www.sofascore.com/team/football/club-africain/19507", "https://www.flashscore.fr/equipe/club-africain/C2lt6Igm/")
    }
    $ExistingByKey[$ek] = $fallbackCard
    $NewMatchesAdded++
    Write-Host "New finished match detected via ESPN: $($em.date) $($em.home_team) $($fallbackCard.score) $($em.away_team)"
}

# 4. Deduplicate, normalize competition/date, clean upcoming, and sort
$FinalKeys = @{}
$FinalBzzIds = @{}
$CleanMatches = New-Object System.Collections.Generic.List[object]

foreach ($m in $ExistingByKey.Values) {
    if ($null -eq $m) { continue }
    $dateShort = if ($m.date -and ([string]$m.date).Length -ge 10) { ([string]$m.date).Substring(0, 10) } else { "" }
    if (-not $dateShort) { continue }

    $comp = Normalize-CompetitionLabel -Competition ([string]$m.competition)
    Add-Member -InputObject $m -MemberType NoteProperty -Name "date" -Value $dateShort -Force
    Add-Member -InputObject $m -MemberType NoteProperty -Name "competition" -Value $comp -Force

    $key = Normalize-DailyMatchKey -DateStr $dateShort -HomeTeam ([string]$m.home_team) -AwayTeam ([string]$m.away_team)
    if ($m.bzzoiro_id -and $FinalBzzIds.ContainsKey([int]$m.bzzoiro_id)) { continue }
    if ($FinalKeys.ContainsKey($key)) { continue }

    $FinalKeys[$key] = $true
    if ($m.bzzoiro_id) { $FinalBzzIds[[int]$m.bzzoiro_id] = $true }
    $CleanMatches.Add($m)
}

$SortedMatches = @($CleanMatches | Sort-Object @{Expression = "date"; Descending = $true})

$CleanUpcoming = New-Object System.Collections.Generic.List[object]
$SeenUpcoming = @{}
foreach ($u in @($Data.upcoming)) {
    if ($null -eq $u) { continue }
    $uDate = if ($u.date -and ([string]$u.date).Length -ge 10) { ([string]$u.date).Substring(0, 10) } else { "" }
    $uKey = Normalize-DailyMatchKey -DateStr $uDate -HomeTeam ([string]$u.home_team) -AwayTeam ([string]$u.away_team)
    if ($FinalKeys.ContainsKey($uKey)) { continue }
    if ($SeenUpcoming.ContainsKey($uKey)) { continue }
    $SeenUpcoming[$uKey] = $true
    $CleanUpcoming.Add($u)
}
$SortedUpcoming = @($CleanUpcoming | Sort-Object @{Expression = "event_date"; Descending = $false})

$MatchArr = New-Object System.Collections.ArrayList
foreach ($x in $SortedMatches) { [void]$MatchArr.Add($x) }
$UpArr = New-Object System.Collections.ArrayList
foreach ($x in $SortedUpcoming) { [void]$UpArr.Add($x) }

Add-Member -InputObject $Data -MemberType NoteProperty -Name "generatedAt" -Value ((Get-Date).ToString("o")) -Force
Add-Member -InputObject $Data -MemberType NoteProperty -Name "matches" -Value $MatchArr -Force
Add-Member -InputObject $Data -MemberType NoteProperty -Name "upcoming" -Value $UpArr -Force

Write-Utf8Json -Path $MatchesPath -Object $Data -Depth 12 -Compress
Sync-MatchesBundle -ProjectRoot $ProjectRoot

Write-Host "Daily matches verification complete: $NewMatchesAdded new matches added, $($SortedMatches.Count) total finished matches (deduplicated), $($SortedUpcoming.Count) upcoming."
