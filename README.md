# Enterprise Active Directory Home Lab
### End-to-End Enterprise Domain Environment on Windows Server 2025 & Windows 11

![Windows Server 2025](https://img.shields.io/badge/Windows_Server_2025-0078D4?style=for-the-badge&logo=windows&logoColor=white)
![Windows 11](https://img.shields.io/badge/Windows_11_Enterprise-0078D4?style=for-the-badge&logo=windows11&logoColor=white)
![VirtualBox](https://img.shields.io/badge/VirtualBox_7.1-183A61?style=for-the-badge&logo=virtualbox&logoColor=white)
![Active Directory](https://img.shields.io/badge/Active_Directory-AD_DS-orange?style=for-the-badge)
![Group Policy](https://img.shields.io/badge/Group_Policy-GPMC-blue?style=for-the-badge)
![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?style=for-the-badge&logo=powershell&logoColor=white)

---

## 📌 Executive Summary

This project documents the design, deployment, and administration of a fully functional on-premises enterprise Active Directory environment built inside Oracle VirtualBox. 

The lab simulates a corporate enterprise network where a **Windows Server 2025 Domain Controller (`DC01`)** acts as the central Identity and Access Management (IAM) authority and DNS server, managing user authentication, Organizational Units (OUs), Security Groups, and Group Policy Objects (GPOs) for an enterprise workstation running **Windows 11 Enterprise (`CLIENT01`)**.

---

## 🏗️ Architecture & Network Topology

```mermaid
flowchart TD
    subgraph Host["Host Machine (Oracle VirtualBox)"]
        subgraph Subnet["Isolated NAT Network: ADLab (10.0.2.0/24)"]
            Gateway["Virtual Gateway & DHCP Server
IP: 10.0.2.1"]
            
            DC01["DC01 (Domain Controller)
OS: Windows Server 2025 Standard
Static IP: 10.0.2.10 / 24
Domain: lab.local (NetBIOS: LAB)
Roles: AD DS, DNS Server (127.0.0.1)"]
            
            CLIENT01["CLIENT01 (Employee Workstation)
OS: Windows 11 Enterprise
IP: 10.0.2.15 (DHCP)
Preferred DNS: 10.0.2.10
Domain-Joined: lab.local"]
            
            CLIENT01 -->|"Kerberos Auth & DNS Queries"| DC01
            DC01 -->|"Outbound Internet Access"| Gateway
            CLIENT01 -->|"Outbound Internet Access"| Gateway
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
| **Workstation (`CLIENT01`) DNS** | `10.0.2.10` (Primary) | Directs all name queries to DC01 |
| **Active Directory Domain Name** | `lab.local` | Enterprise forest and domain root |
| **NetBIOS Domain Name** | `LAB` | Pre-Windows 2000 domain identifier |

---

## 🖥️ System Specifications

| Host Name | Operating System | vCPU | RAM | Disk | Roles / Workload |
|---|---|---|---|---|---|
| **`DC01`** | Windows Server 2025 Standard (Desktop Experience) | 2 | 4 GB | 60 GB | AD DS, DNS Server, Domain Controller |
| **`CLIENT01`** | Windows 11 Enterprise | 2 | 4 GB | 64 GB | Domain-joined corporate workstation |

---

## 📂 Active Directory Hierarchy (OUs, Users & Groups)

The directory structure was designed following the enterprise standard **Tiered Organizational Unit** architecture:

```
lab.local
├── Company Computers
│   └── CLIENT01 (Windows 11 Workstation)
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
- Provisioned user accounts (`MuhammadU`, `Rayanc`, `Ilmann`) with initial temporary passwords and enforced the flag **"User must change password at next logon"**.
- Provisioned the global security group **`HelpDesk`** and assigned administrative users.

### Step 5: Workstation Deployment & Domain Join (`CLIENT01`)
- Provisioned `CLIENT01` running Windows 11 Enterprise attached to `ADLab`.
- Configured workstation DNS assignment to point explicitly to `DC01` (`10.0.2.10`).
- Validated network route and DNS name resolution via `ping lab.local`.
- Joined `CLIENT01` to the domain `lab.local` using authorized domain credentials (`LAB\Administrator`).
- Moved `CLIENT01` from the default `Computers` container into the managed `Company Computers` OU in ADUC.
- Verified domain authentication on `CLIENT01` by signing in as `LAB\Rayanc` and completing the forced password change workflow.

---

## 🎯 Hands-On IT Support & Administration Scenarios

### Scenario 1: Password Resets & Complexity Enforcement
- **Ticket:** User forgot their logon credentials.
- **Resolution:** Reset user account password in Active Directory Users and Computers (ADUC).
- **Security Constraint Validated:** Attempted password change with `Rayanc2026` was rejected by the domain security engine. Active Directory enforced default domain password complexity:
  1. Minimum character length (8+ chars).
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
  - Logged into `CLIENT01` as Sales employee `LAB\Rayanc`.
  - Synchronized policy via `gpupdate /force`.
  - Verified policy application using `gpresult /r` (confirmed `Block Control Panel` was applied).
  - Attempted to launch Control Panel (`control`) and Windows Settings (`Win + I`).
  - **Result:** Access was blocked with error:  
    *`This operation has been cancelled due to restrictions in effect on this computer. Please contact your system administrator.`*

---

## 📸 Lab Evidence & Screenshots

| Screenshot | Description |
|---|---|
| ![VirtualBox Infrastructure](screenshots/01-virtualbox-vms.png) | Oracle VirtualBox Manager displaying `DC01` (Windows Server) and `CLIENT01` (Windows 11). |
| ![Group Policy Management](screenshots/02-group-policy-mgmt.jpg) | Group Policy Management Console showing the domain tree, Default Domain Policy, and OU links. |
| ![Client Domain Authentication](screenshots/03-client-domain-login.jpg) | Windows 11 lock screen authenticating domain users via Kerberos against `DC01`. |
| ![DNS Troubleshooting](screenshots/04-network-dns-troubleshooting.jpg) | Command Prompt verifying DNS name resolution for `lab.local` during domain join testing. |
| ![Domain Join Auth](screenshots/05-domain-join-auth.jpg) | Verifying domain join authentication and credential validation against Active Directory. |

---

## 💡 Key Technical Competencies Demonstrated

- **Identity & Access Management (IAM):** User provisioning, deprovisioning, role-based access control (RBAC), and security group architecture.
- **Directory Services:** AD DS deployment, schema hierarchy, organizational units (OUs), and domain controllers.
- **Enterprise Networking:** Static IP assignment, NAT networking, DHCP, and DNS phonebook resolution for domain services.
- **Policy Automation & Security Hardening:** Group Policy Objects (GPOs), account lockout policies, and administrative desktop lockdown.
- **Tier 1 / Tier 2 Help Desk Support:** Troubleshooting authentication failures, DNS resolution issues, password resets, and account lockouts.

---

## 👤 Author

**Mohammed Kaif**  
- GitHub: [@kaif2518](https://github.com/kaif2518)  
- Focus: Cloud, Systems Administration & Cybersecurity
