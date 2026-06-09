#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Debug script to identify all USB devices and find WinWing hardware

.DESCRIPTION
    Lists all USB devices with detailed information to help identify
    the WinWing WINCTRL device if auto-detection isn't working.
#>

Write-Host "🔍 Searching for USB Devices..." -ForegroundColor Cyan
Write-Host ""

# Get all USB devices
$usbDevices = Get-WmiObject Win32_PnPEntity | Where-Object { $_.PNPDeviceID -like "USB*" }

Write-Host "Total USB devices found: $($usbDevices.Count)" -ForegroundColor Yellow
Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" 
Write-Host ""

$count = 1
foreach ($device in $usbDevices | Sort-Object Name) {
    Write-Host "[$count] $($device.Name)" -ForegroundColor Green
    Write-Host "    PNPDeviceID: $($device.PNPDeviceID)"
    Write-Host "    Manufacturer: $($device.Manufacturer)"
    Write-Host "    ConfigManagerErrorCode: $($device.ConfigManagerErrorCode)"
    Write-Host ""
    $count++
}

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" 
Write-Host ""
Write-Host "🔍 Known WinWing VID/PIDs:" -ForegroundColor Cyan
Write-Host "  • VID_26CE - Commonly used by WinWing"
Write-Host "  • VID_10F5 - Also used by some WinWing devices"
Write-Host ""

Write-Host "💾 Checking MobiFlight config location..." -ForegroundColor Cyan
$mobiFlight = Join-Path $env:APPDATA "MobiFlight"
if (Test-Path $mobiFlight) {
    Write-Host "✓ Found at: $mobiFlight" -ForegroundColor Green
    $configFiles = Get-ChildItem -Path $mobiFlight -Recurse -Filter "*.json" -ErrorAction SilentlyContinue
    if ($configFiles) {
        Write-Host "  Config files found:"
        $configFiles | ForEach-Object { Write-Host "    • $($_.FullName)" }
        Write-Host ""
        Write-Host "Searching for serial numbers in config files..." -ForegroundColor Yellow
        foreach ($file in $configFiles) {
            $content = Get-Content $file -Raw
            $serials = $content | Select-String -Pattern '"Serial"\s*:\s*"([^"]+)"' -AllMatches
            if ($serials.Matches) {
                Write-Host "  ✓ Found in $($file.Name):"
                $serials.Matches | ForEach-Object { 
                    Write-Host "      Serial: $($_.Groups[1].Value)" -ForegroundColor Yellow
                }
            }
        }
    } else {
        Write-Host "✗ No config files found in MobiFlight directory" -ForegroundColor Yellow
    }
} else {
    Write-Host "✗ Not found at: $mobiFlight" -ForegroundColor Yellow
    Write-Host "  (MobiFlight may not have been configured yet)" -ForegroundColor Gray
}

Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" 
Write-Host ""
Write-Host "📝 Next steps:" -ForegroundColor Cyan
Write-Host "  1. Look at the device list above"
Write-Host "  2. Find your WinWing device (usually has 'USB Input Device' or similar name)"
Write-Host "  3. Copy the device name or PNP ID"
Write-Host "  4. Run setup with explicit serial: .\setup-profile.ps1 -SerialNumber ""YOUR-SERIAL"""
Write-Host ""
