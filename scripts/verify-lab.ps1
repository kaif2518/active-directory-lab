<#
.SYNOPSIS
    Active Directory Lab Health & Configuration Verification
.DESCRIPTION
    Audits Domain Controller status, OUs, Users, and Group Memberships.
.AUTHOR
    Mohammed Kaif (github.com/kaif2518)
#>

Import-Module ActiveDirectory

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host " ACTIVE DIRECTORY LAB VERIFICATION REPORT " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

# Check Domain Information
$domainInfo = Get-ADDomain
Write-Host "`n[Domain Information]" -ForegroundColor Yellow
Write-Host " Name: $($domainInfo.DNSRoot)"
Write-Host " NetBIOS: $($domainInfo.NetBIOSName)"
Write-Host " Forest: $($domainInfo.Forest)"
Write-Host " Domain Mode: $($domainInfo.DomainMode)"

# List OUs
Write-Host "`n[Configured Organizational Units]" -ForegroundColor Yellow
Get-ADOrganizationalUnit -Filter * | Select-Object -ExpandProperty DistinguishedName

# List Users
Write-Host "`n[Provisioned Lab Users]" -ForegroundColor Yellow
Get-ADUser -Filter * -SearchBase "OU=Company Users,DC=lab,DC=local" -Properties Enabled, PasswordLastSet, LockedOut | `
    Select-Object Name, SamAccountName, Enabled, LockedOut | Format-Table -AutoSize

# List Groups & Members
Write-Host "[Security Groups & Membership]" -ForegroundColor Yellow
Get-ADGroupMember -Identity "HelpDesk" | Select-Object Name, SamAccountName | Format-Table -AutoSize

Write-Host "[✓] Verification complete." -ForegroundColor Green
