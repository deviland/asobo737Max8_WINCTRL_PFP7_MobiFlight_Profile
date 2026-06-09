# ASOBO 737 MAX 8 WINCTRL-PFP7 MobiFlight Profile

A comprehensive MobiFlight profile for the ASOBO 737 MAX 8 with WinWing CDU controls on the PFP-7 control panel.

## 🙏 Special Thanks & Credits

**This project would not be possible without [msfs-737-747-ww-cdu](https://github.com/hsystems7/msfs-737-747-ww-cdu)**

This incredible project by @hsystems7 provides the essential CDU display integration for MSFS 737/747 aircraft. It bridges the gap between MobiFlight and the simulator's CDU system, enabling physical CDU controls to interact seamlessly with the virtual aircraft.

If you find this profile useful, **please support and star** the [original msfs-737-747-ww-cdu repository](https://github.com/hsystems7/msfs-737-747-ww-cdu) as it's the backbone of this integration!

## Features

- **Captain CDU Configuration**: Full mapping of the PFP-7 Captain CDU panel with MobiFlight
- **Status Lights**: CDU execution and status indicator integration
- **SimConnect Integration**: Proper bindings to ASOBO 737 MAX 8 variables
- **WinWing CDU Support**: Optimized for WinWing control hardware

## Prerequisites

### Required Software
1. **Microsoft Flight Simulator 2024** (or 2020)
2. **MobiFlight** - [Download here](https://www.mobiflight.com/)
3. **MSFS 737/747 WW CDU Integration** - Clone or download from [msfs-737-747-ww-cdu](https://github.com/hsystems7/msfs-737-747-ww-cdu)
4. **WinWing Hardware** - PFP-7 Control Panel or compatible hardware

### System Requirements
- Windows 10/11
- .NET Framework
- Python 3.8+ (for the CDU integration script)

### Important: SimAppPro Conflict
⚠️ **SimAppPro cannot be running** while using this profile. SimAppPro and MobiFlight conflict with each other over hardware control. Please ensure SimAppPro is completely closed before launching MobiFlight with this profile.

## Installation

### Automated Setup (Recommended)

Use the included PowerShell script to automatically detect and configure your hardware:

```powershell
# Run from the project directory
.\setup-profile.ps1
```

The script will:
1. Auto-detect your WinWing devices from Windows Device Manager or MobiFlight config
2. Prompt you to select your device if multiple are found
3. Copy profile files to `profiles_configured/` directory
4. Update all 76 configuration locations with your serial number
5. Display success and next steps

**Already know your serial?** Specify it directly:
```powershell
.\.\setup-profile.ps1 -SerialNumber "5E5604127D0606532A610123"
```

**Optional:** Custom output directory:
```powershell
.\setup-profile.ps1 -OutputDir "C:\MyProfiles"
```

### Manual Setup

Before starting, ensure:
- ✅ **SimAppPro is completely closed** - Check Task Manager (Ctrl+Shift+Esc) and kill any running SimAppPro processes
- ✅ Microsoft Flight Simulator is not running
- ✅ Your WinWing hardware is connected to the computer

### Step 1: Set Up MobiFlight

1. Download and install [MobiFlight](https://www.mobiflight.com/)
2. Connect your WinWing hardware and configure it in MobiFlight
3. Note your hardware serial number for later reference

### Step 2: Install the CDU Integration

1. Clone the [msfs-737-747-ww-cdu](https://github.com/hsystems7/msfs-737-747-ww-cdu) repository:
   ```bash
   git clone https://github.com/hsystems7/msfs-737-747-ww-cdu.git
   ```

2. Follow the installation instructions in that repository's README

3. Ensure the CDU integration script is configured to run with your MSFS instance

### Step 3: Import This Profile

1. In MobiFlight, open the **File** menu and select **Open**
2. Navigate to the `profiles/` folder in this repository
3. Select `ASOBO_737MAX8_PFP7_CDU_Captain.mfproj`
4. MobiFlight will prompt you to configure hardware serial numbers - select your WinWing device from the list to auto-populate the serial
5. Save the configuration

### Step 4: Configure and Test

1. Start Microsoft Flight Simulator 2024
2. Select the ASOBO 737 MAX 8 aircraft
3. Launch MobiFlight and activate this profile
4. Verify the CDU integration script is running
5. Test CDU controls and status light indicators

## Profile Structure

```
profiles/
├── ASOBO_737MAX8_PFP7_CDU_Captain.mfproj    # Main MobiFlight project file
└── ASOBO_737MAX8_PFP7_CDU_Captain.mcc       # Configuration file
docs/
└── CONFIGURATION.md                         # Detailed configuration guide
```

## Configuration Files

- **ASOBO_737MAX8_PFP7_CDU_Captain.mfproj**: MobiFlight project file containing hardware mappings
- **ASOBO_737MAX8_PFP7_CDU_Captain.mcc**: XML configuration file with SimConnect variable bindings

## Troubleshooting

### CDU Display Not Showing
- Verify the **msfs-737-747-ww-cdu** integration script is running
- Check that Python is installed and the script has proper permissions
- Review the CDU integration script logs for errors

### Hardware Not Responding
- Confirm WinWing hardware is connected and detected by MobiFlight
- Verify USB drivers are up to date
- Check MobiFlight logs in the application directory
- Restart MobiFlight and re-enable the profile

### SimConnect Errors
- Ensure MSFS is running before starting MobiFlight
- Verify SimConnect is properly installed with MSFS
- Check Windows Event Viewer for SimConnect connection errors

## Documentation

For detailed configuration and customization options, see [CONFIGURATION.md](docs/CONFIGURATION.md)

For detailed setup script usage and troubleshooting, see [SETUP-SCRIPT.md](docs/SETUP-SCRIPT.md)

## Reporting Issues

If you encounter issues with this profile:
1. Check the [msfs-737-747-ww-cdu issues](https://github.com/hsystems7/msfs-737-747-ww-cdu/issues) first
2. Consult the [MobiFlight documentation](https://www.mobiflight.com/en/index.html)
3. Collect MobiFlight and MSFS logs for troubleshooting

## License

This profile is provided as-is for use with MobiFlight and MSFS.

## Contributing

Improvements and feedback are welcome! Please ensure any modifications are compatible with both the latest MobiFlight version and the MSFS 737 MAX 8 aircraft.

---

**Made with ❤️ for the MSFS flight sim community**

*Special acknowledgment to [hsystems7](https://github.com/hsystems7) and the msfs-737-747-ww-cdu project for making this integration possible.*
