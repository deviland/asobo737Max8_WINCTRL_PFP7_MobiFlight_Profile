#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Configures the ASOBO 737 MAX 8 MobiFlight profile with your hardware serial number.

.DESCRIPTION
    This script takes your WinWing hardware serial number (or auto-detects it), copies the profile files
    to an output directory, and updates all the necessary configuration with your serial number.
    
    If no serial number is provided, the script will attempt to auto-detect WinWing devices from:
    - Windows Device Manager
    - MobiFlight configuration files

.PARAMETER SerialNumber
    Your WinWing hardware serial number (e.g., 5E5604127D0606532A610123).
    If omitted, the script will attempt to auto-detect. Optional.

.PARAMETER OutputDir
    Optional. The output directory where configured files will be saved.
    Default: ./profiles_configured

.PARAMETER AutoDetect
    Optional. Force auto-detection even if serial number is provided.
    Default: $false

.PARAMETER Dry
    Optional. Dry-run mode: prints what would be done without making changes.
    Default: $false

.EXAMPLE
    .\setup-profile.ps1
    # Auto-detects your device and prompts for selection
    
.EXAMPLE
    .\.\setup-profile.ps1 -SerialNumber "5E5604127D0606532A610123"
    
.EXAMPLE
    .\.\setup-profile.ps1 -SerialNumber "5E5604127D0606532A610123" -OutputDir "C:\MyProfiles"
    
.EXAMPLE
    .\.\setup-profile.ps1 -SerialNumber "5E5604127D0606532A610123" -Dry
    # Preview changes without modifying files
#>

param(
    [Parameter(Mandatory=$false, HelpMessage="Your WinWing hardware serial number")]
    [ValidateLength(0, 100)]
    [string]$SerialNumber = "",
    
    [Parameter(Mandatory=$false)]
    [string]$OutputDir = "./output",
    
    [Parameter(Mandatory=$false)]
    [switch]$AutoDetect = $false,
    
    [Parameter(Mandatory=$false)]
    [switch]$Dry = $false
)

# Color output helper
function Write-Success {
    param([string]$Message)
    Write-Host "✓ $Message" -ForegroundColor Green
}

function Write-Error-Custom {
    param([string]$Message)
    Write-Host "✗ $Message" -ForegroundColor Red
}

function Write-Info {
    param([string]$Message)
    Write-Host "ℹ $Message" -ForegroundColor Cyan
}

