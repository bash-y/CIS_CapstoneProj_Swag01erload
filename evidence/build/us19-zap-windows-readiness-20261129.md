# ZAP runner readiness on Windows Docker Desktop • 2026-11-29

Issue #130, US-19. Tested the runner files from PR #162, unchanged between `b5736e0` and `018c14f`, with Windows Docker Desktop (Engine 29.8.2, Compose 5.6.0, Linux containers). The original checkout passed `python -I scripts/zap/zap_check.py config`. The separate Compose project `cafe106` reused only its own firewall, WAF and DVWA services. Its Guest and Business subnets were remapped to `172.30.106.0/24` and `172.30.107.0/24`, with no host-published ports. Compose configuration validation also passed for the isolated copy. Readiness checks were performed with equivalent PowerShell and Docker commands because the Bash runbook utility was not available.

## Observations

- Docker reported the pinned image `zaproxy/zap-stable:2.17.0@sha256:9624669db72f54d86c4b46a7064518bd9bf79d8c61a4c31befa9923489f328af`. The version command returned `2.17.0`. The add-on list matched all 49 recorded entries in `configs/zap/addons.txt` exactly.
- Docker showed a single Guest attachment at `172.30.106.60` and no host port bindings. `/proc/net/route` showed one interface and the Business subnet route through `172.30.106.254`. PID 1 was idle (`sleep`), ran as UID 1000, had empty effective and bounding capability sets, and had no-new-privileges enabled. The only TCP listener seen was on Docker's internal DNS address 127.0.0.11.
- Ordinary HTTP GET checks used `curl` with a three-second connection timeout and five-second total timeout from inside the runner. HTTP 302 is the expected login redirect. Requests did not follow redirects.

| Firewall state | WAF on Business, port 8080 | Direct DVWA, port 80 |
| --- | --- | --- |
| Defended, 16:50 UTC | HTTP 302, exit 0 | HTTP 000, timed out, exit 28 |
| Baseline, 16:51 UTC | HTTP 302, exit 0 | HTTP 302, exit 0 |

The unprivileged `zap` user wrote a test marker to `/zap/wrk`. Compose stopped and started just the `zap` service, and the same marker was read successfully on `cafe106_zap_reports`. The run ended with the test router back in defended mode and the four isolated services stopped. No test volume was deleted. The normal lab's original DVWA container remained running.

The run covers #130 setup. It generated no scan findings.
