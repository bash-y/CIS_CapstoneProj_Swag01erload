# Clean-checkout startup check • 2026-11-28

Issue #106. Tested the lab-mode candidate from PR #162 at `b5736e047505fbb948002e1868d7827f4a9f4901` in a separate Windows checkout. `git status --porcelain` returned no changes. Docker Desktop used the desktop-linux context. Engine 29.8.2 responded and Compose reported v5.6.0.

## Configuration passed

From the clean checkout, `docker compose -f docker/docker-compose.yml config --services` returned nine default services: dvwa, firewall, kali, suricata, waf, wazuh, workstation, business-server and dashboard. Setting LAB_MODE separately to baseline and defended and reading services.firewall.environment.LAB_MODE from `docker compose -f docker/docker-compose.yml config --format json` returned the corresponding value in each case.

## Live startup blocked on this engine

The running swagpc-dvwa container already owned 127.0.0.1:8080. A stopped container also held the swagpc-kali name. Docker network inspection showed cafe-validation-guest already allocated 192.168.10.0/24 and cafe-validation-business already allocated 192.168.20.0/24. The candidate requests both subnets, fixed container names and the same DVWA port. Changing only the Compose project name cannot isolate this checkout.

No existing container, network or volume was changed. Startup, service health, employee-to-portal connectivity and mode persistence after restart remain untested in this run.

## Independent reproduction still required

Use a separate Docker engine with both subnets, the documented ports and fixed container names available. Follow wiki/Lab-Modes.md **at the tested revision**. Record the teammate, commit, engine resources and versions, startup output and service health in each mode. Check an ordinary employee request to the business portal. Compare the configured and live firewall modes before and after restarting the test router. For a temporary shutdown use Compose stop and start with the same project and mode. Preserve volumes throughout.
