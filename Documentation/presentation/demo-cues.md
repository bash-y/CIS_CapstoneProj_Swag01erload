# Final demo cue sheet

Use with the [presentation](swagpc-capstone.html). The six-minute schedule is a presenter target. The observations below come from October 27, 2026. The November 29 manual-led walkthrough is recorded below.

| Elapsed target | Slide and presenter cue | Evidence to show |
|---|---|---|
| 0:00–1:00 | **Build.** Trace the Guest and Business networks on the topology slide. Identify the Alpine router, DVWA, employee workstation and business server. Establish what legitimate traffic should still work. | [04:52:45 UTC build check](../../evidence/build/us4-workstation-to-server.txt). The workstation reached the business portal on TCP 80. |
| 1:00–2:00 | **Attack baseline.** Show the Guest's recorded ping to DVWA and its HTTP response. A redirect to login establishes reachability. Ask what should happen to those same requests after segmentation. | [05:56:23 UTC baseline validation](../../evidence/attack/undefended-validation-20261027T055623Z.md) and [before/after record](../../evidence/verification/segmentation-before-after.md). |
| 2:00–3:30 | **Defend.** On the same Guest-to-DVWA path, compare the same destination and port before and after router segmentation. Read the timeout line aloud. The historical suite classified the HTTP result incorrectly. | [Direct checks](../../evidence/verification/segmentation-ground-truth.txt). Guest ping changed from replies to 100% loss; HTTP changed from 302 to a timeout. |
| 3:30–4:45 | **Web defense.** Switch to the recorded three-segment layout. Show the benign lookup and blocked requests together, then the direct-origin result. Explain which responses came from the WAF. | [14:33:06 UTC WAF run](../../evidence/defense/segmented-verify-20261027T143306Z.txt). Benign lookup 200, tested requests 403, direct origin unreachable, nine checks passed. |
| 4:45–5:30 | **Endpoint.** Explain why the workstation comparison used open routing. Show the host counters so the audience can identify which device enforced the policy. | [Alpine endpoint comparison](../../evidence/verification/us9-endpoint-hardening.md). Three ping replies before hardening, 100% loss afterward, six matches on each host LOG and DROP rule. |
| Close | **Monitoring.** Show the matching Guest event in Suricata and Wazuh. Explain the time from starting the ping check to observing the matching dashboard result. | [Recorded dashboard check](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/054d4e7f2d0330b644c1975aeaf29654347fa0f6/evidence/defense/us11-dashboard-timing-20261130T011935Z.md). The result appeared after 13.17 seconds against a 60-second target. [Router denial evidence](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/104). |

## Run the employee portal live on Windows

From the repository root in PowerShell, use the project's validation overlay with the base Compose file. It gives the café networks their own names and keeps the Business subnet at `192.168.20.0/24`. Use Docker Desktop with Linux containers on a local engine. Compose 2.24.4 or newer supports the overlay.

```powershell
$cafe = @('-p', 'cafe-waf-validation', '-f', 'docker/docker-compose.yml', '-f', 'docker/docker-compose.waf-validation.yml')
docker compose @cafe config --quiet
if ($LASTEXITCODE -ne 0) { throw 'Check the Compose configuration before continuing.' }
docker compose @cafe up -d --no-recreate business-server workstation
if ($LASTEXITCODE -ne 0) { throw 'The employee portal services did not start.' }
docker compose @cafe exec -T workstation curl --noproxy '*' --retry 5 --retry-connrefused --max-time 5 -fsS -o /dev/null -w 'Employee portal HTTP %{http_code}\n' http://192.168.20.20/
```

Expect `Employee portal HTTP 200`. The request goes from the employee workstation at `192.168.20.25` to the business server at `192.168.20.20`. Show the terminal result. This overlay keeps the portal inside Docker. The first startup may download and build the validation image. On repeat runs `--no-recreate` reuses the pair, so use the checkout that created it if you need the bind-mounted portal content from that checkout.

If Docker reports an overlapping address pool, check which network already owns `192.168.20.0/24`. Reuse the café validation project if it owns the subnet, or use a clean local Docker engine if another lab owns it. Keep existing containers and networks in place. After the walkthrough, `docker compose @cafe stop workstation business-server` stops only these two services.

## Evidence provenance and rehearsal record

The build artifact records `sh scripts/testing/verify-workstation-to-server.sh`. For segmentation, the direct-check artifact records the Guest probes against DVWA at `192.168.20.10`, including HTTP on port 80 and ping. For the three-segment result, the [network layout](../../wiki/Network-Segmentation.md) identifies the WAF verification script and topology parameters. The linked evidence is historical; the exact runtime checkout SHA is absent from these records. Git revisions containing the build, segmentation comparison, WAF result and endpoint comparison are respectively `a292e25`, `d322576`, `ff42af2` and `c9a8b81`.

## November 29 walkthrough — Ant Huynh

Ant reported following the instructional manual on his installed café lab and successfully reproducing the walkthrough. This manual-led run is the team's rehearsal record for #108. The **Issue #108 Rehearsal Guide** describes the comparison: Guest access to DVWA before and after segmentation, with employee and approved web-firewall access available. The [teammate manual](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/2b2aeb4b21e732443da309d1779e42ea62c2a7a5/Documentation/teammate-lab-manual.md) explains setup, the request path and monitoring. The October results above provide the saved before/after comparison.

Ant's [Wazuh Discover screenshot](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/733ee4862fede1642f2b4d991396b82f4901d81d/evidence/defense/us11-wazuh-discover-alert-20261129T231244Z.png) records a matching Guest-to-Business event from 192.168.10.50 to 192.168.20.20, Suricata signature 9000002 and Wazuh rule 86601. The separate employee portal preflight below records HTTP 200. Ant did not supply a duration, a per-step live result list, or a slide-view check.


## Presenter preflight, November 29, 2026 (Central)

[Open the 22-slide presentation](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/7ca00d5f96285b24e734665e4404dfec04f0ea23/Documentation/presentation-stuff/SwagPc-Cafe-Final-Presentation.pptx). Use the saved baseline and defended comparisons above. For the live employee example on the installed café lab, the workstation (192.168.20.25) and business server (192.168.20.20) were running at 01:26:20 UTC on November 30. The command below returned HTTP/1.0 200 OK with exit code 0. This check used the existing deployment. Its checkout and selected mode were unverified.

```text
docker exec swagpc-cafe-workstation-1 wget -S -O /dev/null -T 5 http://192.168.20.20/
```

This preflight covers the employee portal.
