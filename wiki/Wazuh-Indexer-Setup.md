# Wazuh indexing and dashboard (US-11, #129)

The opt-in Wazuh setup connects Suricata's EVE log to the Wazuh manager, Filebeat, Wazuh Indexer, and the dashboard. The three Wazuh services use version 4.9.2 to match the café lab. The indexer stays on the Business network with no published host port.

## Windows quick start for the full lab

Use a local Docker Desktop Linux engine, Compose 2.24.4 or later, and Python 3. Start from a checkout containing this guide and the launcher. The full lab reserves Guest 192.168.10.0/24 and Business 192.168.20.0/24 and publishes its browser ports on loopback. Use a dedicated Docker engine if another project already occupies those subnets, café container names, or ports. See the engine prerequisites below.

From PowerShell in the repository folder, paste:

```powershell
.\scripts\Start-CafeLab.ps1
```

This generates the local monitoring configuration on first use, starts the full lab in defended mode, checks the active firewall mode, and lists the services. Use the dashboard sign-in and indexer readiness checks below to confirm monitoring independently. The [browser-facing services](../README.md) and the employee portal can also be checked separately. Only use the explicit baseline mode in an isolated teaching lab.

```powershell
.\scripts\Start-CafeLab.ps1 -Action Status
.\scripts\Start-CafeLab.ps1 -Action Stop
```

Stop retains containers, named volumes and the generated monitoring configuration. Keep the same checkout and engine when resuming. Use -Mode defended or -Mode baseline explicitly when selecting a mode.

## macOS and Linux quick start for the full lab

Use a local Docker engine with Linux containers, Compose 2.24.4 or later, Bash and Python 3. The Guest and Business subnets and loopback ports listed above need to be available. See the engine prerequisites below.

From a terminal in the repository folder, paste:

```bash
bash scripts/start-cafe-lab.sh
```

The launcher sets up monitoring on first use, starts in defended mode, and waits for the firewall to confirm that mode. Check the employee portal and use the indexer and dashboard readiness steps below after startup.

```bash
bash scripts/start-cafe-lab.sh status
bash scripts/start-cafe-lab.sh stop
```

Stop preserves the containers, named volumes and generated monitoring configuration. To resume, run the startup command again from the same checkout. In an isolated teaching lab, choose the intentionally vulnerable baseline with bash scripts/start-cafe-lab.sh start baseline.

## Reinstall from Docker Desktop

The launchers create one Compose project named swagpc-cafe. To manually
reinstall it, stop that group in Docker Desktop, expand it, and remove its
service containers. Keep the project’s named volumes if you want to
retain Wazuh data. Removing the DVWA container discards its database in
this lab. For a clean data reset, also remove only the volumes whose names
start with swagpc-cafe_. The optional cleanup scripts below can do this
by project.

From the same checkout, run the setup command in the quick start above.
It recreates missing containers and networks, uses any retained named
volumes, and reuses the local Wazuh certificates and passwords.

## Optional cleanup scripts

Setup and cleanup are separate. Use these commands only when you want
cleanup from the terminal. The default removes the project containers
and networks while keeping named volumes. The data flag also removes
the project volumes, including stored Wazuh data.

Windows PowerShell:

```powershell
.\scripts\Remove-CafeLab.ps1
.\scripts\Remove-CafeLab.ps1 -DeleteData
```

macOS and Linux:

```bash
bash scripts/remove-cafe-lab.sh
bash scripts/remove-cafe-lab.sh --delete-data
```

Use the same local Docker engine and checkout that started the lab.
Multiple checkouts on one engine use the same project name. Older lab
projects still need separate handling if they occupy the required
subnets or ports. Cached images and generated local credentials remain
available for the next install. To create new credentials too, first
reset the project’s volumes and then start from a fresh checkout.

To check the reinstalled employee portal:

```bash
docker compose -p swagpc-cafe --env-file .cafe-wazuh/lab.env -f docker/docker-compose.yml -f docker/docker-compose.wazuh.yml -f docker/docker-compose.install.yml exec -T workstation curl -fsS http://192.168.20.20/
```

## First startup

