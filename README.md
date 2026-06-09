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

## Quick Start

### Prerequisites
Before starting:
- ✅ **SimAppPro is completely closed** - Check Task Manager (Ctrl+Shift+Esc) and kill any SimAppPro processes
- ✅ **MobiFlight installed** - [Download here](https://www.mobiflight.com/)
- ✅ **WinWing hardware connected** and powered on
- ✅ **MSFS 737/747 WW CDU Integration installed** - [Clone from here](https://github.com/hsystems7/msfs-737-747-ww-cdu)

### Installation Steps

**1. Run the setup script:**
```powershell
cd 'path\to\asobo737Max8_WINCTRL_PFP7_MobiFlight_Profile'
.\setup-profile.ps1
```

The script will:
- 🔍 Auto-detect your WinWing hardware serial from SimAppPro, MobiFlight, or Device Manager
- 📋 Ask you to select a device if multiple are found
- 📁 Create configured profile files in `output/` directory
- ✅ Update all 76 serial number locations with your hardware

**2. Import the configured profile into MobiFlight:**
- Open MobiFlight
- File → Open
- Navigate to: `output/ASOBO_737MAX8_PFP7_CDU_Captain.mfproj`
- Save the configuration

**3. Launch MSFS and test:**
- Start Microsoft Flight Simulator 2024
- Select ASOBO 737 MAX 8
- Launch MobiFlight with this profile
- Test your CDU controls

### Setup Script Options

For detailed setup script documentation, see [SETUP-SCRIPT.md](docs/SETUP-SCRIPT.md)

Quick reference:
```powershell
# Auto-detect mode (recommended)
.\setup-profile.ps1

# Provide serial manually
.\setup-profile.ps1 -SerialNumber "5E5604127D0606532A610123"

# Custom output directory
.\setup-profile.ps1 -OutputDir "C:\MyProfiles"

# Preview without making changes
.\setup-profile.ps1 -Dry
```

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

### Setup Script Issues
- **Hardware not detected?** See the troubleshooting guide in [SETUP-SCRIPT.md](docs/SETUP-SCRIPT.md#troubleshooting)
- **Need to specify serial manually?** Use: `.\setup-profile.ps1 -SerialNumber "YOUR-SERIAL"`
- **Want to preview first?** Use dry-run mode: `.\setup-profile.ps1 -Dry`

### CDU Display Not Showing
- Verify the **msfs-737-747-ww-cdu** integration script is running
- Check that Python is installed and the script has proper permissions
- Review the CDU integration script logs for errors
- Ensure SimAppPro is fully closed (not just minimized)

### Hardware Not Responding
- Confirm WinWing hardware is connected and detected by MobiFlight
- Verify USB drivers are up to date
- Check MobiFlight logs in the application directory
- Restart MobiFlight and re-enable the profile
- If SimAppPro was recently running, restart MobiFlight completely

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
