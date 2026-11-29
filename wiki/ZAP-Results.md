# ZAP results and evidence gaps (US-24, #135)

**Status as of November 29, 2026:** Draft. The evidence supports runner readiness and ordinary HTTP reachability in an isolated Windows Docker lab. The authenticated baseline, scan comparison, and request-to-alert correlation have no linked result artifacts. See the [sanitized evidence index](../evidence/verification/us24-zap-evidence-index.md).

## Build and baseline

The team verified ZAP 2.17.0 and all 49 pinned add-ons in a runner attached only to the simulated Guest network. It published no host ports. The report volume retained a test marker across stop and start. The runner's ordinary HTTP requests received a 302 login redirect through the WAF and directly from DVWA in baseline mode. A login redirect establishes reachability. Authenticated coverage, scanned endpoints, and scanner findings still require the baseline report from [#131](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/131).

## Defended comparison

| Path checked from the runner | Baseline | Defended | Interpretation |
|---|---|---|---|
| Ordinary request through the WAF | HTTP 302 | HTTP 302 | The WAF route could still return a login redirect. |
| Ordinary request directly to DVWA | HTTP 302 | Timeout, curl exit 28 | The direct route was unavailable in the defended fixture. The run recorded a network outcome. |

One additional readiness check used a local redirect fixture. The allowed endpoint returned 302 and the off-list destination recorded zero requests. A direct positive control reached that destination and incremented its counter. This evidence covers the readiness client. Runtime scanner navigation remains unverified. See [#130](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/130).

### Per-finding results

There are no paired scan artifacts from [#132](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/132) to substantiate endpoint-specific findings, severity, confidence, manual validation, or false-positive decisions. The team's separate [historical WAF test](../evidence/defense/segmented-verify-20261027T143306Z.txt) records an ordinary lookup returning 200 and selected harmful requests receiving 403. That test supports the WAF result in its three-network fixture. A WAF refusal establishes a proxy decision. A source-level fix needs evidence from the application. Coverage loss, failed authentication, and failed startup can all reduce observed findings. Even a completed run with zero alerts leaves untested behavior outside its coverage.

## Detection and timing

[The separate Wazuh indexing run](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/0afa6d6edbca6336f200b1e7666e162c5583465d/evidence/defense/us11-wazuh-indexing-20261129.md) recorded Suricata signature 9000002 and Wazuh rule 86601 for an independent ICMP event. Those records show that an event reached the indexer. They came from a different run, with a different source event. No ZAP request has a linked WAF decision, Suricata signature, Wazuh event identifier, or measured latency in [#133](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/133). The 60-second target has no ZAP measurement.

## Review and completion

The [defense test matrix](Defense-Test-Matrix.md), [detection mapping](Detection-Mapping.md), and [verification guide](Testing-and-Verification.md) link here for current ZAP evidence coverage. The final report and demo can cite the separate, dated WAF results for current capabilities. Once the scan and correlation artifacts exist, a teammate must check the report against them before the findings are carried into [#102](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/102) or [#108](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/108). Keep [#135](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/135) open until that review and the missing evidence are recorded.
