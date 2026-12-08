param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = "Stop"
if ($PSVersionTable.PSVersion.Major -lt 6) {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
}

$ConfigPath = [System.IO.Path]::Combine($ProjectRoot, "config", "sources.json")
$DataDir = Join-Path $ProjectRoot "data"
if (-not (Test-Path $DataDir)) {
    New-Item -ItemType Directory -Path $DataDir -Force | Out-Null
}

. (Join-Path $PSScriptRoot "cms_helper.ps1")

$ExistingCacheByUrl = @{}
$ExistingNewsPath = Join-Path $DataDir "news.json"
$PrevNews = $null
$ExistingArticlesList = @()
if (Test-Path $ExistingNewsPath) {
    try {
        $PrevNews = Read-Utf8Json -Path $ExistingNewsPath
        if ($PrevNews -and $PrevNews.articles) {
            $ExistingArticlesList = @($PrevNews.articles)
            foreach ($pa in $ExistingArticlesList) {
                $hasData = ($pa.body -or $pa.thumbnail -or ($pa.PSObject.Properties["images"] -and $pa.images.Count -gt 0) -or ($pa.PSObject.Properties["videos"] -and $pa.videos.Count -gt 0))
                if (-not $hasData -and -not ($pa.PSObject.Properties["sourceUrl"] -and $pa.sourceUrl -ne $pa.url)) { continue }
                if ($pa.url) {
                    $ExistingCacheByUrl[[string]$pa.url] = $pa
                }
                if ($pa.PSObject.Properties["sourceUrl"] -and $pa.sourceUrl) {
                    $ExistingCacheByUrl[[string]$pa.sourceUrl] = $pa
                }
            }
        }
    } catch {
        $PrevNews = $null
    }
}

function Clean-HtmlFull {
    param([string]$Text)
    if ([string]::IsNullOrWhiteSpace($Text)) { return "" }
    $decoded = [System.Net.WebUtility]::HtmlDecode($Text)
    $withBreaks = [regex]::Replace($decoded, "(?i)</(p|div|br|li|h[1-6])>", "`n`n")
    $noTags = [regex]::Replace($withBreaks, "<[^>]+>", " ")
    $lines = @($noTags -split "`n+" | ForEach-Object { ([regex]::Replace($_, "\s+", " ")).Trim() } | Where-Object { $_.Length -gt 0 })
    return ($lines -join "`n`n")
}

$Config = Get-Content -Path $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
$SourcesById = @{}
foreach ($s in $Config.sources) {
    $SourcesById[$s.id] = $s
}

function Clean-Html {
    param([string]$Text)
    if ([string]::IsNullOrWhiteSpace($Text)) { return "" }
    $decoded = [System.Net.WebUtility]::HtmlDecode($Text)
    $noTags = [regex]::Replace($decoded, "<[^>]+>", " ")
    $collapsed = [regex]::Replace($noTags, "\s+", " ").Trim()
    if ($collapsed.Length -gt 280) {
        return $collapsed.Substring(0, 277) + "..."
    }
    return $collapsed
}

function Sanitize-FeedXml {
    param([string]$XmlText)
    if ([string]::IsNullOrWhiteSpace($XmlText)) { return $XmlText }
    $cleaned = $XmlText.TrimStart([char]0xFEFF).Trim()
    $firstTag = $cleaned.IndexOf("<")
    if ($firstTag -gt 0) {
        $cleaned = $cleaned.Substring($firstTag)
    }
    foreach ($endTag in @("</feed>", "</rss>", "</rdf:RDF>")) {
        $idx = $cleaned.LastIndexOf($endTag)
        if ($idx -gt 0) {
            return $cleaned.Substring(0, $idx + $endTag.Length)
        }
    }
    return $cleaned
}

function Fetch-Utf8Text {
    param([string]$Url)
    $attempts = 2
    for ($try = 1; $try -le $attempts; $try++) {
        try {
            $wc = New-Object System.Net.WebClient
            $wc.Encoding = [System.Text.Encoding]::UTF8
            $wc.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) ClubAfricainNewsBot/1.0")
            $wc.Headers.Add("Accept", "application/rss+xml, application/atom+xml, application/xml, text/xml;q=0.9, */*;q=0.8")
            $bytes = $wc.DownloadData($Url)
            return [System.Text.Encoding]::UTF8.GetString($bytes)
        } catch {
            if ($try -eq $attempts) { throw }
            Start-Sleep -Milliseconds 1200
        }
    }
}

