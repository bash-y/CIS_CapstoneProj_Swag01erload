# CIS 3353 Capstone Plan
## SwagPc Café — Defending Against Guest-Network Compromise, Web Application Attacks, and Lateral Movement

> Dates are intentionally relative (sprints/weeks). The real due dates live on Canvas — map each milestone to the posted Canvas deadline before you commit to the board.

---

## 1. The Project Idea

**Organization:** *SwagPc Café* — a small coffee shop offering free public guest Wi-Fi while maintaining internal employee business workstations and an on-premise Linux server hosting a café web application (ordering & management).

**Threat:** An attacker connects to the café's guest network, discovers internal business hosts due to a flat/unsegmented network, exploits a vulnerable café web application (command injection / SQL injection on DVWA), and pivots toward business workstations and administrative resources.

### Brainstorm Sentence (proposal-ready)
> "A **small café with public guest Wi-Fi** is vulnerable to **unauthorized network reconnaissance, web application exploitation, and lateral movement into business operations**. We will replicate this environment, demonstrate the attack on an undefended flat network (reconnaissance, DVWA exploitation, and unauthorized access to business resources), and protect it by implementing **(1) network segmentation with pfSense (Guest VLAN 10 vs. Business VLAN 20)**, **(2) application-layer security hardening**, **(3) endpoint hardening on Windows workstations**, and **(4) intrusion detection and security monitoring (Suricata + Wazuh)**. We will verify effectiveness by **re-running each attack and proving it is blocked, denied, or alerted, capturing logs and screenshots as evidence**."

### Build → Attack → Defend

**BUILD (the environment):**
- **pfSense firewall/router** — zones: WAN, Guest Network (VLAN 10), Business Network (VLAN 20)
- **Linux Web Server (Ubuntu)** — hosting the café web application (DVWA containerized via Docker)
- **Windows Employee PC** — business workstation connected to the business network
- **Kali Linux attacker VM** — positioned on the guest network
- **Virtual networks / Docker bridges** — isolating Guest and Business segments with configurable routing

**ATTACK (before any defenses — undefended baseline demo):**
- Guest network reconnaissance: ARP scanning, Nmap ping sweep, and service enumeration discovering business systems
- Web exploitation: Attacking DVWA on the web server from the guest network
- Lateral movement: Demonstrating traffic reaching the employee workstation and business server from the guest network

**DEFEND (implement, then test each one):**
| Defense | Test that proves it works |
|---|---|
| pfSense segmentation (Guest VLAN 10 → Business VLAN 20 DENY) | Re-run host discovery/ping from Guest → Business hosts unreachable + firewall logs drop |
| pfSense firewall access controls | Re-attempt direct connection to business services → connection denied + logged |
| DVWA / Web application hardening (input validation, restricted access) | Re-run web exploit → HTTP 403 / payload sanitized, attack fails |
| Windows endpoint hardening (firewall rules, disabled insecure protocols) | Re-attempt unauthorized network access against employee PC → connection rejected |
| Suricata IDS + Wazuh SIEM monitoring | Re-run attacks → alerts triggered in Wazuh dashboard with corresponding logs |

### Modules Integrated
| Module | Where it shows up |
|---|---|
| **2 — Pervasive Attack Surfaces & Controls** | Guest Wi-Fi & web application as initial attack surfaces; defense-in-depth architecture |
| **5 — Endpoint Vulnerabilities, Attacks & Defenses** | Windows employee workstation hardening, local firewall policies, least-privilege controls |
| **8 — Infrastructure Threats & Security Monitoring** *(core)* | Suricata IDS network signatures + Wazuh SIEM log collection and alert generation |
| **9 — Infrastructure Security** *(core)* | pfSense firewall, VLAN segmentation (VLAN 10 Guest vs VLAN 20 Business), access rules |
| **10 — Wireless Network Attacks & Defenses** *(optional/context)* | Public guest Wi-Fi isolation and rogue access mitigation concepts |

### Declared Commit Approach
**Individual Commits** — Each member commits and pushes their own assigned work from their respective GitHub account. Story points follow the individual contributor, maintaining clean accountability and verifying individual effort on the contribution board. *(Unanimously approved by team)*.

