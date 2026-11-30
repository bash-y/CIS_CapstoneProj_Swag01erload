# SwagPc Café teammate lab manual

**Your assignment:** Help a café employee open the private business portal. Then explain how the team limited what a guest could reach, protected the public website, and collected evidence that the defenses worked. Work in pairs if possible. One person drives while the other predicts the result. Swap roles after the first successful page load.

## 1. Get your own copy and check your tools

Use **Windows PowerShell** for the copy-and-paste blocks unless a step explicitly says otherwise. Paste one block at a time, press Enter, and compare your output with the checkpoint. Keep the same window open. The first run downloads software, so use an internet connection. Use a personal lab computer or the team's dedicated classroom machine. The exercise uses Docker Desktop's Linux engine and Git for Windows. If either is missing, use the school's approved installation process before continuing.

```powershell
git --version
docker compose version
docker version --format '{{.Server.Os}}'
docker context show
```

**Checkpoint:** You should see Git and Compose versions, then `linux`. Check in Docker Desktop that the context points to your local engine. If Docker reports a connection error, open Docker Desktop, wait until the engine is running, and repeat. A version for the Docker client alone doesn't tell you the engine is ready.

For a **new copy**, paste this in PowerShell. If you already have a project checkout, open PowerShell in that folder and skip the clone block.

```powershell
Set-Location ([Environment]::GetFolderPath('MyDocuments'))
git clone https://github.com/bash-y/CIS_CapstoneProj_Swag01erload.git SwagPc-Team-Lab
if ($LASTEXITCODE -ne 0) { throw 'Clone failed. Open the existing project folder or choose an unused folder name.' }
Set-Location SwagPc-Team-Lab
```

```powershell
git branch --show-current
git rev-parse --short HEAD
git status --short
$baseRoot = (Get-Location).Path
$lab = 'docker/docker-compose.yml'
docker compose -f $lab config --quiet
if ($LASTEXITCODE -ne 0) { throw 'Fix the configuration error above before starting.' }
docker compose -f $lab config --services
docker ps -a --filter 'name=swagpc-' --format 'table {{.Names}}\t{{.Status}}'
docker network ls --format '{{.Name}}'
```

**Checkpoint:** This route follows `main` as inspected at `e54b0e1`. Save your actual revision for your notes. A valid configuration makes the quiet check print nothing. The base file lists nine services. On a fresh engine there should be no existing café containers or networks named `guest-net` or `business-net`. The project uses fixed names. If any already exist, identify their owner before starting. Use a fresh local lab engine if you can't confirm they belong to this checkout. A different folder name alone cannot isolate two copies. An overlapping home or VPN subnet also needs a separate lab environment.

## 2. Build the first working piece

A **container** is a running copy of a packaged service. **Compose** reads the project file and connects those services for you. Start with the employee and the internal server. This small exercise works independently of the monitoring dashboard.

```powershell
docker compose -f $lab up -d --build business-server workstation
docker compose -f $lab ps -a
docker compose -f $lab logs --tail 12 workstation
```

The first command builds the business server and starts both services in the background. Wait for the workstation log to say **Employee Workstation Ready**. If it is downloading packages, give it time and rerun the last two lines. Open **http://127.0.0.1:8090/** in your browser. Look for **Business Operations**. The address beginning with `127` means this computer. Docker maps port 8090 on your computer to the web service inside the lab.

Now try the employee's path. Predict the result before you paste:

```powershell
docker compose -f $lab exec -T workstation ping -c 3 192.168.20.20
docker compose -f $lab exec -T workstation curl --noproxy '*' --max-time 5 -sS -o /dev/null -w 'Employee portal HTTP %{http_code}\n' http://192.168.20.20/
docker compose -f $lab exec -T workstation curl --noproxy '*' --max-time 5 -fsS http://192.168.20.20/
```

**Checkpoint:** Look for ping replies, HTTP **200**, and **Business Operations** in the page text. Ping shows that the server answers a network message. HTTP 200 means a web request succeeded. The page text confirms you reached the intended service. The browser check began on your laptop. These three checks began inside the employee container. That difference matters when explaining who has access.

## 3. Meet the other services

