# How the café defenses work

A visitor should be able to use the café website. Employees need continued access to their private Business Operations portal. The demo follows both requests so the team can show which controls intervene and which services still work.

## Router and network separation

Kali represents a café guest. In baseline mode, the router forwards the guest's direct request to the DVWA practice site, which returns a login redirect. In defended mode, the [router policy](../defense/firewall/firewall-init.sh) admits traffic to the web firewall, drops other new Guest-to-Business traffic, and counts the packets it drops. The employee workstation and private portal share the Business network, so their request stays on that network. [Direct before-and-after comparison](../evidence/verification/segmentation-ground-truth.txt) · [Employee success and Guest denial](../evidence/verification/us8-verifier-20261123T012038Z.txt) · [Router denial log](../evidence/verification/us8-router-nflog-20261123T014940Z.txt)

The proposal called for a pfSense virtual machine with WAN, Guest VLAN 10, and Business VLAN 20. The all-Docker lab uses Alpine Linux as the router, iptables for its rules, and two Docker bridges for the segments. This demonstrates the routing and filtering policy. Native pfSense setup, tagged VLANs, and WAN behavior still need their own evidence. The project record leaves instructor acceptance of the substitutions unconfirmed. [Architecture and platform coverage](Architecture.md)

## Web firewall and website

The web application firewall (WAF) checks HTTP requests before forwarding them to DVWA. A normal lookup passed with HTTP 200. Two selected tests received HTTP 403 when their input tried to change a database instruction or trigger an operating-system command. Blocking the direct Guest route makes the WAF the approved way to visit the website. The private Business Operations portal is a separate service. Code-level validation and authorization are separate application controls. [Three-network WAF test](../evidence/defense/segmented-verify-20261027T143306Z.txt) · [Application controls](../defense/application-security/README.md)

## Employee workstation

The workstation firewall checks incoming traffic at the employee device. With the router path open, the Guest got three ping replies before workstation hardening and zero afterward. The workstation's own rules recorded six LOG and six DROP matches across the test. The local employee account also ran without administrator groups. The verified results apply to the Alpine workstation, with native Windows validation still open. [Workstation comparison](../evidence/verification/us9-endpoint-hardening.md)

## Monitoring and alerts

Suricata observes the router interfaces and writes events to `eve.json`. The Wazuh manager evaluates those events, Filebeat forwards alerts to the indexer, and the dashboard searches what was stored. This gives the team the event's source, time, and matching rule. Router counters record enforcement. In an isolated monitoring run, Suricata signature 9000002 produced Wazuh rule 86601, and the indexed record remained searchable after restart. Browser validation and the independent 60-second check are tracked separately. [Isolated monitoring run](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/0afa6d6edbca6336f200b1e7666e162c5583465d/evidence/defense/us11-wazuh-indexing-20261129.md) · [Timing check #107](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/107)

The [defense test matrix](Defense-Test-Matrix.md) lists more checks and their evidence.
