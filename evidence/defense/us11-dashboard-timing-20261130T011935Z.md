# Guest event visibility in Wazuh

On November 29 (Central time), a fresh event was visible through the café dashboard search API within 13.17 seconds of starting the Guest ping check. The target was 60 seconds. This measures time to the first successful poll observed in this run.

The local Compose project was swagpc-cafe. Docker inspection confirmed Guest 192.168.10.50 and business server 192.168.20.20. The authenticated dashboard query used the lab CA, filtered on manager timestamp since test start, both IPs, Suricata signature 9000002 and Wazuh rule 86601. A preflight query for fresh matching records was empty. The stopwatch started immediately before the command. Once ping returned, the test polled the dashboard with a one-second wait between empty responses.

`docker exec swagpc-cafe-kali-1 ping -c 6 -i 0.25 -W 1 192.168.20.20`

Six packets transmitted, zero replies. First matching dashboard result:

```json
{
  "Started": "2026-11-30T01:19:35.8562456+00:00",
  "Observed": "2026-11-30T01:19:49.0276635+00:00",
  "Seconds": 13.1687433,
  "Document": "QBEJKqIBeLMmKJKcUXaB",
  "ManagerTime": "2026-11-29T19:19:38.341-06:00",
  "SensorTime": "2026-11-29T19:19:37.040366-06:00",
  "Source": "192.168.10.50",
  "Destination": "192.168.20.20",
  "SID": "9000002",
  "Rule": "86601"
}
```

Prerequisites reviewed: #9 and #62 are closed. #129 records indexing and the earlier browser capture. This observation confirms the specified rule fired in the running lab. #77 tracks rule deployment, and #78 tracks endpoint agents. Both remain open. This measurement covers the network sensor path.