# Auto-detect WinWing devices
function Find-WinWingDevices {
    Write-Info "Searching for WinWing devices..."
    $devices = @()
    
    # Known WinWing VID/PIDs
    $winwingVIDs = @("26CE", "10F5", "0FD9")  # Common WinWing vendor IDs
    
    # First, search in SimAppPro config files (most reliable hardware serial)
    try {
        $simAppProPath = Join-Path $env:APPDATA "SimAppPro"
        if (Test-Path $simAppProPath) {
            $configFile = Join-Path $simAppProPath "config.json"
            if (Test-Path $configFile) {
                $content = Get-Content -Raw $configFile -ErrorAction SilentlyContinue
                # Look for hardware serial as JSON keys (24+ hex chars)
                # Pattern: "5E5604127D0606532A610032": {
                $matches_obj = [regex]::Matches($content, '"([0-9A-F]{20,})":\s*{')
                foreach ($match in $matches_obj) {
                    $serial = $match.Groups[1].Value
                    if ($serial -notmatch '^0+$' -and $serial -notmatch '^F+$') {
                        $devices += @{
                            Name = "SimAppPro Hardware Serial"
                            ID = $serial
                            Source = "SimAppPro"
                        }
                        Write-Info "Found SimAppPro serial: $serial"
                        break  # Only take the first valid serial found
                    }
                }
            }
        }
    } catch {
        Write-Info "Could not read SimAppPro config"
    }
    
    # Search in MobiFlight config files
    try {
        $mobiFlight = Join-Path $env:APPDATA "MobiFlight"
        if (Test-Path $mobiFlight) {
            $configFiles = Get-ChildItem -Path $mobiFlight -Filter "*.json" -Recurse -ErrorAction SilentlyContinue
            
            foreach ($configFile in $configFiles) {
                $content = Get-Content -Raw $configFile -ErrorAction SilentlyContinue
                # Prefer longer serials (24 chars) which are hardware serials
                if ($content -match '"Serial"\s*:\s*"([0-9A-F]{20,}|JS-[0-9A-F\-]+)"') {
                    $serial = $matches[1]
                    if ($devices.ID -notcontains $serial) {
                        $devices += @{
                            Name = "MobiFlight Config: $($configFile.Name)"
                            ID = $serial
                            Source = "Config"
                        }
                        Write-Info "Found in MobiFlight config: $serial"
                    }
                }
            }
        }
    } catch {
        Write-Info "Could not search MobiFlight config"
    }
    
    # Search in Device Manager via WMI (fallback, lower priority)
    try {
        $allUsbDevices = Get-WmiObject Win32_PnPEntity | Where-Object { $_.PNPDeviceID -like "USB*" }
        
        foreach ($device in $allUsbDevices) {
            # Check if it matches WinWing patterns by name
            if ($device.Name -match "WINCTRL|WinWing") {
                if ($device.PNPDeviceID -match '\\(.+?)$') {
                    $deviceID = $matches[1]
                    if ($devices.ID -notcontains $deviceID) {
                        $devices += @{
                            Name = $device.Name
                            ID = $deviceID
                            Source = "DeviceManager"
                        }
                        Write-Info "Found by name: $($device.Name) (ID: $deviceID)"
                    }
                }
            }
            # Also check by known VID/PIDs
            elseif ($device.PNPDeviceID -match "VID_($($winwingVIDs -join '|'))") {
                if ($device.PNPDeviceID -match '\\([^\\]+)$') {
                    $serial = $matches[1]
                    # Only add USB IDs if no config serial was found
                    if ($serial -match '^[0-9A-F]{10,}$' -and $devices.Count -eq 0) {
                        if ($devices.ID -notcontains $serial) {
                            $devices += @{
                                Name = if ($device.Name) { $device.Name } else { "USB Device" }
                                ID = $serial
                                Source = "USB"
                            }
                            Write-Info "Found by VID: $($device.Name) (ID: $serial)"
                        }
                    }
                }
            }
        }
    } catch {
        Write-Info "Could not query Device Manager via WMI"
    }
    
    return $devices
}

# Prompt user to select from available devices
function Select-WinWingDevice {
    param([array]$Devices, [bool]$DryRun = $false)
    
    if ($Devices.Count -eq 0) {
        Write-Error-Custom "No WinWing devices found"
        Write-Host ""
        Write-Host "⚠️  Auto-detection failed. Possible reasons:" -ForegroundColor Yellow
        Write-Host "  1. SimAppPro is not installed or not configured"
        Write-Host "  2. MobiFlight configuration files were not found"
        Write-Host "  3. No WinWing hardware is connected to USB"
        Write-Host ""
        Write-Host "To resolve:" -ForegroundColor Yellow
        Write-Host "  • Make sure SimAppPro is installed: https://www.simappstore.com/"
        Write-Host "  • OR provide your hardware serial directly:"
        Write-Host ""
        Write-Host "    .\setup-profile.ps1 -SerialNumber ""YOUR-SERIAL-HERE"""
        Write-Host ""
        return $null
    }
    
    if ($Devices.Count -eq 1) {
        Write-Success "Found 1 device: $($Devices[0].Name)"
        return $Devices[0].ID
    }
    
    Write-Host ""
    Write-Host "Found $($Devices.Count) device(s):" -ForegroundColor Yellow
    for ($i = 0; $i -lt $Devices.Count; $i++) {
        Write-Host "  $($i + 1). $($Devices[$i].Name) - $($Devices[$i].ID)"
    }
    
    # In dry-run mode, use a device automatically (prefer real-looking serials)
    if ($DryRun) {
        # Prioritize by source: SimAppPro > Config > Device Manager > USB
        $simappproDevices = $Devices | Where-Object { $_.Source -eq "SimAppPro" }
        $configDevices = $Devices | Where-Object { $_.Source -eq "Config" }
        $otherDevices = $Devices | Where-Object { $_.Source -notin @("SimAppPro", "Config") }
        
        if ($simappproDevices.Count -gt 0) {
            $selectedDevice = $simappproDevices | Select-Object -First 1
        } elseif ($configDevices.Count -gt 0) {
            $selectedDevice = $configDevices | Where-Object { 
                -not ($_.ID -match '^0+$') -and  # Not all zeros
                -not ($_.ID -match '^F+$')       # Not all Fs
            } | Select-Object -First 1
            
            if (-not $selectedDevice) {
                $selectedDevice = $configDevices | Select-Object -First 1
            }
        } else {
            # Fallback to other sources, prefer longer serials
            $selectedDevice = $otherDevices | Where-Object { 
                -not ($_.ID -match '^0+$') -and
                -not ($_.ID -match '^F+$') -and
                ($_.ID.Length -ge 10)
            } | Sort-Object { $_.ID.Length } | Select-Object -Last 1
            
            if (-not $selectedDevice) {
                $selectedDevice = $otherDevices | Select-Object -First 1
            }
        }
        
        Write-Info "[DRY RUN] Would select: $($selectedDevice.Name) ($($selectedDevice.ID))"
        Write-Host "  (Use device selection in actual run to choose differently)"
        return $selectedDevice.ID
    }
    
    $selection = Read-Host "Select device (1-$($Devices.Count))"
    $index = $selection - 1
    
    if ($index -ge 0 -and $index -lt $Devices.Count) {
        return $Devices[$index].ID
    }
    
    Write-Error-Custom "Invalid selection"
    return $null
}

