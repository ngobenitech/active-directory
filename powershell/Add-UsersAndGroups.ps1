<#
.SYNOPSIS
    Creates enterprise OUs, security groups, and users from CSV.
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $false)]
    [string]$CsvPath = "..\csv\Users.csv",

    [Parameter(Mandatory = $false)]
    [string]$DomainDN = "DC=corp,DC=local",

    [Parameter(Mandatory = $false)]
    [string]$LogPath = "C:\Logs\Add-UsersAndGroups.log"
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
    $logDirectory = Split-Path $LogPath -Parent
    if (-not (Test-Path $logDirectory)) { New-Item -Path $logDirectory -ItemType Directory -Force | Out-Null }

    $organizationalUnits = @(
        "OU=Corp,$DomainDN",
        "OU=Users,OU=Corp,$DomainDN",
        "OU=Computers,OU=Corp,$DomainDN",
        "OU=Servers,OU=Corp,$DomainDN",
        "OU=Groups,OU=Corp,$DomainDN",
        "OU=Service Accounts,OU=Corp,$DomainDN",
        "OU=Disabled Users,OU=Corp,$DomainDN",
        "OU=IT,OU=Users,OU=Corp,$DomainDN",
        "OU=HR,OU=Users,OU=Corp,$DomainDN",
        "OU=Finance,OU=Users,OU=Corp,$DomainDN",
        "OU=Operations,OU=Users,OU=Corp,$DomainDN"
    )

    foreach ($ouDn in $organizationalUnits) {
        if (-not (Get-ADOrganizationalUnit -LDAPFilter "(distinguishedName=$ouDn)" -ErrorAction SilentlyContinue)) {
            $name = ($ouDn -split ',')[0] -replace '^OU='
            $path = ($ouDn -split ',', 2)[1]
            Write-LabLog "Creating OU: $ouDn"
            if ($PSCmdlet.ShouldProcess($ouDn, "Create OU")) {
                New-ADOrganizationalUnit -Name $name -Path $path -ProtectedFromAccidentalDeletion $true -ErrorAction Stop
            }
        }
    }

    $groups = @(
        @{Name="GG-IT-Helpdesk"; Scope="Global"; Path="OU=Groups,OU=Corp,$DomainDN"; Description="Helpdesk support group"},
        @{Name="GG-Server-Admins"; Scope="Global"; Path="OU=Groups,OU=Corp,$DomainDN"; Description="Server administration group"},
        @{Name="GG-Workstation-Admins"; Scope="Global"; Path="OU=Groups,OU=Corp,$DomainDN"; Description="Workstation administration group"},
        @{Name="GG-HR-Users"; Scope="Global"; Path="OU=Groups,OU=Corp,$DomainDN"; Description="HR department users"},
        @{Name="GG-Finance-Users"; Scope="Global"; Path="OU=Groups,OU=Corp,$DomainDN"; Description="Finance department users"}
    )

    foreach ($group in $groups) {
        if (-not (Get-ADGroup -Filter "Name -eq '$($group.Name)'" -ErrorAction SilentlyContinue)) {
            Write-LabLog "Creating group: $($group.Name)"
            New-ADGroup -Name $group.Name -GroupScope $group.Scope -GroupCategory Security -Path $group.Path -Description $group.Description -ErrorAction Stop
        }
    }

    if (-not (Test-Path $CsvPath)) { throw "CSV file not found: $CsvPath" }
    $users = Import-Csv -Path $CsvPath

    foreach ($user in $users) {
        $targetOu = "$($user.OU),OU=Users,OU=Corp,$DomainDN"
        $securePassword = ConvertTo-SecureString $user.InitialPassword -AsPlainText -Force

        if (Get-ADUser -Filter "SamAccountName -eq '$($user.SamAccountName)'" -ErrorAction SilentlyContinue) {
            Write-LabLog "User already exists, skipping: $($user.SamAccountName)" "WARN"
            continue
        }

        Write-LabLog "Creating user: $($user.SamAccountName) in $targetOu"
        New-ADUser `
            -Name "$($user.FirstName) $($user.LastName)" `
            -GivenName $user.FirstName `
            -Surname $user.LastName `
            -SamAccountName $user.SamAccountName `
            -UserPrincipalName "$($user.SamAccountName)@corp.local" `
            -EmailAddress $user.Email `
            -Department $user.Department `
            -Title $user.Title `
            -Path $targetOu `
            -AccountPassword $securePassword `
            -Enabled $true `
            -ChangePasswordAtLogon $true `
            -ErrorAction Stop
    }

    Write-LabLog "User and group provisioning completed."
}
catch {
    Write-LabLog "Provisioning failed: $($_.Exception.Message)" "ERROR"
    throw
}
