# 05 - CLIENT01: rename and join the domain, then move it to the Workstations OU

# ===== Run on CLIENT01, in PowerShell as Administrator =====
# (CLIENT01 is on the LabNet switch and has a 192.168.50.1xx address from DHCP)

ipconfig /all                                   # Check IP, DHCP server and DNS = 192.168.50.10
Rename-Computer -NewName "CLIENT01" -Restart

# After the restart:
nslookup homelab.local                          # Must answer 192.168.50.10 before joining
Add-Computer -DomainName "homelab.local" -Credential HOMELAB\Administrator -Restart

# After the restart, check the join:
(Get-CimInstance Win32_ComputerSystem).Domain   # homelab.local
Test-ComputerSecureChannel                      # True

# ===== Run on DC01, in PowerShell as Administrator =====
Get-ADComputer CLIENT01                         # Lands in CN=Computers by default

# Move it into the Workstations OU so computer GPOs apply
Get-ADComputer CLIENT01 | Move-ADObject -TargetPath "OU=Workstations,OU=HomeLab,DC=homelab,DC=local"
Get-ADComputer CLIENT01 | Select-Object Name, DistinguishedName
