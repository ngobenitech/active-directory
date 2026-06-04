<#
.SYNOPSIS
Configures Windows LAPS AD permissions and GPO registry settings for workstation password rotation.
#>
[CmdletBinding(SupportsShouldProcess)]
# Requires Windows 10/11 or Windows Server 2019+ with Windows LAPS support.
if ([Environment]::OSVersion.Version.Major -lt 10) { throw 'Windows 10/Server 2019+ required' }

param(
    [Parameter(Mandatory)] [string] $WorkstationsOU,
    [Parameter(Mandatory)] [string] $ReadersGroup,
    [string] $GpoName = 'SEC-Windows-LAPS-Workstations',
    [int] $PasswordLength = 16,
    [int] $PasswordAgeDays = 30,
    [string] $LogPath = '.\logs\Configure-WindowsLAPS.log'
)

function Write-Log {
    # Requires Windows 10/11 or Windows Server 2019+ with Windows LAPS support.
if ([Environment]::OSVersion.Version.Major -lt 10) { throw 'Windows 10/Server 2019+ required' }

param([string]$Message,[string]$Level='INFO')
    $line = "$(Get-Date -Format s) [$Level] $Message"
    $dir = Split-Path $LogPath -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    Add-Content -Path $LogPath -Value $line
    Write-Host $line
}

try {
    Import-Module ActiveDirectory -ErrorAction Stop
    Import-Module GroupPolicy -ErrorAction Stop
    Import-Module LAPS -ErrorAction Stop

    Write-Log 'Updating Windows LAPS AD schema if required.'
    if ($PSCmdlet.ShouldProcess('AD Schema','Update-LapsADSchema')) { Update-LapsADSchema -ErrorAction Stop }

    Write-Log "Delegating computer self-permission on $WorkstationsOU"
    if ($PSCmdlet.ShouldProcess($WorkstationsOU,'Set-LapsADComputerSelfPermission')) { Set-LapsADComputerSelfPermission -Identity $WorkstationsOU -ErrorAction Stop }

    Write-Log "Delegating LAPS read permission to $ReadersGroup"
    if ($PSCmdlet.ShouldProcess($ReadersGroup,'Set-LapsADReadPasswordPermission')) { Set-LapsADReadPasswordPermission -Identity $WorkstationsOU -AllowedPrincipals $ReadersGroup -ErrorAction Stop }

    $gpo = Get-GPO -Name $GpoName -ErrorAction SilentlyContinue
    if (-not $gpo) {
        Write-Log "Creating GPO $GpoName"
        if ($PSCmdlet.ShouldProcess($GpoName,'New-GPO')) { New-GPO -Name $GpoName -ErrorAction Stop | Out-Null }
    }

    Write-Log "Linking GPO $GpoName to $WorkstationsOU"
    if ($PSCmdlet.ShouldProcess($WorkstationsOU,'New-GPLink')) { New-GPLink -Name $GpoName -Target $WorkstationsOU -LinkEnabled Yes -ErrorAction SilentlyContinue | Out-Null }

    $key = 'HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\LAPS'
    $settings = @{
        BackupDirectory = 2
        PasswordAgeDays = $PasswordAgeDays
        PasswordLength = $PasswordLength
        PasswordComplexity = 4
        PostAuthenticationActions = 1
        PostAuthenticationResetDelay = 8
    }

    foreach ($name in $settings.Keys) {
        Write-Log "Setting $name to $($settings[$name]) in $GpoName"
        if ($PSCmdlet.ShouldProcess($GpoName,"Set-GPRegistryValue $name")) {
            Set-GPRegistryValue -Name $GpoName -Key $key -ValueName $name -Type DWord -Value $settings[$name] -ErrorAction Stop
        }
    }

    Write-Log 'Windows LAPS configuration completed successfully.'
}
catch {
    Write-Log $_.Exception.Message 'ERROR'
    throw
}


# Evidence capture examples to run after deployment:
# Get-LapsADPassword -Identity PC01 -AsPlainText | Format-List | Out-File .\evidence\sample-outputs\laps-validation.txt
# Get-WinEvent -LogName 'Microsoft-Windows-LAPS/Operational' -MaxEvents 5 | Format-List | Out-File .\evidence\sample-outputs\laps-client-events.txt
