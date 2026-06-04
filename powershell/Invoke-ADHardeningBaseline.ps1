<#
.SYNOPSIS
Applies and verifies selected Active Directory hardening controls for a lab domain.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string] $DomainFqdn = 'corp.local',
    [string] $RenamedAdministratorName = 'CORP-BreakGlass-Admin',
    [string] $TranscriptPath = 'C:\PS-Transcripts',
    [string] $EvidencePath = '.\evidence\sample-outputs',
    [string] $LogPath = '.\logs\Invoke-ADHardeningBaseline.log'
)

function Write-Log {
    param([string]$Message,[string]$Level='INFO')
    $line = "$(Get-Date -Format s) [$Level] $Message"
    $dir = Split-Path $LogPath -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    Add-Content -Path $LogPath -Value $line
    Write-Host $line
}

try {
    Import-Module ActiveDirectory -ErrorAction Stop
    if (-not (Test-Path $EvidencePath)) { New-Item -ItemType Directory -Path $EvidencePath -Force | Out-Null }

    Write-Log 'Disabling Guest account.'
    if ($PSCmdlet.ShouldProcess('Guest','Disable-ADAccount')) { Disable-ADAccount -Identity 'Guest' -ErrorAction Stop }

    $admin = Get-ADUser -Filter "SID -like '*-500'" -Properties SID,Enabled,Description
    if ($admin.Name -ne $RenamedAdministratorName) {
        Write-Log "Renaming RID 500 Administrator to $RenamedAdministratorName"
        if ($PSCmdlet.ShouldProcess($admin.DistinguishedName,'Rename-ADObject')) {
            Rename-ADObject -Identity $admin.DistinguishedName -NewName $RenamedAdministratorName -ErrorAction Stop
        }
    }

    Write-Log 'Applying domain password and lockout policy.'
    if ($PSCmdlet.ShouldProcess($DomainFqdn,'Set-ADDefaultDomainPasswordPolicy')) {
        Set-ADDefaultDomainPasswordPolicy -Identity $DomainFqdn -MinPasswordLength 14 -ComplexityEnabled $true -PasswordHistoryCount 24 -MaxPasswordAge (New-TimeSpan -Days 90) -LockoutThreshold 5 -LockoutDuration (New-TimeSpan -Minutes 15) -LockoutObservationWindow (New-TimeSpan -Minutes 15) -ErrorAction Stop
    }

    Write-Log 'Setting LmCompatibilityLevel to 5.'
    if ($PSCmdlet.ShouldProcess('HKLM LSA','Set LmCompatibilityLevel')) {
        New-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' -Name 'LmCompatibilityLevel' -PropertyType DWord -Value 5 -Force | Out-Null
    }

    Write-Log 'Requiring SMB server signing.'
    if ($PSCmdlet.ShouldProcess('SMB Server','Require signing')) {
        Set-SmbServerConfiguration -RequireSecuritySignature $true -EnableSecuritySignature $true -Force | Out-Null
    }

    Write-Log 'Configuring PowerShell logging.'
    $base = 'HKLM:\Software\Policies\Microsoft\Windows\PowerShell'
    if ($PSCmdlet.ShouldProcess($base,'Enable logging')) {
        New-Item "$base\ScriptBlockLogging" -Force | Out-Null
        New-ItemProperty "$base\ScriptBlockLogging" -Name EnableScriptBlockLogging -Value 1 -PropertyType DWord -Force | Out-Null
        New-Item "$base\ModuleLogging\ModuleNames" -Force | Out-Null
        New-ItemProperty "$base\ModuleLogging" -Name EnableModuleLogging -Value 1 -PropertyType DWord -Force | Out-Null
        New-ItemProperty "$base\ModuleLogging\ModuleNames" -Name '*' -Value '*' -PropertyType String -Force | Out-Null
        New-Item "$base\Transcription" -Force | Out-Null
        New-ItemProperty "$base\Transcription" -Name EnableTranscripting -Value 1 -PropertyType DWord -Force | Out-Null
        New-ItemProperty "$base\Transcription" -Name OutputDirectory -Value $TranscriptPath -PropertyType String -Force | Out-Null
    }

    Write-Log 'Exporting validation evidence.'
    Get-ADDefaultDomainPasswordPolicy -Identity $DomainFqdn | Out-File "$EvidencePath\password-policy.txt"
    Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' -Name 'LmCompatibilityLevel' | Out-File "$EvidencePath\ntlm-settings.txt"
    Get-SmbServerConfiguration | Select-Object EnableSMB1Protocol,EnableSMB2Protocol,EnableSecuritySignature,RequireSecuritySignature,EncryptData | Out-File "$EvidencePath\smb-signing.txt"
    cmd /c 'auditpol /get /category:*' | Out-File "$EvidencePath\auditpol-all.txt"

    Write-Log 'AD hardening baseline completed successfully.'
}
catch {
    Write-Log $_.Exception.Message 'ERROR'
    throw
}
