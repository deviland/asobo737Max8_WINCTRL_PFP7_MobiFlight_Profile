#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Configures the ASOBO 737 MAX 8 MobiFlight profile with your hardware serial number.

.DESCRIPTION
    This script takes your WinWing hardware serial number, copies the profile files to an output
    directory, and updates all the necessary configuration with your serial number.

.PARAMETER SerialNumber
    Your WinWing hardware serial number (e.g., 5E5604127D0606532A610123).
    This is required and will be validated.

.PARAMETER OutputDir
    Optional. The output directory where configured files will be saved.
    Default: ./profiles_configured

.EXAMPLE
    .\setup-profile.ps1 -SerialNumber "5E5604127D0606532A610123"
    
.EXAMPLE
    .\setup-profile.ps1 -SerialNumber "5E5604127D0606532A610123" -OutputDir "C:\MyProfiles"
#>

param(
    [Parameter(Mandatory=$true, HelpMessage="Your WinWing hardware serial number")]
    [ValidateLength(1, 100)]
    [string]$SerialNumber,
    
    [Parameter(Mandatory=$false)]
    [string]$OutputDir = "./profiles_configured"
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

# Main script
Write-Info "ASOBO 737 MAX 8 Profile Setup"
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

try {
    # Validate serial number format
    if ($SerialNumber -match '^\s*$') {
        throw "Serial number cannot be empty"
    }
    
    Write-Info "Serial Number: $SerialNumber"
    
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
