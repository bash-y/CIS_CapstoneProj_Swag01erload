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
