param([switch]$DeleteData)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$oldProject = $env:COMPOSE_PROJECT_NAME
Push-Location $root
try {
    $env:COMPOSE_PROJECT_NAME = 'swagpc-cafe'
    $compose = @(
        'compose', '--project-name', 'swagpc-cafe', '--env-file', '.cafe-wazuh/lab.env',
        '-f', 'docker/docker-compose.yml',
        '-f', 'docker/docker-compose.wazuh.yml',
        '-f', 'docker/docker-compose.install.yml',
        '--profile', '*'
    )
    if (-not (Test-Path -LiteralPath '.cafe-wazuh/lab.env')) {
        throw 'The monitoring configuration is missing. Run this from the checkout that started the lab.'
    }
    docker @compose config --quiet
    if ($LASTEXITCODE -ne 0) { throw 'Compose configuration validation failed. Nothing was removed.' }
    $down = @('down')
    if ($DeleteData) { $down += '--volumes' }
    docker @compose @down
    if ($LASTEXITCODE -ne 0) { throw 'Cleanup failed. See the Docker output above.' }
} finally {
    $env:COMPOSE_PROJECT_NAME = $oldProject
    Pop-Location
}
