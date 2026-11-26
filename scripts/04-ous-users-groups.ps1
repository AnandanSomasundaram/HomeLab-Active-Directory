# 04 - DC01: OUs, a security group and two staff users
# Run on: DC01, in PowerShell as Administrator

# OUs: HomeLab, with Staff, Workstations and Groups inside it
New-ADOrganizationalUnit -Name "HomeLab" -Path "DC=homelab,DC=local"
"Staff","Workstations","Groups" | ForEach-Object {
    New-ADOrganizationalUnit -Name $_ -Path "OU=HomeLab,DC=homelab,DC=local"
}
Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName

# Security group (GroupCategory written out explicitly for clarity and audit)
New-ADGroup -Name "Finance Team" -GroupCategory Security -GroupScope Global `
    -Path "OU=Groups,OU=HomeLab,DC=homelab,DC=local"

# Two staff users. Prompts for each password (12+ characters with complexity).
$staff = @(
    @{First="Jane"; Last="Smith";  Sam="jsmith"},
    @{First="Tom";  Last="Nguyen"; Sam="tnguyen"}
)
foreach ($u in $staff) {
    New-ADUser -Name "$($u.First) $($u.Last)" `
        -GivenName $u.First -Surname $u.Last `
        -SamAccountName $u.Sam -UserPrincipalName "$($u.Sam)@homelab.local" `
        -Path "OU=Staff,OU=HomeLab,DC=homelab,DC=local" `
        -AccountPassword (Read-Host -AsSecureString "Password for $($u.Sam)") `
        -Enabled $true
}

# Only Jane goes in Finance Team at this stage (Tom is added in Ticket 4)
Add-ADGroupMember -Identity "Finance Team" -Members jsmith

# Checks
Get-ADGroup -Identity "Finance Team" | Select-Object Name, GroupCategory, GroupScope
Get-ADUser -Filter * -SearchBase "OU=Staff,OU=HomeLab,DC=homelab,DC=local" |
    Select-Object Name, SamAccountName, Enabled
Get-ADGroupMember -Identity "Finance Team" | Select-Object Name

# --- Fix used in this lab ---
# A weak password made New-ADUser fail, but the accounts were still created,
# disabled and with no password. Fixed with:
# Set-ADAccountPassword -Identity jsmith -Reset -NewPassword (Read-Host -AsSecureString "Password for jsmith")
# Enable-ADAccount -Identity jsmith
