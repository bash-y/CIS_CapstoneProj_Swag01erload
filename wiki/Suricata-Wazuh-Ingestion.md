# Suricata to Wazuh event ingestion (US-11, #129)

Suricata watches the café router and writes events to `/var/log/suricata/eve.json`. The manager reads this file through the shared `suricata_logs` volume, mounted read-only on the manager. Its JSON logcollector and built-in Suricata rules convert an EVE alert into a Wazuh alert. Filebeat sends `alerts.json` records over TLS to Wazuh Indexer, and the dashboard queries the indexed alerts.

The manager's `<localfile>` entry lives in `configs/monitoring/wazuh_ossec.conf`. The opt-in Compose configuration loads that file through the Wazuh image's config initialization path. It also keeps the index and Filebeat registry in named volumes.

Follow the [indexer setup and validation guide](Wazuh-Indexer-Setup.md) to start services and generate an ordinary local probe. The [live evidence](../evidence/defense/us11-wazuh-indexing-20261129.md) records matching Suricata alerts, Wazuh alerts and dashboard query results in both café layouts. It also records successful retrieval of the same indexed document after restart.

The sensor sees traffic that traverses the router. WAF-to-DVWA traffic that stays on the private App network bypasses it. Independent timing and final acceptance remain tracked in [#107](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/107).
