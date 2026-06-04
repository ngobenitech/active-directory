<#
.SYNOPSIS
    Exports AD users for audit reporting.
#>

[CmdletBinding()]
param(
    [string]$SearchBase = "OU=Users,OU=Corp,DC=corp,DC=local",
    [string]$OutputPath = "C:\Logs\ADUsers-Audit.csv"
)

Import-Module ActiveDirectory -ErrorAction Stop

Get-ADUser -SearchBase $SearchBase -Filter * -Properties Department, Title, EmailAddress, LastLogonDate, Enabled, PasswordLastSet, WhenCreated |
    Where-Object { $_.SamAccountName -notlike "svc-*" } |
    Select-Object Name, SamAccountName, Department, Title, EmailAddress, Enabled, LastLogonDate, PasswordLastSet, WhenCreated, DistinguishedName |
    Export-Csv -Path $OutputPath -NoTypeInformation

Write-Host "AD user audit exported to $OutputPath"
