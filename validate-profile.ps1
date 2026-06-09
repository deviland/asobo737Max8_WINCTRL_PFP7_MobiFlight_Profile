#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Validates output profile is structurally valid.

.DESCRIPTION
    Verifies the output profile files are properly structured with all required
    fields, correct ConfigItem count, and valid serial number configuration.
    Reports any deviations without making file changes.

.PARAMETER OutputDir
    The output directory containing the configured profile files.
    Default: ./output

.EXAMPLE
    .\validate-profile.ps1 -OutputDir "./output"
    
.EXAMPLE
    .\validate-profile.ps1 -OutputDir "./profiles_configured"
#>

param(
    [Parameter(Mandatory=$false)]
    [string]$OutputDir = "./output"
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
    # Validate directory exists
    if (-not (Test-Path $OutputDir)) {
        throw "Output directory not found: $OutputDir"
    }
    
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
        
        $outputFile = Join-Path $OutputDir $filename
        
        # Check if file exists
        if (-not (Test-Path $outputFile)) {
            Write-Error-Custom "  Output file not found: $outputFile"
            $hasDeviations = $true
            continue
        }
        
        # Read output file
        $outputContent = Get-Content -Raw $outputFile
        
        # Parse as JSON if .mfproj
        if ($filename -match '\.mfproj$') {
            try {
                $outputJson = $outputContent | ConvertFrom-Json
                
                # Validate required structure
                if (-not $outputJson.ConfigFiles -or $outputJson.ConfigFiles.Count -eq 0) {
                    Write-Error-Custom "  Missing ConfigFiles array"
                    $hasDeviations = $true
                    $totalDeviations++
                    continue
                }
                
                if (-not $outputJson.ConfigFiles[0].ConfigItems) {
                    Write-Error-Custom "  Missing ConfigItems array"
                    $hasDeviations = $true
                    $totalDeviations++
                    continue
                }
                
                # Check ConfigItems count
                $outputItemCount = $outputJson.ConfigFiles[0].ConfigItems.Count
                $expectedItemCount = 76
                
                if ($outputItemCount -ne $expectedItemCount) {
                    Write-Error-Custom "  ConfigItems count invalid: expected=$expectedItemCount, found=$outputItemCount"
                    $hasDeviations = $true
                    $totalDeviations++
                } else {
                    Write-Success "  ConfigItems count valid: $outputItemCount items"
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
                
                # Get all serials and validate each item has required fields
                $outputSerials = @()
                $structureErrors = 0
                $missingFieldsCount = 0
                
                for ($i = 0; $i -lt $outputItemCount; $i++) {
                    $item = $outputJson.ConfigFiles[0].ConfigItems[$i]
                    
                    # Validate required fields exist
                    $requiredFields = @('Name', 'Type', 'Active', 'DeviceType', 'Controller')
                    foreach ($field in $requiredFields) {
                        if (-not (Get-Member -InputObject $item -Name $field -MemberType Properties -ErrorAction SilentlyContinue)) {
                            if ($missingFieldsCount -eq 0) {
                                Write-Host "    Missing required fields:" -ForegroundColor Red
                            }
                            Write-Host "      Item ${i}: Missing '$field'" -ForegroundColor Red
                            $structureErrors++
                            $missingFieldsCount++
                        }
                    }
                    
                    # Extract serial if item is valid
                    if ($item.Controller -and $item.Controller.Serial) {
                        $outputSerials += $item.Controller.Serial
                    }
                }
                
                # Check that all ConfigItems have the same serial
                $uniqueOutputSerials = @($outputSerials | Sort-Object | Get-Unique)
                if ($uniqueOutputSerials.Count -eq 1) {
                    $outputSerial = $uniqueOutputSerials[0]
                    Write-Success "    All ConfigItems use consistent serial: $outputSerial"
                    
                    # Check that serial is not the placeholder
                    if ($outputSerial -eq "JS-67a57fb0-61aa-11f1-8001-444553540000" -or $outputSerial -eq "YOUR-HARDWARE-SERIAL-HERE") {
                        Write-Error-Custom "    Serial is still a placeholder value"
                        $hasDeviations = $true
                        $totalDeviations++
                    } else {
                        Write-Success "    Serial is properly configured"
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
        
        # Validate file size is reasonable (sanity check - file shouldn't be too small or too large)
        $outputSize = (Get-Item $outputFile).Length
        $minExpectedSize = 10000   # At least 10KB for any valid profile file
        $maxExpectedSize = 500000  # At most 500KB (very conservative upper limit)
        
        if ($outputSize -lt $minExpectedSize) {
            Write-Error-Custom "  File size too small: $outputSize bytes (expected at least 10KB)"
            $hasDeviations = $true
            $totalDeviations++
        } elseif ($outputSize -gt $maxExpectedSize) {
            Write-Error-Custom "  File size too large: $outputSize bytes (expected at most 500KB)"
            $hasDeviations = $true
            $totalDeviations++
        } else {
            Write-Success "  File size valid: $outputSize bytes"
        }
        
        Write-Host ""
    }
    
    # Summary
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    if ($hasDeviations) {
        Write-Error-Custom "Validation completed with $totalDeviations deviation(s)"
        Write-Host ""
        Write-Info "Review the deviations above and ensure your output profile is valid."
        exit 1
    } else {
        Write-Success "Validation completed successfully!"
        Write-Host ""
        Write-Info "Output profile is structurally valid."
        Write-Info "Serial numbers properly configured."
        exit 0
    }
    
} catch {
    Write-Error-Custom "Validation failed: $_"
    exit 1
}
