# 01 - DC01: fixed IP, DNS, time zone and computer name
# Run on: DC01, in PowerShell as Administrator (fresh Windows Server 2025 install)

# Find the network adapter name (it was "Ethernet" in this lab)
Get-NetAdapter

# Give DC01 a fixed (static) IP address on the LabNet network (192.168.50.0/24)
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 192.168.50.10 -PrefixLength 24

# Point DNS at itself (127.0.0.1 = loopback). DC01 becomes the DNS server in script 02.
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 127.0.0.1

# Windows Server installs with US Pacific time by default. Set the local time zone.
Get-TimeZone
Set-TimeZone -Id "Cen. Australia Standard Time"

# Rename the server before it becomes a domain controller, then restart
Rename-Computer -NewName "DC01" -Restart

# After the restart, check:
#   hostname   -> DC01
#   ipconfig   -> IPv4 192.168.50.10, mask 255.255.255.0
