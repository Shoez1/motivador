#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Exposes the Windows Apple Mobile Device Service (usbmuxd) to WSL for xtool.

.DESCRIPTION
    The iPhone is paired with Windows through iTunes or the Apple Devices app.
    xtool runs inside WSL and needs to reach the Windows usbmuxd daemon on
    TCP 127.0.0.1:27015. This script creates a one-time firewall rule and a
    port proxy bound to the WSL host interface.

    Run this in an elevated PowerShell window. Re-run it after a Windows/WSL
    restart if the WSL host IP changes.

.PARAMETER Remove
    Removes the firewall rule and the port proxy instead of creating them.
#>
[CmdletBinding()]
param(
    [switch]$Remove,
    [string]$Distro = 'Ubuntu-24.04',
    [int]$Port = 27015
)

$ErrorActionPreference = 'Stop'
$ruleName = "WSL usbmuxd $Port"

function Get-WslHostAddress {
    $route = & wsl.exe -d $Distro -- ip route list default 2>$null
    if ($route -match 'via\s+([0-9]+\.[0-9]+\.[0-9]+\.[0-9]+)') {
        return $Matches[1]
    }
    throw "Não consegui descobrir o IP do host WSL. A distribuição '$Distro' está instalada?"
}

$wslHost = Get-WslHostAddress

if ($Remove) {
    Remove-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue
    if (Get-Command Remove-NetFirewallHyperVRule -ErrorAction SilentlyContinue) {
        Remove-NetFirewallHyperVRule -Name "WSL-usbmuxd-$Port" -ErrorAction SilentlyContinue
    }
    netsh interface portproxy delete v4tov4 listenport=$Port listenaddress=$wslHost 2>$null | Out-Null
    Write-Host "Removido: regra de firewall '$ruleName' e portproxy em ${wslHost}:$Port"
    exit 0
}

$service = Get-Service 'Apple Mobile Device Service' -ErrorAction SilentlyContinue
if (-not $service) {
    throw "Apple Mobile Device Service não encontrado. Instale o iTunes ou o app Apple Devices."
}
if ($service.Status -ne 'Running') {
    Start-Service $service
}

$iphlpsvc = Get-Service iphlpsvc -ErrorAction SilentlyContinue
if ($iphlpsvc -and $iphlpsvc.Status -ne 'Running') {
    Start-Service $iphlpsvc
}

Remove-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue

$params = @{
    DisplayName  = $ruleName
    Direction    = 'Inbound'
    Action       = 'Allow'
    Protocol     = 'TCP'
    LocalPort    = $Port
    LocalAddress = $wslHost
    Profile      = 'Any'
}
New-NetFirewallRule @params | Out-Null
Write-Host "Regra de firewall criada: $ruleName"

# Windows 11 24H2+ also filters WSL traffic with the Hyper-V firewall.
# Without this rule, the WSL VM cannot reach the port proxy on the host.
$vmCreatorId = '{40E0AC32-46A5-438A-A0B2-2B479E8F2E90}'
if (Get-Command New-NetFirewallHyperVRule -ErrorAction SilentlyContinue) {
    if (-not (Get-NetFirewallHyperVRule -Name "WSL-usbmuxd-$Port" -ErrorAction SilentlyContinue)) {
        New-NetFirewallHyperVRule -Name "WSL-usbmuxd-$Port" -DisplayName $ruleName `
            -Direction Inbound -Action Allow -Protocol TCP -LocalPorts $Port `
            -VMCreatorId $vmCreatorId | Out-Null
        Write-Host "Regra do firewall Hyper-V (WSL) criada: $ruleName"
    }
}

netsh interface portproxy delete v4tov4 listenport=$Port listenaddress=$wslHost 2>$null | Out-Null
netsh interface portproxy add v4tov4 listenport=$Port listenaddress=$wslHost connectport=$Port connectaddress=127.0.0.1 | Out-Null

Write-Host ""
Write-Host "Pronto. O usbmuxd do Windows está acessível para o WSL em ${wslHost}:$Port."
Write-Host ""
Write-Host "No WSL, rode:"
Write-Host "  export USBMUXD_SOCKET_ADDRESS=`"${wslHost}:$Port`""
Write-Host "  ideviceinfo"
Write-Host ""
Write-Host "Se o iPhone ainda não aparecer, conecte-o, desbloqueie e confie no computador."
