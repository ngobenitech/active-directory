<#
.SYNOPSIS
Creates least-privilege admin groups and delegates helpdesk permissions using dsacls.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string] $DomainNetBIOS = 'CORP',
    [string] $GroupsOU = 'OU=Groups,OU=Corp,DC=corp,DC=local',
    [string] $UsersOU = 'OU=Users,OU=Corp,DC=corp,DC=local',
    [string] $WorkstationsOU = 'OU=Workstations,OU=Corp,DC=corp,DC=local',
    [string] $LogPath = '.\logs\Delegate-LeastPrivilege.log'
)

function Write-Log {
    param([string]$Message,[string]$Level='INFO')
    $line = "$(Get-Date -Format s) [$Level] $Message"
    $dir = Split-Path $LogPath -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    Add-Content -Path $LogPath -Value $line
    Write-Host $line
}

function Invoke-Dsacls {
    param([string]$Target,[string]$Grant)
    Write-Log "dsacls $Target /G $Grant /I:T"
    if ($PSCmdlet.ShouldProcess($Target,"Grant $Grant")) {
        & dsacls $Target /G $Grant /I:T | Tee-Object -FilePath $LogPath -Append
        if ($LASTEXITCODE -ne 0) { throw "dsacls failed for $Target grant $Grant" }
    }
}

try {
    Import-Module ActiveDirectory -ErrorAction Stop

    $groups = 'GG-IT-Helpdesk','GG-IT-Workstation-Admins','GG-IT-Server-Admins','GG-IT-Helpdesk-LAPS-Readers'
    foreach ($group in $groups) {
        if (-not (Get-ADGroup -Filter "Name -eq '$group'" -ErrorAction SilentlyContinue)) {
            Write-Log "Creating group $group"
            if ($PSCmdlet.ShouldProcess($group,'New-ADGroup')) {
                New-ADGroup -Name $group -GroupScope Global -GroupCategory Security -Path $GroupsOU -ErrorAction Stop
            }
        }
    }

    $helpdesk = "$DomainNetBIOS\GG-IT-Helpdesk"
    Invoke-Dsacls -Target $UsersOU -Grant "$helpdesk:CA;Reset Password;user"
    Invoke-Dsacls -Target $UsersOU -Grant "$helpdesk:RPWP;lockoutTime;user"
    Invoke-Dsacls -Target $UsersOU -Grant "$helpdesk:RPWP;pwdLastSet;user"
    Invoke-Dsacls -Target $UsersOU -Grant "$helpdesk:RP;telephoneNumber;user"
    Invoke-Dsacls -Target $UsersOU -Grant "$helpdesk:RP;department;user"
    Invoke-Dsacls -Target $UsersOU -Grant "$helpdesk:RP;title;user"
    Invoke-Dsacls -Target $UsersOU -Grant "$helpdesk:RP;manager;user"

    Invoke-Dsacls -Target $WorkstationsOU -Grant "$helpdesk:CCDC;computer"
    Invoke-Dsacls -Target $WorkstationsOU -Grant "$helpdesk:RPWP;description;computer"

    Write-Log 'Least privilege delegation completed successfully.'
}
catch {
    Write-Log $_.Exception.Message 'ERROR'
    throw
}
