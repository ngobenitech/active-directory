<#
.SYNOPSIS
    Installs AD DS and promotes the server to a new domain controller.
.DESCRIPTION
    This script installs required Windows features and creates a new AD forest.
    Run from an elevated PowerShell session on Windows Server.
.NOTES
    Tested target: Windows Server 2019/2022 lab environment.
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$DomainName = "corp.local",

    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$NetbiosName = "CORP",

    [Parameter(Mandatory = $true)]
    [SecureString]$SafeModeAdministratorPassword,

    [Parameter(Mandatory = $false)]
    [string]$LogPath = "C:\Logs\Create-ADForest.log"
)

function Write-LabLog {
    param([string]$Message, [string]$Level = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $entry = "[$timestamp] [$Level] $Message"
    Write-Host $entry
    Add-Content -Path $LogPath -Value $entry
}

try {
    $logDirectory = Split-Path $LogPath -Parent
    if (-not (Test-Path $logDirectory)) {
        New-Item -Path $logDirectory -ItemType Directory -Force | Out-Null
    }

    Write-LabLog "Starting AD forest deployment for $DomainName"

    $features = @("AD-Domain-Services", "DNS", "GPMC")
    foreach ($feature in $features) {
        Write-LabLog "Installing Windows feature: $feature"
        Install-WindowsFeature -Name $feature -IncludeManagementTools -ErrorAction Stop | Out-Null
    }

    if ($PSCmdlet.ShouldProcess($DomainName, "Create new AD forest")) {
        Install-ADDSForest `
            -DomainName $DomainName `
            -DomainNetbiosName $NetbiosName `
            -SafeModeAdministratorPassword $SafeModeAdministratorPassword `
            -InstallDns `
            -Force `
            -ErrorAction Stop
    }
}
catch {
    Write-LabLog "Forest deployment failed: $($_.Exception.Message)" "ERROR"
    throw
}
