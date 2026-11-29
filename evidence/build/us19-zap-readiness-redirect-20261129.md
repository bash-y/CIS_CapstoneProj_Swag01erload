# ZAP readiness redirect verification • 2026-11-29

Issue #130, US-19. Windows Docker Desktop, Engine 29.8.2 and Compose 5.6.0. The test used pinned ZAP 2.17.0 from PR #162, with only its curl client running as UID 1000 and all container capabilities dropped. The fixture ran on a dedicated internal-only Docker network with zero host ports published.

An ordinary HTTP request to the allowed fixture endpoint received a 302 pointing to a different local port outside the test allowlist. The existing target checker returned exit 0 for the origin and exit 2 for the destination. The probe used the exact guarded curl arguments added to `scripts/zap/check-ready.sh`, with a local curl setting that requested redirect following. The client ignored that setting. The fixture counted each HTTP request.

| Check | Observed |
| --- | --- |
| Guarded request | HTTP 302, one origin request, zero requests at the off-list destination |
| Direct positive control to the isolated destination | HTTP 200, one request counted at the destination |

The positive control shows the destination was reachable and its request counter worked. The fixture and its internal network were removed after the test. No public destinations were contacted, and no scans ran. This verifies the setup probe's redirect behavior. It does not establish a redirect policy for separate ZAP scan workflows. Issue #130 also requires a teammate to check the corresponding runbook and result sections before closure.
