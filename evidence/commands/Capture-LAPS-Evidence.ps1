<#
.SYNOPSIS
Captures Windows LAPS validation evidence for GitHub portfolio proof.

.DESCRIPTION
Run this from an elevated PowerShell session on a domain controller or admin workstation
with RSAT + Windows LAPS cmdlets installed. Replace PC01 with your actual lab computer.
#>

param(
    [Parameter(Mandatory=$false)]
    [string]$ComputerName = 'PC01',

    [Parameter(Mandatory=$false)]
    [string]$OutputPath = '.\evidence\sample-outputs'
)

if ([Environment]::OSVersion.Version.Major -lt 10) {
    throw 'Windows 10/Server 2019+ required for Windows LAPS cmdlets and client-side support.'
}

New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null

$timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
"Evidence captured: $timestamp" | Out-File "$OutputPath\laps-validation.txt"

Import-Module LAPS -ErrorAction Stop
Import-Module ActiveDirectory -ErrorAction Stop

"`n=== OS VERSION ===" | Out-File "$OutputPath\laps-validation.txt" -Append
Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, OsHardwareAbstractionLayer | Format-List | Out-File "$OutputPath\laps-validation.txt" -Append

"`n=== LAPS PASSWORD READ TEST ===" | Out-File "$OutputPath\laps-validation.txt" -Append
Get-LapsADPassword -Identity $ComputerName -AsPlainText | Format-List | Out-File "$OutputPath\laps-validation.txt" -Append

"`n=== LAPS AD ATTRIBUTES ===" | Out-File "$OutputPath\laps-validation.txt" -Append
Get-ADComputer -Identity $ComputerName -Properties msLAPS-PasswordExpirationTime,msLAPS-EncryptedPassword,msLAPS-EncryptedPasswordHistory | 
    Select-Object Name, DistinguishedName, msLAPS-PasswordExpirationTime, msLAPS-EncryptedPassword, msLAPS-EncryptedPasswordHistory | 
    Format-List | Out-File "$OutputPath\laps-validation.txt" -Append

"`n=== LAPS OPERATIONAL EVENTS ===" | Out-File "$OutputPath\laps-client-events.txt"
Get-WinEvent -LogName 'Microsoft-Windows-LAPS/Operational' -MaxEvents 10 |
    Select-Object TimeCreated, Id, ProviderName, LevelDisplayName, Message |
    Format-List | Out-File "$OutputPath\laps-client-events.txt" -Append

Write-Host "Evidence written to $OutputPath" -ForegroundColor Green
