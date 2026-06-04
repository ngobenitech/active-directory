<#
.SYNOPSIS
    Reports currently locked AD user accounts.
#>

[CmdletBinding()]
param(
    [string]$OutputPath = "C:\Logs\LockedAccounts.csv",
    [string]$LogPath = "C:\Logs\Audit-LockedAccounts.log"
)

Import-Module ActiveDirectory -ErrorAction Stop

function Write-LabLog {
    param([string]$Message, [string]$Level = "INFO")
    $entry = "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] [$Level] $Message"
    Write-Host $entry
    Add-Content -Path $LogPath -Value $entry
}

try {
    $lockedUsers = Search-ADAccount -LockedOut -UsersOnly -ErrorAction Stop |
        Get-ADUser -Properties LockedOut, LastBadPasswordAttempt, BadPwdCount, Department

    $lockedUsers |
        Select-Object Name, SamAccountName, Department, LockedOut, LastBadPasswordAttempt, BadPwdCount, DistinguishedName |
        Export-Csv -Path $OutputPath -NoTypeInformation

    Write-LabLog "Locked account audit completed. Count: $($lockedUsers.Count). Report: $OutputPath"
}
catch {
    Write-LabLog "Locked account audit failed: $($_.Exception.Message)" "ERROR"
    throw
}
