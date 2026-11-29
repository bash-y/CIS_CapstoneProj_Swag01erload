# Defense test matrix

## Recorded results

These records cover the October 27 baseline and later checks in the isolated Docker fixture. The endpoints and enforcement layer matter when comparing results. The workstation firewall check used open routing. The WAF captures used several different layouts.

| Defense and acceptance measure | Check and observed result | Evidence |
|---|---|---|
| Router isolation (US-8). Guest loses ICMP access to both tested Business hosts. | From the lab Guest container, `ping -c 2 -W 2` to 192.168.20.10 and 192.168.20.25. Both answered before segmentation and showed 100% loss after. | [segmentation comparison](../evidence/verification/segmentation-before-after.md) |
| Router isolation (US-8). Guest loses HTTP access to DVWA. | Guest request to `http://192.168.20.10:80/` returned HTTP 302 before segmentation. The follow-up curl and TCP checks timed out. The original suite misclassified the timeout (#64). | [segmentation comparison](../evidence/verification/segmentation-before-after.md), [direct checks](../evidence/verification/segmentation-ground-truth.txt), [suite output](../evidence/verification/verify-defenses-after.txt) |
| WAF (US-10). Benign lookup succeeds and both tested injection requests receive 403. | [WAF verification script](../scripts/testing/verify-waf.sh). The routed run recorded 8 passes and denied direct origin access. The monitoring run recorded 8 passes and one direct-access gap. The three-segment run recorded 9 passes, including direct-origin denial, using `WAF_IP=192.168.10.15` and `DIRECT_IP=192.168.30.10`. | [routed run](../evidence/defense/waf-routed-verify-20261027T135519Z.txt), [monitoring run](../evidence/defense/waf-monitoring-verify-20261027T142318Z.txt), [three-segment run](../evidence/defense/segmented-verify-20261027T143306Z.txt) |
| Workstation host firewall (US-9). Guest loses access at the endpoint. | With router forwarding open, Guest ping to 192.168.20.25 changed from 3/3 replies to 100% loss. The endpoint LOG and DROP counters recorded six packets each. The account inspection recorded a nonprivileged employee and locked root account. [Controls and check procedure](../defense/endpoint-hardening/README.md). | [workstation comparison](../evidence/verification/us9-endpoint-hardening.md) |
| Employee-to-server reachability (US-4). ICMP, TCP 80 and the portal respond. | `sh scripts/testing/verify-workstation-to-server.sh` passed all three checks in the recorded build. The November replay repeated all three checks before and after segmentation. Both runs returned HTTP 200 from the workstation. | [Build check](../evidence/build/us4-workstation-to-server.txt), [matched replay](../evidence/verification/us8-permitted-traffic-20261123T010217Z.txt) |
| Defense verifier (#64) | The portal returned HTTP 200 from the employee workstation. Guest HTTP timed out as the router DROP counter rose from 16 to 19. Five Guest ICMP requests got no replies and generated a fresh Suricata alert with SID 9000002. | [Live replay](../evidence/verification/us8-verifier-20261123T012038Z.txt), [offline cases](../scripts/testing/test-verify-defenses.sh) |
| Router denial logging (#104) | A Guest HTTP request timed out. The fixture's NFLOG group 104 recorded the matching TCP SYN immediately before the DROP rule. The original kernel LOG check produced no matching line. | [NFLOG replay](../evidence/verification/us8-router-nflog-20261123T014940Z.txt), [kernel LOG check](../evidence/verification/us8-router-denial-20261123T012142Z.txt) |
| Firewall recovery (#150) | The isolated router and Alpine workstation restored their exact custom default-DROP policies after normal apply and interruption immediately after commit. Repeated apply left the rules identical. Business HTTP remained available and the pre-existing workstation deny still applied. | [Live recovery replay](../evidence/verification/us25-firewall-recovery-20261123T020942Z.txt) |

### Router denial correlation

At 01:49:47.230841 UTC on November 23, the validation router captured a TCP SYN from `192.168.10.50:45104` to `192.168.20.20:80`. The matching NFLOG rule used the configured prefix `FW-DROP-GUEST:`. Its counter and the DROP counter each reached three, and the replay restored the starting FORWARD policy. Reproduce with [the NFLOG script](../scripts/testing/verify-router-denial-nflog.sh) after preparing the [permitted-traffic fixture](Firewall-Rules.md#permitted-traffic-replay-105).

## Read-only observations for the endpoint comparison

With the same router policy on both runs, use `docker exec swagpc-kali ping -c 3 -W 2 192.168.20.25`. Read workstation counters before and after with `docker exec swagpc-workstation iptables -nvL INPUT`. Inspect account membership with `docker exec swagpc-workstation id employee` and root lock state with `docker exec swagpc-workstation passwd -S root`. The recorded counters are specific to the original run.

## Outstanding acceptance evidence

| Control | Required observation |
|---|---|
| Guest and Business Internet access | Unverified. The Docker fixture has no modeled pfSense WAN. |
| DVWA hardening (#51) | Compare direct application behavior before and after applying the security-level control. The WAF result measures a separate layer. |
| Login throttling and authorization (#109, #110) | Verify the lockout threshold, legitimate recovery, authorized operations and denial of unauthorized requests against the deployed controls. Dated paired results are missing. |
| Suricata and Wazuh (#107) | Capture a fresh Suricata event with source and signature, its corresponding Wazuh event, and elapsed time against the 60-second target. The [Compose rule mount](../docker/docker-compose.yml) and WAF audit matches alone establish no delivery time. |
| Native platforms (#103) | Native pfSense, tagged VLANs and Windows controls require platform evidence or a recorded rubric decision. See [Architecture](Architecture.md). |

### Custom Suricata rules (#77)

The [synthetic replay](../evidence/defense/us11-suricata-rules-replay-20261122T202639Z.txt) loaded all 11 custom rules after the fix to SID 9000011 and recorded alerts for three traffic categories. The separate live ICMP result above covers SID 9000002. Corresponding Wazuh delivery remains open under #107.
