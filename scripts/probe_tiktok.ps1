$token = gcloud secrets versions access latest --secret=tiktok-access-token
$pixel = gcloud secrets versions access latest --secret=tiktok-pixel-code
$ts    = [int][double]::Parse((Get-Date -UFormat %s))
$probe = "tiktok-probe-$ts"

$body = @{
    event_source    = "offline"
    event_source_id = $pixel
    data = @(@{
        event      = "Purchase"
        event_time = $ts
        event_id   = $probe
        user       = @{ email = "b3e1a51a16a08c30e66ab5c0c7e9e0f0ba97ed7e2f0b46b9f66a3bd2727adc58" }
        properties = @{ value = 99.99; currency = "USD"; order_id = $probe }
    })
} | ConvertTo-Json -Depth 10 -Compress

try {
    $r = Invoke-WebRequest -Uri "https://business-api.tiktok.com/open_api/v1.3/event/track/" `
        -Method POST -Headers @{ "Access-Token" = $token } -ContentType "application/json" `
        -Body $body -UseBasicParsing
    Write-Host ("Status: {0}" -f $r.StatusCode)
    Write-Host ("Body: {0}" -f $r.Content)
    Write-Host ("Probe ID: {0}" -f $probe)
} catch {
    Write-Host ("StatusCode: {0}" -f [int]$_.Exception.Response.StatusCode)
    $reader = New-Object IO.StreamReader($_.Exception.Response.GetResponseStream())
    Write-Host ("Body: {0}" -f $reader.ReadToEnd())
}