<#
.SYNOPSIS
    Disables users inactive for a configurable number of days and moves them to a disabled OU.
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [int]$InactiveDays = 90,
    [string]$SearchBase = "OU=Users,OU=Corp,DC=corp,DC=local",
    [string]$DisabledOu = "OU=Disabled Users,OU=Corp,DC=corp,DC=local",
    [string]$ReportPath = "C:\Logs\InactiveUsers.csv",
    [string]$LogPath = "C:\Logs\Disable-InactiveUsers.log"
)

Import-Module ActiveDirectory -ErrorAction Stop

function Write-LabLog {
    param([string]$Message, [string]$Level = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $entry = "[$timestamp] [$Level] $Message"
    Write-Host $entry
    Add-Content -Path $LogPath -Value $entry
}

try {
    $cutoff = (Get-Date).AddDays(-$InactiveDays)
    Write-LabLog "Searching for enabled users inactive before $cutoff"

    $users = Get-ADUser -SearchBase $SearchBase -Filter { Enabled -eq $true } -Properties LastLogonDate, Department, Title |
        Where-Object { -not $_.LastLogonDate -or $_.LastLogonDate -lt $cutoff }

    $report = foreach ($user in $users) {
        [PSCustomObject]@{
            SamAccountName = $user.SamAccountName
            Name           = $user.Name
            LastLogonDate  = $user.LastLogonDate
            Department     = $user.Department
            Action         = "Disable and move to Disabled Users OU"
        }
    }

    $report | Export-Csv -Path $ReportPath -NoTypeInformation

    foreach ($user in $users) {
        Write-LabLog "Disabling inactive user: $($user.SamAccountName)"
        if ($PSCmdlet.ShouldProcess($user.SamAccountName, "Disable and move user")) {
            Disable-ADAccount -Identity $user.DistinguishedName -ErrorAction Stop
            Move-ADObject -Identity $user.DistinguishedName -TargetPath $DisabledOu -ErrorAction Stop
        }
    }

    Write-LabLog "Inactive user process completed. Report: $ReportPath"
}
catch {
    Write-LabLog "Inactive user process failed: $($_.Exception.Message)" "ERROR"
    throw
}
