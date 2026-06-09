# Setup Script Documentation

## Overview

The `setup-profile.ps1` PowerShell script automates the configuration of the ASOBO 737 MAX 8 MobiFlight profile for your specific WinWing hardware.

## What It Does

1. **Validates** your hardware serial number
2. **Copies** profile files to an output directory
3. **Updates** 76 configuration locations with your serial number
4. **Verifies** all updates were successful
5. **Reports** results and next steps

## Installation

### System Requirements

- **Windows 10/11** with PowerShell 5.1 or later
- **MobiFlight** installed
- Your **WinWing hardware serial number**

### Finding Your Serial Number

Your WinWing hardware serial number can be found:

1. **In MobiFlight Settings:**
   - Open MobiFlight
   - Go to Settings → General
   - Look for your device in the Joystick devices list

2. **In Windows Device Manager:**
   - Press `Windows key + X` → Device Manager
   - Expand "Ports (COM & LPT)" 
   - Find your WinWing device
   - Right-click → Properties → Details tab
   - Select "Hardware IDs" or similar entry
   - Example format: `5E5604127D0606532A610123`

## Usage

### Auto-Detect Mode (Recommended)

The script can automatically find your WinWing devices:

```powershell
cd 'C:\path\to\project'
.\setup-profile.ps1
```

The script will:
1. Search for WinWing devices in Windows Device Manager
2. Check MobiFlight configuration files for existing serials
3. Display found devices and ask you to select one
4. Configure the profile with your selected device

### Specify Serial Manually

If auto-detection doesn't find your device, provide the serial directly:

```powershell
.\.\setup-profile.ps1 -SerialNumber "5E5604127D0606532A610123"
```

### Advanced Options

**Dry-run mode (preview without making changes):**
```powershell
.\.\setup-profile.ps1 -SerialNumber "5E5604127D0606532A610123" -Dry
```

Use `-Dry` to preview exactly what the script will do without modifying any files. This is useful for:
- Verifying the script finds your hardware correctly
- Checking which directory and file names will be used
- Confirming the number of serial replacements
- Planning your setup without committing changes

**Specify custom output directory:**
```powershell
.\.\setup-profile.ps1 -SerialNumber "5E5604127D0606532A610123" -OutputDir "C:\MyMobiFlight"
```

**Auto-detect with custom output:**
```powershell
.\setup-profile.ps1 -OutputDir "C:\MyProfiles"
```

**View help:**
```powershell
.\setup-profile.ps1 -?
```

## Output

The script creates a new directory (default: `profiles_configured/`) containing:

- `ASOBO_737MAX8_PFP7_CDU_Captain.mfproj` - Configured MobiFlight project file
- `ASOBO_737MAX8_PFP7_CDU_Captain.mcc` - Configuration file

These files are ready to use in MobiFlight with your hardware serial number already configured.

## Output Example

```
ℹ ASOBO 737 MAX 8 Profile Setup
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
ℹ Serial Number: 5E5604127D0606532A610123
✓ Source profile files found
✓ Created output directory: ./profiles_configured
✓ Copied profile file to .\profiles_configured\ASOBO_737MAX8_PFP7_CDU_Captain.mfproj
✓ Copied config file to .\profiles_configured\ASOBO_737MAX8_PFP7_CDU_Captain.mcc
ℹ Updating serial number in configuration...
✓ Updated 76 serial number(s) in profile file

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✓ Profile setup completed successfully!

ℹ Summary:
  • Output Directory: C:\path\to\project\profiles_configured
  • Profile File: .\profiles_configured\ASOBO_737MAX8_PFP7_CDU_Captain.mfproj
  • Config File: .\profiles_configured\ASOBO_737MAX8_PFP7_CDU_Captain.mcc
  • Serial Number Updated: 76 locations

ℹ Next Steps:
  1. Open MobiFlight
  2. Click File > Open
  3. Select: .\profiles_configured\ASOBO_737MAX8_PFP7_CDU_Captain.mfproj
  4. Confirm your WinWing hardware is detected
  5. Test your buttons and lights!
```

## Dry-Run Mode (Preview)

Use the `-Dry` parameter to preview exactly what the script will do without making any changes:

```powershell
.\setup-profile.ps1 -SerialNumber "5E5604127D0606532A610123" -Dry
```

### Dry-Run Output Example

