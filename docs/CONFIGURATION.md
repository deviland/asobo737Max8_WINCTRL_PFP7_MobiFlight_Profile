# Configuration Guide

## Overview

This guide provides detailed information about configuring the ASOBO 737 MAX 8 WINCTRL-PFP7 MobiFlight profile.

## Profile Components

### CDU Display Output
The CDU display is handled through the msfs-737-747-ww-cdu integration script rather than direct MobiFlight output. This script:
- Monitors SimConnect CDU variables
- Renders the display on external screens
- Handles button input routing

### Status Lights
The profile includes mappings for:
- **EXEC Light**: Indicates execution is active
- Additional status indicators as configured in your hardware

## SimConnect Variable Bindings

### Key Variables Used

| Variable | Purpose | Type |
|----------|---------|------|
| `(L:FMC_EXEC_ACTIVE)` | CDU Execution status | Number |
| `(L:ASOBO_CDU_DISPLAY_STATUS)` | CDU display state | Code |

## Hardware Configuration

### WinWing PFP-7 Mapping

Ensure your hardware serial number in the .mfproj file matches your actual WinWing panel:

- **Expected Serial Format**: `JS-XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX`
- **Location in File**: ConfigItems > Controller > Serial

To find your hardware serial:
1. Open MobiFlight
2. Go to Settings > Hardware
3. Your serial number will be listed next to your device

## Customization

### Adding New Outputs

1. Open the `.mfproj` file in MobiFlight
2. Create a new output mapping
3. Select your WinWing hardware
4. Choose a SimConnect variable
5. Map to the appropriate button/light on your panel

### Modifying Existing Mappings

1. Right-click an existing mapping in MobiFlight
2. Select "Edit"
3. Modify the SimConnect variable or hardware pin
4. Test the mapping in the simulator

## Integration with CDU Script

For the CDU display to work properly:

1. The CDU integration script must be running on the same machine
2. It monitors the same SimConnect events as this profile
3. Ensure no port conflicts between MobiFlight and the Python script

## Advanced Configuration

For more complex setups, edit the `.mcc` XML configuration file directly:

```xml
<config guid="...">
  <active>true</active>
  <description>Your description</description>
  <settings>
    <source type="SimConnect" VarType="CODE" Value="(L:YOUR_VARIABLE)" />
    <test type="String" value="Test value" />
  </settings>
</config>
```

## Performance Considerations

- Keep the number of active SimConnect variables to a minimum
- Poll rates: typically 100ms intervals for most variables
- Monitor CPU usage in Task Manager while running

## Debugging

### Check Active Bindings
1. In MobiFlight, go to Tools > Event Viewer
2. Monitor variable updates in real-time
3. Verify SimConnect connection status

### Review Logs
- MobiFlight logs: `%APPDATA%\MobiFlight\Logs\`
- MSFS SimConnect logs: Check Event Viewer > Windows Logs > System

## Related Resources

- [MobiFlight Configuration Guide](https://www.mobiflight.com/en/index.html)
- [msfs-737-747-ww-cdu Setup](https://github.com/hsystems7/msfs-737-747-ww-cdu)
- [MSFS SimConnect Documentation](https://learn.microsoft.com/en-us/previous-versions/microsoft-esp/cc526949(v=msdn.10))
