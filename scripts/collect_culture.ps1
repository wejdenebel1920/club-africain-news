param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = "Stop"
if ($PSVersionTable.PSVersion.Major -lt 6) {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
}

. (Join-Path $PSScriptRoot "cms_helper.ps1")

$ConfigPath = [System.IO.Path]::Combine($ProjectRoot, "config", "culture_sources.json")
if (-not (Test-Path $ConfigPath)) {
    throw "Configuration introuvable : $ConfigPath"
}
$Config = Read-Utf8Json -Path $ConfigPath

$TifosAssetsDir = [System.IO.Path]::Combine($ProjectRoot, "public", "assets", "tifos")
if (-not (Test-Path $TifosAssetsDir)) {
    New-Item -ItemType Directory -Path $TifosAssetsDir -Force | Out-Null
}

function Normalize-CultureKey {
    param([string]$Text)
    if ([string]::IsNullOrWhiteSpace($Text)) { return "" }
    $n = $Text.ToLowerInvariant().Trim()
    $n = [regex]::Replace($n, "[\u0640\u064B-\u065F\u0670]", "")
    $n = [regex]::Replace($n, "[^\p{L}\p{N}]+", " ").Trim()
    return $n
}

function Extract-FirstTitleLine {
    param([string]$Message, [string]$Fallback)
    if (-not [string]::IsNullOrWhiteSpace($Message)) {
        foreach ($rawLine in ($Message -split "(?:\r?\n)+")) {
            $line = ([regex]::Replace($rawLine, "\s+", " ")).Trim()
            if ($line.Length -ge 4 -and $line -notmatch '^https?://') {
                if ($line.Length -gt 120) { return ($line.Substring(0, 117) + "...") }
                return $line
            }
        }
    }
    return $Fallback
}

function Download-VerifiedTifoImage {
    param([string]$ImageUrl, [string]$TargetBaseName)
    if ([string]::IsNullOrWhiteSpace($ImageUrl) -or $ImageUrl -notmatch '^https?://') {
        return ""
    }
    try {
        $req = [System.Net.HttpWebRequest]::Create($ImageUrl)
        $req.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) ClubAfricainNewsBot/1.0"
        $req.Timeout = 10000
        $req.ReadWriteTimeout = 10000
        $req.AllowAutoRedirect = $true
        $resp = $req.GetResponse()
        $ct = [string]$resp.ContentType
        $ext = if ($ct -match 'png') { ".png" } elseif ($ct -match 'webp') { ".webp" } else { ".jpg" }
        $ms = New-Object System.IO.MemoryStream
        $resp.GetResponseStream().CopyTo($ms)
        $bytes = $ms.ToArray()
        $ms.Dispose()
        $resp.Close()

        # Skip tiny placeholders / 1x1 pixels / HTML error responses
        if ($bytes.Length -lt 4096 -or ($ct -and $ct -notmatch '(?i)image/')) {
            return ""
        }
        $fileName = "$TargetBaseName$ext"
        $outPath = Join-Path $TifosAssetsDir $fileName
        [System.IO.File]::WriteAllBytes($outPath, $bytes)
        return "assets/tifos/$fileName"
    } catch {
        return ""
    }
}

$SecretsPath = [System.IO.Path]::Combine($ProjectRoot, "config", "secrets.json")
$Secrets = if (Test-Path $SecretsPath) { Read-Utf8Json -Path $SecretsPath } else { $null }
$GraphBase = if ($Config.PSObject.Properties["graphApiBase"] -and $Config.graphApiBase) { ([string]$Config.graphApiBase).TrimEnd('/') } else { "https://graph.facebook.com" }
$ApiVer = if ($Config.graphApiVersion) { [string]$Config.graphApiVersion } else { "v21.0" }
$script:FacebookAuthMode = "none"
$script:FacebookAuthError = $null

function Test-RealCredential {
    param([string]$Val)
    return (-not [string]::IsNullOrWhiteSpace($Val) -and $Val -notmatch '^VOTRE_')
}

