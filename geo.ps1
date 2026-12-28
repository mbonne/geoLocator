<#
.SYNOPSIS
    Look up the location and owner of a public IP address or hostname.
.DESCRIPTION
    Windows companion to geo (bash/macOS/Linux). Uses ip-api.com, nslookup and Start-Process.
    Menu has a 10 second timeout: no selection quits automatically.
.NOTES
    Install: copy geo.ps1 into a directory on your PATH, then call: geo 8.8.8.8
#>
param([string]$hostAddress)

if (-not $hostAddress) {
    $hostAddress = (Invoke-WebRequest http://ifconfig.me/ip).Content.Trim()
    Write-Host "No host targeted, using your current WAN IP: $hostAddress" -ForegroundColor Green
    Write-Host "To check a specific host: geo example.com  or  geo 1.1.1.1"
}

Write-Host ">>> Running nslookup against host with your current DNS server"
nslookup $hostAddress
Write-Host ">>> Getting Host Address Details from http://ip-api.com"
$targetHostInfo = Invoke-RestMethod -Method Get -Uri "http://ip-api.com/json/$hostAddress"
$targetHostInfo

$targetHostIP  = ($targetHostInfo).query -replace '\s',''
$targetHostLat = ($targetHostInfo).lat -replace '\s',''
$targetHostLon = ($targetHostInfo).lon -replace '\s',''

Write-Host "Some helpful links using the target host: $hostAddress" -ForegroundColor Green
$mainMenu = {
    Write-Host
    Write-Host " 1.) Info about IP address: https://ipinfo.io/$targetHostIP"
    Write-Host " 2.) Talos Intelligence: https://talosintelligence.com/reputation_center/lookup?search=$hostAddress"
    Write-Host " 3.) VirusTotal: https://www.virustotal.com/gui/ip-address/$targetHostIP"
    Write-Host " 4.) Open Google Map: https://www.google.com/maps/@$targetHostLat,$targetHostLon,15z?entry=ttu"
    Write-Host " 5.) Quit"
    Write-Host
    Write-Host "Select an option and press Enter (quits after 10s): " -nonewline -ForegroundColor Green
}

Do {
    Invoke-Command $mainMenu
    $deadline = (Get-Date).AddSeconds(10)
    $select = ""
    while ((Get-Date) -lt $deadline) {
        if ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            if ($k.Key -eq 'Enter') { break }
            $select += $k.KeyChar
        } else { Start-Sleep -Milliseconds 100 }
    }
    Switch ($select) {
        1 { Start-Process "https://ipinfo.io/$targetHostIP" }
        2 { Start-Process "https://talosintelligence.com/reputation_center/lookup?search=$hostAddress" }
        3 { Start-Process "https://www.virustotal.com/gui/ip-address/$targetHostIP" }
        4 { Start-Process "https://www.google.com/maps/@$targetHostLat,$targetHostLon,15z?entry=ttu" }
    }
}
while ($select -ne 5 -and $select -ne "")
