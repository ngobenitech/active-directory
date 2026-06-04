<#
.SYNOPSIS
    Resets one or more user passwords with audit logging.
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$SamAccountName,
    [string]$CsvPath,
    [Parameter(Mandatory = $true)]
    [SecureString]$NewPassword,
    [string]$LogPath = "C:\Logs\Reset-UserPasswords.log"
)

Import-Module ActiveDirectory -ErrorAction Stop

function Write-LabLog {
    param([string]$Message, [string]$Level = "INFO")
    $entry = "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] [$Level] $Message"
    Write-Host $entry
    Add-Content -Path $LogPath -Value $entry
}

try {
    if (-not $SamAccountName -and -not $CsvPath) {
        throw "Provide either -SamAccountName or -CsvPath."
    }

    $targets = @()
    if ($SamAccountName) { $targets += [PSCustomObject]@{ SamAccountName = $SamAccountName } }
    if ($CsvPath) { $targets += Import-Csv -Path $CsvPath }

    foreach ($target in $targets) {
        $user = Get-ADUser -Identity $target.SamAccountName -ErrorAction Stop
        Write-LabLog "Reset requested for $($user.SamAccountName) by $env:USERNAME"
        if ($PSCmdlet.ShouldProcess($user.SamAccountName, "Reset password")) {
            Set-ADAccountPassword -Identity $user -NewPassword $NewPassword -Reset -ErrorAction Stop
            Set-ADUser -Identity $user -ChangePasswordAtLogon $true -ErrorAction Stop
            Write-LabLog "Password reset completed for $($user.SamAccountName)"
        }
    }
}
catch {
    Write-LabLog "Password reset failed: $($_.Exception.Message)" "ERROR"
    throw
}
