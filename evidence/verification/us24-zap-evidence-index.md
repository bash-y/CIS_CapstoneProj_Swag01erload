# US-24 sanitized evidence index

## Available artifacts

| UTC date or time | Artifact and revision | Mode and recorded check | Authenticated coverage or report |
|---|---|---|---|
| 2026-11-29, 16:50–16:51 | [Windows readiness record](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/b0e9e9b413c7e22f15a1a9661e00014942dc1317/evidence/build/us19-zap-windows-readiness-20261129.md). Runner inputs unchanged from `b5736e0` to `018c14f`. | Baseline and defended. Compose validation, runner config check, ordinary HTTP GET, runner inventory and report-volume marker. | Ordinary HTTP only. No scan report. |
| 2026-11-29 UTC | [Redirect fixture record](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/3e936d584bed2cad64fdd382f3dc6605c083819d/evidence/build/us19-zap-readiness-redirect-20261129.md), revision `3e936d5`. | Internal fixture. Readiness HTTP client checked with separate destination request counter and a positive control. Exact run time unrecorded. | No authenticated coverage or scan report. |
| 2026-10-27, 14:33:06 | [Three-network WAF verification](../defense/segmented-verify-20261027T143306Z.txt). | Historical functional WAF comparison. | Manual evidence from a separate run. |
| 2026-11-29, 06:37–06:38 | [Suricata and Wazuh indexing record](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/0afa6d6edbca6336f200b1e7666e162c5583465d/evidence/defense/us11-wazuh-indexing-20261129.md). | Two- and three-network monitoring fixture. ICMP event indexed and found after restart. | Separate monitoring evidence. No ZAP request identifier. |

The readiness record identifies Windows Docker Desktop Engine 29.8.2 and Compose 5.6.0 with Linux containers. It reports image `zaproxy/zap-stable:2.17.0@sha256:9624669db72f54d86c4b46a7064518bd9bf79d8c61a4c31befa9923489f328af` and all 49 pinned add-ons. It names the configuration command `python -I scripts/zap/zap_check.py config` and records ordinary HTTP requests using curl from the isolated runner. The credentials and captured response bodies are omitted here.

## Evidence still needed

| Source issue | Material required before the report can be completed |
|---|---|
| [#131](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/131) | Dated authenticated baseline report, revision, runtime and add-on inventory, exit status, and coverage summary. |
| [#132](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/132) | Paired report artifacts, comparable coverage, safe finding summaries, and evidence for each before/after result. |
| [#133](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/133) | Sanitized run identifier, WAF enforcement decision, any matching Suricata/Wazuh events, timestamps, and explicit gaps. |
| [#135](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/135) | Teammate review after the linked artifacts are available. |