function Discover-FeedUrlFromHtml {
    param([string]$HtmlText, [string]$BaseUrl)
    if ([string]::IsNullOrWhiteSpace($HtmlText)) { return $null }
    $linkMatches = [regex]::Matches($HtmlText, "<link\b[^>]*>", [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    foreach ($m in $linkMatches) {
        $tag = $m.Value
        $isAlternate = $tag -match "rel\s*=\s*[`"'][^`"']*alternate[^`"']*[`"']"
        $isFeedType = $tag -match "type\s*=\s*[`"']application/(rss|atom)\+xml[`"']"
        if ($isAlternate -and $isFeedType -and ($tag -match "href\s*=\s*[`"']([^`"']+)[`"']")) {
            $href = [System.Net.WebUtility]::HtmlDecode($Matches[1].Trim())
            try {
                return ([Uri]::new([Uri]$BaseUrl, $href)).AbsoluteUri
            } catch {
                return $href
            }
        }
    }
    return $null
}

function Select-FirstNodeText {
    param($Parent, [string[]]$XPaths, $NsMgr)
    foreach ($xp in $XPaths) {
        $n = if ($NsMgr) { $Parent.SelectSingleNode($xp, $NsMgr) } else { $Parent.SelectSingleNode($xp) }
        if ($n) {
            $val = if ($n -is [System.Xml.XmlAttribute]) { $n.Value } else { $n.InnerText }
            if (-not [string]::IsNullOrWhiteSpace($val)) { return $val.Trim() }
        }
    }
    return ""
}

function Is-ClubAfricainFootball {
    param([string]$Title, [string]$Summary)
    $text = ($Title + " " + $Summary).ToLowerInvariant()
    $hasCA = $text -match "club africain|clubistes|bab jedid|النادي الإفريقي|النادي الافريقي|الإفريقي|الافريقي|باب جديد"
    if (-not $hasCA) { return $false }
    if ($text -match "meilleur club africain|best african club|trophée.*club africain" -and $text -notmatch "tunisie|tunis|bab jedid|kanzari|zamalek|radès|ligue 1") {
        return $false
    }
    $isOtherSport = $text -match "basket-ball|basketball|handball|volley-ball|volleyball|natation|كرة السلة|كرة اليد|الكرة الطائرة|السباحة"
    if ($isOtherSport) { return $false }
    return $true
}

function Resolve-PublisherSourceId {
    param([string]$PublisherName, [string]$PublisherUrl, [string]$DefaultSourceId)
    $hay = ($PublisherName + " " + $PublisherUrl).ToLowerInvariant()
    if ($hay -match "mosaique|موزاييك") { return "mosaiquefm" }
    if ($hay -match "kawarji|كوارجي") { return "kawarji" }
    if ($hay -match "diwan|ديوان") { return "diwanfm" }
    if ($hay -match "jawhara|جوهرة") { return "jawharafm" }
    if ($hay -match "lapresse|la presse") { return "lapresse" }
    if ($hay -match "lequotidien|le quotidien") { return "lequotidien" }
    if ($hay -match "tunisienumerique|tunisie numérique|تونس الرقمية") { return "tunisienumerique" }
    if ($hay -match "foot24|فوت 24|فوت24") { return "foot24" }
    if ($hay -match "footballtunisien") { return "footballtunisien" }
    if ($hay -match "cafonline|caf") { return "cafonline" }
    if ($hay -match "bein") { return "beinsports" }
    if ($hay -match "winwin|kooora|وين وين|كووورة") { return "winwin" }
    if ($hay -match "transfermarkt") { return "transfermarkt" }
    if ($hay -match "allafrica|ysscores|sofascore|flashscore") { return "allafrica" }
    if ($hay -match "nessma|tuniscope|gnet|نسمة|تونيسكوب") { return "nessma_tuniscope" }
    if ($hay -match "clubafricain") { return "ca_portal" }
    return $DefaultSourceId
}

function Classify-Topic {
    param([string]$Title, [string]$Summary, [string]$SourceId)
    $text = ($Title + " " + $Summary).ToLowerInvariant()
    if ($SourceId -eq "ca_youtube" -or $text -match "communiqué|بلاغ|officiel|رسمي|passeportenligne") {
        if ($text -match "ligue des champions|caf|zamalek|الزمالك|دوري أبطال") { return "caf" }
        return "official"
    }
    if ($text -match "ligue des champions|caf|zamalek|mc alger|الزمالك|دوري أبطال|إفريقيا|قاري") { return "caf" }
    if ($text -match "mercato|transfert|recrutement|contrat|signature|ميركاتو|انتداب|تعاقد|صفقة|رحيل") { return "mercato" }
    if ($text -match "blessure|infirmerie|forfait|kanzari|kanté|diatta|entraînement|compo|liste|إصابة|الكنزاري|قائمة|تدريبات|تشكيلة|عودة") { return "squad" }
    return "ligue1"
}

function Get-KeywordSignature {
    param([string]$Title)
    $clean = $Title.ToLowerInvariant()
    $clean = [regex]::Replace($clean, "[^\p{L}\p{N}\s]", " ")
    $words = $clean -split "\s+" | Where-Object {
        $_.Length -ge 4 -and $_ -notin @(
            "club", "africain", "tunisie", "football", "pour", "avec", "dans", "contre",
            "النادي", "الإفريقي", "الافريقي", "تونس", "مباراة", "فريق", "كرة", "القدم"
        )
    }
    return ($words | Select-Object -Unique)
}

function Parse-DateSafe {
    param([string]$DateStr)
    if ([string]::IsNullOrWhiteSpace($DateStr)) { return (Get-Date).ToUniversalTime() }
    $normalized = $DateStr.Trim()
    if ($normalized -match "^(\d{4}-\d{2}-\d{2})UTC(\d{2}:\d{2}):\d+$") {
        $normalized = "$($Matches[1])T$($Matches[2]):00Z"
    }
    try {
        return ([DateTimeOffset]::Parse($normalized)).UtcDateTime
    } catch {
        return (Get-Date).ToUniversalTime()
    }
}

function Get-CachedArticlesForFeed {
    param($PrevNews, $Feed)
    if (-not $PrevNews -or -not $PrevNews.articles) { return @() }
    $fid = [string]$Feed.id
    $sid = [string]$Feed.sourceId
    $flang = [string]$Feed.lang

    return @($PrevNews.articles | Where-Object {
        if ($_.PSObject.Properties["feedId"] -and -not [string]::IsNullOrWhiteSpace([string]$_.feedId)) {
            return ([string]$_.feedId -eq $fid)
        }
        if ($sid -like "google_news_*") {
            return ([string]$_.lang -eq $flang -and [string]$_.sourceId -notin @("ca_youtube", "mosaiquefm", "kawarji", "diwanfm"))
        }
        return ([string]$_.sourceId -eq $sid -and [string]$_.lang -eq $flang)
    })
}

$RawItems = New-Object System.Collections.Generic.List[object]
$FeedStatuses = New-Object System.Collections.Generic.List[object]

foreach ($feed in $Config.feeds) {
    if ($null -ne $feed.enabled -and -not [bool]$feed.enabled) {
        continue
    }
    $status = [ordered]@{
        id = $feed.id
        url = $feed.url
        lang = $feed.lang
        ok = $false
        fetchedCount = 0
        keptCount = 0
        usedCache = $false
        discoveredUrl = $null
        error = $null
    }
    try {
        $rawBody = Fetch-Utf8Text -Url $feed.url
        $xmlText = Sanitize-FeedXml $rawBody

        # Auto-discover RSS/Atom feed if URL returned an HTML webpage instead of XML
        if ($xmlText -match "^(?i)\s*(<!doctype\s+html|<html[\s>])") {
            $discovered = Discover-FeedUrlFromHtml -HtmlText $rawBody -BaseUrl $feed.url
            if ($discovered) {
                $status.discoveredUrl = $discovered
                $xmlText = Sanitize-FeedXml (Fetch-Utf8Text -Url $discovered)
            }
        }

        [xml]$doc = $xmlText

        $isAtom = ($null -ne $doc.DocumentElement -and $doc.DocumentElement.LocalName -eq "feed")

        if ($isAtom) {
            $ns = New-Object System.Xml.XmlNamespaceManager($doc.NameTable)
            $ns.AddNamespace("atom", "http://www.w3.org/2005/Atom")
            $ns.AddNamespace("media", "http://search.yahoo.com/mrss/")
            $ns.AddNamespace("dc", "http://purl.org/dc/elements/1.1/")
            $entries = $doc.SelectNodes("//atom:entry", $ns)
            if (-not $entries -or $entries.Count -eq 0) {
                $entries = $doc.SelectNodes("//*[local-name()='entry']")
            }
            $status.fetchedCount = $entries.Count
            foreach ($entry in $entries) {
                $title = Select-FirstNodeText -Parent $entry -XPaths @("atom:title", "*[local-name()='title']") -NsMgr $ns
                $link = Select-FirstNodeText -Parent $entry -XPaths @("atom:link[@rel='alternate']/@href", "atom:link/@href", "*[local-name()='link'][@rel='alternate']/@href", "*[local-name()='link']/@href", "*[local-name()='link']") -NsMgr $ns
                $pub = Select-FirstNodeText -Parent $entry -XPaths @("atom:published", "atom:updated", "dc:date", "*[local-name()='published']", "*[local-name()='updated']") -NsMgr $ns

                $rawDesc = Select-FirstNodeText -Parent $entry -XPaths @("media:group/media:description", "atom:summary", "atom:content", "*[local-name()='summary']", "*[local-name()='content']") -NsMgr $ns
                $thumb = Select-FirstNodeText -Parent $entry -XPaths @("media:group/media:thumbnail/@url", "media:thumbnail/@url", "media:content/@url") -NsMgr $ns
                $summary = Clean-Html $rawDesc

                $cleanTitle = Clean-Html $title
                if ([string]::IsNullOrWhiteSpace($cleanTitle) -or [string]::IsNullOrWhiteSpace($link)) {
                    continue
                }
                if ($feed.filterRequired -and -not (Is-ClubAfricainFootball -Title $cleanTitle -Summary $summary)) {
                    continue
                }

                $dt = Parse-DateSafe $pub
                $src = $SourcesById[$feed.sourceId]
                $vidList = @()
                if ($feed.type -eq "youtube_atom") {
                    $vn = Normalize-VideoEmbed -RawUrl $link
                    if ($vn) { $vidList = @($vn) }
                }
                $imgList = if (-not [string]::IsNullOrWhiteSpace($thumb)) { @($thumb) } else { @() }
                $RawItems.Add([PSCustomObject]@{
                    feedId = $feed.id
                    title = $cleanTitle
                    summary = $summary
                    body = ""
                    url = $link
                    sourceUrl = $link
                    thumbnail = $thumb
                    images = (To-StrictArray $imgList)
                    videos = (To-StrictArray $vidList)
                    publishedAt = $dt.ToString("o")
                    publishedUtc = $dt
                    lang = $feed.lang
                    sourceId = $feed.sourceId
                    sourceName = $src.name
                    sourceNameAr = $src.nameAr
                    sourceDomain = $src.domain
                    topic = (Classify-Topic -Title $cleanTitle -Summary $summary -SourceId $feed.sourceId)
                    isVideo = ($feed.type -eq "youtube_atom")
                })
                $status.keptCount++
            }
        } else {
            $rssNs = New-Object System.Xml.XmlNamespaceManager($doc.NameTable)
            $rssNs.AddNamespace("dc", "http://purl.org/dc/elements/1.1/")
            $rssNs.AddNamespace("content", "http://purl.org/rss/1.0/modules/content/")
            $rssNs.AddNamespace("media", "http://search.yahoo.com/mrss/")
            $items = $doc.SelectNodes("//*[local-name()='item']")
            $status.fetchedCount = $items.Count
            foreach ($item in $items) {
                $rawTitle = Select-FirstNodeText -Parent $item -XPaths @("*[local-name()='title']") -NsMgr $rssNs
                $link = Select-FirstNodeText -Parent $item -XPaths @("*[local-name()='link']", "*[local-name()='guid'][starts-with(.,'http')]") -NsMgr $rssNs
                $pub = Select-FirstNodeText -Parent $item -XPaths @("*[local-name()='pubDate']", "dc:date", "*[local-name()='published']", "*[local-name()='updated']") -NsMgr $rssNs
                $rawDesc = Select-FirstNodeText -Parent $item -XPaths @("*[local-name()='description']", "content:encoded", "*[local-name()='summary']") -NsMgr $rssNs
                $desc = Clean-Html $rawDesc
                $encodedBody = Select-FirstNodeText -Parent $item -XPaths @("content:encoded") -NsMgr $rssNs
                $rawBodySource = if (-not [string]::IsNullOrWhiteSpace($encodedBody)) { $encodedBody } else { $rawDesc }
                $rssBody = Clean-HtmlFull $rawBodySource
                if ($rssBody.Length -lt 220) { $rssBody = "" }

                $rssThumb = Select-FirstNodeText -Parent $item -XPaths @("media:content/@url", "media:thumbnail/@url", "*[local-name()='enclosure']/@url") -NsMgr $rssNs

                $resolvedSourceId = $feed.sourceId
                $cleanTitle = Clean-Html $rawTitle
                $publisherLabel = ""

                if ($feed.type -eq "google_news_rss") {
                    $pubNode = $item.SelectSingleNode("*[local-name()='source']")
                    $pubName = if ($pubNode) { $pubNode.InnerText } else { "" }
                    $pubUrl = if ($pubNode) { $pubNode.GetAttribute("url") } else { "" }
                    $publisherLabel = $pubName
                    if (-not [string]::IsNullOrWhiteSpace($pubName)) {
                        $suffix = " - " + $pubName
                        if ($cleanTitle.EndsWith($suffix)) {
                            $cleanTitle = $cleanTitle.Substring(0, $cleanTitle.Length - $suffix.Length).Trim()
                        }
                    }
                    $resolvedSourceId = Resolve-PublisherSourceId -PublisherName $pubName -PublisherUrl $pubUrl -DefaultSourceId $feed.sourceId
                    # Google News RSS description often repeats title + source; avoid noisy duplicate text
                    if ($desc.StartsWith($cleanTitle)) {
                        $desc = ""
                    }
                    $rssBody = ""
                }

                if ([string]::IsNullOrWhiteSpace($cleanTitle) -or [string]::IsNullOrWhiteSpace($link)) {
                    continue
                }
                if ($feed.filterRequired -and -not (Is-ClubAfricainFootball -Title $cleanTitle -Summary $desc)) {
                    continue
                }

                $dt = Parse-DateSafe $pub
                $src = if ($SourcesById.ContainsKey($resolvedSourceId)) { $SourcesById[$resolvedSourceId] } else { $SourcesById[$feed.sourceId] }
                $displaySourceName = if ($src.id -like "google_news_*" -and -not [string]::IsNullOrWhiteSpace($publisherLabel)) { $publisherLabel } else { $src.name }
                $displaySourceNameAr = if ($src.id -like "google_news_*" -and -not [string]::IsNullOrWhiteSpace($publisherLabel)) { $publisherLabel } else { $src.nameAr }

                $rssImgs = New-Object System.Collections.Generic.List[string]
                $rssVids = @()
                if (-not [string]::IsNullOrWhiteSpace($rssThumb) -and (Is-ContentImageUrl $rssThumb)) {
                    $rssImgs.Add($rssThumb)
                }
                if ($feed.type -ne "google_news_rss" -and $rawBodySource -match '(?i)<(?:img|iframe|video)') {
                    $rssMedia = Extract-ArticleContentFromHtml -Html $rawBodySource -BaseUrl $link
                    foreach ($rim in $rssMedia.images) {
                        if (-not ($rssImgs -contains $rim)) { $rssImgs.Add($rim) }
                    }
                    if ($rssMedia.videos.Count -gt 0) { $rssVids = @($rssMedia.videos) }
                    if ([string]::IsNullOrWhiteSpace($rssThumb) -and $rssImgs.Count -gt 0) { $rssThumb = $rssImgs[0] }
                }

                $RawItems.Add([PSCustomObject]@{
                    feedId = $feed.id
                    title = $cleanTitle
                    summary = $desc
                    body = $rssBody
                    url = $link
                    sourceUrl = $link
                    thumbnail = $rssThumb
                    images = (To-StrictArray $rssImgs)
                    videos = (To-StrictArray $rssVids)
                    publishedAt = $dt.ToString("o")
                    publishedUtc = $dt
                    lang = $feed.lang
                    sourceId = $src.id
                    sourceName = $displaySourceName
                    sourceNameAr = $displaySourceNameAr
                    sourceDomain = $src.domain
                    topic = (Classify-Topic -Title $cleanTitle -Summary $desc -SourceId $src.id)
                    isVideo = $false
                })
                $status.keptCount++
            }
        }
        $status.ok = $true
    } catch {
        $status.error = $_.Exception.Message
        $cached = Get-CachedArticlesForFeed -PrevNews $PrevNews -Feed $feed
        if ($cached.Count -gt 0) {
            $status.usedCache = $true
            foreach ($ca in $cached) {
                $dtCached = Parse-DateSafe ([string]$ca.publishedAt)
                $RawItems.Add([PSCustomObject]@{
                    feedId = $feed.id
                    title = [string]$ca.title
                    summary = [string]$ca.summary
                    body = if ($ca.body) { [string]$ca.body } else { "" }
                    url = [string]$ca.url
                    sourceUrl = if ($ca.PSObject.Properties["sourceUrl"] -and $ca.sourceUrl) { [string]$ca.sourceUrl } else { [string]$ca.url }
                    thumbnail = [string]$ca.thumbnail
                    images = if ($ca.PSObject.Properties["images"] -and $ca.images) { @($ca.images) } else { @() }
                    videos = if ($ca.PSObject.Properties["videos"] -and $ca.videos) { @($ca.videos) } else { @() }
                    publishedAt = $dtCached.ToString("o")
                    publishedUtc = $dtCached
                    lang = [string]$ca.lang
                    sourceId = [string]$ca.sourceId
                    sourceName = [string]$ca.sourceName
                    sourceNameAr = [string]$ca.sourceNameAr
                    sourceDomain = [string]$ca.sourceDomain
                    topic = [string]$ca.topic
                    isVideo = [bool]$ca.isVideo
                })
                $status.keptCount++
            }
        }
    }
    $FeedStatuses.Add([PSCustomObject]$status)
}

# Deduplicate by URL and near-identical titles
$SeenUrls = @{}
$UniqueItems = New-Object System.Collections.Generic.List[object]
foreach ($it in ($RawItems | Sort-Object publishedUtc -Descending)) {
    if ([string]::IsNullOrWhiteSpace($it.url)) { continue }
    if ($SeenUrls.ContainsKey($it.url)) { continue }
    $SeenUrls[$it.url] = $true
    $UniqueItems.Add($it)
}

# Fallback cache already restored per failed feed inside catch; deduplicate and preserve any unmatched legacy items if needed
$FailedFeeds = @($FeedStatuses | Where-Object { -not $_.ok -and -not $_.usedCache })
if ($FailedFeeds.Count -gt 0 -and $ExistingArticlesList.Count -gt 0) {
    foreach ($pa in $ExistingArticlesList) {
        if (-not $pa.url -or $SeenUrls.ContainsKey([string]$pa.url)) { continue }
        $dtPrev = Parse-DateSafe ([string]$pa.publishedAt)
        $SeenUrls[[string]$pa.url] = $true
        $UniqueItems.Add([PSCustomObject]@{
            feedId = if ($pa.PSObject.Properties["feedId"]) { [string]$pa.feedId } else { "" }
            title = [string]$pa.title
            summary = [string]$pa.summary
            body = if ($pa.body) { [string]$pa.body } else { "" }
            url = [string]$pa.url
            sourceUrl = if ($pa.PSObject.Properties["sourceUrl"] -and $pa.sourceUrl) { [string]$pa.sourceUrl } else { [string]$pa.url }
            thumbnail = [string]$pa.thumbnail
            images = if ($pa.PSObject.Properties["images"] -and $pa.images) { @($pa.images) } else { @() }
            videos = if ($pa.PSObject.Properties["videos"] -and $pa.videos) { @($pa.videos) } else { @() }
            publishedAt = [string]$pa.publishedAt
            publishedUtc = $dtPrev
            lang = [string]$pa.lang
            sourceId = [string]$pa.sourceId
            sourceName = [string]$pa.sourceName
            sourceNameAr = [string]$pa.sourceNameAr
            sourceDomain = [string]$pa.sourceDomain
            topic = [string]$pa.topic
            isVideo = [bool]$pa.isVideo
        })
    }
}

$NowUtc = (Get-Date).ToUniversalTime()
$KeywordsMap = @{}
for ($i = 0; $i -lt $UniqueItems.Count; $i++) {
    $KeywordsMap[$i] = Get-KeywordSignature -Title $UniqueItems[$i].title
}

$ScoredArticles = New-Object System.Collections.Generic.List[object]
$SourceArticleCounts = @{}

# Batch parallel fetch (up to 120 uncached non-video articles, solving Google News redirects & media)
$HelperScriptPath = Join-Path $PSScriptRoot "cms_helper.ps1"
$FetchedByIndex = @{}
$TargetsToFetch = New-Object System.Collections.Generic.List[object]

for ($i = 0; $i -lt $UniqueItems.Count; $i++) {
    $it = $UniqueItems[$i]
    if ($it.isVideo) { continue }
    $hasCached = $ExistingCacheByUrl.ContainsKey($it.url)
    $cachedItem = if ($hasCached) { $ExistingCacheByUrl[$it.url] } else { $null }
    $alreadyResolved = $cachedItem -and $cachedItem.url -and ($cachedItem.url -notmatch '^https?://news\.google\.com/')
    $hasBody = (-not [string]::IsNullOrWhiteSpace([string]$it.body)) -or ($cachedItem -and -not [string]::IsNullOrWhiteSpace([string]$cachedItem.body))
    if ($hasBody -and ($alreadyResolved -or $it.url -notmatch '^https?://news\.google\.com/')) { continue }
    if ($TargetsToFetch.Count -lt 120) {
        $fetchUrl = if ($alreadyResolved) { [string]$cachedItem.url } else { [string]$it.url }
        $TargetsToFetch.Add([PSCustomObject]@{ idx = $i; url = $fetchUrl })
    }
}

if ($TargetsToFetch.Count -gt 0) {
    $HelperCode = [System.IO.File]::ReadAllText($HelperScriptPath, [System.Text.Encoding]::UTF8)
    $pool = [RunspaceFactory]::CreateRunspacePool(1, 6)
    $pool.Open()
    $jobs = New-Object System.Collections.Generic.List[object]
    foreach ($t in $TargetsToFetch) {
        $ps = [PowerShell]::Create()
        $ps.RunspacePool = $pool
        [void]$ps.AddScript({
            param($helperSrc, $articleUrl, $articleIdx)
            Invoke-Expression $helperSrc
            $res = Fetch-ArticleDetails -Url $articleUrl -TimeoutMs 4500
            return [PSCustomObject]@{ idx = $articleIdx; details = $res }
        }).AddArgument($HelperCode).AddArgument($t.url).AddArgument($t.idx)
        $jobs.Add([PSCustomObject]@{ ps = $ps; handle = $ps.BeginInvoke() })
    }
    foreach ($j in $jobs) {
        try {
            $out = $j.ps.EndInvoke($j.handle)
            foreach ($row in $out) {
                if ($null -ne $row -and $null -ne $row.idx) {
                    $FetchedByIndex[[int]$row.idx] = $row.details
                }
            }
        } catch {} finally {
            $j.ps.Dispose()
        }
    }
    $pool.Close()
    $pool.Dispose()
}

for ($i = 0; $i -lt $UniqueItems.Count; $i++) {
    $it = $UniqueItems[$i]
    $src = $SourcesById[$it.sourceId]
    $baseScore = [int]$src.baseScore

    $artUrl = [string]$it.url
    $artSourceUrl = if ($it.PSObject.Properties["sourceUrl"] -and $it.sourceUrl) { [string]$it.sourceUrl } else { [string]$it.url }
    $artBody = [string]$it.body
    $artThumb = [string]$it.thumbnail
    $artImages = if ($it.PSObject.Properties["images"] -and $it.images) { @($it.images) } else { @() }
    $artVideos = if ($it.PSObject.Properties["videos"] -and $it.videos) { @($it.videos) } else { @() }

    if ($ExistingCacheByUrl.ContainsKey($it.url)) {
        $prev = $ExistingCacheByUrl[$it.url]
        if ($prev.url -and $prev.url -notmatch '^https?://news\.google\.com/') { $artUrl = [string]$prev.url }
        if ([string]::IsNullOrWhiteSpace($artBody) -and $prev.body) { $artBody = [string]$prev.body }
        if ([string]::IsNullOrWhiteSpace($artThumb) -and $prev.thumbnail) { $artThumb = [string]$prev.thumbnail }
        if ($artImages.Count -eq 0 -and $prev.PSObject.Properties["images"] -and $prev.images) { $artImages = @($prev.images) }
        if ($artVideos.Count -eq 0 -and $prev.PSObject.Properties["videos"] -and $prev.videos) { $artVideos = @($prev.videos) }
    }
    if ($FetchedByIndex.ContainsKey($i)) {
        $fetched = $FetchedByIndex[$i]
        if ($fetched.resolvedUrl -and $fetched.resolvedUrl -notmatch '^https?://news\.google\.com/') {
            $artUrl = [string]$fetched.resolvedUrl
        }
        if ([string]::IsNullOrWhiteSpace($artBody) -and $fetched.body) { $artBody = [string]$fetched.body }
        if ([string]::IsNullOrWhiteSpace($artThumb) -and $fetched.thumbnail) { $artThumb = [string]$fetched.thumbnail }
        if ($fetched.images -and $fetched.images.Count -gt 0) { $artImages = @($fetched.images) }
        if ($fetched.videos -and $fetched.videos.Count -gt 0) { $artVideos = @($fetched.videos) }
    }

    $kwA = $KeywordsMap[$i]
    $corroboratingSources = New-Object System.Collections.Generic.HashSet[string]
    if ($kwA.Count -ge 2) {
        for ($j = 0; $j -lt $UniqueItems.Count; $j++) {
            if ($i -eq $j) { continue }
            $other = $UniqueItems[$j]
            if ($other.sourceId -eq $it.sourceId) { continue }
            $hoursDiff = [Math]::Abs(($it.publishedUtc - $other.publishedUtc).TotalHours)
            if ($hoursDiff -gt 72) { continue }
            $kwB = $KeywordsMap[$j]
            $overlap = ($kwA | Where-Object { $kwB -contains $_ }).Count
            if ($overlap -ge 2) {
                [void]$corroboratingSources.Add($other.sourceId)
            }
        }
    }
    $corroborationBonus = [Math]::Min(12, $corroboratingSources.Count * 4)

    $ageHours = ($NowUtc - $it.publishedUtc).TotalHours
    $freshnessDelta = if ($ageHours -le 6) { 4 }
        elseif ($ageHours -le 24) { 0 }
        elseif ($ageHours -le 48) { -4 }
        elseif ($ageHours -le 96) { -8 }
        else { -12 }

    $textCheck = ($it.title + " " + $it.summary).ToLowerInvariant()
    $isSpeculative = $textCheck -match "rumeur|selon nos informations|serait proche|piste|تقارير|أنباء|يقترب من|مفاوضات"
    $rumorPenalty = if ($isSpeculative -and $corroboratingSources.Count -eq 0 -and $src.category -ne "official") { 12 } else { 0 }

    $finalScore = [Math]::Max(0, [Math]::Min(100, $baseScore + $corroborationBonus + $freshnessDelta - $rumorPenalty))

    $verification = if ($src.category -eq "official" -or $it.topic -eq "official") { "official" }
        elseif ($corroboratingSources.Count -ge 1 -or $finalScore -ge 84) { "verified" }
        elseif ($finalScore -ge 72 -and $rumorPenalty -eq 0) { "press" }
        else { "rumor" }

    if (-not $SourceArticleCounts.ContainsKey($src.id)) { $SourceArticleCounts[$src.id] = 0 }
    $SourceArticleCounts[$src.id]++

    $ScoredArticles.Add([PSCustomObject]@{
        id = [System.BitConverter]::ToString(([System.Security.Cryptography.MD5]::Create()).ComputeHash([System.Text.Encoding]::UTF8.GetBytes($artSourceUrl))).Replace("-", "").Substring(0, 12).ToLowerInvariant()
        feedId = $it.feedId
        title = $it.title
        summary = $it.summary
        body = $artBody
        url = $artUrl
        sourceUrl = $artSourceUrl
        thumbnail = $artThumb
        images = (To-StrictArray $artImages)
        videos = (To-StrictArray $artVideos)
        publishedAt = $it.publishedAt
        lang = $it.lang
        topic = $it.topic
        isVideo = $it.isVideo
        sourceId = $src.id
        sourceName = $it.sourceName
        sourceNameAr = $it.sourceNameAr
        sourceDomain = $src.domain
        sourceCategory = $src.category
        score = $finalScore
        verification = $verification
        corroborationCount = $corroboratingSources.Count
        scoreBreakdown = [PSCustomObject]@{
            baseScore = $baseScore
            corroborationBonus = $corroborationBonus
            freshnessDelta = $freshnessDelta
            rumorPenalty = $rumorPenalty
        }
    })
}

# Deduplicate resolved publisher URLs while keeping official videos guaranteed in the output
$FinalUniqueArticles = New-Object System.Collections.Generic.List[object]
$SeenResolved = @{}
foreach ($sa in ($ScoredArticles | Sort-Object @{Expression="publishedAt";Descending=$true}, @{Expression="score";Descending=$true})) {
    $dedupeKey = if ($sa.url) { [string]$sa.url } else { [string]$sa.id }
    if ($SeenResolved.ContainsKey($dedupeKey)) { continue }
    $SeenResolved[$dedupeKey] = $true
    $FinalUniqueArticles.Add($sa)
}

$PressArticles = @($FinalUniqueArticles | Where-Object { -not $_.isVideo } | Select-Object -First 120)
$VideoArticles = @($FinalUniqueArticles | Where-Object { $_.isVideo } | Select-Object -First 15)
$SortedArticles = @($PressArticles + $VideoArticles | Sort-Object @{Expression="publishedAt";Descending=$true}, @{Expression="score";Descending=$true})

$EnrichedSources = foreach ($s in $Config.sources) {
    $cnt = if ($SourceArticleCounts.ContainsKey($s.id)) { $SourceArticleCounts[$s.id] } else { 0 }
    [PSCustomObject]@{
        id = $s.id
        name = $s.name
        nameAr = $s.nameAr
        domain = $s.domain
        url = $s.url
        category = $s.category
        lang = $s.lang
        accessMode = $s.accessMode
        accessModeAr = $s.accessModeAr
        F = $s.F
        R = $s.R
        C = $s.C
        D = $s.D
        B = $s.B
        baseScore = $s.baseScore
        articleCount = $cnt
    }
}

$Payload = [PSCustomObject]@{
    generatedAt = (Get-Date).ToString("o")
    scope = "football-v1"
    totalArticles = $SortedArticles.Count
    feeds = $FeedStatuses
    sources = $EnrichedSources
    articles = $SortedArticles
}

$JsonOutput = ConvertTo-Json -InputObject $Payload -Depth 6
$JsonPath = Join-Path $DataDir "news.json"

$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($JsonPath, $JsonOutput, $Utf8NoBom)

Sync-PublicJsBundle -ProjectRoot $ProjectRoot

Write-Host "Collected $($SortedArticles.Count) football articles across $($FeedStatuses.Count) free feeds."
foreach ($fs in $FeedStatuses) {
    $extra = if ($fs.usedCache) { " [CACHE]" } elseif ($fs.discoveredUrl) { " [AUTO-URL]" } else { "" }
    Write-Host (" - {0}: ok={1}, fetched={2}, kept={3}{4} {5}" -f $fs.id, $fs.ok, $fs.fetchedCount, $fs.keptCount, $extra, $fs.error)
}