---

## 2. Milestones

| # | Milestone | "Done" means | Target |
|---|---|---|---|
| **M1** | **Proposal Approved** | Repo, board, and wiki are live; proposal signed off by instructor | End of Sprint 1 |
| **M2** | **Environment Built & Attack Demonstrated** | VMs/containers & virtual networks up; undefended attacks proven & evidenced | End of Sprint 3 |
| **M3** | **Defenses Implemented & Verified** | Segmentation, endpoint hardening, and monitoring in place; all defense verification tests pass | End of Sprint 5 |
| **M4** | **Documentation & Presentation** | Wiki report complete with before/after evidence; slide deck ready; demo dry-run complete | End of Sprint 6 |

---

## 3. Team Roster & Allocation

| Code | Team Member | GitHub Handle | Primary Role |
|---|---|---|---|
| **A** | **Ant Huynh** | `@UiwAntHuynhCIS` | Project Lead |
| **B** | **Sebastian Cadena** | `@bash-y` | System Architect |
| **C** | **joromanii** | `@joromanii` | Security-Documentation Lead |

*Note: Roles are coordination hats; all members complete hands-on technical work.*

---

## 4. User Stories, Tasks, and Points

- **Story points (1, 2, 3, 5)** live **only on user stories** (no story exceeds 5 points).
- **Sizes (XS, S, M, L, XL)** live **only on subtasks**.
- Backlog was balanced at **18 points per team member** (54 points); US-14 (5 pts, Sebastian Cadena) was added later, for 59 points total. US-15 (2 pts, Sebastian Cadena) was added after that, for 61 points total. US-16 (3 pts, Sebastian Cadena) followed, for 64 points total. US-17 through US-24 added 23 points. US-25 adds 5, bringing the original backlog to 92 points. Re-estimating US-20 and US-21 at five points each brings the current total to 96.

### Milestone 1 — Proposal Approved

