<#
.SYNOPSIS
    Active Directory Lab Provisioning Automation Script
.DESCRIPTION
    Automates the creation of Organizational Units, Groups, and Users in the lab.local domain.
.AUTHOR
    Mohammed Kaif (github.com/kaif2518)
#>

Import-Module ActiveDirectory

$Domain = "DC=lab,DC=local"

# 1. Create Organizational Units
Write-Host "[*] Creating Organizational Units..." -ForegroundColor Cyan

$OUs = @(
    "OU=Company Users,$Domain",
    "OU=Company Computers,$Domain"
)

foreach ($ou in $OUs) {
    if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$ou'")) {
        New-ADOrganizationalUnit -Path $Domain -Name ($ou.Split(',')[0].Replace("OU=",""))
        Write-Host " [+] Created OU: $ou" -ForegroundColor Green
    }
}

$SubOUs = @("IT", "Sales", "HR")
foreach ($sub in $SubOUs) {
    $path = "OU=Company Users,$Domain"
    if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq 'OU=$sub,$path'")) {
        New-ADOrganizationalUnit -Path $path -Name $sub
        Write-Host " [+] Created Department OU: $sub under Company Users" -ForegroundColor Green
    }
}

# 2. Create Security Group
Write-Host "`n[*] Creating Security Groups..." -ForegroundColor Cyan
$IT_OU = "OU=IT,OU=Company Users,$Domain"
if (-not (Get-ADGroup -Filter "Name -eq 'HelpDesk'")) {
    New-ADGroup -Name "HelpDesk" -GroupScope Global -GroupCategory Security -Path $IT_OU
    Write-Host " [+] Created Group: HelpDesk in $IT_OU" -ForegroundColor Green
}

# 3. Create Users
Write-Host "`n[*] Creating Domain Users..." -ForegroundColor Cyan
$Users = @(
    @{ Name="Muhammad Umar"; Given="Muhammad"; Sur="Umar"; Sam="MuhammadU"; OU="OU=IT,OU=Company Users,$Domain" },
    @{ Name="Rayan Cherki"; Given="Rayan"; Sur="Cherki"; Sam="Rayanc"; OU="OU=Sales,OU=Company Users,$Domain" },
    @{ Name="Ilman Ndiaye"; Given="Ilman"; Sur="Ndiaye"; Sam="Ilmann"; OU="OU=HR,OU=Company Users,$Domain" }
)

$SecurePassword = ConvertTo-SecureString "Mancity@2026" -AsPlainText -Force

foreach ($u in $Users) {
    if (-not (Get-ADUser -Filter "SamAccountName -eq '$($u.Sam)'")) {
        New-ADUser -Name $u.Name `
                   -GivenName $u.Given `
                   -Surname $u.Sur `
                   -SamAccountName $u.Sam `
                   -UserPrincipalName "$($u.Sam)@lab.local" `
                   -Path $u.OU `
                   -AccountPassword $SecurePassword `
                   -Enabled $true `
                   -ChangePasswordAtLogon $false
        Write-Host " [+] Created User: $($u.Sam) in $($u.OU)" -ForegroundColor Green
    }
}

# 4. Add Muhammad Umar to HelpDesk Group
Write-Host "`n[*] Assigning Security Group Memberships..." -ForegroundColor Cyan
Add-ADGroupMember -Identity "HelpDesk" -Members "MuhammadU"
Write-Host " [+] Added MuhammadU to HelpDesk group" -ForegroundColor Green

Write-Host "`n[✓] Active Directory Structure Provisioned Successfully!" -ForegroundColor Green
