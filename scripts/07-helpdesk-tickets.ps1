# 07 - Helpdesk tickets
# Run on: DC01, in PowerShell as Administrator (unless noted)

# ----- Ticket 2: "I'm locked out" -----
Search-ADAccount -LockedOut | Select-Object Name, SamAccountName
Get-ADUser tnguyen -Properties LockedOut, BadLogonCount, LastBadPasswordAttempt, AccountLockoutTime |
    Select-Object Name, LockedOut, BadLogonCount, LastBadPasswordAttempt, AccountLockoutTime
Unlock-ADAccount -Identity tnguyen
Search-ADAccount -LockedOut | Select-Object Name, SamAccountName   # Should return nothing

# ----- Ticket 3: "I forgot my password" -----
# (Verify the caller's identity first.)
Set-ADAccountPassword -Identity tnguyen -Reset -NewPassword (Read-Host -AsSecureString "Temporary password")
Set-ADUser -Identity tnguyen -ChangePasswordAtLogon $true
Get-ADUser tnguyen -Properties PasswordLastSet, PasswordExpired |
    Select-Object Name, PasswordLastSet, PasswordExpired

# ----- Ticket 4: "I need access to the Finance drive" -----
Add-ADGroupMember -Identity "Finance Team" -Members tnguyen
Get-ADGroupMember -Identity "Finance Team" | Select-Object Name
# On CLIENT01, as the user (after signing out and in, or restarting):
#   whoami /groups | findstr Finance

# ----- Ticket 5: Offboard a staff member -----
Disable-ADAccount -Identity jsmith
Remove-ADGroupMember -Identity "Finance Team" -Members jsmith -Confirm:$false
Get-ADUser jsmith | Select-Object Name, Enabled
# Undo for the lab:
# Enable-ADAccount -Identity jsmith
# Add-ADGroupMember -Identity "Finance Team" -Members jsmith

# ----- Ticket 6: Why didn't the policy apply? -----
# Cause it: move CLIENT01 out of the Workstations OU
Get-ADComputer CLIENT01 | Move-ADObject -TargetPath "CN=Computers,DC=homelab,DC=local"
# On CLIENT01 (admin prompt, after a restart): gpresult /r /scope computer
#   -> Workstation Security is missing, CN= line shows CN=Computers
# Fix it:
Get-ADComputer CLIENT01 | Move-ADObject -TargetPath "OU=Workstations,OU=HomeLab,DC=homelab,DC=local"
