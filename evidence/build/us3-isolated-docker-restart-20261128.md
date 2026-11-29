# Isolated Windows lab startup and restart • 2026-11-28

Tested PR #162 revision `b5736e047505fbb948002e1868d7827f4a9f4901` with Docker Engine 29.8.2 and Compose 5.6.0 (Linux containers, 12 CPUs, about 15.6 GiB RAM). A disposable checkout used Compose project `cafe106`, separate names and image tags, Guest `172.30.106.0/24`, Business `172.30.107.0/24`, and no published host ports. Address references were remapped in the router, portal build, Suricata and Wazuh configs, WAF template and local checks. Windows Git had checked out tracked Linux scripts with CRLF line endings. The disposable copy was restored to LF before build.

Built and started the nine services with `docker compose -p cafe106 -f docker/docker-compose.yml up -d --build`. Switched modes by setting LAB_MODE and using `up -d --force-recreate --no-deps firewall suricata`. Restarted the entire test stack with `docker compose -p cafe106 -f docker/docker-compose.yml restart` for each mode. Read the configured mode from Docker and the live mode with `sh /scripts/firewall/firewall-init.sh status` inside the router.

| Observation | Configured / live mode | Employee portal wget | Guest portal curl |
| --- | --- | --- | --- |
| Defended startup | defended / defended | exit 0 | HTTP 000, timeout (exit 28) |
| Baseline after router recreation | baseline / baseline | exit 0 | HTTP 200 (exit 0) |
| Baseline after full restart and readiness | baseline / baseline | exit 0 | HTTP 200 (exit 0) |
| Defended after full restart and readiness | defended / defended | exit 0 | HTTP 000, timeout (exit 28) |

The portal briefly refused connections immediately after full restart. Rechecks at roughly 12 seconds confirmed portal readiness. Only ordinary HTTP requests to the test portal were sent.

## Service readiness gap

Suricata repeatedly exited with code 1. The pinned image's entrypoint called `chown -R suricata:suricata /etc/suricata`, which failed for the read-only mounts `/etc/suricata/suricata.yaml` and `/etc/suricata/rules/swagpc-custom.rules`. At the final observation the other eight services were running and WAF's health check still read `starting`. Dashboard functionality and data retention across restart were not verified. The stack was stopped using Compose stop, preserving its volumes. Docker still showed the original `swagpc-dvwa` running.

This run verifies portal behavior and firewall mode persistence on the isolated configuration. Full service health and independent teammate reproduction remain open.
