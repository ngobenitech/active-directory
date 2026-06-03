#Requires -RunAsAdministrator
<#
.SYNOPSIS
Runs Active Directory operational health checks and exports timestamped evidence.

.DESCRIPTION
Runs dcdiag, repadmin, netdom, nltest, and gpresult checks.
Exports raw outputs, a summary CSV, and a structured log file.
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$DomainName = "corp.local",
    [string]$OutputDirectory = ".\evidence\sample-outputs\ADHealth",
    [string]$LogPath = ".\logs\Test-ADHealth.log"
)

function Write-Log {
    param(
        [string]$Message,
        [string]$Level = "INFO"
    )

    $line = "$(Get-Date -Format s) [$Level] $Message"
    $logDir = Split-Path $LogPath -Parent

    if ($logDir -and -not (Test-Path $logDir)) {
        New-Item -ItemType Directory -Path $logDir -Force | Out-Null
    }

    Add-Content -Path $LogPath -Value $line
    Write-Host $line
}

function Invoke-HealthCommand {
    param(
        [string]$Name,
        [string]$Executable,
        [string[]]$Arguments,
        [string]$OutputFile
    )

    if (-not (Get-Command $Executable -ErrorAction SilentlyContinue)) {
        Write-Log "$Executable not found. Skipping $Name." "WARN"

        return [PSCustomObject]@{
            Check      = $Name
            Command    = "$Executable $($Arguments -join ' ')"
            OutputFile = $OutputFile
            ExitCode   = "N/A"
            Status     = "SKIPPED"
            Notes      = "Command not found"
        }
    }

    $commandText = "$Executable $($Arguments -join ' ')"
    Write-Log "Running: $commandText"

    if ($PSCmdlet.ShouldProcess($OutputFile, "Export AD health check output")) {
        $output = & $Executable @Arguments 2>&1
        $exitCode = $LASTEXITCODE

        $output | Out-File -FilePath $OutputFile -Encoding UTF8

        $status = "PASS"
        $notes = "No obvious error keywords detected"

        if ($exitCode -ne 0) {
            $status = "WARN"
            $notes = "Command exited with code $exitCode"
        }

        if ($output -match "failed|failure|error|denied|unavailable|could not|cannot") {
            $status = "WARN"
            $notes = "Potential issue detected in output"
        }

        Write-Log "$Name completed with status $status"

        return [PSCustomObject]@{
            Check      = $Name
            Command    = $commandText
            OutputFile = $OutputFile
            ExitCode   = $exitCode
            Status     = $status
            Notes      = $notes
        }
    }
}

try {
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

    if (-not (Test-Path $OutputDirectory)) {
        New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
    }

    Write-Log "Starting AD health checks for domain $DomainName"

    $checks = @(
        @{
            Name       = "dcdiag"
            Executable = "dcdiag"
            Arguments  = @("/v")
        },
        @{
            Name       = "repadmin-showrepl"
            Executable = "repadmin"
            Arguments  = @("/showrepl")
        },
        @{
            Name       = "repadmin-replsummary"
            Executable = "repadmin"
            Arguments  = @("/replsummary")
        },
        @{
            Name       = "netdom-fsmo"
            Executable = "netdom"
            Arguments  = @("query", "fsmo")
        },
        @{
            Name       = "nltest-dsgetdc"
            Executable = "nltest"
            Arguments  = @("/dsgetdc:$DomainName")
        },
        @{
            Name       = "gpresult-computer"
            Executable = "gpresult"
            Arguments  = @("/scope", "computer", "/r")
        }
    )

    $results = foreach ($check in $checks) {
        $outputFile = Join-Path $OutputDirectory "$($check.Name)-$timestamp.txt"

        Invoke-HealthCommand `
            -Name $check.Name `
            -Executable $check.Executable `
            -Arguments $check.Arguments `
            -OutputFile $outputFile
    }

    $summaryPath = Join-Path $OutputDirectory "ADHealth-Summary-$timestamp.csv"
    $results | Export-Csv -Path $summaryPath -NoTypeInformation

    Write-Log "AD health check summary exported to $summaryPath"
    Write-Log "AD health checks completed."
}
catch {
    Write-Log $_.Exception.Message "ERROR"
    throw
}


