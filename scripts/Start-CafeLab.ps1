param(
    [ValidateSet('Start', 'Status', 'Stop', 'Uninstall', 'Reset')]
    [string]$Action = 'Start',
    [ValidateSet('defended', 'baseline')]
    [string]$Mode = 'defended',
    [switch]$DeleteData
)

$ErrorActionPreference = 'Stop'
if ($Action -eq 'Reset' -and -not $DeleteData) {
    throw 'Reset deletes the swagpc-cafe Docker volumes. Add -DeleteData to confirm.'
}
if ($DeleteData -and $Action -ne 'Reset') {
    throw '-DeleteData is only valid with -Action Reset.'
}
$root = Split-Path -Parent $PSScriptRoot
$oldProject = $env:COMPOSE_PROJECT_NAME
Push-Location $root
try {
    $env:COMPOSE_PROJECT_NAME = 'swagpc-cafe'
    $compose = @(
        'compose', '--project-name', 'swagpc-cafe', '--env-file', '.cafe-wazuh/lab.env',
        '-f', 'docker/docker-compose.yml',
        '-f', 'docker/docker-compose.wazuh.yml',
        '-f', 'docker/docker-compose.install.yml'
    )
    if ($Action -eq 'Start') {
        $engine = docker info --format '{{.OSType}}'
        if ($LASTEXITCODE -ne 0 -or $engine -ne 'linux') {
            throw 'Start Docker Desktop with a local Linux-container engine.'
        }
        if (-not (Test-Path -LiteralPath '.cafe-wazuh/lab.env')) {
            $python = Get-Command py, python3, python -CommandType Application -ErrorAction SilentlyContinue |
                Select-Object -First 1
            if (-not $python) { throw 'Python 3 is required to generate the monitoring configuration.' }
            $pythonArgs = @('scripts/setup-wazuh-indexer.py')
            if ($python.Name -eq 'py.exe') { $pythonArgs = @('-3') + $pythonArgs }
            & $python.Source @pythonArgs
            if ($LASTEXITCODE -ne 0) { throw 'Monitoring setup failed. See the error above.' }
        }
        $previousMode = $env:LAB_MODE
        try {
            $env:LAB_MODE = $Mode
            docker @compose config --quiet
            if ($LASTEXITCODE -ne 0) { throw 'Compose configuration validation failed.' }
            Write-Host "Starting the café lab in $Mode mode."
            docker @compose up -d --build
            if ($LASTEXITCODE -ne 0) { throw 'Startup failed. Check Docker output for occupied ports, container names, or overlapping subnets.' }
            $confirmed = $false
            for ($attempt = 0; $attempt -lt 30; $attempt++) {
                $actual = docker @compose exec -T firewall sh /scripts/firewall/firewall-init.sh status 2>$null
                if ($LASTEXITCODE -eq 0 -and $actual -eq $Mode) {
                    $confirmed = $true
                    break
                }
                Start-Sleep -Seconds 1
            }
            if (-not $confirmed) { throw "The firewall did not report $Mode mode. Inspect the firewall container logs." }
            Write-Host "Firewall confirmed in $Mode mode. Check the service list and verify the portal and dashboard separately."
        } finally {
            $env:LAB_MODE = $previousMode
        }
    }
    if (-not (Test-Path -LiteralPath '.cafe-wazuh/lab.env')) {
        throw 'The monitoring configuration is missing. Run commands from the checkout that started this lab.'
    }
    if ($Action -in 'Uninstall', 'Reset') {
        docker @compose --profile '*' config --quiet
        if ($LASTEXITCODE -ne 0) { throw 'Compose configuration validation failed. Nothing was removed.' }
    }
    switch ($Action) {
        'Stop' { docker @compose stop }
        'Uninstall' { docker @compose --profile '*' down }
        'Reset' { docker @compose --profile '*' down --volumes }
        default { docker @compose ps -a }
    }
    if ($LASTEXITCODE -ne 0) { throw "Could not complete $Action. See the Docker output above." }
} finally {
    $env:COMPOSE_PROJECT_NAME = $oldProject
    Pop-Location
}