```
ℹ ASOBO 737 MAX 8 Profile Setup
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
[DRY RUN MODE]
ℹ No files will be modified. This is a preview only.

✓ Using Serial Number: 5E5604127D0606532A610123
✓ Source profile files found
ℹ [DRY RUN] Would create output directory: ./output
ℹ [DRY RUN] Would copy C:\path\to\profiles\ASOBO_737MAX8_PFP7_CDU_Captain.mfproj
ℹ [DRY RUN]   -> .\output\ASOBO_737MAX8_PFP7_CDU_Captain.mfproj
ℹ [DRY RUN] Would copy C:\path\to\profiles\ASOBO_737MAX8_PFP7_CDU_Captain.mcc
ℹ [DRY RUN]   -> .\output\ASOBO_737MAX8_PFP7_CDU_Captain.mcc
ℹ Analyzing configuration...
ℹ [DRY RUN] Would replace 76 placeholder(s) with: 5E5604127D0606532A610123
ℹ [DRY RUN] in file: ASOBO_737MAX8_PFP7_CDU_Captain.mfproj

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✓ Dry-Run Preview Completed

ℹ Summary:
  • Output Directory: ./output
  • Profile File: .\output\ASOBO_737MAX8_PFP7_CDU_Captain.mfproj
  • Config File: .\output\ASOBO_737MAX8_PFP7_CDU_Captain.mcc
  • Serial Number Updates: 76 locations

To apply these changes, run without the -Dry parameter:
  .\.\setup-profile.ps1 -SerialNumber "5E5604127D0606532A610123" -OutputDir "./output"
```

**Dry-run mode is useful for:**
- Verifying hardware auto-detection worked
- Checking output file paths before running
- Confirming the correct number of replacements (should be 76 in .mfproj)
- Planning your setup in multiple steps

## How It Works

### File Processing

The script uses PowerShell's built-in `Get-Content` and `Set-Content` cmdlets to:

1. Read the entire `.mfproj` JSON file into memory
2. Search for all instances of the placeholder string `YOUR-HARDWARE-SERIAL-HERE`
3. Replace each occurrence with your actual serial number
4. Write the updated content back to disk

### Validation

The script validates:
- Serial number is not empty
- Source profile files exist
- Output directory can be created
- Replacement was successful (counts matches before/after)

## Troubleshooting

### Auto-Detection Not Finding Device

If the script can't auto-detect your device:

1. Ensure your WinWing hardware is connected and powered on
2. Check Device Manager to verify the device is recognized
3. Manually provide the serial: `.\setup-profile.ps1 -SerialNumber "YOUR-SERIAL"`

### "No WinWing devices found"

- Verify WinWing hardware is connected via USB
- Check Device Manager for the device
- Ensure MobiFlight has been configured at least once (creates config files)
- Manually specify serial number as fallback

### "Profile file not found"
- Ensure you're running the script from the project root directory
- Check that the `profiles/` folder exists with the `.mfproj` file

### "No placeholder found"
- The profile may already be configured with a different serial number
- Use a different output directory with `-OutputDir` parameter
- Or manually reset the profile file from git: `git checkout profiles/ASOBO_737MAX8_PFP7_CDU_Captain.mfproj`

### Execution Policy Error
If you get an error about PowerShell execution policy:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

Then run the script again.

### Script Won't Run
Ensure you're using the correct command. On Windows, use:
```powershell
.\setup-profile.ps1
```

Not: `./setup-profile.ps1` (Unix-style)

## Automation Examples

### Batch Processing Multiple Serials

```powershell
$serials = @("SERIAL1", "SERIAL2", "SERIAL3")
foreach ($serial in $serials) {
    .\setup-profile.ps1 -SerialNumber $serial -OutputDir "./profiles_$serial"
}
```

### Create Profiles for Team Members

```powershell
$members = @{
    "Alice" = "5E5604127D0606532A610123"
    "Bob"   = "1A2B3C4D5E6F7G8H9I0J1K2L"
}

foreach ($name in $members.Keys) {
    .\setup-profile.ps1 -SerialNumber $members[$name] -OutputDir "./profiles_$name"
}
```

## Technical Details

- **Language:** PowerShell 5.1+
- **File Format:** JSON (.mfproj)
- **Replacements:** Uses regex-based matching and replacement
- **Safety:** Script creates copies; original files are never modified
- **Performance:** Typically completes in < 1 second

## License

This script is part of the ASOBO 737 MAX 8 MobiFlight Profile project and follows the same license terms.
