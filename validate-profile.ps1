#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Validates output profile against backup template.

.DESCRIPTION
    Compares the output profile files against the backup template to ensure
    proper configuration. Reports any deviations without making file changes.

.PARAMETER OutputDir
    The output directory containing the configured profile files.
    Default: ./output

.PARAMETER BackupDir
    The backup directory containing the valid template files.
    Default: ./.backup

.EXAMPLE
    .\validate-profile.ps1 -OutputDir "./output"
    
.EXAMPLE
    .\validate-profile.ps1 -OutputDir "./profiles_configured" -BackupDir "./.backup"
#>

param(
    [Parameter(Mandatory=$false)]
    [string]$OutputDir = "./output",
    
    [Parameter(Mandatory=$false)]
    [string]$BackupDir = "./.backup"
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

function Write-Warning-Custom {
    param([string]$Message)
    Write-Host "⚠ $Message" -ForegroundColor Yellow
}

# Main validation
Write-Info "Profile Validation Tool"
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

try {
    # Validate directories exist
    if (-not (Test-Path $BackupDir)) {
        throw "Backup directory not found: $BackupDir"
    }
    
    if (-not (Test-Path $OutputDir)) {
        throw "Output directory not found: $OutputDir"
    }
    
    Write-Success "Backup directory found: $BackupDir"
    Write-Success "Output directory found: $OutputDir"
    Write-Host ""
    
    # Files to validate
    $filesToValidate = @(
        "ASOBO_737MAX8_PFP7_CDU_Captain.mfproj",
        "ASOBO_737MAX8_PFP7_CDU_Captain.mcc"
    )
    
    $hasDeviations = $false
    $totalDeviations = 0
    
    foreach ($filename in $filesToValidate) {
        Write-Info "Validating: $filename"
        
        $backupFile = Join-Path $BackupDir $filename
        $outputFile = Join-Path $OutputDir $filename
        
        # Check if files exist
        if (-not (Test-Path $backupFile)) {
            Write-Error-Custom "  Backup file not found: $backupFile"
            $hasDeviations = $true
            continue
        }
        
        if (-not (Test-Path $outputFile)) {
            Write-Error-Custom "  Output file not found: $outputFile"
            $hasDeviations = $true
            continue
        }
        
        # Read both files
        $backupContent = Get-Content -Raw $backupFile
        $outputContent = Get-Content -Raw $outputFile
        
        # Parse as JSON if .mfproj
        if ($filename -match '\.mfproj$') {
            try {
                $backupJson = $backupContent | ConvertFrom-Json
                $outputJson = $outputContent | ConvertFrom-Json
                
                # Compare structure - check if output has more ConfigItems
                $backupItemCount = $backupJson.ConfigFiles[0].ConfigItems.Count
                $outputItemCount = $outputJson.ConfigFiles[0].ConfigItems.Count
                
                if ($backupItemCount -ne $outputItemCount) {
                    Write-Error-Custom "  ConfigItems count mismatch: backup=$backupItemCount, output=$outputItemCount"
                    $hasDeviations = $true
                    $totalDeviations++
                } else {
                    Write-Success "  ConfigItems count matches: $outputItemCount items"
                }
                
                # Check for serial number replacements (should have actual serial, not placeholder)
                $placeholderCount = ([regex]::Matches($outputContent, 'YOUR-HARDWARE-SERIAL-HERE')).Count
                if ($placeholderCount -gt 0) {
                    Write-Error-Custom "  Found $placeholderCount unresolved placeholder(s) in output"
                    $hasDeviations = $true
                    $totalDeviations += $placeholderCount
                } else {
                    Write-Success "  No unresolved placeholders found"
                }
                
                # Validate ConfigItem structure and serial consistency
                Write-Info "  Validating ConfigItem structure..."
                
                # Get all serials from output
                $outputSerials = @()
                $backupSerials = @()
                
                foreach ($item in $outputJson.ConfigFiles[0].ConfigItems) {
                    if ($item.Controller -and $item.Controller.Serial) {
                        $outputSerials += $item.Controller.Serial
                    }
                }
                
                foreach ($item in $backupJson.ConfigFiles[0].ConfigItems) {
                    if ($item.Controller -and $item.Controller.Serial) {
                        $backupSerials += $item.Controller.Serial
                    }
                }
                
                # Check that all output ConfigItems have the same serial
                $uniqueOutputSerials = @($outputSerials | Sort-Object | Get-Unique)
                if ($uniqueOutputSerials.Count -eq 1) {
                    $outputSerial = $uniqueOutputSerials[0]
                    Write-Success "    All ConfigItems use consistent serial: $outputSerial"
                    
                    # Check that output serial is different from backup placeholder serial
                    if ($outputSerial -ne $backupSerials[0]) {
                        Write-Success "    Serial properly updated from placeholder"
                    } else {
                        Write-Error-Custom "    Serial was not updated from backup template"
                        $hasDeviations = $true
                        $totalDeviations++
                    }
                } else {
                    Write-Error-Custom "    Found $($uniqueOutputSerials.Count) different serials in ConfigItems (should be 1)"
                    Write-Host "      Serials found:" -ForegroundColor Red
                    $uniqueOutputSerials | ForEach-Object { Write-Host "        - $_" -ForegroundColor Red }
                    $hasDeviations = $true
                    $totalDeviations++
                }
                
                # Validate each ConfigItem matches the backup template
                $structureDeviations = 0
                for ($i = 0; $i -lt [Math]::Min($backupItemCount, $outputItemCount); $i++) {
                    $backupItem = $backupJson.ConfigFiles[0].ConfigItems[$i]
                    $outputItem = $outputJson.ConfigFiles[0].ConfigItems[$i]
                    
                    # Check critical properties
                    if ($backupItem.Name -ne $outputItem.Name) {
                        if ($structureDeviations -eq 0) {
                            Write-Host "    ConfigItem structure mismatches:" -ForegroundColor Red
                        }
                        Write-Host "      Item ${i}: Name mismatch (backup='$($backupItem.Name)', output='$($outputItem.Name)')" -ForegroundColor Red
                        $structureDeviations++
                    }
                    
                    if ($backupItem.Type -ne $outputItem.Type) {
                        if ($structureDeviations -eq 0) {
                            Write-Host "    ConfigItem structure mismatches:" -ForegroundColor Red
                        }
                        Write-Host "      Item ${i}: Type mismatch (backup='$($backupItem.Type)', output='$($outputItem.Type)')" -ForegroundColor Red
                        $structureDeviations++
                    }
                    
                    if ($backupItem.Active -ne $outputItem.Active) {
                        if ($structureDeviations -eq 0) {
                            Write-Host "    ConfigItem structure mismatches:" -ForegroundColor Red
                        }
                        Write-Host "      Item ${i}: Active status mismatch (backup=$($backupItem.Active), output=$($outputItem.Active))" -ForegroundColor Red
                        $structureDeviations++
                    }
                    
                    if ($backupItem.DeviceType -ne $outputItem.DeviceType) {
                        if ($structureDeviations -eq 0) {
                            Write-Host "    ConfigItem structure mismatches:" -ForegroundColor Red
                        }
                        Write-Host "      Item ${i}: DeviceType mismatch (backup='$($backupItem.DeviceType)', output='$($outputItem.DeviceType)')" -ForegroundColor Red
                        $structureDeviations++
                    }
                }
                
                if ($structureDeviations -eq 0) {
                    Write-Success "    All ConfigItem structures valid ($outputItemCount items checked)"
                } else {
                    Write-Error-Custom "    Found $structureDeviations structure deviation(s)"
                    $hasDeviations = $true
                    $totalDeviations += $structureDeviations
                }
                
            } catch {
                Write-Error-Custom "  Failed to parse JSON: $_"
                $hasDeviations = $true
            }
        }
        
        # Compare file sizes as sanity check
        $backupSize = (Get-Item $backupFile).Length
        $outputSize = (Get-Item $outputFile).Length
        
        # Size should be similar (within 10% - serial numbers are similar length)
        $sizeDiff = [math]::Abs($backupSize - $outputSize)
        $sizePercent = ($sizeDiff / $backupSize) * 100
        
        if ($sizePercent -gt 10) {
            Write-Warning-Custom "  File size deviation: backup=$backupSize bytes, output=$outputSize bytes (diff: {0:F1}%)" -f $sizePercent
            $hasDeviations = $true
            $totalDeviations++
        } else {
            Write-Success "  File size: $outputSize bytes (within tolerance)"
        }
        
        Write-Host ""
    }
    
    # Summary
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    if ($hasDeviations) {
        Write-Error-Custom "Validation completed with $totalDeviations deviation(s)"
        Write-Host ""
        Write-Info "Review the deviations above and ensure your output profile is correct."
        exit 1
    } else {
        Write-Success "Validation completed successfully!"
        Write-Host ""
        Write-Info "Output profile matches backup template structure."
        Write-Info "Serial numbers properly configured."
        exit 0
    }
    
} catch {
    Write-Error-Custom "Validation failed: $_"
    exit 1
}
