# Enterprise Active Directory & Hybrid Linux Lab
### Cross-Platform Enterprise IAM on Windows Server 2025, Windows 11 & Ubuntu Server 24.04

![Windows Server 2025](https://img.shields.io/badge/Windows_Server_2025-0078D4?style=for-the-badge&logo=windows&logoColor=white)
![Windows 11](https://img.shields.io/badge/Windows_11_Enterprise-0078D4?style=for-the-badge&logo=windows11&logoColor=white)
![Ubuntu Server](https://img.shields.io/badge/Ubuntu_24.04_LTS-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![VirtualBox](https://img.shields.io/badge/VirtualBox_7.1-183A61?style=for-the-badge&logo=virtualbox&logoColor=white)
![Active Directory](https://img.shields.io/badge/Active_Directory-AD_DS-orange?style=for-the-badge)
![SSSD & Kerberos](https://img.shields.io/badge/SSSD_%26_Kerberos-Linux_IAM-success?style=for-the-badge)
![Group Policy](https://img.shields.io/badge/Group_Policy-GPMC-blue?style=for-the-badge)
![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?style=for-the-badge&logo=powershell&logoColor=white)

---

## 📌 Executive Summary

This project documents the design, deployment, and administration of a cross-platform on-premises enterprise Active Directory environment built inside Oracle VirtualBox.

The lab simulates a real-world hybrid corporate network where a **Windows Server 2025 Domain Controller (`DC01`)** serves as the central Identity and Access Management (IAM) authority and DNS server—managing centralized authentication, Organizational Units (OUs), Security Groups, Group Policy Objects (GPOs), and Role-Based Access Control (RBAC) across both **Windows 11 (`CLIENT01`)** and **Ubuntu Linux 24.04 (`LINUX01`)** endpoints.

---

## 🏗️ Architecture & Network Topology

```mermaid
flowchart TD
    subgraph Host["Host Machine (Oracle VirtualBox)"]
        subgraph Subnet["Isolated NAT Network: ADLab (10.0.2.0/24)"]
            Gateway["Virtual Gateway & DHCP Server\nIP: 10.0.2.1"]
            
            DC01["DC01 (Domain Controller)\nOS: Windows Server 2025 Standard\nStatic IP: 10.0.2.10 / 24\nDomain: lab.local (NetBIOS: LAB)\nRoles: AD DS, DNS Server (127.0.0.1)"]
            
            CLIENT01["CLIENT01 (Employee Workstation)\nOS: Windows 11 Enterprise\nIP: 10.0.2.15 (DHCP)\nPreferred DNS: 10.0.2.10\nDomain-Joined: lab.local"]

            LINUX01["LINUX01 (Enterprise Linux Server)\nOS: Ubuntu Server 24.04.5 LTS\nIP: 10.0.2.6 (DHCP) | DNS: 10.0.2.10\nAuth: realmd + SSSD + Kerberos\nRBAC: %helpdesk sudo access"]
            
            CLIENT01 -->|"Kerberos Auth & DNS Queries"| DC01
            LINUX01 -->|"SSSD / Kerberos Auth & Unicast DNS"| DC01
            DC01 -->|"Outbound Internet Access"| Gateway
            CLIENT01 -->|"Outbound Internet Access"| Gateway
            LINUX01 -->|"Outbound Internet Access"| Gateway
        end
    end
```

### Network Configuration Matrix

| Parameter | Specification | Purpose |
|---|---|---|
| **Virtual Network Name** | `ADLab` | Isolated VirtualBox NAT Network |
| **Network CIDR** | `10.0.2.0/24` | Private internal IP space |
| **Default Gateway** | `10.0.2.1` | Network routing and internet access |
| **Domain Controller (`DC01`) IP** | `10.0.2.10` (Static) | Fixed IP for AD DS and DNS resolution |
| **Domain Controller Subnet Mask** | `255.255.255.0` (`/24`) | Subnet definition |
| **Client DNS (`CLIENT01` & `LINUX01`)** | `10.0.2.10` (Primary) | Directs all domain & SRV queries to DC01 |
| **Active Directory Domain Name** | `lab.local` | Enterprise forest and domain root |
| **NetBIOS Domain Name** | `LAB` | Pre-Windows 2000 domain identifier |

---

## 🖥️ System Specifications

| Host Name | Operating System | vCPU | RAM | Disk | Roles / Workload |
|---|---|---|---|---|---|
| **`DC01`** | Windows Server 2025 Standard (Desktop Experience) | 2 | 4 GB | 60 GB | AD DS, DNS Server, Domain Controller |
| **`CLIENT01`** | Windows 11 Enterprise | 2 | 4 GB | 64 GB | Domain-joined Windows workstation |
| **`LINUX01`** | Ubuntu Server 24.04.5 LTS | 2 | 2 GB | 25 GB | Domain-joined Linux server (`realmd`, `sssd`, SSH) |

---

## 📂 Active Directory Hierarchy (OUs, Users & Groups)

The directory structure follows an enterprise **Tiered Organizational Unit** architecture:

```
lab.local
├── Company Computers
│   ├── CLIENT01 (Windows 11 Workstation)
│   └── LINUX01  (Ubuntu Server 24.04 Endpoint)
└── Company Users
    ├── IT
    │   ├── User: Muhammad Umar (LAB\MuhammadU)
    │   └── Security Group: HelpDesk (Member: MuhammadU)
    ├── Sales
    │   └── User: Rayan Cherki (LAB\Rayanc)
    └── HR
        └── User: Ilman Ndiaye (LAB\Ilmann)
```

### Directory Accounts Summary

| Department / OU | Full Name | User Logon Name (sAMAccountName) | UPN | Security Groups |
|---|---|---|---|---|
| **IT** | Muhammad Umar | `MuhammadU` | `MuhammadU@lab.local` | Domain Users, HelpDesk |
| **Sales** | Rayan Cherki | `Rayanc` | `Rayanc@lab.local` | Domain Users |
| **HR** | Ilman Ndiaye | `Ilmann` | `Ilmann@lab.local` | Domain Users |

---

## 🛠️ Step-by-Step Implementation

### Step 1: Virtualization & Hypervisor Setup
- Installed Oracle VirtualBox 7.1 with Expert Mode enabled.
- Configured a dedicated VM directory structure and created the internal **NAT Network (`ADLab`)** using CIDR prefix `10.0.2.0/24` with DHCP enabled.

### Step 2: Domain Controller Provisioning (`DC01`)
- Created VM `DC01` with 4 GB RAM, 2 vCPUs, and a 60 GB virtual hard drive attached to `ADLab`.
- Installed **Windows Server 2025 Standard Evaluation** (Desktop Experience).
- Renamed the host computer to `DC01` and assigned a static IP (`10.0.2.10/24`, Gateway: `10.0.2.1`, Preferred DNS: `127.0.0.1`).

### Step 3: AD DS Installation & Forest Promotion
- Deployed **Active Directory Domain Services (AD DS)** and DNS Server roles via Server Manager.
- Promoted `DC01` to a Domain Controller:
  - Created a new forest root domain: **`lab.local`**.
  - Configured NetBIOS name: **`LAB`**.
  - Set Directory Services Restore Mode (DSRM) credentials.
  - Verified automatic generation of the SYSVOL and Netlogon shares.

### Step 4: Active Directory Users and Computers (ADUC) Hierarchy
- Created top-level Organizational Units: `Company Users` and `Company Computers`.
- Created department sub-OUs under `Company Users`: `IT`, `Sales`, and `HR`.
- Provisioned user accounts (`MuhammadU`, `Rayanc`, `Ilmann`) with initial temporary passwords and enforced **"User must change password at next logon"**.
- Provisioned the global security group **`HelpDesk`** and assigned administrative user `MuhammadU`.

### Step 5: Windows Workstation Deployment & Domain Join (`CLIENT01`)
- Provisioned `CLIENT01` running Windows 11 Enterprise attached to `ADLab`.
- Configured workstation DNS assignment to point explicitly to `DC01` (`10.0.2.10`).
- Validated network route and DNS name resolution via `ping lab.local`.
- Joined `CLIENT01` to `lab.local` using authorized domain credentials (`LAB\Administrator`).
- Moved `CLIENT01` from the default `Computers` container into `Company Computers`.
- Verified domain authentication by signing in as `LAB\Rayanc` and completing the forced password change workflow.

### Step 6: Enterprise Linux Integration (`LINUX01` via SSSD & Kerberos)
- Deployed `LINUX01` running **Ubuntu Server 24.04.5 LTS** attached to `ADLab` with OpenSSH Server enabled.
- Configured **Netplan** (`/etc/netplan/50-cloud-init.yaml`) to override DHCP DNS (`use-dns: false`) and route DNS directly to `10.0.2.10`.
- **Resolved the Ubuntu `.local` mDNS Conflict:** Ubuntu's `systemd-resolved` reserves `.local` for Multicast DNS (mDNS) by default, which blocks AD SRV lookups. Created `/etc/systemd/resolved.conf.d/ad.conf` (`DNS=10.0.2.10`, `Domains=lab.local`) to force unicast DNS routing to `DC01`.
- Installed `realmd`, `sssd`, `sssd-tools`, `adcli`, `krb5-user`, `oddjob-mkhomedir`, and `samba-common-bin`.
- Discovered and joined `lab.local` (`sudo realm join -U Administrator lab.local`), verified `configured: kerberos-member`.
- Enabled automatic home directory provisioning via PAM (`sudo pam-auth-update --enable mkhomedir`).
- Tuned `/etc/sssd/sssd.conf` (`use_fully_qualified_names = False`, `fallback_homedir = /home/%u`) for clean SSH logins without `@lab.local` suffixes.

---

## 🎯 Hands-On IT Support, Security & RBAC Scenarios

### Scenario 1: Password Resets & Complexity Enforcement
- **Ticket:** User forgot their logon credentials.
- **Resolution:** Reset user account password in Active Directory Users and Computers (ADUC).
- **Security Constraint Validated:** Attempted password change with `Rayanc2026` was rejected by the domain security engine. Active Directory enforced default domain password complexity:
  1. Minimum character length.
  2. Character diversity (Uppercase, Lowercase, Numbers, Symbols).
  3. Strict prohibition of the user's logon name or full name within the password.
  - Compliant password `Mancity@2026` was successfully verified and accepted.

### Scenario 2: Account Lockout Policy & Unlock Workflow
- **Objective:** Defend against automated brute-force password guessing attacks.
- **Configuration:** Configured the **Default Domain Policy** via Group Policy Management (`gpmc.msc`):
  - `Computer Configuration -> Policies -> Windows Settings -> Security Settings -> Account Policies -> Account Lockout Policy`
  - **Account lockout threshold:** `5 invalid logon attempts`.
  - **Account lockout duration & Reset window:** `30 minutes`.
- **Testing:** Forced policy synchronization on workstation via `gpupdate /force`. Attempted 5 incorrect logons as `LAB\Ilmann`.
- **Result:** Windows locked the account with message:  
  *`The referenced account is currently locked out and may not be logged on to.`*
- **Resolution:** Located user in ADUC -> Account Tab -> Checked **`Unlock account`** -> Authenticated successfully.

### Scenario 3: Employee Offboarding (Disabling vs. Deleting)
- **Objective:** Securely revoke access for departing staff while maintaining auditability.
- **Workflow:** In ADUC, right-clicked the employee account (`Ilmann`) and selected **Disable Account**.
- **Result:** Workstation logon was immediately denied with:  
  *`Your account has been disabled. Please see your system administrator.`*
- **Enterprise Best Practice:** Accounts are disabled rather than deleted to preserve the Security Identifier (SID), access control lists (ACLs), file ownership, and forensic audit logs.

### Scenario 4: Department-Specific Group Policy Deployment (GPO)
- **Objective:** Restrict access to administrative configuration utilities for non-technical departments.
- **Configuration:**
  - In `gpmc.msc`, created and linked a GPO named **`Block Control Panel`** directly to the **`Sales` OU**.
  - Navigated to: `User Configuration -> Policies -> Administrative Templates -> Control Panel`.
  - Enabled: **"Prohibit access to Control Panel and PC settings"**.
- **Verification:**
  - Logged into `CLIENT01` as Sales employee `LAB\Rayanc`, synchronized policy (`gpupdate /force`), and confirmed with `gpresult /r`.
  - **Result:** Launching Control Panel (`control`) was blocked with:  
    *`This operation has been cancelled due to restrictions in effect on this computer. Please contact your system administrator.`*

### Scenario 5: Cross-Platform Linux RBAC via AD Security Groups
- **Objective:** Centralize Linux server `sudo` privileges using Windows Active Directory security groups without managing local Linux accounts.
- **Configuration:** Created `/etc/sudoers.d/ad-helpdesk` using `visudo` granting sudo access strictly to the Active Directory `HelpDesk` group:
  ```text
  %helpdesk ALL=(ALL:ALL) ALL
  ```
- **Verification:**
  - **Non-privileged department (`Sales`):** Logged into `LINUX01` via SSH as `rayanc` (`ssh rayanc@localhost`). SSSD auto-created `/home/rayanc`. Running `sudo apt update` was **denied**: `rayanc is not in the sudoers file.`
  - **Privileged department (`IT / HelpDesk`):** Verified `muhammadu` resolved AD group `helpdesk` (`uid=28401104(muhammadu) ... groups=28400513(domain users),28401105(helpdesk)`) and confirmed full sudo authorization via `sudo -l -U muhammadu` (`(ALL : ALL) ALL`).

---

## 📸 Lab Evidence & Screenshots

| Screenshot | Description |
|---|---|
| ![VirtualBox Infrastructure](screenshots/01-virtualbox-vms.png) | Oracle VirtualBox Manager displaying `DC01` (Windows Server) and `CLIENT01` (Windows 11). |
| ![Group Policy Management](screenshots/02-group-policy-mgmt.jpg) | Group Policy Management Console showing the domain tree, Default Domain Policy, and OU links. |
| ![Client Domain Authentication](screenshots/03-client-domain-login.jpg) | Windows 11 lock screen authenticating domain users via Kerberos against `DC01`. |
| ![DNS Troubleshooting](screenshots/04-network-dns-troubleshooting.jpg) | Command Prompt verifying DNS name resolution for `lab.local` during domain join testing. |
| ![Domain Join Auth](screenshots/05-domain-join-auth.jpg) | Verifying domain join authentication and credential validation against Active Directory. |
| ![Linux Realm Join](screenshots/06-linux-realm-join-ad.jpg) | Ubuntu Server `LINUX01` joined to `lab.local` (`configured: kerberos-member`) resolving AD UIDs and `helpdesk` group via `sssd`. |
| ![Linux RBAC Denied](screenshots/07-linux-ad-rbac-denied.png) | Sales user `rayanc` authenticating into Ubuntu via AD SSH and properly blocked from `sudo` execution. |
| ![Linux RBAC Allowed](screenshots/08-linux-ad-rbac-helpdesk-sudo.png) | IT user `muhammadu` inheriting Linux `(ALL : ALL) ALL` sudo privileges directly from the AD `HelpDesk` security group. |

---

## 📜 Automation Scripts

| Script | Purpose |
|---|---|
| [`scripts/setup-ad-lab.ps1`](scripts/setup-ad-lab.ps1) | Automates creation of OUs, Security Groups, and Users in Windows AD via PowerShell. |
| [`scripts/verify-lab.ps1`](scripts/verify-lab.ps1) | Audits Active Directory domain health, OUs, users, and group memberships. |
| [`scripts/join-ad-linux.sh`](scripts/join-ad-linux.sh) | Automates Ubuntu 24.04 `.local` DNS fix, `realmd`/`sssd` AD domain join, PAM `mkhomedir`, and `HelpDesk` `sudo` RBAC setup. |

---

## 💡 Key Technical Competencies Demonstrated

- **Identity & Access Management (IAM):** Cross-platform user lifecycle management, Role-Based Access Control (RBAC), and security group architecture.
- **Directory Services & Linux IAM:** AD DS deployment, organizational units, `realmd`, `sssd`, Kerberos tickets, PAM `mkhomedir`, and `sudoers` integration.
- **Enterprise Networking:** Static IP assignment, Netplan YAML configuration, `systemd-resolved` `.local` unicast routing, NAT networking, DHCP, and DNS SRV resolution.
- **Policy Automation & Security Hardening:** Group Policy Objects (GPOs), account lockout policies, administrative desktop lockdown, and least-privilege Linux `sudo`.
- **Tier 1 / Tier 2 Infrastructure Support:** Troubleshooting Kerberos/DNS failures, password complexity enforcement, account lockouts, and Linux SSH/PAM authentication.

---

## 👤 Author

**Mohammed Kaif**  
- GitHub: [@kaif2518](https://github.com/kaif2518)  
- Focus: Cloud, Linux Systems Administration & Cybersecurity
