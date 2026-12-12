#Requires -Version 5.1

function Set-ClassicContextMenu {
    <#
    .SYNOPSIS
        Toggles the classic Windows 10 context menu in Windows 11 (including 26H2).

    .DESCRIPTION
        Adds or removes the required CLSID registry overrides under HKCU:\Software\Classes\CLSID
        to restore the legacy File Explorer context menu in Windows 11 26H2, then restarts
        Windows Explorer to apply the changes immediately.

    .PARAMETER State
        Specifies whether to 'Enable' the classic context menu or 'Disable' it (reverting to 
        the default Windows 11 modern menu). Defaults to 'Enable'.

    .EXAMPLE
        Set-ClassicContextMenu
        Adds the legacy CLSID registry keys and restarts Explorer to activate the classic menu (default behavior).

    .EXAMPLE
        Set-ClassicContextMenu -State Disable
        Removes the CLSID overrides and restarts Explorer to restore the modern Windows 11 menu.

    .EXAMPLE
        Set-ClassicContextMenu -WhatIf
        Previews the registry changes and Explorer restart without actually modifying the system.

    .NOTES
        Author: DJ Stomp <https://GitHub.com/DJStompZone>
        Requires: PowerShell 5.1, Windows 11 (21H2 - 26H2)
    #>
    [CmdletBinding(SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $false, Position = 0)]
        [ValidateSet('Enable', 'Disable')]
        [string]$State = 'Enable'
    )

    begin {
        $clsids = @(
            "{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}",
            "{51668040-5e31-4023-bbe3-149163bd80f1}"
        )
    }

    process {
        if ($State -eq 'Enable') {
            foreach ($id in $clsids) {
                $regPath = "HKCU:\Software\Classes\CLSID\$id\InprocServer32"
                
                if ($PSCmdlet.ShouldProcess($regPath, "Create/Set (Default) registry value")) {
                    if (-not (Test-Path -Path $regPath)) {
                        New-Item -Path $regPath -Force | Out-Null
                    }
                    Set-ItemProperty -Path $regPath -Name "(Default)" -Value "" -Force
                }
            }
            Write-Verbose "Classic context menu registry keys applied."
        }
        elseif ($State -eq 'Disable') {
            foreach ($id in $clsids) {
                $regPath = "HKCU:\Software\Classes\CLSID\$id"
                
                if (Test-Path -Path $regPath) {
                    if ($PSCmdlet.ShouldProcess($regPath, "Remove registry key recursively")) {
                        Remove-Item -Path $regPath -Recurse -Force
                    }
                }
            }
            Write-Verbose "Classic context menu registry keys removed."
        }

        if ($PSCmdlet.ShouldProcess("explorer.exe", "Restart Windows Explorer")) {
            Write-Host "Restarting Windows Explorer to apply changes..." -ForegroundColor Cyan
            Stop-Process -Name "explorer" -Force
        }
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    Set-ClassicContextMenu
}
