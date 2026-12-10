param(
    [string]$VivaldiAppDir = "$env:LOCALAPPDATA\Vivaldi\Application",
    [string]$WindowHtmlPath = ""
)

$ErrorActionPreference = "Stop"

# Resolve target window.html (auto-detect latest Vivaldi version if not explicitly specified)
if ([string]::IsNullOrWhiteSpace($WindowHtmlPath)) {
    $versionDir = Get-ChildItem -Path $VivaldiAppDir -Directory |
        Where-Object { $_.Name -match '^\d+(\.\d+)+$' -and (Test-Path (Join-Path $_.FullName "resources\vivaldi\window.html")) } |
        Sort-Object { [version]$_.Name } -Descending |
        Select-Object -First 1

    if (-not $versionDir) {
        throw "Could not find a Vivaldi version folder containing resources\vivaldi\window.html in: $VivaldiAppDir"
    }

    $WindowHtmlPath = Join-Path $versionDir.FullName "resources\vivaldi\window.html"
}

if (-not (Test-Path $WindowHtmlPath)) {
    throw "window.html not found at: $WindowHtmlPath"
}

$vivaldiResDir = Split-Path -Parent $WindowHtmlPath
$jsFiles = Get-ChildItem -Path $PSScriptRoot -Filter "*.js" -File

if (-not $jsFiles) {
    throw "No .js files found in: $PSScriptRoot"
}

# One-time backup of window.html
$backupPath = "$WindowHtmlPath.bak"
if (-not (Test-Path $backupPath)) {
    Copy-Item -Path $WindowHtmlPath -Destination $backupPath
    Write-Host "Backed up window.html -> $backupPath"
}

$html = Get-Content -Path $WindowHtmlPath -Raw -Encoding UTF8
$modified = $false

foreach ($js in $jsFiles) {
    $destJs = Join-Path $vivaldiResDir $js.Name
    Copy-Item -Path $js.FullName -Destination $destJs -Force
    Write-Host "Copied $($js.Name) -> $destJs"

    $scriptTag = "  <script src=`"$($js.Name)`"></script>"
    if ($html -notmatch [regex]::Escape("src=`"$($js.Name)`"")) {
        if ($html -match "(?i)</body>") {
            $html = $html -replace "(?i)</body>", "$scriptTag`r`n</body>"
            $modified = $true
            Write-Host "Injected $scriptTag into window.html"
        } else {
            throw "Could not find </body> tag in $WindowHtmlPath"
        }
    } else {
        Write-Host "Already injected: $($js.Name)"
    }
}

if ($modified) {
    $utf8NoBom = [System.Text.UTF8Encoding]::new($false)
    [System.IO.File]::WriteAllText($WindowHtmlPath, $html, $utf8NoBom)
    Write-Host "Updated $WindowHtmlPath"
} else {
    Write-Host "window.html already up to date."
}

Write-Host "Done! Restart Vivaldi to apply changes."
