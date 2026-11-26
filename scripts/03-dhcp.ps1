# 03 - DC01: DHCP server for LabNet
# Run on: DC01, in PowerShell as Administrator

# Install the DHCP role
Install-WindowsFeature DHCP -IncludeManagementTools

# Authorise DHCP in Active Directory (blocks rogue DHCP servers)
Add-DhcpServerInDC -DnsName "dc01.homelab.local" -IPAddress 192.168.50.10

# Create the local DHCP Administrators and DHCP Users groups, then restart the service
Add-DhcpServerSecurityGroup
Restart-Service DHCPServer

# Scope: the range of addresses handed out to client PCs (8-day lease by default)
Add-DhcpServerv4Scope -Name "LabNet" -StartRange 192.168.50.100 -EndRange 192.168.50.200 -SubnetMask 255.255.255.0

# Scope options: clients use DC01 for DNS and get the homelab.local suffix
# (The scope must exist before options can be set on it.)
Set-DhcpServerv4OptionValue -ScopeId 192.168.50.0 -DnsServer 192.168.50.10 -DnsDomain "homelab.local"

# Checks
Get-DhcpServerv4Scope                           # State should be Active
Get-DhcpServerv4OptionValue -ScopeId 192.168.50.0
Get-DhcpServerInDC
Get-DhcpServerv4Lease -ScopeId 192.168.50.0     # Which device has which IP