Use a Bash terminal from the repository root with Python 3, Docker in Linux-container mode, and Compose 2.24.4 or newer. The indexer needs Linux `vm.max_map_count` of at least `262144` and its configuration allocates a 1 GiB Java heap. If the engine falls below this prerequisite, record the failure and have its administrator configure it. The generator needs access to GitHub, Docker Hub and Wazuh's certificate tooling.

```bash
python3 scripts/setup-wazuh-indexer.py
compose=(docker compose --env-file .cafe-wazuh/lab.env -f docker/docker-compose.yml -f docker/docker-compose.wazuh.yml)
"${compose[@]}" config --quiet
"${compose[@]}" up -d --build
"${compose[@]}" ps -a
```

Use `python` in place of `python3` on Windows if that is the Python 3 launcher. Append `-f docker/docker-compose.segmented.yml` to the Compose array before starting for the three-network layout. Keep the same env file and file order for subsequent commands.

The generator stages a local CA and per-service certificates, generates separate credentials for the indexer administrator, dashboard service, and manager API, and places the result in `.cafe-wazuh/`. Keep that directory private to your account, including its private keys. Check folder permissions on shared Windows hosts. Docker administrators can read container environment variables. Keep the env file and output from unfiltered Compose config or Docker inspect out of evidence. Re-running setup reuses the existing directory and credentials.

The dashboard listens on HTTPS at host loopback port 5601. Sign in as `admin` with the locally generated `CAFE_INDEXER_PASSWORD`. The generated dashboard certificate names `wazuh.dashboard`. For a browser with hostname validation, resolve that name to loopback on your workstation and trust the generated local CA. During the test, the authenticated dashboard API was reached by that DNS name from inside the Business network.

## Validate a fresh event and restart

1. Check that the manager's analysis, logcollector and API processes are running. Run `"${compose[@]}" exec wazuh /var/ossec/bin/wazuh-control status`.
2. Check the indexer from the manager over verified TLS. This command reads credentials inside the manager and prints only cluster status.
   ```bash
   "${compose[@]}" exec wazuh sh -c 'curl -fsS --cacert /etc/ssl/root-ca.pem -u "$INDEXER_USERNAME:$INDEXER_PASSWORD" "$INDEXER_URL/_cluster/health?filter_path=status"'
   ```
3. In the defended local lab, send six ordinary pings from Guest to the Business portal over the router.
   ```bash
   "${compose[@]}" exec kali ping -c 6 -i 0.25 -W 1 192.168.20.20
   "${compose[@]}" exec suricata sh -c 'grep "9000002" /var/log/suricata/eve.json | tail -1'
   ```
   Expect no ping replies in defended mode. Record the latest alert timestamp, source and signature.
4. In the dashboard use Discover or Dev Tools to search `wazuh-alerts-*` for `rule.id:86601`, `data.alert.signature_id:9000002`, and the matching source and event timestamp. Record the document ID. See the [live evidence](../evidence/defense/us11-wazuh-indexing-20261129.md) for an authenticated Dev Tools API result.
5. Run `"${compose[@]}" restart wazuh-indexer wazuh dashboard`, wait for authenticated readiness, and find the same document ID. Use `"${compose[@]}" stop` for a temporary shutdown. Keep the named volumes and local certificate directory for subsequent starts.

## Retention and capture scope

The Suricata log, Wazuh logs, manager configuration and queue, Filebeat registry, and indexed documents use named volumes. The restart test confirmed the same indexed alert remained searchable. This setup leaves periodic index pruning to the operator. If an indexer volume already exists, reusing the original credentials avoids creating a mismatch between the on-disk security index and new credentials.

Suricata shares the router's interfaces. The Guest-to-Business route was visible in both Compose layouts. In the three-network layout, WAF-to-DVWA traffic on the private App network bypasses the router sensor. Use WAF logs for that hop.

See [Suricata ingestion](Suricata-Wazuh-Ingestion.md) for the local event path. Use [#107](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/107) for independent timing acceptance.

The TLS and service paths follow the [Wazuh 4.9.2 Docker configuration](https://github.com/wazuh/wazuh-docker/tree/574c7b05c747499e6af31a1ba8a33abebee1f298/single-node).
