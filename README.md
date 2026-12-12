# Set-ClassicContextMenu

A lightweight PowerShell script and function to toggle the classic Windows 10 File Explorer context menu in Windows 11 (21H2 through 26H2).

## What it Does

It manages the required per-user CLSID registry overrides under `HKCU` and automatically restarts Windows Explorer to apply the change immediately. No administrator privileges are required.

## Requirements

* Windows 11 (21H2 - 26H2)
* Windows PowerShell 5.1 or later

## Usage

### For Those in a Hurry

Execute the script directly to enable the classic context menu right away:

```powershell
.\Set-ClassicContextMenu.ps1
```

If your system's execution policy blocks local scripts, bypass it for a single run without changing system-wide settings:

```powershell
powershell -ExecutionPolicy Bypass -File .\Set-ClassicContextMenu.ps1
```

### Dot-Source (Disable, WhatIf, and Other Flags)

Dot-source the script to load the `Set-ClassicContextMenu` function into your current session without executing it immediately. This gives you access to all parameters and common switches:

```powershell
. .\Set-ClassicContextMenu.ps1
```

Enable the classic context menu (default behavior):

```powershell
Set-ClassicContextMenu
```

Revert to the default Windows 11 modern context menu:

```powershell
Set-ClassicContextMenu -State Disable
```

Preview registry changes and the Explorer restart without modifying the system:

```powershell
Set-ClassicContextMenu -WhatIf
```

Run with verbose logging:

```powershell
Set-ClassicContextMenu -State Enable -Verbose
```

## Parameters

| Parameter | Type | Required | Default | Description |
| :--- | :--- | :--- | :--- | :--- |
| `-State` | `String` | No | `Enable` | Accepts `Enable` (restore classic menu) or `Disable` (restore modern Windows 11 menu). Positional (`0`). |
| `-WhatIf` | `Switch` | No | `False` | Displays what would happen if the cmdlet runs without actually making changes. |
| `-Confirm` | `Switch` | No | `False` | Prompts for confirmation before each registry modification and before restarting Explorer. |
| `-Verbose` | `Switch` | No | `False` | Outputs additional status messages during execution. |

## What It Changes

* **Enable:** Creates empty `(Default)` string values under the following per-user registry keys:
  * `HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32`
  * `HKCU:\Software\Classes\CLSID\{51668040-5e31-4023-bbe3-149163bd80f1}\InprocServer32`
* **Disable:** Recursively removes both CLSID keys from `HKCU:\Software\Classes\CLSID\`.
* **Apply:** Terminates `explorer.exe` so Windows automatically restarts the shell with the updated context menu.

## Author

DJ Stomp — [GitHub](https://github.com/DJStompZone)

## License

MIT licence. See the [LICENSE](LICENSE) file for details.