function Resolve-FacebookToken {
    if (Test-RealCredential $env:FB_ACCESS_TOKEN) {
        $script:FacebookAuthMode = "env_token"
        return $env:FB_ACCESS_TOKEN.Trim()
    }
    if ($Secrets -and $Secrets.PSObject.Properties["fbAccessToken"] -and (Test-RealCredential ([string]$Secrets.fbAccessToken))) {
        $script:FacebookAuthMode = "secrets_token"
        return ([string]$Secrets.fbAccessToken).Trim()
    }

    $appId = ""
    $appSecret = ""
    if ((Test-RealCredential $env:FB_APP_ID) -and (Test-RealCredential $env:FB_APP_SECRET)) {
        $appId = $env:FB_APP_ID.Trim()
        $appSecret = $env:FB_APP_SECRET.Trim()
        $script:FacebookAuthMode = "env_app"
    } elseif ($Secrets -and $Secrets.PSObject.Properties["fbAppId"] -and $Secrets.PSObject.Properties["fbAppSecret"] `
              -and (Test-RealCredential ([string]$Secrets.fbAppId)) -and (Test-RealCredential ([string]$Secrets.fbAppSecret))) {
        $appId = ([string]$Secrets.fbAppId).Trim()
        $appSecret = ([string]$Secrets.fbAppSecret).Trim()
        $script:FacebookAuthMode = "secrets_app"
    }

    if ($appId -and $appSecret) {
        $oauthUrl = "$GraphBase/$ApiVer/oauth/access_token?client_id=$([System.Uri]::EscapeDataString($appId))&client_secret=$([System.Uri]::EscapeDataString($appSecret))&grant_type=client_credentials"
        try {
            $tokResp = Invoke-GraphGetJson -Url $oauthUrl
            if ($tokResp -and $tokResp.PSObject.Properties["access_token"] -and -not [string]::IsNullOrWhiteSpace([string]$tokResp.access_token)) {
                return ([string]$tokResp.access_token).Trim()
            }
        } catch {
            $script:FacebookAuthError = $_.Exception.Message
        }
        return "$appId|$appSecret"
    }

    $script:FacebookAuthMode = "none"
    return ""
}

function Get-FacebookPostBestImage {
    param($Post)
    if ($Post.PSObject.Properties["full_picture"] -and -not [string]::IsNullOrWhiteSpace([string]$Post.full_picture)) {
        return [string]$Post.full_picture
    }
    if ($Post.PSObject.Properties["attachments"] -and $Post.attachments -and $Post.attachments.data) {
        foreach ($att in @($Post.attachments.data)) {
            if ($att.PSObject.Properties["media"] -and $att.media -and $att.media.PSObject.Properties["image"] -and $att.media.image.src) {
                return [string]$att.media.image.src
            }
            if ($att.PSObject.Properties["subattachments"] -and $att.subattachments -and $att.subattachments.data) {
                foreach ($sub in @($att.subattachments.data)) {
                    if ($sub.PSObject.Properties["media"] -and $sub.media -and $sub.media.PSObject.Properties["image"] -and $sub.media.image.src) {
                        return [string]$sub.media.image.src
                    }
                }
            }
        }
    }
    return ""
}

function Invoke-GraphGetJson {
    param([string]$Url)
    $req = [System.Net.HttpWebRequest]::Create($Url)
    $req.UserAgent = "ClubAfricainNewsBot/1.0"
    $req.Timeout = 10000
    $req.ReadWriteTimeout = 10000
    try {
        $resp = $req.GetResponse()
        $reader = New-Object System.IO.StreamReader($resp.GetResponseStream(), [System.Text.Encoding]::UTF8)
        $raw = $reader.ReadToEnd()
        $reader.Close()
        $resp.Close()
        return ($raw | ConvertFrom-Json)
    } catch [System.Net.WebException] {
        $errBody = ""
        if ($_.Exception.Response) {
            try {
                $er = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream(), [System.Text.Encoding]::UTF8)
                $errBody = $er.ReadToEnd()
                $er.Close()
            } catch {}
        }
        if ($errBody) {
            try {
                $errJson = $errBody | ConvertFrom-Json
                if ($errJson.error -and $errJson.error.message) {
                    throw "Graph API (#$($errJson.error.code)): $($errJson.error.message)"
                }
            } catch {
                if ($_.Exception.Message -match '^Graph API') { throw }
            }
        }
        throw
    }
}

# Load existing curated collections
$TifosData = Get-CultureData -ProjectRoot $ProjectRoot -Kind "tifos"
$SongsData = Get-CultureData -ProjectRoot $ProjectRoot -Kind "songs"

$TifosList = New-Object System.Collections.Generic.List[object]
$SongsList = New-Object System.Collections.Generic.List[object]

$SeenTifoIds = @{}
$SeenTifoUrls = @{}
$SeenTifoTitles = @{}
foreach ($tf in @($TifosData.tifos)) {
    if (-not (Test-TifoHasValidPhoto -ProjectRoot $ProjectRoot -TifoItem $tf)) { continue }
    $TifosList.Add($tf)
    if ($tf.id) { $SeenTifoIds[[string]$tf.id] = $true }
    if ($tf.sourceUrl) { $SeenTifoUrls[[string]$tf.sourceUrl] = $true }
    $tk = Normalize-CultureKey -Text ([string]$tf.title)
    if ($tk) { $SeenTifoTitles[$tk] = $true }
}

$SeenSongIds = @{}
$SeenSongAudioUrls = @{}
$SeenSongTitles = @{}
foreach ($sg in @($SongsData.songs)) {
    if ($null -eq $sg) { continue }
    $SongsList.Add($sg)
    if ($sg.id) { $SeenSongIds[[string]$sg.id] = $true }
    if ($sg.audioUrl) { $SeenSongAudioUrls[[string]$sg.audioUrl] = $true }
    $sk = Normalize-CultureKey -Text ([string]$sg.title)
    if ($sk) { $SeenSongTitles[$sk] = $true }
}

$NewTifosCount = 0
$NewSongsCount = 0
$FbStatuses = New-Object System.Collections.Generic.List[object]
$YtStatuses = New-Object System.Collections.Generic.List[object]

# 1. Meta Graph API collection (developers.facebook.com)
$GlobalToken = Resolve-FacebookToken
$Limit = if ($Config.maxPostsPerPage) { [int]$Config.maxPostsPerPage } else { 25 }
$TifoRx = [string]$Config.tifoKeywordsRegex
$SongRx = [string]$Config.songKeywordsRegex
$CaRx = [string]$Config.caContextRegex

foreach ($page in @($Config.facebookPages)) {
    if ($null -ne $page.enabled -and -not [bool]$page.enabled) { continue }
    $pageToken = $GlobalToken
    if ($page.PSObject.Properties["pageAccessTokenEnv"] -and $page.pageAccessTokenEnv) {
        $envName = [string]$page.pageAccessTokenEnv
        $envVal = [Environment]::GetEnvironmentVariable($envName)
        if (Test-RealCredential $envVal) {
            $pageToken = $envVal.Trim()
        } elseif ($Secrets -and $Secrets.PSObject.Properties["fbPageTokens"] -and $Secrets.fbPageTokens -and $Secrets.fbPageTokens.PSObject.Properties[$envName]) {
            $secPageTok = [string]$Secrets.fbPageTokens.$envName
            if (Test-RealCredential $secPageTok) { $pageToken = $secPageTok.Trim() }
        }
    }
    if ($Secrets -and $Secrets.PSObject.Properties["fbPageTokens"] -and $Secrets.fbPageTokens -and $Secrets.fbPageTokens.PSObject.Properties[[string]$page.id]) {
        $secById = [string]$Secrets.fbPageTokens.([string]$page.id)
        if (Test-RealCredential $secById) { $pageToken = $secById.Trim() }
    }

    $st = [ordered]@{
        id = [string]$page.id
        name = [string]$page.name
        ok = $false
        fetched = 0
        addedTifos = 0
        addedSongs = 0
        error = $null
    }

    if ([string]::IsNullOrWhiteSpace($pageToken)) {
        $st.error = if ($script:FacebookAuthError) { $script:FacebookAuthError } else { "Token developers.facebook.com absent (FB_ACCESS_TOKEN ou FB_APP_ID/FB_APP_SECRET)." }
        $FbStatuses.Add([PSCustomObject]$st)
        continue
    }

    try {
        $fields = [System.Uri]::EscapeDataString("id,message,created_time,permalink_url,full_picture,attachments{media,subattachments,type,url}")
        $tokEsc = [System.Uri]::EscapeDataString($pageToken)
        $graphUrl = "$GraphBase/$ApiVer/$([System.Uri]::EscapeDataString([string]$page.id))/posts?fields=$fields&limit=$Limit&access_token=$tokEsc"
        $resp = Invoke-GraphGetJson -Url $graphUrl
        $posts = if ($resp -and $resp.data) { @($resp.data) } else { @() }
        $st.fetched = $posts.Count

        foreach ($post in $posts) {
            $msg = if ($post.PSObject.Properties["message"]) { [string]$post.message } else { "" }
            $permalink = if ($post.PSObject.Properties["permalink_url"]) { [string]$post.permalink_url } else { "" }
            if ([string]::IsNullOrWhiteSpace($msg) -and [string]::IsNullOrWhiteSpace($permalink)) { continue }
            if ($page.requireCaContext -and $msg -notmatch $CaRx) { continue }

            $createdRaw = if ($post.PSObject.Properties["created_time"]) { [string]$post.created_time } else { "" }
            $dt = try { ([DateTimeOffset]::Parse($createdRaw)).UtcDateTime } catch { (Get-Date).ToUniversalTime() }
            $dateStr = $dt.ToString("yyyy-MM-dd")
            $yearInt = [int]$dt.Year
            $postHash = (Get-Sha256Hex -Text ([string]$post.id)).Substring(0, 10)

            $bestImg = Get-FacebookPostBestImage -Post $post
            $isTifo = (-not [string]::IsNullOrWhiteSpace($bestImg)) -and ($msg -match $TifoRx)
            $isSong = (-not $isTifo) -and ($msg -match $SongRx)

            if ($isTifo) {
                $tifoId = "tifo_fb_$postHash"
                $title = Extract-FirstTitleLine -Message $msg -Fallback "$($page.name) — Tifo ($dateStr)"
                $tk = Normalize-CultureKey -Text $title
                if ($SeenTifoIds.ContainsKey($tifoId) -or ($permalink -and $SeenTifoUrls.ContainsKey($permalink)) -or ($tk -and $SeenTifoTitles.ContainsKey($tk))) {
                    continue
                }
                $localImg = Download-VerifiedTifoImage -ImageUrl $bestImg -TargetBaseName "fb-$dateStr-$postHash"
                if ([string]::IsNullOrWhiteSpace($localImg)) { continue }

                $isAr = ($title -match '[\u0600-\u06FF]')
                $newTifo = [PSCustomObject]@{
                    id = $tifoId
                    title = $title
                    titleAr = if ($isAr) { $title } else { "" }
                    group = [string]$page.group
                    groupCode = [string]$page.groupCode
                    creator = [string]$page.name
                    date = $dateStr
                    year = $yearInt
                    match = "Club Africain ($dateStr)"
                    competition = "Curva Nord / Tribunes"
                    stadium = "Stade Hammadi Agrebi, Radès"
                    bannerText = ""
                    story = $msg.Trim()
                    imageUrl = $localImg
                    sourceUrl = $permalink
                }
                if (Test-TifoHasValidPhoto -ProjectRoot $ProjectRoot -TifoItem $newTifo) {
                    $TifosList.Add($newTifo)
                    $SeenTifoIds[$tifoId] = $true
                    if ($permalink) { $SeenTifoUrls[$permalink] = $true }
                    if ($tk) { $SeenTifoTitles[$tk] = $true }
                    $st.addedTifos++
                    $NewTifosCount++
                }
            } elseif ($isSong) {
                $songId = "song_fb_$postHash"
                $title = Extract-FirstTitleLine -Message $msg -Fallback "$($page.name) — Chant ($dateStr)"
                $sk = Normalize-CultureKey -Text $title
                $audioUrl = $permalink
                if ($msg -match '(https?://(?:www\.)?(?:youtube\.com|youtu\.be)/[^\s]+)') {
                    $audioUrl = $Matches[1]
                }
                if ($SeenSongIds.ContainsKey($songId) -or ($audioUrl -and $SeenSongAudioUrls.ContainsKey($audioUrl)) -or ($sk -and $SeenSongTitles.ContainsKey($sk))) {
                    continue
                }
                $isAr = ($msg -match '[\u0600-\u06FF]')
                $newSong = [PSCustomObject]@{
                    id = $songId
                    title = $title
                    titleAr = if ($isAr) { $title } else { "" }
                    group = [string]$page.group
                    groupCode = [string]$page.groupCode
                    creator = [string]$page.name
                    album = "Publication Facebook ($yearInt)"
                    date = $dateStr
                    year = $yearInt
                    lang = if ($isAr) { "ar" } else { "fr" }
                    theme = "Curva Nord & Fierté"
                    lyrics = $msg.Trim()
                    story = "Publié sur la page officielle $($page.name) le $dateStr."
                    audioUrl = $audioUrl
                }
                $SongsList.Add($newSong)
                $SeenSongIds[$songId] = $true
                if ($audioUrl) { $SeenSongAudioUrls[$audioUrl] = $true }
                if ($sk) { $SeenSongTitles[$sk] = $true }
                $st.addedSongs++
                $NewSongsCount++
            }
        }
        $st.ok = $true
    } catch {
        $st.error = $_.Exception.Message
    }
    $FbStatuses.Add([PSCustomObject]$st)
}

# 2. YouTube Official Ultra Channels (free Atom feeds, no Facebook token required)
foreach ($yt in @($Config.youtubeSongChannels)) {
    if ($null -ne $yt.enabled -and -not [bool]$yt.enabled) { continue }
    $ytUrl = "https://www.youtube.com/feeds/videos.xml?channel_id=$([string]$yt.channelId)"
    $st = [ordered]@{
        id = [string]$yt.id
        name = [string]$yt.name
        ok = $false
        fetched = 0
        addedTifos = 0
        addedSongs = 0
        error = $null
    }
    try {
        $wc = New-Object System.Net.WebClient
        $wc.Encoding = [System.Text.Encoding]::UTF8
        $wc.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) ClubAfricainNewsBot/1.0")
        $xmlText = $wc.DownloadString($ytUrl)
        [xml]$doc = $xmlText

        $ns = New-Object System.Xml.XmlNamespaceManager($doc.NameTable)
        $ns.AddNamespace("atom", "http://www.w3.org/2005/Atom")
        $ns.AddNamespace("media", "http://search.yahoo.com/mrss/")
        $entries = $doc.SelectNodes("//atom:entry", $ns)
        $st.fetched = $entries.Count

        $minYear = if ($yt.minYear) { [int]$yt.minYear } else { 2024 }
        foreach ($entry in $entries) {
            $titleNode = $entry.SelectSingleNode("atom:title", $ns)
            $title = if ($titleNode) { $titleNode.InnerText.Trim() } else { "" }
            $linkNode = $entry.SelectSingleNode("atom:link[@rel='alternate']", $ns)
            $audioUrl = if ($linkNode) { $linkNode.GetAttribute("href") } else { "" }
            $pubNode = $entry.SelectSingleNode("atom:published", $ns)
            $pubRaw = if ($pubNode) { $pubNode.InnerText } else { "" }
            $descNode = $entry.SelectSingleNode("media:group/media:description", $ns)
            $desc = if ($descNode) { $descNode.InnerText.Trim() } else { "" }
            $thumbNode = $entry.SelectSingleNode("media:group/media:thumbnail", $ns)
            $thumbUrl = if ($thumbNode) { $thumbNode.GetAttribute("url") } else { "" }

            if ([string]::IsNullOrWhiteSpace($title) -or [string]::IsNullOrWhiteSpace($audioUrl)) { continue }
            $dt = try { ([DateTimeOffset]::Parse($pubRaw)).UtcDateTime } catch { (Get-Date).ToUniversalTime() }
            if ($dt.Year -lt $minYear) { continue }
            if ($title -match '(?i)\b(teasing|teaser|communiqu[eé]|match\s+highlight|résumé)\b') { continue }

            $ytHash = (Get-Sha256Hex -Text $audioUrl).Substring(0, 10)
            $isYtTifo = ($title -match '(?i)\b(tifo|dakhla|choreo|chor[eé]graphie|voile)\b|دخلة|تيفو|كوريغرافي') -and ($title -notmatch '(?i)\b(paroles|lyrics|audio|mp3|album|chanson|chant)\b|أغنية|كلمات') -and (-not [string]::IsNullOrWhiteSpace($thumbUrl))
            if ($isYtTifo) {
                $tifoId = "tifo_yt_$ytHash"
                $tk = Normalize-CultureKey -Text $title
                if (-not ($SeenTifoIds.ContainsKey($tifoId) -or $SeenTifoUrls.ContainsKey($audioUrl) -or ($tk -and $SeenTifoTitles.ContainsKey($tk)))) {
                    $dateStrYt = $dt.ToString("yyyy-MM-dd")
                    $localImgYt = Download-VerifiedTifoImage -ImageUrl $thumbUrl -TargetBaseName "yt-$dateStrYt-$ytHash"
                    if (-not [string]::IsNullOrWhiteSpace($localImgYt)) {
                        $isArYt = ($title -match '[\u0600-\u06FF]')
                        $newYtTifo = [PSCustomObject]@{
                            id = $tifoId
                            title = $title
                            titleAr = if ($isArYt) { $title } else { "" }
                            group = [string]$yt.group
                            groupCode = [string]$yt.groupCode
                            creator = [string]$yt.name
                            date = $dateStrYt
                            year = [int]$dt.Year
                            match = "Club Africain ($dateStrYt)"
                            competition = "Curva Nord / Tribunes"
                            stadium = "Stade Hammadi Agrebi, Radès"
                            bannerText = ""
                            story = if (-not [string]::IsNullOrWhiteSpace($desc)) { $desc } else { "Vidéo officielle publiée sur $($yt.name) le $dateStrYt." }
                            imageUrl = $localImgYt
                            sourceUrl = $audioUrl
                        }
                        if (Test-TifoHasValidPhoto -ProjectRoot $ProjectRoot -TifoItem $newYtTifo) {
                            $TifosList.Add($newYtTifo)
                            $SeenTifoIds[$tifoId] = $true
                            $SeenTifoUrls[$audioUrl] = $true
                            if ($tk) { $SeenTifoTitles[$tk] = $true }
                            $st.addedTifos++
                            $NewTifosCount++
                        }
                    }
                }
                continue
            }

            $songId = "song_yt_$ytHash"
            $sk = Normalize-CultureKey -Text $title
            if ($SeenSongIds.ContainsKey($songId) -or $SeenSongAudioUrls.ContainsKey($audioUrl) -or ($sk -and $SeenSongTitles.ContainsKey($sk))) {
                continue
            }

            $isAr = ($title -match '[\u0600-\u06FF]')
            $lyricsText = if (-not [string]::IsNullOrWhiteSpace($desc)) { $desc } else { "Chant officiel publié sur $($yt.name) ($($dt.ToString('yyyy-MM-dd')))." }
            $newSong = [PSCustomObject]@{
                id = $songId
                title = $title
                titleAr = if ($isAr) { $title } else { "" }
                group = [string]$yt.group
                groupCode = [string]$yt.groupCode
                creator = [string]$yt.group
                album = "$($yt.group) ($($dt.Year))"
                date = $dt.ToString("yyyy-MM-dd")
                year = [int]$dt.Year
                lang = if ($isAr) { "ar" } else { "fr" }
                theme = if ($yt.defaultTheme) { [string]$yt.defaultTheme } else { "Curva Nord & Fierté" }
                lyrics = $lyricsText
                story = "Audio/Vidéo officiel publié sur la chaîne $($yt.name) le $($dt.ToString('yyyy-MM-dd'))."
                audioUrl = $audioUrl
            }
            $SongsList.Add($newSong)
            $SeenSongIds[$songId] = $true
            $SeenSongAudioUrls[$audioUrl] = $true
            if ($sk) { $SeenSongTitles[$sk] = $true }
            $st.addedSongs++
            $NewSongsCount++
        }
        $st.ok = $true
    } catch {
        $st.error = $_.Exception.Message
    }
    $YtStatuses.Add([PSCustomObject]$st)
}

# Sort newest first and persist both tifos & songs
$SortedTifos = To-StrictArray @($TifosList | Sort-Object @{Expression = "date"; Descending = $true}, @{Expression = "year"; Descending = $true})
$SortedSongs = To-StrictArray @($SongsList | Sort-Object @{Expression = "date"; Descending = $true}, @{Expression = "year"; Descending = $true})

Save-CultureData -ProjectRoot $ProjectRoot -Kind "tifos" -ItemsList $SortedTifos
Save-CultureData -ProjectRoot $ProjectRoot -Kind "songs" -ItemsList $SortedSongs

$SyncReport = [PSCustomObject]@{
    generatedAt = (Get-Date).ToString("o")
    facebookConfigured = (-not [string]::IsNullOrWhiteSpace($GlobalToken))
    facebookAuthMode = $script:FacebookAuthMode
    totalTifos = $SortedTifos.Count
    totalSongs = $SortedSongs.Count
    newTifosAdded = $NewTifosCount
    newSongsAdded = $NewSongsCount
    facebookPages = $FbStatuses.ToArray()
    youtubeChannels = $YtStatuses.ToArray()
}
Write-Utf8Json -Path ([System.IO.Path]::Combine($ProjectRoot, "data", "culture_sync.json")) -Object $SyncReport -Depth 8

Write-Host "Culture sync complete: $($SortedTifos.Count) tifos (+$NewTifosCount), $($SortedSongs.Count) songs (+$NewSongsCount)."
foreach ($fs in $FbStatuses) {
    Write-Host (" - FB {0}: ok={1}, fetched={2}, +tifos={3}, +songs={4} {5}" -f $fs.id, $fs.ok, $fs.fetched, $fs.addedTifos, $fs.addedSongs, $fs.error)
}
foreach ($ys in $YtStatuses) {
    Write-Host (" - YT {0}: ok={1}, fetched={2}, +tifos={3}, +songs={4} {5}" -f $ys.id, $ys.ok, $ys.fetched, $ys.addedTifos, $ys.addedSongs, $ys.error)
}
