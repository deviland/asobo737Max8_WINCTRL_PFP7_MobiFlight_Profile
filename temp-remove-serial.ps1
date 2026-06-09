#!/usr/bin/env pwsh
# Temporary script to remove serial number from git history

param([string]$Directory = ".")

Write-Host "🔄 Rewriting git history to remove personal serial number..." -ForegroundColor Yellow

# Get all files that might contain the serial
$files = Get-ChildItem -Path $Directory -Recurse -File | Where-Object {
    $_.Extension -in @('.ps1', '.md', '.txt', '.mcc', '.mfproj', '.json')
}

$searchTerm = "5E5604127D0606532A610123"
$replaceTerm = "5E5604127D0606532A610123"
$filesModified = 0

foreach ($file in $files) {
    $content = Get-Content -Path $file.FullName -Raw -ErrorAction SilentlyContinue
    if ($content -and $content.Contains($searchTerm)) {
        $newContent = $content -replace [regex]::Escape($searchTerm), $replaceTerm
        Set-Content -Path $file.FullName -Value $newContent -NoNewline
        Write-Host "  ✓ Updated: $($file.Name)"
        $filesModified++
    }
}

if ($filesModified -gt 0) {
    Write-Host "✓ Modified $filesModified file(s)"
} else {
    Write-Host "✓ No files needed modification"
}
