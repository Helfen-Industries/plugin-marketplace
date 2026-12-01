param(
    [Parameter(Mandatory)][string]$PlanFolder,
    [Parameter(Mandatory)][string]$HtmlFile,
    [Parameter(Mandatory)][int]$WorkItemId,
    [Parameter(Mandatory)][string]$ProjectUrl
)

# Posts an approved screenshot document as one HTML comment on an Azure DevOps work item.
# Screenshots in <PlanFolder>\screenshots are uploaded as attachments and referenced by URL.
# Run with: powershell -NoProfile -File Post-AdoDoc.ps1 ...  (a direct call in the agent terminal can silently do nothing)
$ErrorActionPreference = 'Stop'
$ProjectUrl = $ProjectUrl.TrimEnd('/')

$token = az account get-access-token --resource 499b84ac-1321-427f-aa17-267ca6975798 --query accessToken -o tsv
if (-not $token) { throw 'No Azure DevOps token; run az login first.' }
$auth = @{ Authorization = "Bearer $token" }

$html = [IO.File]::ReadAllText((Join-Path $PlanFolder $HtmlFile), [Text.Encoding]::UTF8)
$references = [regex]::Matches($html, '(?<tag><img [^>]*?src="screenshots/(?<img>[^"]+\.png)"[^>]*>)|(?<ph>\[Bild (?<phimg>[^\]]+\.png)\])')
$uploaded = @{}
foreach ($reference in $references) {
    $name = if ($reference.Groups['img'].Success) { $reference.Groups['img'].Value } else { $reference.Groups['phimg'].Value }
    if (-not $uploaded.ContainsKey($name)) {
        $bytes = [IO.File]::ReadAllBytes((Join-Path $PlanFolder "screenshots\$name"))
        $uri = "$ProjectUrl/_apis/wit/attachments?fileName=$([uri]::EscapeDataString($name))&api-version=7.1"
        $attachment = Invoke-RestMethod -Method Post -Uri $uri -Headers $auth -ContentType 'application/octet-stream' -Body $bytes
        $uploaded[$name] = $attachment.url
        "uploaded $name"
    }
}
foreach ($reference in $references) {
    $name = if ($reference.Groups['img'].Success) { $reference.Groups['img'].Value } else { $reference.Groups['phimg'].Value }
    $html = $html.Replace($reference.Value, "<img src=`"$($uploaded[$name])`" alt=`"$name`" />")
}

$body = @{ text = $html } | ConvertTo-Json -Compress
$comment = Invoke-RestMethod -Method Post -Uri "$ProjectUrl/_apis/wit/workItems/$WorkItemId/comments?format=html&api-version=7.1-preview.4" -Headers $auth -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($body))
"comment id: $($comment.id)"

$readBack = Invoke-RestMethod -Method Get -Uri "$ProjectUrl/_apis/wit/workItems/$WorkItemId/comments/$($comment.id)?api-version=7.1-preview.4" -Headers $auth
$imageCount = ([regex]::Matches($readBack.text, '_apis/wit/attachments/')).Count
if ($imageCount -lt $uploaded.Count) { throw "Comment $($comment.id) holds $imageCount of $($uploaded.Count) uploaded images." }
"verified: $imageCount image(s) in comment $($comment.id)"
