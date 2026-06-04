<#
.SYNOPSIS
    Creates starter GPOs and links them to lab OUs.
.DESCRIPTION
    This script creates GPO containers. Some security settings should be configured through security templates,
    Group Policy Management Console, or advanced policy tooling depending on the environment.
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$DomainDN = "DC=corp,DC=local",
    [string]$LogPath = "C:\Logs\Configure-GPOs.log"
)

Import-Module GroupPolicy -ErrorAction Stop

function Write-LabLog {
    param([string]$Message, [string]$Level = "INFO")
    $entry = "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] [$Level] $Message"
    Write-Host $entry
    Add-Content -Path $LogPath -Value $entry
}

$gpos = @(
    @{ Name = "CORP - Password and Lockout Baseline"; Link = $DomainDN },
    @{ Name = "CORP - Audit Policy Baseline"; Link = $DomainDN },
    @{ Name = "CORP - Workstation Security Baseline"; Link = "OU=Computers,OU=Corp,$DomainDN" },
    @{ Name = "CORP - Drive Mapping"; Link = "OU=Users,OU=Corp,$DomainDN" },
    @{ Name = "CORP - USB Restriction"; Link = "OU=Computers,OU=Corp,$DomainDN" }
)

foreach ($gpo in $gpos) {
    if (-not (Get-GPO -Name $gpo.Name -ErrorAction SilentlyContinue)) {
        Write-LabLog "Creating GPO: $($gpo.Name)"
        if ($PSCmdlet.ShouldProcess($gpo.Name, "Create GPO")) {
            New-GPO -Name $gpo.Name -Comment "Created by lab automation. See gpo/*.md for documented settings." -ErrorAction Stop | Out-Null
        }
    }

    Write-LabLog "Linking GPO $($gpo.Name) to $($gpo.Link)"
    if ($PSCmdlet.ShouldProcess($gpo.Link, "Link GPO $($gpo.Name)")) {
        New-GPLink -Name $gpo.Name -Target $gpo.Link -LinkEnabled Yes -ErrorAction SilentlyContinue | Out-Null
    }
}

Write-LabLog "GPO creation and linking completed."
