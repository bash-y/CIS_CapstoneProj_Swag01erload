# SwagPc Café — Capstone (CIS 3353 Computer Systems Security)

Defending a small café against **guest-network compromise, web application attacks, and lateral movement**, following the **Build → Attack → Defend** pattern.

* **Course:** CIS 3353 Computer Systems Security · Dr. Gonzalo D. Parra
* **Commit approach:** **Individual Commits** *(unanimous team vote — declared on the proposal)*
* **Project board:** [GitHub Project Board](https://github.com/users/bash-y/projects/7/views/7) · **Wiki report:** [Published final report](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/wiki/Final-Report)
* **Overview dashboard:** [bash-y.github.io/CIS_CapstoneProj_Swag01erload](https://bash-y.github.io/CIS_CapstoneProj_Swag01erload/) · progress, open PRs, milestones and commits, refreshed on every push to `main` and every 6 hours
* **Project dashboard:** an interactive Gantt, activity feed, board and analytics view that reads this repo's milestones, issues and commits. Download [`git_project-dashboard.html`](https://github.com/UIWCyber/UIW-PMD/blob/main/git_project-dashboard.html) from [UIW-PMD](https://github.com/UIWCyber/UIW-PMD), open it in a browser, then use **•••** → **Connect a project…** and paste `https://github.com/bash-y/CIS_CapstoneProj_Swag01erload`. Edits stay in your browser; use **Reload from GitHub** to pull the latest data.

---

**New teammate?** Start with the [hands-on lab manual](Documentation/teammate-lab-manual.md) for Windows setup, service walkthroughs and practice reading project evidence.

## Scenario

**Organization:** *SwagPc Café* — a small coffee shop that provides free guest Wi-Fi while maintaining internal employee workstations and a Linux business server hosting a café web application.

**Threat:** An attacker connects to the café's guest network, discovers internal systems, accesses a vulnerable web application, and attempts to use that access to reach business resources because the initial environment is poorly segmented.

> A small café is vulnerable to unauthorized access and lateral movement from its public guest network. We will replicate this environment, demonstrate the attack against the **undefended** network using a vulnerable web application, and protect it by implementing network segmentation, firewall access controls, application security controls, endpoint hardening, and security monitoring. We will verify effectiveness by re-running the same attacks and confirming that unauthorized access is blocked, restricted, or detected.

---

## Build → Attack → Defend

**Build:** `swagpc-firewall` (Alpine/iptables — simulates pfSense) · `swagpc-kali` (attacker on Guest VLAN 10) · `swagpc-dvwa` (vulnerable café web portal on Business VLAN 20) · `swagpc-workstation` (simulated employee PC) · `swagpc-wazuh` (SIEM) · `swagpc-suricata` (IDS) — all 100% Docker, no VMs required.

**Attack (undefended):** guest-network reconnaissance · host discovery · service enumeration · access to internal DVWA application · controlled web application attack · attempted access toward business resources.

**Defend (with a test for each):**

| **Defense**                              | **Verification test**                                                               |
| ---------------------------------------- | ----------------------------------------------------------------------------------- |
| Guest/Business network segmentation      | Re-run host discovery from Guest → Business hosts should no longer be reachable     |
| pfSense firewall access controls         | Re-attempt Guest → Business connections → traffic should be denied + logged         |
| DVWA/application-layer security controls | Re-run the selected web attack → malicious request should be blocked/restricted     |
| Windows endpoint hardening               | Re-attempt unauthorized access → endpoint should deny/restrict access               |
| Wazuh/Suricata security monitoring       | Re-run reconnaissance/web attacks → relevant security events should generate alerts |

Web scanning with OWASP ZAP is opt-in and runs from the Guest network only; setup and scope are in the [ZAP Runbook](wiki/ZAP-Runbook.md) (draft; the scan procedures are planned).

### Planned Network

```text
                         INTERNET
                             │
                         pfSense
                             │
              ┌──────────────┴──────────────┐
              │                             │
        GUEST NETWORK                  BUSINESS NETWORK
          VLAN 10                         VLAN 20
              │                             │
          Kali Linux                  Windows Employee PC
          Attacker                           │
              │                             │
              X                       Ubuntu Server
        Guest → Business                      │
              DENIED                         DVWA
                                             │
                                         Monitoring
```

The **undefended environment** will intentionally permit excessive communication between the Guest and Business networks so the attack can be demonstrated.

The **defended environment** will enforce segmentation and access-control rules.

Planned access policy:

```text
GUEST → INTERNET       ALLOW
GUEST → BUSINESS       DENY
GUEST → EMPLOYEE       DENY
GUEST → ADMIN          DENY

EMPLOYEE → SERVER      ALLOW
ADMIN → SERVER         ALLOW
SERVER → INTERNET      AS REQUIRED
```

Exact IP addresses, VLAN configuration, firewall rules, and services will be documented after implementation.

---

## Course Modules Integrated

| **Module**                                                        | **Where it appears**                                                                   |
| ----------------------------------------------------------------- | -------------------------------------------------------------------------------------- |
| **2 — Pervasive Attack Surfaces & Controls**                      | Guest network and web application as attack surfaces; reconnaissance; defense-in-depth |
| **5 — Endpoint Vulnerabilities, Attacks & Defenses**              | Windows employee workstation hardening and endpoint access controls                    |
| **8 — Infrastructure Threats & Security Monitoring**              | Security logging, attack detection, Wazuh/Suricata monitoring and alerts               |
| **9 — Infrastructure Security**                                   | pfSense firewall, VLANs, network segmentation, and access-control rules                |
| **10 — Wireless Network Attacks & Defenses** *(planned/optional)* | Guest Wi-Fi as the initial attack surface and wireless security controls               |

The project will count only modules whose concepts are **actually implemented and demonstrated** in the environment, not simply mentioned in the report.

The core planned integration is **Modules 2, 8, and 9**, with Modules 5 and 10 providing additional integration if implemented.

---

## Repository Structure

```text
/
├── README.md
│
├── configs/
│   ├── pfsense/
│   ├── firewall/
│   ├── endpoints/
│   ├── dvwa/
│   └── monitoring/
│
├── scripts/
│   ├── attack/
│   └── testing/
│
├── evidence/
│   ├── screenshots/
│   ├── logs/
│   ├── attack/
│   ├── defense/
│   └── test-results/
│
├── diagrams/
│   ├── initial-network.png
│   ├── secured-network.png
│   └── architecture.png
│
├── build/
│   ├── virtualization/
│   ├── network/
│   ├── server/
│   └── endpoints/
│
├── attack/
│   ├── reconnaissance/
│   ├── enumeration/
│   ├── dvwa/
│   └── lateral-movement/
│
├── defense/
│   ├── segmentation/
│   ├── firewall/
│   ├── application-security/
│   ├── endpoint-hardening/
│   └── monitoring/
│
├── testing/
│   ├── before-defense/
│   ├── after-defense/
│   └── results/
│
└── Wiki
    └── Final report
```

---

## Team & Roles

Roles are coordination hats — **every member does hands-on technical work**.

| **Member** | **GitHub** | **Role**                    |
| ---------- | ---------- | --------------------------- |
| Ant Huynh | [@UiwAntHuynhCIS](https://github.com/UiwAntHuynhCIS) | Project Lead |
| Sebastian Cadena | [@bash-y](https://github.com/bash-y) | System Architect |
| joromanii | [@joromanii](https://github.com/joromanii) | Security-Documentation Lead |

### Example technical responsibilities

**Project Lead**

* Coordinate project board and milestones
* Participate in firewall/segmentation implementation
* Participate in attack and verification testing

**System Architect**

* Design VM and network architecture
* Build virtual environment
* Configure servers and services
* Participate in attack/defense

**Security-Documentation Lead**

* Configure monitoring/security controls
* Develop verification tests
* Maintain technical evidence
* Participate in attack/defense

Roles do **not** eliminate technical responsibilities. No member should be documentation-only.

---

## Windows café security tool

[Build and run the service inventory executable](security-tool/README.md). US-25 tracks WAF integration and live acceptance separately.

## Individual Contribution Summary Table

Contribution % uses allocated story points. The November 29 board audit counted canonical `user-story` issues and assigned non-story issues, excluding duplicate and not-planned closures. A shared non-story issue counts for each assignee. The [published contribution record](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/wiki/Contributions) distinguishes allocations from completed work.

[US-19 (#130)](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/130) is co-assigned to Ant and Sebastian. Ant has eight story assignments on the board, which show 32 points if the shared story is included for both assignees. The team allocation credits its three points once, under Sebastian.

| **Member**     | **Assigned points** | **Allocated points** | **Allocated stories** | **Board story assignments** | **Assigned non-story issues** | **Contribution %** | **Key contributions (link issues/PRs)**               |
| -------------- | ---------------: | ---------------: | -----------------: | --------------------------: | ----------------------------: | -----------------: | ----------------------------------------------------- |
| Ant Huynh (`@UiwAntHuynhCIS`) | 32 | 29 | 7 | 8 | 21 | 30.2% | #42 US-1 Setup, #44 US-3 pfSense Dual-VLAN Architecture, #49 US-8 pfSense Segmentation, #53 US-12 Docs & Evidence, US-19 (#130), US-22 (#133), US-24 (#135), US-25 (#143) |
| Sebastian Cadena (`@bash-y`) | 36 | 36 | 10 | 10 | 25 | 37.5% | #43 US-2 Proposal & Topology, #45 US-4 Business Server & PC, #50 US-9 Windows Endpoint Hardening, #54 US-13 Presentation & Demo, #100 US-14 Discord PR Bot, #122 US-15 Skill Scanning, #124 US-16 Project Skills, US-17 (#127), US-19 (#130), US-23 (#134) |
| joromanii (`@joromanii`) | 31 | 31 | 8 | 8 | 10 | 32.3% | #46 US-5 DVWA & Kali Attacker, #47 US-6 Reconnaissance, #48 US-7 Web Exploit & Pivot, #51 US-10 App Security, #52 US-11 Wazuh Monitoring, US-18 (#128), US-20 (#131), US-21 (#132) |
| **Team total** | **99** | **96** | **25** | **26 memberships** | | **100%** | 25 User Stories (#42–#54, #100, #122, #124, #127–#128, #130–#135, #143) |

Member percentages are rounded independently to one decimal place.

**Story points:** 1, 2, 3, or 5 only.

Tasks underneath stories should use **XS, S, M, L, or XL**, not story points.

---

## Core Attack/Defense Demonstration

The final presentation should tell one continuous story:

```text
BEFORE
   ↓
Customer connects to SwagPc Café Guest Wi-Fi
   ↓
ATTACK
   ↓
Kali performs reconnaissance
   ↓
Internal web server discovered
   ↓
DVWA discovered
   ↓
Controlled web attack demonstrated
   ↓
Attempted access toward business resources
   ↓
Attack evidence captured
   ↓
DEFEND
   ↓
Segmentation + Firewall
Application Security
Endpoint Hardening
Monitoring
   ↓
AFTER
   ↓
Repeat the SAME attack
   ↓
Traffic blocked / access restricted
   ↓
Security event detected
   ↓
Compare BEFORE vs AFTER
