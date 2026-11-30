# Live Verification Run — 2026-11-30

Captured on the local Docker lab (Docker Desktop, amd64 images emulated on arm64). Undefended
baseline then defended re-test, per the Build → Attack → Defend lifecycle. Commands were run via
the project scripts and saved with `scripts/capture-evidence.sh`. No credentials beyond DVWA's
synthetic lab defaults appear in any artifact.

| Issue | Result | Evidence file |
|---|---|---|
| **#46** US-5 Kali→DVWA reachability | PASS — ICMP + TCP/80 + HTTP 200 (undefended) | `attack/us5-kali-dvwa-reach-*.txt` |
| **#47** US-6 recon | 8 Business hosts + services discovered (ARP + routed nmap) | `attack/us6-recon-*.txt` |
| **#48 / #63** US-7 command injection | VULNERABLE — `/etc/passwd` leaked (`root:x:0:0:`) | `attack/us7-cmdi-*.txt` |
| **#48** US-7 SQL injection | boolean dumps all users; UNION dumps user/password-hash table | `attack/us7-sqli-*.txt` |
| **#109** US-10 brute force | VULNERABLE — guessed `admin:password` on attempt 5 (undefended) | `attack/us10-bruteforce-*.txt` |
| **#110** US-10 broken access control | BEFORE: horizontal/vertical/unauth all 200 (broken). AFTER: 403/403/401 denied, owner+admin still 200 | `attack/us10-broken-access-*.txt` |
| **#51** US-10 WAF app-layer | SQLi→403, cmd-injection→403, benign→200 (through the WAF) | `defense/us10-waf-block-*.txt` |
| **#128** US-18 segmentation | 8 Business hosts reachable → 1 after `lab.sh defend` | `verification/us18-seg-after-*.txt` |
| **#128** US-18 segmentation attribution | firewall LOG+DROP counter 4064 pkts for Guest→Business | `verification/us18-seg-fw-counters-*.txt` |

## Monitoring (#52 / #78) — see the Wazuh-fix PR

Captured with the Wazuh `analysisd` fix: Suricata custom rules (sids 9000020/21) decoded into
Wazuh `alerts.json` as `SWAGPC ...` alerts, and the business-server enrolled as agent 001.
Files: `defense/us11-wazuh-suricata-alerts-*.txt`, `defense/us11-wazuh-agent-enroll-*.txt`,
`verification/us11-wazuh-analysisd-ok-*.txt`.

## Not run

- **#131 / #132** (ZAP) — blocked on the US-19 #130 ZAP runner, which is still open. Plans are
  ready (`configs/zap/`); nothing executed.
