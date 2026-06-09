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

.EXAMPLE
    .\setup-profile.ps1
    # Auto-detects your device and prompts for selection
    
.EXAMPLE
    .\setup-profile.ps1 -SerialNumber "5E5604127D0606532A610123"
    
.EXAMPLE
    .\setup-profile.ps1 -SerialNumber "5E5604127D0606532A610123" -OutputDir "C:\MyProfiles"
#>

param(
    [Parameter(Mandatory=$false, HelpMessage="Your WinWing hardware serial number")]
    [ValidateLength(0, 100)]
    [string]$SerialNumber = "",
    
    [Parameter(Mandatory=$false)]
    [string]$OutputDir = "./output",
    
    [Parameter(Mandatory=$false)]
    [switch]$AutoDetect = $false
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
    
    # Search in Device Manager via WMI
    try {
        $usbDevices = Get-WmiObject Win32_PnPEntity | Where-Object { $_.Name -match "WINCTRL|WinWing" }
        
        foreach ($device in $usbDevices) {
            if ($device.PNPDeviceID -match '\\(.+?)$') {
                $deviceID = $matches[1]
                $devices += @{
                    Name = $device.Name
                    ID = $deviceID
                }
                Write-Info "Found: $($device.Name) (ID: $deviceID)"
            }
        }
    } catch {
        Write-Info "Could not query Device Manager via WMI"
    }
    
    # Search in MobiFlight config files
    try {
        $mobiFlight = Join-Path $env:APPDATA "MobiFlight"
        if (Test-Path $mobiFlight) {
            $configFiles = Get-ChildItem -Path $mobiFlight -Filter "*.json" -Recurse -ErrorAction SilentlyContinue
            
            foreach ($configFile in $configFiles) {
                $content = Get-Content -Raw $configFile -ErrorAction SilentlyContinue
                if ($content -match '"Serial"\s*:\s*"([^"]+)"') {
                    $serial = $matches[1]
                    if ($serial -match "^[0-9A-F]{20,}$" -or $serial -match "^JS-") {
                        if ($devices.ID -notcontains $serial) {
                            $devices += @{
                                Name = "MobiFlight Config: $($configFile.Name)"
                                ID = $serial
                            }
                            Write-Info "Found in MobiFlight config: $serial"
                        }
                    }
                }
            }
        }
    } catch {
        Write-Info "Could not search MobiFlight config"
    }
    
    return $devices
}

# Prompt user to select from available devices
function Select-WinWingDevice {
    param([array]$Devices)
    
    if ($Devices.Count -eq 0) {
        Write-Error-Custom "No WinWing devices found"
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

try {
    # Handle serial number - auto-detect if not provided
    if ([string]::IsNullOrWhiteSpace($SerialNumber)) {
        Write-Info "No serial number provided, attempting auto-detection..."
        Write-Host ""
        
        $devices = Find-WinWingDevices
        Write-Host ""
        
        $SerialNumber = Select-WinWingDevice -Devices $devices
        
        if ([string]::IsNullOrWhiteSpace($SerialNumber)) {
            throw "Could not determine serial number. Please run with -SerialNumber parameter."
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
    if (Test-Path $OutputDir) {
        Write-Info "Output directory already exists: $OutputDir"
    } else {
        New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
        Write-Success "Created output directory: $OutputDir"
    }
    
    # Copy files to output directory
    $outMfprojFile = Join-Path $OutputDir "ASOBO_737MAX8_PFP7_CDU_Captain.mfproj"
    $outMccFile = Join-Path $OutputDir "ASOBO_737MAX8_PFP7_CDU_Captain.mcc"
    
    Copy-Item -Path $mfprojFile -Destination $outMfprojFile -Force
    Write-Success "Copied profile file to $outMfprojFile"
    
    Copy-Item -Path $mccFile -Destination $outMccFile -Force
    Write-Success "Copied config file to $outMccFile"
    
    # Read and update the .mfproj file
    Write-Info "Updating serial number in configuration..."
    $mfprojContent = Get-Content -Raw $outMfprojFile
    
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
        
        # Write updated content back
        Set-Content -Path $outMfprojFile -Value $updatedContent -NoNewline
        Write-Success "Updated $placeholderCount serial number(s) in profile file"
    }
    
    # Verify the update
    $verifyContent = Get-Content -Raw $outMfprojFile
    $serialVerifyCount = ([regex]::Matches($verifyContent, [regex]::Escape($SerialNumber))).Count
    
    # Also update the .mcc file with serial number
    Write-Info "Updating config file..."
    $mccContent = Get-Content -Raw $outMccFile
    $mccPlaceholderCount = ([regex]::Matches($mccContent, 'YOUR-HARDWARE-SERIAL-HERE')).Count
    
    if ($mccPlaceholderCount -gt 0) {
        $updatedMccContent = $mccContent -replace 'YOUR-HARDWARE-SERIAL-HERE', $SerialNumber
        Set-Content -Path $outMccFile -Value $updatedMccContent -NoNewline
        Write-Success "Updated $mccPlaceholderCount serial number(s) in config file"
    }
    
    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    Write-Success "Profile setup completed successfully!"
    Write-Host ""
    Write-Info "Summary:"
    Write-Host "  • Output Directory: $(Resolve-Path $OutputDir)"
    Write-Host "  • Profile File: $outMfprojFile"
    Write-Host "  • Config File: $outMccFile"
    Write-Host "  • Serial Number Updated: $serialVerifyCount locations"
    Write-Host ""
    Write-Info "Next Steps:"
    Write-Host "  1. Open MobiFlight"
    Write-Host "  2. Click File > Open"
    Write-Host "  3. Select: $outMfprojFile"
    Write-Host "  4. Confirm your WinWing hardware is detected"
    Write-Host "  5. Test your buttons and lights!"
    Write-Host ""
    
} catch {
    Write-Error-Custom "Setup failed: $_"
    exit 1
}

exit 0