On the same dedicated engine, add the remaining base services. This starts the team's original nine-service configuration. Its router begins with open forwarding. A successful start message says Docker launched containers. Each service still needs its own check.

```powershell
docker compose -f $lab up -d --build
docker compose -f $lab ps -a
docker compose -f $lab logs --tail 15 firewall suricata
```

| Part | What the café uses it for | What to look for |
|---|---|---|
| Guest network (10) and Kali | Kali represents a guest computer. A separate network gives the router a place to enforce a boundary. | In the Compose file, find Kali's address, `192.168.10.50`. |
| Business network (20) | The employee and internal portal share this network. Employees need access even when Guest is blocked. | Find workstation `.20.25` and server `.20.20` at the end of their addresses. |
| Router and firewall | A router moves traffic between networks. Firewall rules decide which traffic may pass. The Docker router runs Alpine Linux and iptables. pfSense is the appliance in the design. | Find both addresses ending in `.254` under the firewall service. The lab uses Docker bridge networks to model the planned VLANs. |
| DVWA | An intentionally vulnerable practice website gives the team a repeatable starting point. Its database lives in the DVWA image. | Open **http://127.0.0.1:8080/** to inspect the direct local web entry. |
| Nginx, ModSecurity and OWASP CRS | Nginx receives the visitor's request and forwards it. ModSecurity inspects it. The Core Rule Set supplies patterns that inspection uses. Together these form the web application firewall (WAF). | Open **http://127.0.0.1:8081/**. A familiar login page can arrive through two different paths. |
| Suricata | The network sensor watches interfaces shared with the router and writes structured events into a file called `eve.json`. | An event can prove the sensor saw traffic. A separate result is needed to show a firewall blocked it. |
| Wazuh manager, indexer and dashboard | The manager processes events, the indexer stores searchable records, and the dashboard lets a person find them. | The inspected base file lists a manager and dashboard. The working indexer setup is a separate configuration in section 6. |

Compare two ordinary page requests from your own computer:

```powershell
curl.exe --max-time 10 -sS -o NUL -w 'Direct login HTTP %{http_code}\n' http://127.0.0.1:8080/login.php
curl.exe --max-time 10 -sS -o NUL -w 'WAF login HTTP %{http_code}\n' http://127.0.0.1:8081/login.php
```

Record the actual codes. **200** means the page was served. **302** tells a browser to go to another location. **403** means the request was refused. **000** is curl's display when it received no HTTP response. Check the error text to distinguish a timeout from a connection refusal. These laptop requests use published ports. To decide what a **guest** could reach, use a result whose source was the Guest container.

## 4. Follow one request through each defense

Open each linked record. Tell your partner **where the request started, where it was headed, who made the decision, and which line supports your answer**. The dates in these files belong to the team's earlier runs. Use them alongside your own results as dated examples.

1. **Before the network rule.** Find the login redirect in the [Guest baseline](../evidence/attack/undefended-validation-20261027T055623Z.md). It shows Guest reached the web service. A redirect doesn't establish that the guest signed in. Then use the [direct before-and-after record](../evidence/verification/segmentation-ground-truth.txt) to find the same destination and port after segmentation. The request timed out. Why does using the same destination make this comparison fair?
2. **At the router.** Open the [defended employee and guest checks](../evidence/verification/us8-verifier-20261123T012038Z.txt). Find the employee's 200, the guest timeout and the drop counter going from 16 to 19. A counter counts packets that matched a rule. Those results together show the portal stayed available to staff and where the guest traffic stopped. Internet access is marked untested because this fixture had no modeled internet link.
3. **At the website entrance.** Open the [three-network WAF results](../evidence/defense/segmented-verify-20261027T143306Z.txt). Find the ordinary lookup that returned 200, the refused requests that returned 403, and the failed direct connection. In this layout the WAF has one connection facing guests and another facing DVWA on a private App network. Keeping the direct path closed makes inspection meaningful. Sketch both connections. [Three-network configuration](../docker/docker-compose.segmented.yml)
4. **Inside the application.** SQL injection occurs when software treats supplied text as part of a database instruction. A prepared statement keeps the instruction separate from its values. Read the [application defense notes](../defense/application-security/README.md). DVWA's Low setting supported the team's external-defense comparison. Its stronger preset was a separate teaching exercise and sets a default for new sessions. Then read the [order-access exercise](../defense/application-security/broken-access-control/README.md). Signing in identifies a user. Authorization checks whether that user may read this specific order. The team used a separate small application for that exercise.
5. **On the employee computer.** Read the [workstation result](../evidence/verification/us9-endpoint-hardening.md). Routing stayed open during the comparison so the team could identify the workstation as the device that dropped traffic. Find the workstation's own rule counters. The lab employee computer runs Alpine. The [Windows agent guide](../configs/monitoring/windows-agent/README.md) covers the planned native Windows environment separately.
6. **After a policy change.** Read the [recovery result](../evidence/verification/us25-firewall-recovery-20261123T020942Z.txt). Identify a check that employee access survived and one that the previous policy was restored. A useful rollback restores what the owner had before the change, including their existing restrictions.

