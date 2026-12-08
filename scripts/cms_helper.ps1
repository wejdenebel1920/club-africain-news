$script:Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function To-StrictArray {
    param($Value)
    $list = New-Object System.Collections.ArrayList
    if ($null -ne $Value) {
        if ($Value -is [string] -or $Value -is [System.Collections.IDictionary] -or -not ($Value -is [System.Collections.IEnumerable])) {
            [void]$list.Add($Value)
        } else {
            foreach ($item in $Value) {
                if ($null -ne $item) { [void]$list.Add($item) }
            }
        }
    }
    return ,($list.ToArray())
}

function Read-Utf8Json {
    param([string]$Path)
    if (-not (Test-Path $Path)) { return $null }
    $raw = [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
    if ([string]::IsNullOrWhiteSpace($raw)) { return $null }
    return ($raw | ConvertFrom-Json)
}

function Write-Utf8Json {
    param([string]$Path, $Object, [int]$Depth = 10, [switch]$Compress)
    $dir = Split-Path -Parent $Path
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $json = if ($Compress) {
        ConvertTo-Json -InputObject $Object -Depth $Depth -Compress
    } else {
        ConvertTo-Json -InputObject $Object -Depth $Depth
    }
    [System.IO.File]::WriteAllText($Path, $json, $script:Utf8NoBom)
}

function Get-Sha256Hex {
    param([string]$Text)
    $bytes = [System.Text.Encoding]::UTF8.GetBytes([string]$Text)
    $hash = ([System.Security.Cryptography.SHA256]::Create()).ComputeHash($bytes)
    return ([System.BitConverter]::ToString($hash)).Replace("-", "").ToLowerInvariant()
}

function Convert-PropsToHashtable {
    param($Obj)
    $map = @{}
    if ($null -eq $Obj) { return $map }
    if ($Obj -is [System.Collections.IDictionary]) {
        foreach ($k in $Obj.Keys) { $map[[string]$k] = $Obj[$k] }
        return $map
    }
    foreach ($p in $Obj.PSObject.Properties) {
        $map[$p.Name] = $p.Value
    }
    return $map
}

function Get-SiteConfig {
    param([string]$ProjectRoot)
    $path = [System.IO.Path]::Combine($ProjectRoot, "config", "site.json")
    $cfg = Read-Utf8Json -Path $path
    if ($null -eq $cfg) {
        $cfg = [PSCustomObject]@{
            siteTitleFr = "Club Africain News"
            siteTitleAr = "أخبار النادي الإفريقي"
            siteSubtitleFr = "Le portail d'actualités football des supporters clubistes"
            siteSubtitleAr = "بوابة أخبار كرة القدم لجماهير النادي الإفريقي"
            breakingEnabled = $false
            breakingFr = ""
            breakingAr = ""
            breakingUrl = ""
            matchBanner = [PSCustomObject]@{
                enabled = $true
                badgeFr = "À SUIVRE"
                badgeAr = "الموعد القادم"
                titleFr = "Club Africain"
                titleAr = "النادي الإفريقي"
                metaFr = ""
                metaAr = ""
                ticketUrl = "https://passeportenligne.clubafricain.com"
            }
            moderation = [PSCustomObject]@{
                autoPublishMinScore = 0
                hideRumorsByDefault = $false
            }
            adminPasswordSha256 = (Get-Sha256Hex -Text "ca1920")
        }
        Write-Utf8Json -Path $path -Object $cfg
    }
    return $cfg
}

function Get-PublicSiteConfig {
    param([string]$ProjectRoot)
    $cfg = Get-SiteConfig -ProjectRoot $ProjectRoot
    return [PSCustomObject]@{
        siteTitleFr = $cfg.siteTitleFr
        siteTitleAr = $cfg.siteTitleAr
        siteSubtitleFr = $cfg.siteSubtitleFr
        siteSubtitleAr = $cfg.siteSubtitleAr
        breakingEnabled = [bool]$cfg.breakingEnabled
        breakingFr = [string]$cfg.breakingFr
        breakingAr = [string]$cfg.breakingAr
        breakingUrl = [string]$cfg.breakingUrl
        matchBanner = $cfg.matchBanner
        moderation = $cfg.moderation
    }
}

function Get-CmsData {
    param([string]$ProjectRoot)
    $path = [System.IO.Path]::Combine($ProjectRoot, "data", "cms.json")
    $cms = Read-Utf8Json -Path $path
    if ($null -eq $cms) {
        $cms = [PSCustomObject]@{
            manualArticles = @()
            overrides = [PSCustomObject]@{}
            deletedIds = @()
        }
        Write-Utf8Json -Path $path -Object $cms
    }
    return $cms
}

function Save-CmsData {
    param([string]$ProjectRoot, $ManualList, $OverridesMap, $DeletedList)
    $path = [System.IO.Path]::Combine($ProjectRoot, "data", "cms.json")
    $overridesObj = New-Object PSObject
    foreach ($k in $OverridesMap.Keys) {
        Add-Member -InputObject $overridesObj -MemberType NoteProperty -Name $k -Value $OverridesMap[$k] -Force
    }
    $payload = [PSCustomObject]@{
        manualArticles = [object[]]@($ManualList)
        overrides = $overridesObj
        deletedIds = [object[]]@($DeletedList)
    }
    Write-Utf8Json -Path $path -Object $payload -Depth 10
}

function Get-MergedArticles {
    param([string]$ProjectRoot)
    $site = Get-SiteConfig -ProjectRoot $ProjectRoot
    $news = Read-Utf8Json -Path ([System.IO.Path]::Combine($ProjectRoot, "data", "news.json"))
    $cms = Get-CmsData -ProjectRoot $ProjectRoot

    $deletedSet = @{}
    foreach ($did in @($cms.deletedIds)) {
        if (-not [string]::IsNullOrWhiteSpace([string]$did)) {
            $deletedSet[[string]$did] = $true
        }
    }

    $overrides = Convert-PropsToHashtable -Obj $cms.overrides
    $minScore = if ($site.moderation -and $null -ne $site.moderation.autoPublishMinScore) { [int]$site.moderation.autoPublishMinScore } else { 0 }
    $hideRumors = if ($site.moderation -and $null -ne $site.moderation.hideRumorsByDefault) { [bool]$site.moderation.hideRumorsByDefault } else { $false }

    $merged = New-Object System.Collections.Generic.List[object]

    # 1. Manual articles first
    foreach ($m in @($cms.manualArticles)) {
        if ($null -eq $m) { continue }
        $id = [string]$m.id
        if ($deletedSet.ContainsKey($id)) { continue }

        $ov = if ($overrides.ContainsKey($id)) { $overrides[$id] } else { $null }
        $status = if ($ov -and $ov.status) { [string]$ov.status } elseif ($m.status) { [string]$m.status } else { "published" }
        $featured = if ($ov -and $null -ne $ov.featured) { [bool]$ov.featured } elseif ($null -ne $m.featured) { [bool]$m.featured } else { $false }

        $merged.Add([PSCustomObject]@{
            id = $id
            title = if ($ov -and $null -ne $ov.title) { [string]$ov.title } else { [string]$m.title }
            summary = if ($ov -and $null -ne $ov.summary) { [string]$ov.summary } else { [string]$m.summary }
            body = if ($ov -and $null -ne $ov.body) { [string]$ov.body } else { [string]$m.body }
            url = if ($ov -and $null -ne $ov.url) { [string]$ov.url } else { [string]$m.url }
            thumbnail = if ($ov -and $null -ne $ov.thumbnail) { [string]$ov.thumbnail } else { [string]$m.thumbnail }
            images = (To-StrictArray $(if ($m.PSObject.Properties["images"] -and $m.images) { $m.images }))
            videos = (To-StrictArray $(if ($m.PSObject.Properties["videos"] -and $m.videos) { $m.videos }))
            publishedAt = [string]$m.publishedAt
            lang = if ($ov -and $ov.lang) { [string]$ov.lang } else { [string]$m.lang }
            topic = if ($ov -and $ov.topic) { [string]$ov.topic } else { [string]$m.topic }
            isVideo = [bool]$m.isVideo
            sourceId = if ($m.sourceId) { [string]$m.sourceId } else { "ca_editorial" }
            sourceName = if ($m.sourceName) { [string]$m.sourceName } else { "Rédaction Club Africain News" }
            sourceNameAr = if ($m.sourceNameAr) { [string]$m.sourceNameAr } else { "تحرير أخبار النادي الإفريقي" }
            sourceDomain = if ($m.sourceDomain) { [string]$m.sourceDomain } else { "clubafricain.news" }
            sourceCategory = "official"
            score = if ($null -ne $m.score) { [int]$m.score } else { 98 }
            verification = if ($ov -and $ov.verification) { [string]$ov.verification } elseif ($m.verification) { [string]$m.verification } else { "official" }
            corroborationCount = 0
            scoreBreakdown = [PSCustomObject]@{
                baseScore = 98
                corroborationBonus = 0
                freshnessDelta = 0
                rumorPenalty = 0
            }
            status = $status
            featured = $featured
            isManual = $true
        })
    }

    # 2. Aggregated articles
    if ($news -and $news.articles) {
        foreach ($a in @($news.articles)) {
            $id = [string]$a.id
            if ($deletedSet.ContainsKey($id)) { continue }

            $defaultStatus = "published"
            if ($hideRumors -and $a.verification -eq "rumor") {
                $defaultStatus = "hidden"
            } elseif ([int]$a.score -lt $minScore) {
                $defaultStatus = "hidden"
            }

            $ov = if ($overrides.ContainsKey($id)) { $overrides[$id] } else { $null }
            $status = if ($ov -and $ov.status) { [string]$ov.status } else { $defaultStatus }
            $featured = if ($ov -and $null -ne $ov.featured) { [bool]$ov.featured } else { $false }

            $merged.Add([PSCustomObject]@{
                id = $id
                title = if ($ov -and $null -ne $ov.title) { [string]$ov.title } else { [string]$a.title }
                summary = if ($ov -and $null -ne $ov.summary) { [string]$ov.summary } else { [string]$a.summary }
                body = if ($ov -and $null -ne $ov.body) { [string]$ov.body } elseif ($a.body) { [string]$a.body } else { "" }
                url = if ($ov -and $null -ne $ov.url) { [string]$ov.url } else { [string]$a.url }
                thumbnail = if ($ov -and $null -ne $ov.thumbnail) { [string]$ov.thumbnail } else { [string]$a.thumbnail }
                images = (To-StrictArray $(if ($a.PSObject.Properties["images"] -and $a.images) { $a.images }))
                videos = (To-StrictArray $(if ($a.PSObject.Properties["videos"] -and $a.videos) { $a.videos }))
                publishedAt = [string]$a.publishedAt
                lang = if ($ov -and $ov.lang) { [string]$ov.lang } else { [string]$a.lang }
                topic = if ($ov -and $ov.topic) { [string]$ov.topic } else { [string]$a.topic }
                isVideo = [bool]$a.isVideo
                sourceId = [string]$a.sourceId
                sourceName = [string]$a.sourceName
                sourceNameAr = [string]$a.sourceNameAr
                sourceDomain = [string]$a.sourceDomain
                sourceCategory = [string]$a.sourceCategory
                score = [int]$a.score
                verification = if ($ov -and $ov.verification) { [string]$ov.verification } else { [string]$a.verification }
                corroborationCount = [int]$a.corroborationCount
                scoreBreakdown = $a.scoreBreakdown
                status = $status
                featured = $featured
                isManual = $false
            })
        }
    }

    if ($merged.Count -eq 0) {
        return @()
    }
    $sorted = @($merged | Sort-Object @{Expression = "featured"; Descending = $true}, @{Expression = "publishedAt"; Descending = $true}, @{Expression = "score"; Descending = $true})
    return $sorted
}

function Build-PublicPayload {
    param([string]$ProjectRoot)
    $news = Read-Utf8Json -Path ([System.IO.Path]::Combine($ProjectRoot, "data", "news.json"))
    $sourcesCfg = Read-Utf8Json -Path ([System.IO.Path]::Combine($ProjectRoot, "config", "sources.json"))
    $publicSite = Get-PublicSiteConfig -ProjectRoot $ProjectRoot
    $allArticles = @(Get-MergedArticles -ProjectRoot $ProjectRoot | Where-Object { $null -ne $_ })

    $published = @($allArticles | Where-Object { $_.status -eq "published" } | ForEach-Object {
        [PSCustomObject]@{
            id = $_.id
            title = $_.title
            summary = $_.summary
            body = $_.body
            url = $_.url
            thumbnail = $_.thumbnail
            images = (To-StrictArray $(if ($_.PSObject.Properties["images"] -and $_.images) { $_.images }))
            videos = (To-StrictArray $(if ($_.PSObject.Properties["videos"] -and $_.videos) { $_.videos }))
            publishedAt = $_.publishedAt
            lang = $_.lang
            topic = $_.topic
            isVideo = $_.isVideo
            sourceId = $_.sourceId
            sourceName = $_.sourceName
            sourceNameAr = $_.sourceNameAr
            sourceDomain = $_.sourceDomain
            sourceCategory = $_.sourceCategory
            verification = $_.verification
            featured = $_.featured
            isManual = $_.isManual
            score = $_.score
        }
    })

    $officialLinks = @()
    if ($sourcesCfg -and $sourcesCfg.sources) {
        $officialLinks = @($sourcesCfg.sources | Where-Object {
            $_.category -eq "official" -or $_.id -in @("x_twitter", "sofascore", "transfermarkt")
        } | ForEach-Object {
            [PSCustomObject]@{
                id = $_.id
                name = $_.name
                nameAr = $_.nameAr
                domain = $_.domain
                url = $_.url
                category = $_.category
            }
        })
    }

    return [PSCustomObject]@{
        generatedAt = if ($news) { [string]$news.generatedAt } else { (Get-Date).ToString("o") }
        scope = "football-v1"
        totalArticles = $published.Count
        site = $publicSite
        officialLinks = [object[]]$officialLinks
        articles = [object[]]$published
    }
}

function Build-AdminPayload {
    param([string]$ProjectRoot)
    $news = Read-Utf8Json -Path ([System.IO.Path]::Combine($ProjectRoot, "data", "news.json"))
    $sourcesCfg = Read-Utf8Json -Path ([System.IO.Path]::Combine($ProjectRoot, "config", "sources.json"))
    $publicSite = Get-PublicSiteConfig -ProjectRoot $ProjectRoot
    $allArticles = @(Get-MergedArticles -ProjectRoot $ProjectRoot | Where-Object { $null -ne $_ })

    $matchesData = Read-Utf8Json -Path ([System.IO.Path]::Combine($ProjectRoot, "data", "matches.json"))
    $statsSync = $null
    if ($matchesData) {
        $l1Rank = $null
        $l1Pts = $null
        if ($matchesData.standings -and $matchesData.standings.ligue1 -and $matchesData.standings.ligue1.standings) {
            $caRow = @($matchesData.standings.ligue1.standings | Where-Object { [int]$_.team_id -eq 1899 } | Select-Object -First 1)
            if ($caRow.Count -gt 0) {
                $l1Rank = $caRow[0].position
                $l1Pts = $caRow[0].pts
            }
        }
        $statsSync = [PSCustomObject]@{
            ok = $true
            generatedAt = [string]$matchesData.generatedAt
            source = [string]$matchesData.source
            matchesCount = @($matchesData.matches | Where-Object { $null -ne $_ }).Count
            upcomingCount = @($matchesData.upcoming | Where-Object { $null -ne $_ }).Count
            squadCount = @($matchesData.squad | Where-Object { $null -ne $_ }).Count
            liveCount = @($matchesData.live | Where-Object { $null -ne $_ }).Count
            ligue1Rank = $l1Rank
            ligue1Pts = $l1Pts
        }
    } else {
        $statsSync = [PSCustomObject]@{
            ok = $false
            generatedAt = $null
            source = "Bzzoiro Sports Data API v2"
            matchesCount = 0
            upcomingCount = 0
            squadCount = 0
            liveCount = 0
            ligue1Rank = $null
            ligue1Pts = $null
        }
    }

    $publishedCount = @($allArticles | Where-Object { $_.status -eq "published" }).Count
    $hiddenCount = @($allArticles | Where-Object { $_.status -eq "hidden" }).Count
    $featuredCount = @($allArticles | Where-Object { $_.featured -eq $true }).Count
    $manualCount = @($allArticles | Where-Object { $_.isManual -eq $true }).Count
    $rumorCount = @($allArticles | Where-Object { $_.verification -eq "rumor" }).Count

    $feeds = if ($sourcesCfg -and $sourcesCfg.feeds) { @($sourcesCfg.feeds) } else { @() }
    $feedStatuses = if ($news -and $news.feeds) { @($news.feeds) } else { @() }
    $statusById = @{}
    foreach ($fs in $feedStatuses) { $statusById[[string]$fs.id] = $fs }

    $mergedFeeds = @($feeds | ForEach-Object {
        $fs = $statusById[[string]$_.id]
        [PSCustomObject]@{
            id = $_.id
            type = $_.type
            lang = $_.lang
            url = $_.url
            sourceId = $_.sourceId
            filterRequired = [bool]$_.filterRequired
            enabled = if ($null -ne $_.enabled) { [bool]$_.enabled } else { $true }
            ok = if ($fs) { [bool]$fs.ok } else { $null }
            fetchedCount = if ($fs) { [int]$fs.fetchedCount } else { 0 }
            keptCount = if ($fs) { [int]$fs.keptCount } else { 0 }
            error = if ($fs) { $fs.error } else { $null }
            usedCache = if ($fs -and $null -ne $fs.usedCache) { [bool]$fs.usedCache } else { $false }
            discoveredUrl = if ($fs) { $fs.discoveredUrl } else { $null }
        }
    })

    $sources = if ($news -and $news.sources) { @($news.sources) } elseif ($sourcesCfg -and $sourcesCfg.sources) { @($sourcesCfg.sources) } else { @() }

    $songsData = Get-CultureData -ProjectRoot $ProjectRoot -Kind "songs"
    $tifosData = Get-CultureData -ProjectRoot $ProjectRoot -Kind "tifos"

    return [PSCustomObject]@{
        generatedAt = if ($news) { [string]$news.generatedAt } else { (Get-Date).ToString("o") }
        stats = [PSCustomObject]@{
            total = $allArticles.Count
            published = $publishedCount
            hidden = $hiddenCount
            featured = $featuredCount
            manual = $manualCount
            rumors = $rumorCount
        }
        site = $publicSite
        statsSync = $statsSync
        feeds = [object[]]$mergedFeeds
        sources = [object[]]$sources
        articles = [object[]]$allArticles
        songs = [object[]]@($songsData.songs | Where-Object { $null -ne $_ })
        tifos = [object[]]@($tifosData.tifos | Where-Object { $null -ne $_ })
    }
}

function Sync-PublicJsBundle {
    param([string]$ProjectRoot)
    $payload = Build-PublicPayload -ProjectRoot $ProjectRoot
    $json = ConvertTo-Json -InputObject $payload -Depth 10
    $jsContent = "window.__CA_NEWS_DATA__ = " + $json + ";"

    $jsPath = [System.IO.Path]::Combine($ProjectRoot, "data", "news.js")
    [System.IO.File]::WriteAllText($jsPath, $jsContent, $script:Utf8NoBom)

    $pubDataDir = [System.IO.Path]::Combine($ProjectRoot, "public", "data")
    if (-not (Test-Path $pubDataDir)) {
        New-Item -ItemType Directory -Path $pubDataDir -Force | Out-Null
    }
    [System.IO.File]::WriteAllText([System.IO.Path]::Combine($pubDataDir, "news.js"), $jsContent, $script:Utf8NoBom)
    [System.IO.File]::WriteAllText([System.IO.Path]::Combine($pubDataDir, "news.json"), $json, $script:Utf8NoBom)
}

function Sync-DataJsonBundle {
    param([string]$ProjectRoot, [string]$BaseName, [string]$GlobalVarName)
    $srcJsonPath = [System.IO.Path]::Combine($ProjectRoot, "data", "$BaseName.json")
    if (-not (Test-Path $srcJsonPath)) { return }
    $json = [System.IO.File]::ReadAllText($srcJsonPath, [System.Text.Encoding]::UTF8)
    $jsContent = "window.$GlobalVarName = " + $json + ";"

    [System.IO.File]::WriteAllText([System.IO.Path]::Combine($ProjectRoot, "data", "$BaseName.js"), $jsContent, $script:Utf8NoBom)

    $pubDataDir = [System.IO.Path]::Combine($ProjectRoot, "public", "data")
    if (-not (Test-Path $pubDataDir)) {
        New-Item -ItemType Directory -Path $pubDataDir -Force | Out-Null
    }
    [System.IO.File]::WriteAllText([System.IO.Path]::Combine($pubDataDir, "$BaseName.json"), $json, $script:Utf8NoBom)
    [System.IO.File]::WriteAllText([System.IO.Path]::Combine($pubDataDir, "$BaseName.js"), $jsContent, $script:Utf8NoBom)
}

function Sync-MatchesBundle {
    param([string]$ProjectRoot)
    Sync-DataJsonBundle -ProjectRoot $ProjectRoot -BaseName "matches" -GlobalVarName "__CA_MATCHES_DATA__"
}

function Get-CultureData {
    param([string]$ProjectRoot, [ValidateSet("songs", "tifos")][string]$Kind)
    $path = [System.IO.Path]::Combine($ProjectRoot, "data", "$Kind.json")
    $data = Read-Utf8Json -Path $path
    if ($null -eq $data) {
        $obj = [PSCustomObject]@{
            generatedAt = (Get-Date).ToString("o")
            notice = ""
        }
        Add-Member -InputObject $obj -MemberType NoteProperty -Name $Kind -Value @() -Force
        Write-Utf8Json -Path $path -Object $obj -Depth 10
        return $obj
    }
    return $data
}

function Save-CultureData {
    param([string]$ProjectRoot, [ValidateSet("songs", "tifos")][string]$Kind, $ItemsList, [string]$Notice = "")
    $path = [System.IO.Path]::Combine($ProjectRoot, "data", "$Kind.json")
    $existing = Get-CultureData -ProjectRoot $ProjectRoot -Kind $Kind
    $finalNotice = if ($Notice) { $Notice } else { [string]$existing.notice }
    $list = New-Object System.Collections.ArrayList
    foreach ($it in @($ItemsList)) {
        if ($null -ne $it) { [void]$list.Add($it) }
    }
    $obj = [PSCustomObject]@{
        generatedAt = (Get-Date).ToString("o")
        notice = $finalNotice
    }
    Add-Member -InputObject $obj -MemberType NoteProperty -Name $Kind -Value $list -Force
    Write-Utf8Json -Path $path -Object $obj -Depth 10
    $globalVar = if ($Kind -eq "songs") { "__CA_SONGS_DATA__" } else { "__CA_TIFOS_DATA__" }
    Sync-DataJsonBundle -ProjectRoot $ProjectRoot -BaseName $Kind -GlobalVarName $globalVar
}

function Sync-HistoryBundle {
    param([string]$ProjectRoot)
    Sync-DataJsonBundle -ProjectRoot $ProjectRoot -BaseName "history" -GlobalVarName "__CA_HISTORY_DATA__"
}

function Sync-CultureBundles {
    param([string]$ProjectRoot)
    Sync-DataJsonBundle -ProjectRoot $ProjectRoot -BaseName "songs" -GlobalVarName "__CA_SONGS_DATA__"
    Sync-DataJsonBundle -ProjectRoot $ProjectRoot -BaseName "tifos" -GlobalVarName "__CA_TIFOS_DATA__"
    Sync-HistoryBundle -ProjectRoot $ProjectRoot
}

function Resolve-AbsoluteUrl {
    param([string]$RawUrl, [string]$BaseUrl)
    if ([string]::IsNullOrWhiteSpace($RawUrl)) { return "" }
    $u = [System.Net.WebUtility]::HtmlDecode($RawUrl).Trim()
    if ($u -match '^(?:data:|javascript:|#|mailto:|tel:)') { return "" }
    if ($u.StartsWith("//")) { $u = "https:$u" }
    if ($u -match '^https?://') { return $u }
    if (-not [string]::IsNullOrWhiteSpace($BaseUrl)) {
        try {
            return ([Uri]::new([Uri]$BaseUrl, $u)).AbsoluteUri
        } catch {}
    }
    return ""
}

function Normalize-VideoEmbed {
    param([string]$RawUrl, [string]$BaseUrl)
    $u = Resolve-AbsoluteUrl -RawUrl $RawUrl -BaseUrl $BaseUrl
    if ([string]::IsNullOrWhiteSpace($u)) { return $null }
    if ($u -match '(?i)doubleclick|googlesyndication|googletagmanager|recaptcha|gstatic|adsystem|taboola|outbrain|facebook\.com/tr') {
        return $null
    }

    if ($u -match '(?i)(?:youtube(?:-nocookie)?\.com/(?:watch\?(?:[^#]*&)?v=|embed/|shorts/|live/)|youtu\.be/)([A-Za-z0-9_-]{11})') {
        $vid = $Matches[1]
        return [PSCustomObject]@{
            type = "youtube"
            url = "https://www.youtube.com/watch?v=$vid"
            embedUrl = "https://www.youtube.com/embed/$vid"
        }
    }
    if ($u -match '(?i)dailymotion\.com/(?:embed/)?video/([A-Za-z0-9]+)') {
        $did = $Matches[1]
        return [PSCustomObject]@{
            type = "dailymotion"
            url = "https://www.dailymotion.com/video/$did"
            embedUrl = "https://www.dailymotion.com/embed/video/$did"
        }
    }
    if ($u -match '(?i)(?:player\.)?vimeo\.com/(?:video/)?(\d+)') {
        $vim = $Matches[1]
        return [PSCustomObject]@{
            type = "vimeo"
            url = "https://vimeo.com/$vim"
            embedUrl = "https://player.vimeo.com/video/$vim"
        }
    }
    if ($u -match '(?i)facebook\.com/plugins/video\.php') {
        return [PSCustomObject]@{
            type = "facebook"
            url = $u
            embedUrl = $u
        }
    }
    if ($u -match '(?i)\.(?:mp4|webm|m3u8)(?:[?#]|$)') {
        return [PSCustomObject]@{
            type = "video"
            url = $u
            embedUrl = $u
        }
    }
    return $null
}

function Resolve-GoogleNewsUrl {
    param([string]$Url, [int]$TimeoutMs = 4500)
    if ([string]::IsNullOrWhiteSpace($Url) -or $Url -notmatch '^https?://news\.google\.com/(?:rss/)?articles/') {
        return $Url
    }
    try {
        $req = [System.Net.HttpWebRequest]::Create($Url)
        $req.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36"
        $req.Timeout = $TimeoutMs
        $req.ReadWriteTimeout = $TimeoutMs
        $req.AllowAutoRedirect = $true
        $resp = $req.GetResponse()
        $finalUri = $resp.ResponseUri.AbsoluteUri
        if ($finalUri -and $finalUri -notmatch '^https?://news\.google\.com/') {
            $resp.Close()
            return $finalUri
        }
        $reader = New-Object System.IO.StreamReader($resp.GetResponseStream(), [System.Text.Encoding]::UTF8)
        $html = $reader.ReadToEnd()
        $reader.Close()
        $resp.Close()

        $mSg = [regex]::Match($html, 'data-n-a-sg="([^"]+)"')
        $mTs = [regex]::Match($html, 'data-n-a-ts="([^"]+)"')
        $mId = [regex]::Match($html, 'data-n-a-id="([^"]+)"')
        if ($mSg.Success -and $mTs.Success -and $mId.Success) {
            $gid = $mId.Groups[1].Value
            $gts = $mTs.Groups[1].Value
            $gsg = $mSg.Groups[1].Value
            $payload = '[[["Fbv4je","[\"garturlreq\",[[\"X\",\"X\",[\"X\",\"X\"],null,null,1,1,\"US:en\",null,1,null,null,null,null,null,0,1],\"X\",\"X\",1,[1,1,1],1,1,null,0,0,null,0],\"' + $gid + '\",' + $gts + ',\"' + $gsg + '\"]"]]]'
            $postBytes = [System.Text.Encoding]::UTF8.GetBytes("f.req=" + [System.Uri]::EscapeDataString($payload))
            $req2 = [System.Net.HttpWebRequest]::Create("https://news.google.com/_/DotsSplashUi/data/batchexecute")
            $req2.Method = "POST"
            $req2.ContentType = "application/x-www-form-urlencoded;charset=UTF-8"
            $req2.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"
            $req2.Timeout = $TimeoutMs
            $req2.ReadWriteTimeout = $TimeoutMs
            $req2.ContentLength = $postBytes.Length
            $reqStream = $req2.GetRequestStream()
            $reqStream.Write($postBytes, 0, $postBytes.Length)
            $reqStream.Close()
            $resp2 = $req2.GetResponse()
            $r2 = New-Object System.IO.StreamReader($resp2.GetResponseStream(), [System.Text.Encoding]::UTF8)
            $batchResp = $r2.ReadToEnd()
            $r2.Close()
            $resp2.Close()

            $uMatch = [regex]::Match($batchResp, 'garturlres\\",\\"(https?://[^\\"]+)\\"')
            if ($uMatch.Success) {
                $decodedUrl = $uMatch.Groups[1].Value -replace '\\u003d', '=' -replace '\\u0026', '&' -replace '\\/', '/'
                if ($decodedUrl -match '^https?://') {
                    return $decodedUrl
                }
            }
        }
    } catch {}
    return $Url
}

function Is-ContentImageUrl {
    param([string]$ImgUrl)
    if ([string]::IsNullOrWhiteSpace($ImgUrl)) { return $false }
    if ($ImgUrl -notmatch '^https?://') { return $false }
    if ($ImgUrl -match '(?i)(?:gravatar\.com/avatar|facebook\.com/tr|doubleclick|googlesyndication|low-quality-src|/logo[^/]*\.|/icon[^/]*\.|favicon|sprite|spacer|1x1|blank\.gif|\.svg(?:[?#]|$))') {
        return $false
    }
    if ($ImgUrl -match '^https?://(?:www\.)?kawarji\.com/') { return $false }
    return $true
}

function Extract-JsonLdArticleFields {
    param([object]$Node, [ref]$BodyOut, [ref]$ImagesOut, [ref]$VideosOut, [string]$BaseUrl)
    if ($null -eq $Node) { return }
    if ($Node -is [System.Collections.IEnumerable] -and -not ($Node -is [string]) -and -not ($Node -is [System.Collections.IDictionary])) {
        foreach ($el in $Node) {
            Extract-JsonLdArticleFields -Node $el -BodyOut $BodyOut -ImagesOut $ImagesOut -VideosOut $VideosOut -BaseUrl $BaseUrl
        }
        return
    }
    $props = $Node.PSObject.Properties
    if (-not $props) { return }
    if ($Node.PSObject.Properties["@graph"] -and $Node."@graph") {
        Extract-JsonLdArticleFields -Node $Node."@graph" -BodyOut $BodyOut -ImagesOut $ImagesOut -VideosOut $VideosOut -BaseUrl $BaseUrl
    }
    if ($Node.PSObject.Properties["articleBody"] -and -not [string]::IsNullOrWhiteSpace([string]$Node.articleBody)) {
        $candBody = [System.Net.WebUtility]::HtmlDecode([string]$Node.articleBody).Trim()
        if ($candBody.Length -gt $BodyOut.Value.Length) {
            $BodyOut.Value = $candBody
        }
    }
    if ($Node.PSObject.Properties["image"] -and $Node.image) {
        $imgs = @($Node.image)
        foreach ($im in $imgs) {
            $u = if ($im -is [string]) { $im } elseif ($im.PSObject.Properties["url"]) { [string]$im.url } else { "" }
            $abs = Resolve-AbsoluteUrl -RawUrl $u -BaseUrl $BaseUrl
            if (Is-ContentImageUrl $abs) { [void]$ImagesOut.Value.Add($abs) }
        }
    }
    if ($Node.PSObject.Properties["video"] -and $Node.video) {
        foreach ($v in @($Node.video)) {
            $vUrl = if ($v -is [string]) { $v } elseif ($v.PSObject.Properties["embedUrl"] -and $v.embedUrl) { [string]$v.embedUrl } elseif ($v.PSObject.Properties["contentUrl"] -and $v.contentUrl) { [string]$v.contentUrl } else { "" }
            $norm = Normalize-VideoEmbed -RawUrl $vUrl -BaseUrl $BaseUrl
            if ($norm) { [void]$VideosOut.Value.Add($norm) }
        }
    }
}

function Extract-ArticleContentFromHtml {
    param([string]$Html, [string]$BaseUrl = "")
    if ([string]::IsNullOrWhiteSpace($Html)) {
        return [PSCustomObject]@{ body = ""; thumbnail = ""; images = @(); videos = @() }
    }

    $ldBody = ""
    $ldImages = New-Object System.Collections.Generic.List[string]
    $ldVideos = New-Object System.Collections.Generic.List[object]
    foreach ($jm in [regex]::Matches($Html, '(?is)<script[^>]+type\s*=\s*["'']application/ld\+json["''][^>]*>(.*?)</script>')) {
        try {
            $parsed = $jm.Groups[1].Value.Trim() | ConvertFrom-Json
            Extract-JsonLdArticleFields -Node $parsed -BodyOut ([ref]$ldBody) -ImagesOut ([ref]$ldImages) -VideosOut ([ref]$ldVideos) -BaseUrl $BaseUrl
        } catch {}
    }

    $thumb = ""
    foreach ($pat in @(
        '<meta[^>]+(?:property|name)=["''](?:og:image|twitter:image|og:image:secure_url)["''][^>]+content=["'']([^"'']+)["'']',
        '<meta[^>]+content=["'']([^"'']+)["''][^>]+(?:property|name)=["''](?:og:image|twitter:image|og:image:secure_url)["'']'
    )) {
        $mThumb = [regex]::Match($Html, $pat, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        if ($mThumb.Success) {
            $cand = Resolve-AbsoluteUrl -RawUrl $mThumb.Groups[1].Value -BaseUrl $BaseUrl
            if (Is-ContentImageUrl $cand) { $thumb = $cand; break }
        }
    }

    # Check meta og:video tags before stripping scripts/head
    $videoList = New-Object System.Collections.Generic.List[object]
    $seenVideoUrls = @{}
    foreach ($v in $ldVideos) {
        if ($v -and -not $seenVideoUrls.ContainsKey($v.embedUrl)) {
            $seenVideoUrls[$v.embedUrl] = $true
            $videoList.Add($v)
        }
    }
    foreach ($vpat in @(
        '<meta[^>]+(?:property|name)=["'']og:video(?::url|:secure_url)?["''][^>]+content=["'']([^"'']+)["'']',
        '<meta[^>]+content=["'']([^"'']+)["''][^>]+(?:property|name)=["'']og:video(?::url|:secure_url)?["'']'
    )) {
        foreach ($vm in [regex]::Matches($Html, $vpat, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)) {
            $norm = Normalize-VideoEmbed -RawUrl $vm.Groups[1].Value -BaseUrl $BaseUrl
            if ($norm -and -not $seenVideoUrls.ContainsKey($norm.embedUrl)) {
                $seenVideoUrls[$norm.embedUrl] = $true
                $videoList.Add($norm)
            }
        }
    }

    $cleanedHtml = [regex]::Replace($Html, '(?is)<(script|style|noscript|nav|header|footer|aside|form|svg)[^>]*>.*?</\1>', ' ')

    # Select best article container (longest <article> or semantic articleBody container)
    $bodyHtml = $cleanedHtml
    $bestContainer = ""
    $bestLen = 0
    foreach ($am in [regex]::Matches($cleanedHtml, '(?is)<article\b[^>]*>(.*?)</article>')) {
        $raw = $am.Groups[1].Value
        $plainLen = ([regex]::Replace($raw, '<[^>]+>', ' ')).Trim().Length
        if ($plainLen -gt $bestLen) {
            $bestLen = $plainLen
            $bestContainer = $raw
        }
    }
    if ($bestLen -lt 350) {
        foreach ($cPat in @(
            '(?is)<div[^>]+(?:itemprop\s*=\s*["'']articleBody["'']|class\s*=\s*["''][^"'']*(?:entry-content|post-content|article-content|article-body|td-post-content|news-details|story-body|single-content)[^"'']*["''])[^>]*>(.*?)</div>\s*(?:<div|<footer|<section|</article)',
            '(?is)<main\b[^>]*>(.*?)</main>'
        )) {
            $cm = [regex]::Match($cleanedHtml, $cPat)
            if ($cm.Success) {
                $plainLen = ([regex]::Replace($cm.Groups[1].Value, '<[^>]+>', ' ')).Trim().Length
                if ($plainLen -gt $bestLen) {
                    $bestLen = $plainLen
                    $bestContainer = $cm.Groups[1].Value
                }
            }
        }
    }
    if ($bestLen -ge 250 -and -not [string]::IsNullOrWhiteSpace($bestContainer)) {
        $bodyHtml = $bestContainer
    }

    $paras = New-Object System.Collections.Generic.List[string]
    $seen = @{}
    foreach ($m in [regex]::Matches($bodyHtml, '(?is)<(?:p|h2|h3)\b[^>]*>(.*?)</(?:p|h2|h3)>')) {
        $txt = [System.Net.WebUtility]::HtmlDecode($m.Groups[1].Value)
        $txt = [regex]::Replace($txt, '<[^>]+>', ' ')
        $txt = [regex]::Replace($txt, '\s+', ' ').Trim()
        if ($txt.Length -lt 25) { continue }
        if ($txt -match '(?i)il n''y a pas encore de commentaires|tous droits r[eé]serv[eé]s|cookies?|abonnez-vous|politique de confidentialit|lire aussi\s*:|partager sur|follow us') { continue }
        if (-not $seen.ContainsKey($txt)) {
            $seen[$txt] = $true
            $paras.Add($txt)
        }
        if ($paras.Count -ge 60) { break }
    }

    $bodyText = ($paras -join "`n`n")
    if ($bodyText.Length -lt 160 -and $ldBody.Length -gt $bodyText.Length) {
        $ldLines = @($ldBody -split "(?:\r?\n)+" | ForEach-Object { [regex]::Replace($_, '\s+', ' ').Trim() } | Where-Object { $_.Length -ge 20 })
        if ($ldLines.Count -gt 0) {
            $bodyText = ($ldLines -join "`n`n")
        } else {
            $bodyText = $ldBody
        }
    }

    # Extract article gallery images
    $images = New-Object System.Collections.Generic.List[string]
    $seenImgs = @{}
    $addImage = {
        param([string]$CandUrl)
        $abs = Resolve-AbsoluteUrl -RawUrl $CandUrl -BaseUrl $BaseUrl
        if ((Is-ContentImageUrl $abs) -and -not $seenImgs.ContainsKey($abs)) {
            $seenImgs[$abs] = $true
            $images.Add($abs)
        }
    }

    if (-not [string]::IsNullOrWhiteSpace($thumb)) { & $addImage $thumb }
    foreach ($im in [regex]::Matches($bodyHtml, '(?is)<img\b([^>]+)>')) {
        $attrs = $im.Groups[1].Value
        if ($attrs -match '(?i)(?:width|height)\s*=\s*["'']?(?:1|2|16|24|32|48)["'']?\b') { continue }
        $srcVal = ""
        foreach ($attrPat in @(
            'data-lazy-src\s*=\s*["'']([^"'']+)["'']',
            'data-src\s*=\s*["'']([^"'']+)["'']',
            'data-original\s*=\s*["'']([^"'']+)["'']',
            '\bsrc\s*=\s*["'']([^"'']+)["'']'
        )) {
            $am = [regex]::Match($attrs, $attrPat, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
            if ($am.Success) {
                $candSrc = $am.Groups[1].Value.Trim()
                if ($candSrc -notmatch '^data:|low-quality-src|placeholder') {
                    $srcVal = $candSrc
                    break
                }
            }
        }
        if ($srcVal) {
            & $addImage $srcVal
            if ($images.Count -ge 10) { break }
        }
    }
    foreach ($lim in $ldImages) {
        if ($images.Count -ge 10) { break }
        & $addImage $lim
    }
    if ([string]::IsNullOrWhiteSpace($thumb) -and $images.Count -gt 0) {
        $thumb = $images[0]
    }

    # Extract embedded iframes and HTML5 videos from article body (or fallback to full cleanedHtml)
    $videoScanHtml = $bodyHtml
    foreach ($scanSource in @($bodyHtml, $cleanedHtml)) {
        if ($videoList.Count -ge 4) { break }
        foreach ($fm in [regex]::Matches($scanSource, '(?is)<iframe\b([^>]+)>')) {
            $fAttrs = $fm.Groups[1].Value
            $fSrc = ""
            if ($fAttrs -match '(?i)(?:data-src|src)\s*=\s*["'']([^"'']+)["'']') {
                $fSrc = $Matches[1]
            }
            $norm = Normalize-VideoEmbed -RawUrl $fSrc -BaseUrl $BaseUrl
            if ($norm -and -not $seenVideoUrls.ContainsKey($norm.embedUrl)) {
                $seenVideoUrls[$norm.embedUrl] = $true
                $videoList.Add($norm)
                if ($videoList.Count -ge 4) { break }
            }
        }
        foreach ($vm in [regex]::Matches($scanSource, '(?is)<(?:video|source)\b[^>]+src\s*=\s*["'']([^"'']+)["'']')) {
            $norm = Normalize-VideoEmbed -RawUrl $vm.Groups[1].Value -BaseUrl $BaseUrl
            if ($norm -and -not $seenVideoUrls.ContainsKey($norm.embedUrl)) {
                $seenVideoUrls[$norm.embedUrl] = $true
                $videoList.Add($norm)
                if ($videoList.Count -ge 4) { break }
            }
        }
        if ($videoList.Count -gt 0) { break }
    }

    return [PSCustomObject]@{
        body = $bodyText
        thumbnail = $thumb
        images = (To-StrictArray $images)
        videos = (To-StrictArray $videoList)
    }
}

function Fetch-ArticleDetails {
    param([string]$Url, [int]$TimeoutMs = 4500)
    if ([string]::IsNullOrWhiteSpace($Url) -or $Url -notmatch '^https?://') {
        return [PSCustomObject]@{ resolvedUrl = $Url; body = ""; thumbnail = ""; images = @(); videos = @() }
    }
    $targetUrl = Resolve-GoogleNewsUrl -Url $Url -TimeoutMs $TimeoutMs
    if ([string]::IsNullOrWhiteSpace($targetUrl) -or $targetUrl -match '^https?://news\.google\.com/') {
        return [PSCustomObject]@{ resolvedUrl = $Url; body = ""; thumbnail = ""; images = @(); videos = @() }
    }
    try {
        $req = [System.Net.HttpWebRequest]::Create($targetUrl)
        $req.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36"
        $req.Accept = "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8"
        $req.Timeout = $TimeoutMs
        $req.ReadWriteTimeout = $TimeoutMs
        $req.AllowAutoRedirect = $true
        $resp = $req.GetResponse()
        $finalUrl = if ($resp.ResponseUri) { $resp.ResponseUri.AbsoluteUri } else { $targetUrl }
        $enc = [System.Text.Encoding]::UTF8
        if ($resp.CharacterSet) {
            try { $enc = [System.Text.Encoding]::GetEncoding($resp.CharacterSet.Trim('"')) } catch { $enc = [System.Text.Encoding]::UTF8 }
        }
        $stream = $resp.GetResponseStream()
        $reader = New-Object System.IO.StreamReader($stream, $enc)
        $html = $reader.ReadToEnd()
        $reader.Close()
        $resp.Close()
        $parsed = Extract-ArticleContentFromHtml -Html $html -BaseUrl $finalUrl
        return [PSCustomObject]@{
            resolvedUrl = $finalUrl
            body = $parsed.body
            thumbnail = $parsed.thumbnail
            images = (To-StrictArray $parsed.images)
            videos = (To-StrictArray $parsed.videos)
        }
    } catch {
        return [PSCustomObject]@{ resolvedUrl = $targetUrl; body = ""; thumbnail = ""; images = @(); videos = @() }
    }
}