# Main script
Write-Info "ASOBO 737 MAX 8 Profile Setup"
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if ($Dry) {
    Write-Host "[DRY RUN MODE]" -ForegroundColor Yellow
    Write-Info "No files will be modified. This is a preview only."
    Write-Host ""
}

try {
    # Handle serial number - auto-detect if not provided
    if ([string]::IsNullOrWhiteSpace($SerialNumber)) {
        Write-Info "No serial number provided, attempting auto-detection..."
        Write-Host ""
        
        $devices = Find-WinWingDevices
        Write-Host ""
        
        $SerialNumber = Select-WinWingDevice -Devices $devices -DryRun $Dry
        
        if ([string]::IsNullOrWhiteSpace($SerialNumber)) {
            exit 1  # Exit gracefully (error message already shown by Select-WinWingDevice)
        }
    }
    
    # Validate serial number format
    if ($SerialNumber -match '^\s*$') {
        throw "Serial number cannot be empty"
    }
    
    Write-Success "Using Serial Number: $SerialNumber"
    
    # Check if source profile files exist
    $sourceDir = Join-Path $PSScriptRoot "profiles"
    $mfprojFile = Join-Path $sourceDir "ASOBO_737MAX8_PFP7_CDU_Captain.mfproj"
    $mccFile = Join-Path $sourceDir "ASOBO_737MAX8_PFP7_CDU_Captain.mcc"
    
    if (-not (Test-Path $mfprojFile)) {
        throw "Profile file not found: $mfprojFile"
    }
    
    if (-not (Test-Path $mccFile)) {
        throw "Config file not found: $mccFile"
    }
    
    Write-Success "Source profile files found"
    
    # Create output directory
    if ($Dry) {
        Write-Info "[DRY RUN] Would create output directory: $OutputDir"
    } else {
        if (Test-Path $OutputDir) {
            Write-Info "Output directory already exists: $OutputDir"
        } else {
            New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
            Write-Success "Created output directory: $OutputDir"
        }
    }
    
    # Copy files to output directory
    $outMfprojFile = Join-Path $OutputDir "ASOBO_737MAX8_PFP7_CDU_Captain.mfproj"
    $outMccFile = Join-Path $OutputDir "ASOBO_737MAX8_PFP7_CDU_Captain.mcc"
    
    if ($Dry) {
        Write-Info "[DRY RUN] Would copy $mfprojFile"
        Write-Info "[DRY RUN]   -> $outMfprojFile"
        Write-Info "[DRY RUN] Would copy $mccFile"
        Write-Info "[DRY RUN]   -> $outMccFile"
    } else {
        Copy-Item -Path $mfprojFile -Destination $outMfprojFile -Force
        Write-Success "Copied profile file to $outMfprojFile"
        
        Copy-Item -Path $mccFile -Destination $outMccFile -Force
        Write-Success "Copied config file to $outMccFile"
    }
    
    # Read and update the .mfproj file
    Write-Info "Analyzing configuration..."
    $mfprojContent = Get-Content -Raw $mfprojFile
    
    # Count occurrences before replacement
    $placeholderCount = ([regex]::Matches($mfprojContent, 'YOUR-HARDWARE-SERIAL-HERE')).Count
    
    if ($placeholderCount -eq 0) {
        Write-Info "No placeholder found. Checking if serial is already set..."
        $serialCount = ([regex]::Matches($mfprojContent, [regex]::Escape($SerialNumber))).Count
        if ($serialCount -gt 0) {
            Write-Success "Profile already configured with this serial number ($serialCount occurrences found)"
        } else {
            throw "Profile has no placeholders and doesn't contain the provided serial number"
        }
    } else {
        # Replace placeholder with actual serial number
        $updatedContent = $mfprojContent -replace 'YOUR-HARDWARE-SERIAL-HERE', $SerialNumber
        
        if ($Dry) {
            Write-Info "[DRY RUN] Would replace $placeholderCount placeholder(s) with: $SerialNumber"
            Write-Info "[DRY RUN] in file: ASOBO_737MAX8_PFP7_CDU_Captain.mfproj"
        } else {
            # Write updated content back
            Set-Content -Path $outMfprojFile -Value $updatedContent -NoNewline
            Write-Success "Updated $placeholderCount serial number(s) in profile file"
        }
    }
    
    # Verify the update
    if (-not $Dry) {
        $verifyContent = Get-Content -Raw $outMfprojFile
        $serialVerifyCount = ([regex]::Matches($verifyContent, [regex]::Escape($SerialNumber))).Count
    } else {
        $serialVerifyCount = $placeholderCount
    }
    
    # Also update the .mcc file with serial number
    Write-Info "Analyzing config file..."
    $mccContent = Get-Content -Raw $mccFile
    $mccPlaceholderCount = ([regex]::Matches($mccContent, 'YOUR-HARDWARE-SERIAL-HERE')).Count
    
    if ($mccPlaceholderCount -gt 0) {
        if ($Dry) {
            Write-Info "[DRY RUN] Would replace $mccPlaceholderCount placeholder(s) with: $SerialNumber"
            Write-Info "[DRY RUN] in file: ASOBO_737MAX8_PFP7_CDU_Captain.mcc"
        } else {
            $updatedMccContent = $mccContent -replace 'YOUR-HARDWARE-SERIAL-HERE', $SerialNumber
            Set-Content -Path $outMccFile -Value $updatedMccContent -NoNewline
            Write-Success "Updated $mccPlaceholderCount serial number(s) in config file"
        }
    }
    
    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    if ($Dry) {
        Write-Host "✓ Dry-Run Preview Completed" -ForegroundColor Yellow
    } else {
        Write-Success "Profile setup completed successfully!"
    }
    Write-Host ""
    Write-Info "Summary:"
    
    $resolvedOutput = if (Test-Path $OutputDir) { (Resolve-Path $OutputDir).Path } else { $OutputDir }
    Write-Host "  • Output Directory: $resolvedOutput"
    Write-Host "  • Profile File: $outMfprojFile"
    Write-Host "  • Config File: $outMccFile"
    Write-Host "  • Serial Number Updates: $serialVerifyCount locations"
    
    if ($Dry) {
        Write-Host ""
        Write-Host "To apply these changes, run without the -Dry parameter:" -ForegroundColor Cyan
        Write-Host "  .\setup-profile.ps1 -SerialNumber ""$SerialNumber"" -OutputDir ""$OutputDir"""
    } else {
        Write-Host ""
        Write-Info "Next Steps:"
        Write-Host "  1. Open MobiFlight"
        Write-Host "  2. Click File > Open"
        Write-Host "  3. Select: $outMfprojFile"
        Write-Host "  4. Confirm your WinWing hardware is detected"
        Write-Host "  5. Test your buttons and lights!"
    }
    Write-Host ""
    
} catch {
    Write-Error-Custom "Setup failed: $_"
    exit 1
}

exit 0
