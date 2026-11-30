# Live Suricata to Wazuh indexing • 2026-11-29

Tested on Windows Docker Desktop with Engine 29.8.2, Compose 5.6.0, Linux containers and vm.max_map_count=262144. The disposable Compose stack was based on PR #162 at 018c14f with the changes from implementation commit 3d3b725. It used a separate project, container names, image tags, volumes, Guest 172.30.106.0/24, Business 172.30.107.0/24 and App 172.30.108.0/24. No host ports were published.

The generated CA validated the indexer and dashboard connections. The authenticated indexer cluster status was green. Before generating the events, the manager passed `wazuh-analysisd -t` and `wazuh-logcollector -t`. Analysis, collection and API processes reported running. The test used ordinary ICMP echo requests from 172.30.106.50 to 172.30.107.20 in defended mode. The router dropped the traffic and Suricata observed it on eth1.

| Layout | Suricata timestamp (UTC) | SID | Wazuh rule | Wazuh alert timestamp (UTC) | Index document ID |
| --- | --- | --- | --- | --- | --- |
| Two networks | 06:37:31.544492 | 9000002 | 86601 | 06:37:32.031 | Z_EFJqIBjzndMwsN_nl2 |
| Three networks | 06:38:41.242663 | 9000002 | 86601 | 06:38:41.951 | pVUHJqIBwhlihWHxDUAS |

The Suricata signature was `SWAGPC RECON ICMP ping sweep from Guest to Business`. The indexer and authenticated dashboard Dev Tools proxy both returned the same document from `wazuh-alerts-4.x-2026.11.29` for each layout. The proxy was queried using a filter for the SID, source and a start timestamp just before the probe. The first document was returned again by both endpoints after a Compose restart of the indexer, manager and dashboard.

For the isolated project, the dashboard query was a POST to `/api/console/proxy?path=wazuh-alerts-%2A%2F_search&method=POST` with the JSON search body and the `osd-xsrf` header. HTTP requests trusted the generated CA and used the dashboard certificate's DNS name. This run confirmed dashboard query results through the API. Browser interaction and independent 60-second timing acceptance are still to be checked in #107.

The WAF and DVWA were the two endpoints on the App bridge in the three-network run. Their App-only exchanges bypass the Suricata sensor attached to the firewall. The disposable stack was stopped with its volumes intact. The original DVWA container remained running.

## Follow-up on the installed café lab

The Windows installer test started at **23:12:40.8145987 UTC**. Six ordinary ICMP requests from the local Guest container to the business server received zero replies. Suricata and the Wazuh manager then recorded the following matching results.

| Field | Suricata sensor | Wazuh manager |
|---|---|---|
| Time on November 29, UTC | 23:12:42.108245 | 23:12:44.106000 |
| Source | 192.168.10.50 | 192.168.10.50 |
| Destination | 192.168.20.20 | 192.168.20.20 |
| Suricata signature | 9000002 | 9000002 |
| Wazuh rule | — | 86601 |

[Wazuh manager capture](us11-wazuh-manager-alert-20261129T231244Z.png)

A TLS-verified query to the indexer returned one document matching the rule IDs and test time window. An authenticated request to the dashboard Dev Tools API returned the same document, **RhGVKaIBeLMmKJKcFnWf**, with the timestamp, rule IDs and addresses shown above. Credentials stayed inside the manager container. The screenshots provide sensor and manager evidence. The API result separately establishes that the event was searchable through the dashboard.

The sensor-to-manager log timestamp difference was approximately **2.0 seconds**. This comparison measures the recorded timestamps. The independent dashboard-visibility timing remains in [#107](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/107).

### Browser verification

The presenter opened Wazuh Discover and expanded the matching alert in the browser. The [Discover screenshot](us11-wazuh-discover-alert-20261129T231244Z.png) shows Wazuh rule 86601, Suricata signature 9000002, source 192.168.10.50, destination 192.168.20.20, and the 17:12:44.106 Central alert timestamp (23:12:44.106 UTC). This confirms the recorded event could be found by a person in the dashboard. The screenshot was taken after the initial test, so it establishes browser visibility without measuring when the alert first became visible.

The displayed data.alert.action value of allowed belongs to Suricata's passive alert record. Use the router's rule and counters or the ping outcome to describe network enforcement.
