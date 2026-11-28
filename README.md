# Windows Server Active Directory Home Lab (Hyper-V)

I built a small Windows domain on my own PC to practise the work IT support and sysadmin teams do every day: Active Directory, DNS, DHCP, Group Policy, file shares and helpdesk tickets. Everything was built with PowerShell, and checked in the GUI consoles.

**Skills:** Windows Server 2025 · Active Directory Domain Services · DNS · DHCP · Group Policy · NTFS and share permissions · PowerShell · Hyper-V · Windows 11 Enterprise · troubleshooting

**One-page summary:** [Hyper-V Active Directory Home Lab (PDF)](https://anandansomasundaram.github.io/files/HyperV-Active-Directory-Lab-Summary.pdf)

## Lab design

```mermaid
flowchart TB
    subgraph HOST["Host PC: Windows 11 Pro, Hyper-V (i7-9700K, 32 GB RAM)"]
        subgraph LABNET["LabNet: Internal virtual switch, 192.168.50.0/24, no internet"]
            DC01["DC01<br/>Windows Server 2025<br/>192.168.50.10 (static)<br/>AD DS, DNS, DHCP, file share"]
            CLIENT01["CLIENT01<br/>Windows 11 Enterprise<br/>192.168.50.101 (DHCP)<br/>Joined to homelab.local"]
        end
    end
    CLIENT01 -- "DHCP lease, DNS lookups,<br/>Kerberos logon, Group Policy, SMB" --> DC01
```

| Machine | Role | IP address | vCPU / RAM / Disk |
| --- | --- | --- | --- |
| DC01 | Domain controller: AD DS, DNS, DHCP, Finance file share | 192.168.50.10 (static) | 2 / 4 GB / 60 GB |
| CLIENT01 | Staff workstation, domain joined | DHCP scope 192.168.50.100–200 | 2 / 4 GB / 64 GB, vTPM + Secure Boot |

- **Domain:** `homelab.local` (NetBIOS `HOMELAB`), Windows Server 2025 functional level
- **Network:** an isolated Internal switch, so the lab's DNS and DHCP never clash with my home router
- **Checkpoints** taken after every stage, so any mistake could be rolled back in seconds

## What I built

1. **Hyper-V and networking:** created the LabNet Internal switch and two Generation 2 VMs. CLIENT01 used the Default Switch for internet during Windows 11 setup, then moved to LabNet.
2. **DC01:** set a static IP, pointed DNS at itself, set the time zone and renamed the server *before* promoting it.
3. **Active Directory:** installed AD DS and created a new forest with integrated DNS (`Install-ADDSForest`).
4. **DHCP:** authorised the server in AD, created the `192.168.50.100–200` scope, and set scope options so clients use DC01 for DNS and get the `homelab.local` suffix.
5. **OUs, users and groups:** a `HomeLab` OU containing `Staff`, `Workstations` and `Groups`; two users; and a `Finance Team` security group (access given to groups, not individuals).
6. **Domain join:** renamed CLIENT01, confirmed DNS with `nslookup`, joined it to the domain, verified the secure channel, and moved it into the Workstations OU.
7. **File share:** `\\DC01\Finance`, restricted to Finance Team at both the share and NTFS layers.
8. **Group Policy:** four GPOs (below), verified with `gpresult`.

All PowerShell is in [`scripts/`](scripts/), in the order it was run.

## Group Policies

| GPO | Linked to | Type | What it does |
| --- | --- | --- | --- |
| Default Domain Policy | Domain | Computer | Minimum password length 12, lockout after 5 bad attempts for 10 minutes |
| Workstation Security | Workstations OU | Computer | "Authorised use only" legal notice before logon |
| Staff Restrictions | Staff OU | User | Blocks Control Panel and PC Settings |
| Drive Maps | Staff OU | User (Preference) | Maps `F:` to `\\DC01\Finance`, with **item-level targeting** so only Finance Team members get it |

Password and lockout rules for domain accounts only work from a GPO linked at the domain level, which is why Policy 1 edits the Default Domain Policy.

## Helpdesk tickets

| # | Ticket | What I checked | Cause | Fix |
| --- | --- | --- | --- | --- |
| 1 | New user Tom: confirm his PC matches his role | Logon banner, Control Panel, mapped drives, `gpresult /r` | — | Banner and restrictions applied; no `F:` drive because Tom isn't in Finance Team. Drive Maps showed as applied, but item-level targeting excluded him. |
| 2 | "I'm locked out" | `Search-ADAccount -LockedOut`; `BadLogonCount` and `LastBadPasswordAttempt` matched the user's own attempts | 5 bad passwords in 10 minutes triggered the lockout policy | `Unlock-ADAccount`. Note: Windows 11 showed its own "delaying next attempt" message instead of "locked out", so I confirmed the real state on the DC. |
| 3 | "I forgot my password" | (Real job: verify the caller's identity first) | — | `Set-ADAccountPassword -Reset` to a temporary password plus `ChangePasswordAtLogon`, so only the user knows the final password |
| 4 | "I need access to the Finance drive" | `Get-ADGroupMember`, then `whoami /groups` on the client | Group membership is read at sign-in (Kerberos ticket); drive maps can also need an extra sign-in because of fast logon | `Add-ADGroupMember`, then the user signed in again; a full restart was needed before `F:` appeared |
| 5 | Offboard Jane | `Get-ADUser jsmith` showed `Enabled: False`, but she could still sign in | An existing session / cached logon on the PC: disabling blocks *new* sign-ins only | Disabled the account and removed group membership; after a restart, sign-in showed "account has been disabled". Lesson: offboarding should also end sessions. |
| 6 | "There's no logon warning on my PC" | `gpresult /r /scope computer`: the `CN=` line showed `CN=Computers` | PC was outside the OU the GPO is linked to | Moved CLIENT01 back to Workstations with `Move-ADObject`, restarted, policy returned |

## Real problems I solved along the way

- **Host PC internet became slow after DHCP went live.** `ipconfig /all` showed the host's `vEthernet (LabNet)` adapter had taken a DHCP lease from DC01, including DC01 as a DNS server, which has no internet. Fixed by giving that adapter a static IP with no DNS. (A multi-homed DNS issue.)
- **Domain user couldn't log in to CLIENT01.** Hyper-V Enhanced Session uses RDP, and standard users aren't in Remote Desktop Users. Switched to Basic Session for a console logon rather than widening remote access.
- **DC01 showed the wrong time.** Windows Server defaulted to US Pacific time. Set the correct zone with `Set-TimeZone`. Time matters in a domain because Kerberos rejects clocks more than 5 minutes apart.
- **`gpresult /scope computer` returned Access Denied** for a standard user. Used Run as administrator with domain admin credentials (UAC over-the-shoulder elevation).

## Screenshots

| | |
| --- | --- |
| ![User policies applied to jsmith](screenshots/06-gpresult-jsmith-user-policies.png) | ![Computer policies applied to CLIENT01](screenshots/07-gpresult-client01-computer-policies.png) |
| `gpresult /r`: Staff Restrictions and Drive Maps applied to Jane | `gpresult /r /scope computer`: Workstation Security applied in the Workstations OU |
| ![Ticket 6](screenshots/09-ticket6-client01-wrong-ou.png) | ![Tom's user policies](screenshots/08-gpresult-tnguyen-user-policies.png) |
| Ticket 6: CLIENT01 in `CN=Computers`, Workstation Security missing | Tom: Drive Maps applied, but no Finance Team membership, so no drive |

More in [`screenshots/`](screenshots/).

## What I'd add next

- **In progress:** an OPNsense firewall (FW01) that splits the lab into separate server and staff networks, with default-deny rules, routing, NAT, DHCP relay and logging
- A second domain controller (DC02) for redundancy and AD replication
- Windows LAPS for unique local admin passwords on each PC
- A reverse DNS lookup zone, DNS forwarders and a router VM for internet access
- A separate file server, with inherited `BUILTIN\Users` NTFS permissions removed (defence in depth)
- Hybrid identity: syncing users to Entra ID with Entra Connect

---

All names, the domain and IP addresses are made up for this lab. No real passwords are stored in this repository.
