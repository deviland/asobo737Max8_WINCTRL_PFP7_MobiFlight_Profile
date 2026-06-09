#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Advanced debug script to extract detailed serial numbers from WinWing USB devices

.DESCRIPTION
    Attempts multiple methods to extract the actual hardware serial number from USB devices,
    including device properties, registry inspection, and hardware IDs.
#>

Write-Host "🔍 Advanced WinWing Device Serial Detection" -ForegroundColor Cyan
Write-Host ""

# Known WinWing VID/PIDs
$winwingVIDs = @("26CE", "10F5", "0FD9")

# Get all USB devices that match WinWing VIDs
$usbDevices = Get-WmiObject Win32_PnPEntity | Where-Object { 
    $_.PNPDeviceID -like "USB*" -and ($_.PNPDeviceID -match "VID_($($winwingVIDs -join '|'))")
}

Write-Host "Found $($usbDevices.Count) potential WinWing device(s)" -ForegroundColor Yellow
Write-Host ""

foreach ($device in $usbDevices) {
    Write-Host "Device: $($device.Name)" -ForegroundColor Green
    Write-Host "  PNPDeviceID: $($device.PNPDeviceID)"
    Write-Host ""
    
    # Extract serial from PNP ID
    if ($device.PNPDeviceID -match '\\([^\\]+)$') {
        $pnpSerial = $matches[1]
        Write-Host "  From PNPDeviceID: $pnpSerial"
    }
    
    # Check WMI properties for serial number
    if ($device.SerialNumber) {
        Write-Host "  WMI SerialNumber: $($device.SerialNumber)" -ForegroundColor Yellow
    }
    
    # Try to get more info from registry
    try {
        $deviceId = $device.PNPDeviceID -replace '\\', '\\'
        $regPath = "HKLM:\SYSTEM\CurrentControlSet\Enum\$deviceId"
        
        if (Test-Path $regPath) {
            $props = Get-ItemProperty -Path $regPath
            
            if ($props.HardwareID) {
                Write-Host "  HardwareID: $($props.HardwareID -join ', ')"
            }
            
            if ($props.FriendlyName) {
                Write-Host "  FriendlyName: $($props.FriendlyName)"
            }
            
            # Check for serial in device properties
            $deviceProps = Get-ItemProperty -Path "$regPath\Device Parameters" -ErrorAction SilentlyContinue
            if ($deviceProps) {
                foreach ($prop in $deviceProps.PSObject.Properties) {
                    if ($prop.Name -like "*serial*" -or $prop.Name -like "*product*" -or $prop.Name -like "*id*") {
                        Write-Host "  Device Property [$($prop.Name)]: $($prop.Value)"
                    }
                }
            }
        }
    } catch {
        Write-Host "  (Could not read registry)"
    }
    
    Write-Host ""
}

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" 
Write-Host ""
Write-Host "💡 Tips to find your actual serial:" -ForegroundColor Cyan
Write-Host "  1. Open Device Manager (devmgmt.msc)"
Write-Host "  2. Find your WinWing device in 'Human Interface Devices' or 'USB devices'"
Write-Host "  3. Right-click → Properties → Details tab"
Write-Host "  4. Try these properties:"
Write-Host "     • Serial Number"
Write-Host "     • Hardware IDs"
Write-Host "     • Device Instance ID"
Write-Host "     • Friendly Name"
Write-Host ""
Write-Host "  5. Or check in MobiFlight Settings → General for the device serial"
Write-Host ""
