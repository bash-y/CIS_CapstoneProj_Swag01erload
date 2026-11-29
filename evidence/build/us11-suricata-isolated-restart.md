# Suricata startup and restart on Windows Docker Desktop

Tested the changes in an isolated copy based on PR #162 at b5736e0, using Docker Engine 29.8.2 and Compose 5.6.0. The copy used different names, bridge networks and volumes, with no published ports. See PR #165 for the initial failure.

- With the config and rules built into the pinned image, Suricata 8.0.8 reported Engine started. Offline configuration validation with the custom rule file loaded 11 rules with zero failures. The stock rules path produced a warning because no stock rules file was present.
- A full Compose restart initially exposed a second issue: Suricata could attempt to join the firewall network namespace while the firewall was restarting. After changing the dependency to the Compose firewall service with restart propagation, the full restart completed with Suricata running. Recreating the router and sensor in baseline and defended modes also left Suricata running.
- The Suricata log kept inode 225105 and grew from 1,959 to 19,272 bytes across restart and recreation. This confirms retention for that log in the test volume.
- WAF reported healthy before restart and returned HTTP 302 to an ordinary request. The dashboard logged a missing dashboard-key.pem. Compose also has no Wazuh Indexer service. Dashboard functionality, Wazuh data retention and delivery of Suricata alerts to Wazuh remain open under #129.
