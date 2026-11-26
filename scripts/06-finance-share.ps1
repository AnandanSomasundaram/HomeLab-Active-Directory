# 06 - DC01: Finance shared folder for the Drive Maps GPO
# Run on: DC01, in PowerShell as Administrator

New-Item -Path "C:\Shares\Finance" -ItemType Directory

# Share permission (the network "front door"): Finance Team only, Change access
New-SmbShare -Name "Finance" -Path "C:\Shares\Finance" -ChangeAccess "HOMELAB\Finance Team"

# NTFS permission (the folder itself): Finance Team Modify, inherited by files (OI) and subfolders (CI)
icacls "C:\Shares\Finance" /grant "HOMELAB\Finance Team:(OI)(CI)M"

# Checks
Get-SmbShareAccess -Name "Finance"
icacls "C:\Shares\Finance"

# The four Group Policies (password/lockout, Workstation Security, Staff Restrictions,
# Drive Maps) were built in the Group Policy Management console. See README.md.

# Confirm the domain password and lockout policy
gpupdate /force
Get-ADDefaultDomainPasswordPolicy
