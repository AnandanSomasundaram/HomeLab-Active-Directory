# 02 - DC01: install Active Directory and create the homelab.local forest
# Run on: DC01, in PowerShell as Administrator

# Install the AD DS role plus management tools (ADUC, Group Policy Management, etc.)
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools

# Create a new forest and domain, with DNS installed on DC01.
# Prompts for the DSRM (Directory Services Restore Mode) recovery password.
# Never put a real password in a script.
Install-ADDSForest `
    -DomainName "homelab.local" `
    -DomainNetbiosName "HOMELAB" `
    -InstallDns `
    -SafeModeAdministratorPassword (Read-Host -AsSecureString "DSRM password")

# The server restarts automatically. Log back in as HOMELAB\Administrator, then check:
Get-ADDomain
Get-ADUser -Filter * | Select-Object Name   # Administrator, Guest, krbtgt
