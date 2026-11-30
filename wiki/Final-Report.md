# SwagPc Café final report

## Mission

The café needs to offer Guest Wi-Fi while protecting business systems and keeping the employee portal available. We built a Docker model of the café, documented the undefended Guest exposure, and verified segmentation, web filtering, and workstation controls against the lab traffic they were designed to handle.

## Architecture and trust boundaries

The base layout assigns Guest to `192.168.10.0/24` (VLAN 10 in the design) and Business to `192.168.20.0/24` (VLAN 20). The Alpine router connects two Docker bridges. The employee workstation is Alpine and the business portal is a separate service from DVWA. In the three-segment WAF replay, the proxy sits on the Guest and App bridges. The private App segment contains DVWA.

```mermaid
flowchart LR
    subgraph G["Guest bridge · 192.168.10.0/24"]
        K["Guest client · .50"]
        W["WAF Guest interface · .15"]
    end
    R["Alpine router · .10.254 and .20.254"]
    subgraph B["Business bridge · 192.168.20.0/24"]
        E["Alpine workstation · .25"]
        P["Business portal · .20"]
    end
    subgraph A["Private App bridge · 192.168.30.0/24"]
        D["DVWA · .10"]
    end
    K --> R
    R -. "Guest-to-Business denied in segmentation replay" .-> B
    E -->|"HTTP 80"| P
    K -->|"HTTP 8080"| W
    W -->|"Private App interface · .2"| D
```

The diagram combines the documented segment layout with the routes exercised in separate replays. The verification records identify the active controls for each run. The planned pfSense, tagged VLAN, and Windows controls are tracked separately from the Docker and Alpine observations. [Addressing and platform coverage](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/main/wiki/Architecture.md) · [Three-segment WAF layout](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/main/wiki/Network-Segmentation.md)

| Course module | How the team applied it |
|---|---|
| **2 · Attack surfaces and controls** | Compared Guest exposure on the undefended lab with WAF and segmentation behavior. |
| **5 · Endpoint security** | Applied an Alpine host firewall and checked employee privileges, password aging, and account lock state. |
| **8 · Infrastructure monitoring** | Recorded WAF audit rule IDs and mapped them to the observed request and response. An isolated branch test matched a fresh Suricata event with a Wazuh alert in both layouts and retrieved it after restart. |
| **9 · Infrastructure security** | Separated Guest and Business networks and measured traffic before and after router policy changes. |

## Build and setup

Use Docker with Linux containers and Compose support for the overlay syntax used by the repository. Check the resolved service list and port bindings before startup. Keep the lab local. The base topology uses the café’s original Compose project. The optional segmented overlay is a distinct topology for the WAF replay.

```sh
docker compose -f docker/docker-compose.yml config --services
docker compose -f docker/docker-compose.yml ps --all
```

The [build guide](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/main/wiki/Build.md) describes the base startup. The [network segmentation guide](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/main/wiki/Network-Segmentation.md) describes the WAF overlay. The [firewall replay](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/main/wiki/Firewall-Rules.md#permitted-traffic-replay-105) starts a separately named four-service validation fixture, checks its identities, and records permitted traffic without exposing ports. Documented platform and clean-checkout limits are tracked in [#106](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/106).

## Attack baseline

The Guest could reach the DVWA and workstation addresses before segmentation. DVWA returned HTTP 302 to the Guest. The workstation answered ICMP, while the tested service ports were closed. The automated web check returned no command output. A later authenticated check after lab initialization recorded the intended result. The report treats reachability, application exposure, and authenticated lateral access as distinct outcomes. [Dated baseline and follow-up](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/main/evidence/attack/undefended-validation-20261027T055623Z.md)

## Defense and verification

| Control | Before | Observed after | Evidence |
|---|---|---|---|
| Router segmentation | Guest reached DVWA and the workstation. | Both tested hosts showed 100% ICMP loss. Follow-up HTTP and TCP checks to DVWA timed out. | [Segmentation comparison](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/main/evidence/verification/segmentation-before-after.md) |
| Business service availability | Employee and Guest could fetch the business portal in the isolated replay. | Employee ICMP, TCP 80, and HTTP 200 passed. The Guest HTTP request timed out and the DROP counter increased from 0 to 3. | [Permitted-traffic replay](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/main/evidence/verification/us8-permitted-traffic-20261123T010217Z.txt) |
| Web filtering | The unprotected application was reachable in the baseline. | The three-segment WAF recorded nine checks passed, including a benign HTTP 200, HTTP 403 for both tested injection classes, and blocked direct origin access. | [Three-segment WAF replay](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/main/evidence/defense/segmented-verify-20261027T143306Z.txt) |
| Workstation hardening | With routing open, Guest pings reached the Alpine workstation. | The workstation dropped the pings. INPUT LOG and DROP counters each matched six packets. Account inspection recorded a nonprivileged employee and locked root. | [Endpoint comparison](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/main/evidence/verification/us9-endpoint-hardening.md) |
| WAF rule recovery | The direct login page returned HTTP 200 to Guest in the isolated tool fixture. | A benign request through the WAF returned HTTP 200, direct origin access timed out, and repeat apply kept the same policy. Normal rollback and rollback after failed verification restored the starting rules. DVWA’s default remained Low. | [Live security-tool replay](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/main/evidence/verification/us25-waf-live-20261122T160650Z.txt) |

The validation fixture has no modeled WAN. Native pfSense and Windows behavior require their own evidence. The verifier, NFLOG correlation, and router/workstation recovery results landed in [PR #154](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/pull/154). PR #166 records authenticated dashboard API retrieval of a matching Suricata alert in both layouts and after restart. The presenter found the matching event in Wazuh Discover. In a separate timed run, the dashboard query returned a fresh matching event within 13.17 seconds of starting the Guest check. [Timing record](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/054d4e7f2d0330b644c1975aeaf29654347fa0f6/evidence/defense/us11-dashboard-timing-20261130T011935Z.md) [Monitoring evidence](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/0afa6d6edbca6336f200b1e7666e162c5583465d/evidence/defense/us11-wazuh-indexing-20261129.md) [Defense test matrix](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/main/wiki/Defense-Test-Matrix.md) · [Monitoring acceptance #107](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/107)

## Milestones and presentation

The team’s plan tracks proposal, environment build and baseline, defenses, and final reporting across the course sprints. GitHub issues record follow-ups and their current status. The presentation cue sheet links the specific records for the demo. Ant completed the manual-led walkthrough on November 29, as recorded in [#108](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/108). [Board-based contributions](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/wiki/Contributions) [Sprint plan and milestones](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/main/CIS3353_Capstone_Plan.md) · [Walkthrough and evidence index](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/81b76c8a2cf7bf3c712ec030ea99f76c83be65e0/Documentation/presentation/demo-cues.md) · [Presentation deck](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/main/Documentation/presentation/swagpc-capstone.html)