## 5. Explore the team's Windows security tool

The executable packages a narrow part of the team's work for the known café Docker layout. It checks which containers, networks and router it is looking at before offering a policy change. Use its inspection commands for this tour. From the repository root in PowerShell:

```powershell
& .\security-tool\build.ps1
if (-not (Test-Path .\security-tool\CafeSecurity.exe)) { throw 'Build did not produce the executable. See the tool README for the compiler command.' }
.\security-tool\CafeSecurity.exe preflight
.\security-tool\CafeSecurity.exe status
.\security-tool\CafeSecurity.exe check-target
```

**Read the output in order.** Preflight checks the project definition. Status checks whether the required services are running. The last check verifies the actual target's identity and layout. A refusal is worth recording. It can explain why a tool should avoid changing a particular machine. If PowerShell blocks the build script, the tool README gives the direct compiler command. Find the recorded apply, verify and rollback sequence and explain why the team tested an ordinary login through the WAF. [Tool guide](../security-tool/README.md) · [Recorded Windows fixture](../evidence/verification/us25-waf-live-20261122T160650Z.txt)

## 6. Trace a monitoring alert

Start with the [November 23 sensor result](../evidence/verification/us8-verifier-20261123T012038Z.txt). Find **9000002**, the ID of the Suricata rule, and the Guest and Business addresses on that line. A dropped packet can still be visible to a sensor. Follow that observation through a second, separately dated [monitoring run](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/0afa6d6edbca6336f200b1e7666e162c5583465d/evidence/defense/us11-wazuh-indexing-20261129.md). Suricata wrote an event, the Wazuh manager recognized it under rule **86601**, Filebeat carried it to the indexer, and the dashboard API could retrieve it. The same document ID was searchable after a restart. The independent, timed browser check is tracked in [#107](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/issues/107).

**Optional hands-on monitoring station.** Use a separate clean lab engine for this station. Its fixed container and network names overlap the first lab. Inspect the pinned team version in a new folder; this keeps your original checkout intact. From the original repository root in PowerShell:

```powershell
git fetch origin refs/pull/166/head
if ($LASTEXITCODE -ne 0) { throw 'Could not fetch the monitoring review branch.' }
git worktree add --detach ../SwagPc-Monitoring 0afa6d6edbca6336f200b1e7666e162c5583465d
if ($LASTEXITCODE -ne 0) { throw 'Check the folder name and revision before continuing.' }
Set-Location ../SwagPc-Monitoring
Get-Content wiki/Wazuh-Indexer-Setup.md
```

For this station, open **Git Bash** in that new folder. You need Python 3, Compose 2.24.4 or later, and a Linux engine with enough memory for the indexer's 1 GiB Java heap plus the other services. The team's guide specifies a minimum engine memory-map limit of 262144. Ask the lab administrator if the engine needs adjustment. On the clean engine, paste:

```bash
python3 scripts/setup-wazuh-indexer.py
```

If your Windows Python 3 command is named `python`, use that name in the line above. Continue only after setup succeeds. The generator creates private certificates and passwords under `.cafe-wazuh/`. Keep that directory out of screenshots and submissions.

```bash
compose=(docker compose --env-file .cafe-wazuh/lab.env -f docker/docker-compose.yml -f docker/docker-compose.wazuh.yml)
"${compose[@]}" config --quiet && "${compose[@]}" up -d --build
"${compose[@]}" ps -a
"${compose[@]}" exec wazuh /var/ossec/bin/wazuh-control status
```

Find the running manager processes. Use the pinned guide's authenticated health check for the indexer, then its dashboard sign-in instructions. The dashboard uses HTTPS and a local certificate for `wazuh.dashboard`. Work with your lab administrator on name resolution and certificate trust. In the dashboard, search the time range of **your** event for the signature, then compare its source and timestamp with the sensor record. A freshly created index will not contain the team's November record. If you have no event yet, practice reading the saved record and mark your own search pending. When finished on this station, run `"${compose[@]}" stop` in the same Git Bash window. [Pinned monitoring setup and verification](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/blob/0afa6d6edbca6336f200b1e7666e162c5583465d/wiki/Wazuh-Indexer-Setup.md)

## 7. Find the rest of the project

| Open this | Explore | Teach it back |
|---|---|---|
| [ZAP project notes](../configs/zap/README.md) | ZAP is a website testing tool. Passive analysis reviews traffic already observed. Active testing sends additional requests. Read the planned scope and reporting fields. | Why are a working runner, an observed finding, and a confirmed fix three different milestones? |
| [Defense test matrix](../wiki/Defense-Test-Matrix.md) and [evidence index](../evidence/verification/EVIDENCE-INDEX.md) | Choose one claim. Trace it to a specific run, date, source and result. | Which part can you support from that file alone? |
| [Plan](../CIS3353_Capstone_Plan.md), [project board](https://github.com/users/bash-y/projects/7) and [Wiki](https://github.com/bash-y/CIS_CapstoneProj_Swag01erload/wiki) | Follow one user story to a task, a change and its evidence. The plan explains intent; the board tracks work; the Wiki tells the project's story. | Show a teammate where to report a failed check and where to find its supporting evidence. |
| [GitHub workflows](../.github/workflows) | Read the names of the dashboard, Discord notifications, commit/issue checks and skill checks. These help the team coordinate changes. | Which automation could tell you a pull request exists? What would you still need to test in Docker? |
| [Six-minute demo cues](presentation/demo-cues.md) | Pick one build, one baseline and one defense result. Practice pointing to a specific line for each. | Can another teammate explain what changed without seeing your notes? |

## 8. Stop, resume and hand off

Back in the **original PowerShell window and base checkout**, use the same configuration you started with. If you changed folders in that window for section 6, return to the original checkout first. These commands stop the services and retain their containers and data:

```powershell
Set-Location $baseRoot
docker compose -f $lab stop
docker compose -f $lab ps -a
```

The services you stopped should show **Exited**. To resume them later, open PowerShell in the base checkout and paste:

```powershell
$lab = 'docker/docker-compose.yml'
docker compose -f $lab start
docker compose -f $lab ps -a
```

Repeat the employee HTTP check from section 2. Record what happens after restart. The base router initializes its rules at startup, so confirm the active policy before presenting a defended result.

| If you see this | Next step |
|---|---|
| Port already allocated, name already in use, or overlapping address pool | Run the inventory commands in section 1. Identify the existing project's owner. A clean engine lets you keep the other team's work intact. |
| Employee portal fails | Check `docker compose -f $lab logs --tail 30 business-server workstation`. Look for package download errors or a service that exited. Retry the employee request once both are ready. |
| WAF returns 502 | The proxy answered but could not get a usable response from its backend. Compare the two login requests in section 3 and read `docker compose -f $lab logs --tail 30 waf dvwa`. |
| Suricata repeatedly restarts or the dashboard never becomes ready | Record the service name and first relevant error. The team encountered read-only sensor configuration files and a missing indexer path on the base setup. Use the separate monitoring station for the team's fixes. |
| A previous team result differs from yours | Record your revision, source, destination, network layout and time. Compare those five details before interpreting the difference. |

**Your handoff:** Write five lines in your rehearsal notes: revision and date; services that were ready; one working employee request; one defense result with its source and evidence; one open question. Label each observation **ran today**, **read from team evidence**, or **couldn't verify**. Then have your partner explain why a working public login page, a blocked Guest connection, and a monitoring alert can all be correct at the same time.