**US-1 (#42) (3 pts) — As a team, we want reviewers to be able to follow our work from a user story on the Project board to its issue, pull request, and supporting evidence in the public repository or Wiki.** *(Sprint 1)*
- [x] Keep the capstone repository public. — *XS* — **A**
- [x] Publish the Wiki home page and final report. — *XS* — **C**
- [x] Set up the four project milestones (M1–M4). — *XS* — **B**
- [x] Include the roster, roles, and individual contribution summary in the README. — *S* — **C**

Collaborator-access confirmation and the reviewer board walkthrough were waived for US-1 and were unverified at closure.

**US-2 (#43) (3 pts) — As a team, we want an approved proposal so that we have formal instructor sign-off to proceed.** *(Sprint 1)*
- [x] Draft scenario, brainstorm sentence, and problem statement for SwagPc Café (`wiki/Proposal.md` §1) — *S* — **B**
- [x] Diagram initial vs. segmented network topology (`Documentation/Undefended vs Segmented Network Topology.png`) — *M* — **A**
- [x] Map course modules (Modules 2, 5, 8, 9) to specific café infrastructure and defenses (README, *Course Modules Integrated*) — *S* — **C**
- [x] Define the test verification criteria and metrics for each defense (`wiki/Defense-Test-Matrix.md`) — *S* — **B**
- [x] Instructor sign-off: approved, confirmed by Sebastian Cadena on 2026-11-23. The date and source of the approval are not yet recorded (`wiki/Proposal.md`) — *XS* — **B**

**US-14 (#100) (5 pts) — As a team member, I want to review, approve and merge pull requests from our Discord channel so that reviews keep moving without leaving the team chat, while GitHub still records who reviewed and merged.** *(Added; tooling)*
- [x] Cloudflare Worker for Discord slash commands and buttons with Ed25519 signature checks — *M* — **B**
- [x] Per-person GitHub sign-in through a GitHub App (`/link`), tokens encrypted in Workers KV — *M* — **B**
- [x] PR cards with Approve, Merge (private confirmation) and Ready for review, pinned to the shown commit — *M* — **B**
- [x] Restrict the bot to the team server and `#swagpc-updates`; slash-command registration script — *S* — **B**
- [x] End-to-end tests, setup guide (`wiki/Discord-PR-Bot.md`) and live verification in Discord — *M* — **B**

**US-15 (#122) (2 pts) — As a team member, I want every AI agent skill in the repo scanned with NVIDIA SkillSpector before it merges, so that a malicious or risky skill cannot reach `main` unnoticed.** *(Added; tooling)*
- [x] `scripts/skill-scan.sh` finds every `SKILL.md`, scans each skill folder with SkillSpector in static-only mode (`--no-llm`), and fails when SkillSpector rates a skill DO NOT INSTALL or the scanner errors — *S* — **B**
- [ ] `.github/workflows/skill-scan.yml` runs the script on pull requests and pushes to `main`, pinned to SkillSpector `v2.13.3`, and uploads SARIF reports as an artifact — *S* — **B**
- [x] Local checks: a clean fixture exits 0, a bad fixture exits 1, a missing path exits 2 — *XS* — **B**
- [x] `CONTRIBUTING.md` documents the gate and how to run it locally — *XS* — **B**
- [ ] The workflow runs green on a pull request — *S* — **B**

**US-16 (#124) (3 pts) — As a team member, I want repeatable agent skills for our recurring project tasks, so that verification runs, new user stories, evidence files and documentation status stay consistent with the project rules.** *(Added; tooling)*
- [x] `lab-verify` skill (`.claude/skills/lab-verify/`): run the lab checks inside the lab subnets only and save each result as evidence — *S* — **B**
- [x] `new-user-story` skill: plan entry, GitHub issue and README contribution table — *S* — **B**
- [x] `evidence-capture` skill and `scripts/capture-evidence.sh` (dated evidence file with title, date, host, command and exit code) — *S* — **B**
- [x] `docs-sync` skill: find status text that contradicts the evidence folder; check AGENTS.md, CLAUDE.md and GEMINI.md are identical — *S* — **B**
- [x] All four skills pass the US-15 SkillSpector gate — *XS* — **B**

---

### Milestone 2 — Environment Built & Attack Demonstrated

**US-3 (#44) (5 pts) — As a system architect, I want separate Guest and Business networks connected by an Alpine router so the café can demonstrate routing and reachability in Docker.** *(Sprint 2)*
- [x] Deploy the Alpine router on both café networks — *M* — **A**
- [x] Configure separate Guest and Business Docker networks — *S* — **B**
- [x] Document addressing and routing in #81 — *S* — **C**
- [x] Verify Guest reachability across subnets in the undefended baseline — *S* — **A**

The team selected Docker bridge networks and an Alpine router for the submitted architecture. Native pfSense, tagged VLANs and a modeled WAN were part of the original proposal. Instructor acceptance of the substitution is unconfirmed. Clean installation and restart remain tracked in #106. [Baseline reachability](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/main/evidence/attack/undefended-validation-20261027T055623Z.md).

**US-4 (#45) (5 pts) — As a systems administrator, I want café business endpoints deployed so that target business resources exist.** *(Sprint 2)*
- [ ] Deploy Ubuntu Linux server VM hosting business services — *M* — **B**
- [ ] Deploy Windows employee workstation VM on the business network — *M* — **A**
- [ ] Configure employee accounts and sample business data/files on the workstation — *S* — **C**
- [ ] Verify employee workstation connectivity to the business server — *XS* — **B**

**US-5 (#46) (3 pts) — As a web administrator, I want the café web application and attacker node deployed so that the attack surface is active.** *(Sprint 2)*
- [ ] Deploy DVWA container on the Linux server representing the café web portal — *S* — **B**
- [ ] Deploy Kali Linux VM/container connected directly to the guest network — *S* — **C**
- [ ] Confirm Kali can reach the DVWA application across the undefended network — *XS* — **C**

**US-6 (#47) (5 pts) — As a penetration tester, I want to conduct guest-network reconnaissance against the undefended network so that exposure is proven.** *(Sprint 3)*
- [ ] Execute ARP scan and Nmap discovery from Kali across the café network — *M* — **C**
- [ ] Enumerate open ports and services on the business server and employee workstation — *M* — **B**
- [ ] Document and capture screenshots/command outputs of all exposed business assets — *S* — **A**

**US-7 (#48) (5 pts) — As a penetration tester, I want to exploit the café web application and demonstrate lateral movement so that business risk is proven.** *(Sprint 3)*
- [ ] Execute web exploit (command injection / SQLi) on DVWA from the guest position — *M* — **C**
- [ ] Attempt lateral ping and service connection from guest position toward employee PC — *M* — **A**
- [ ] Capture all before-defense attack evidence, logs, and screenshots — *S* — **B**

---

### Milestone 3 — Defenses Implemented & Verified

**US-17 (#127) (3 pts) — Reproducible baseline and persistent defended lab modes.** Assigned to @bash-y.

**US-18 (#128) (3 pts) — Verify each defense layer independently and in combination.** Assigned to @joromanii.

**US-19 (#130) (3 pts) — Integrate ZAP into the isolated café lab.** Assigned to @bash-y.

**US-20 (#131) (5 pts) — Automate authenticated DVWA baseline scanning with ZAP.** Assigned to @joromanii.

**US-21 (#132) (5 pts) — Compare bounded ZAP active scans before and through the WAF.** Assigned to @joromanii.

**US-22 (#133) (3 pts) — Correlate ZAP requests with WAF, Suricata and Wazuh evidence.** Assigned to @UiwAntHuynhCIS.

**US-25 (#143) (5 pts) — Package the café’s verified Docker defenses in a security tool.** Assigned to @UiwAntHuynhCIS.
- [ ] #144 Build the Windows executable and inspect the local café services — M — A
- [ ] #145 Apply the WAF route and restore previous rules — L — A
- [ ] #146 Verify permitted traffic, isolation and recovery — M — A
- [ ] #147 Qualify segmentation and Alpine endpoint controls — M — A
- [ ] #148 Record prerequisites and eligibility for future integrations — M — A

**US-8 (#49) (5 pts) — As the café operator, I want the Alpine router to isolate guests from staff services while allowing access to the public login page through the WAF.** *(Sprint 4)*
- [x] Allow the Guest network to reach the WAF login page (HTTP 200).
- [x] Log and drop direct Guest traffic to the staff portal (timeout and matching router counter increases).
- [x] Allow the employee workstation to reach the same staff portal (HTTP 200).

The original proposal included native pfSense and a separate WAN. The team selected Docker Guest and Business networks for submission. Instructor acceptance of the substitution is unconfirmed. [Installed-lab verification](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/1107861765fdad2fc9a792c24b262b444961846c/evidence/verification/us8-installed-cafe-20261130T021124Z.md).

**US-9 (#50) (5 pts) — As an endpoint security engineer, I want endpoint defenses configured on the business workstation so that unauthorized access is blocked.** *(Sprint 4)*
- [ ] Configure Windows Defender Firewall rules to restrict incoming connections to authorized subnets — *S* — **B**
- [ ] Disable unneeded legacy protocols (NetBIOS, LLMNR, SMBv1) on the employee PC — *S* — **A**
- [ ] Implement local account least-privilege and password policies — *S* — **B**
- [ ] **Verification Test:** Re-attempt direct connection/access to employee PC from guest node; verify connection rejected — *M* — **C**

**US-10 (#51) (2 pts) — As an application security engineer, I want web application defenses implemented so that web exploits are mitigated.** *(Sprint 5)*
- [ ] Harden DVWA security settings (increase security level to High/Impossible or implement input sanitization) — *S* — **C**
- [ ] Implement reverse proxy / web application access controls restricting web portal management — *S* — **B**
- [ ] **Verification Test:** Re-run identical web exploit payloads; verify HTTP 403 or sanitized responses with logs — *M* — **A**

**US-11 (#52) (3 pts) — As a SOC analyst, I want Suricata IDS and Wazuh SIEM deployed so that network and endpoint attacks generate alerts.** *(Sprint 5)*
- [ ] Deploy Suricata IDS monitoring traffic across the network interfaces — *M* — **A**
- [ ] Deploy Wazuh manager and configure Wazuh agents on the Linux server and Windows PC — *M* — **C**
- [ ] Configure custom alert rules for reconnaissance scans and web exploitation attempts — *S* — **B**
- [ ] **Verification Test:** Re-run attack sequence; capture Wazuh dashboard alerts and log entries demonstrating detection — *M* — **B**

---

### Milestone 4 — Documentation & Presentation

**US-23 (#134) (2 pts) — Document and independently reproduce the ZAP setup and scanning runbook.** Assigned to @bash-y.

**US-24 (#135) (3 pts) — Document ZAP findings, before/after results and detection evidence.** Assigned to @UiwAntHuynhCIS.

**US-12 (#53) (5 pts) — As a documentation lead, I want a comprehensive Wiki report with before-and-after evidence so that the capstone is fully documented.** *(Sprint 6)*
- [ ] Compile complete Build, Attack, and Defend sections in the GitHub Wiki — *M* — **C**
- [ ] Format before vs. after side-by-side comparison tables, screenshots, and log snippets — *M* — **A**
- [ ] Cross-check that the README contribution table matches the GitHub Project board exactly — *S* — **B**

**US-13 (#54) (5 pts) — As a team, we want a polished presentation slide deck and rehearsed demo so that our final presentation succeeds.** *(Sprint 6)*
- [ ] Create capstone presentation slide deck covering scenario, attack, defense, and outcomes — *S* — **B**
- [ ] Script and rehearse the live/recorded demonstration video backup — *S* — **A**
- [ ] Conduct full team dry-run rehearsal — *S* — **C**

---

## 5. Story Points Balance Summary

| Team Member | GitHub | Assigned Stories | Total Points | % Contribution |
|---|---|---|---|---|
| **Ant Huynh** | `@UiwAntHuynhCIS` | US-1 (3), US-3 (5), US-8 (5), US-12 (5), US-22 (#133), US-24 (#135), US-25 (#143) | **29 pts** | **30.2%** |
| **Sebastian Cadena** | `@bash-y` | US-2 (3), US-4 (5), US-9 (5), US-13 (5), US-14 (5), US-15 (2), US-16 (3), US-17 (#127), US-19 (#130), US-23 (#134) | **36 pts** | **37.5%** |
| **joromanii** | `@joromanii` | US-5 (3), US-6 (5), US-7 (5), US-10 (2), US-11 (3), US-18 (#128), US-20 (#131), US-21 (#132) | **31 pts** | **32.3%** |
| **Total Team Backlog** | | **25 User Stories** | **96 pts** | **100%** |

Member percentages are rounded independently to one decimal place.

---

## 6. Sprint Schedule (6 Sprints × 2 Weeks)

| Sprint | Timeline | Primary Objective | User Stories | Target Milestone |
|---|---|---|---|---|
| **Sprint 1** | Weeks 1–2 | Project Setup, Proposal Sign-off, Topology Design | US-1, US-2 | **M1: Proposal Approved** |
| **Sprint 2** | Weeks 3–4 | Environment Build: pfSense, Networks, DVWA, Workstation | US-3, US-4, US-5 | — |
| **Sprint 3** | Weeks 5–6 | Undefended Attacks: Reconnaissance, DVWA Exploit, Evidence | US-6, US-7 | **M2: Build & Attack Demo** |
| **Sprint 4** | Weeks 7–8 | Defenses Part 1: pfSense Segmentation & Endpoint Hardening | US-8, US-9 | — |
| **Sprint 5** | Weeks 9–10 | Defenses Part 2: App Hardening, Wazuh/Suricata & Verification | US-10, US-11 | **M3: Defenses Verified** |
| **Sprint 6** | Weeks 11–12 | Wiki Report Finalization, Slide Deck, Demo Rehearsal | US-12, US-13 | **M4: Docs & Presentation** |
| **Buffer** | Finals Week | Freeze Wiki, Freeze Board, Deliver Capstone Presentation | — | **Final Submission** |
