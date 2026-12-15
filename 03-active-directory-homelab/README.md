# Active Directory & Help Desk Troubleshooting Lab

This project documents a virtualized Windows Server 2022 and Windows 11 Enterprise lab built in Oracle VirtualBox. The goal was to build a working Active Directory domain from scratch, enforce a Group Policy security baseline, join a workstation to the domain, and resolve a standard Tier 1 account lockout ticket using PowerShell.

## Lab Environment

Both virtual machines run on an isolated VirtualBox Internal Network (`LabNet`) with static IPv4 addressing.

| Hostname | Role | Operating System | IP Address | Preferred DNS |
| :--- | :--- | :--- | :--- | :--- |
| `DC01` | Domain Controller, AD DS, DNS | Windows Server 2022 | `192.168.10.10` | `127.0.0.1` |
| `CLIENT01` | Domain Workstation | Windows 11 Enterprise | `192.168.10.20` | `192.168.10.10` |

- Domain: `lab.local`
- Subnet: `192.168.10.0/24`
- Hypervisor: Oracle VirtualBox

## Implementation Walkthrough

### 1. Domain Setup & PowerShell User Provisioning
Promoted `DC01` to a Domain Controller for `lab.local` with integrated DNS. Ran a PowerShell script to create a departmental Organizational Unit (OU) structure under `Departments` (`Finance`, `HR`, `IT`, `Sales`) and provision test user accounts, including Elena Rostova and Marcus Vance in `IT`.

![Active Directory OUs and Users](images/01-ad-ous-users.png)

### 2. Account Lockout Policy (GPO)
Opened Group Policy Management on `DC01` and edited the `Default Domain Policy` to configure an Account Lockout Policy under `Computer Configuration > Policies > Windows Settings > Security Settings > Account Policies > Account Lockout Policy`:

- Account lockout threshold: 3 invalid logon attempts
- Account lockout duration: 30 minutes
- Reset account lockout counter after: 30 minutes

Ran `gpupdate /force` in PowerShell to apply the policy across the domain.

![Account Lockout GPO](images/02-gpo-lockout-policy.png)

### 3. Workstation Networking & Domain Join
Configured `CLIENT01` with static IP `192.168.10.20` and set its preferred DNS server to `192.168.10.10` so it could resolve `lab.local`. Renamed the machine to `CLIENT01`, joined it to `lab.local` using domain administrator credentials, and rebooted.

![CLIENT01 Domain Join](images/03-client01-domain-join.jpg)

### 4. Tier 1 Help Desk Scenario: Account Lockout & Resolution
Simulated a locked-out user ticket on `CLIENT01` by signing in as `mvance` (Marcus Vance) with an incorrect password three times. On the next attempt, Windows blocked sign-in with the domain lockout message.

![Account Lockout Error](images/04-account-lockout.jpg)

Switched to `DC01` and used PowerShell to confirm the lockout, clear it, and verify the account status:

```powershell
# Confirm which domain accounts are currently locked out
Search-ADAccount -LockedOut | Select-Object Name, SamAccountName, LockedOut

# Unlock Marcus Vance's account
Unlock-ADAccount -Identity mvance

# Verify the account is unlocked
Get-ADUser -Identity mvance -Properties LockedOut | Select-Object Name, LockedOut