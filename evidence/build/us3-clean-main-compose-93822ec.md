# Clean checkout configuration check for #106

On November 29 (Central time), a fresh Windows checkout of main at 93822ec1a09ed5e4d8755edf2efab93702088559 was clean before and after validation. Docker Compose 5.6.0 successfully rendered nine services in each mode. The firewall received the expected LAB_MODE value in each configuration.

From the checkout root in PowerShell:

```powershell
foreach ($mode in 'baseline', 'defended') {
    $env:LAB_MODE = $mode
    $config = docker compose -f docker/docker-compose.yml config --format json | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0 -or $config.services.firewall.environment.LAB_MODE -ne $mode) { throw 'Mode validation failed' }
    $config.services.psobject.Properties.Name.Count
}
```

The main checkout provides lab.sh. It lacks scripts/Start-CafeLab.ps1 and the default Compose service list lacks wazuh-indexer. The ten-service ZIP demonstration uses a different revision. Startup and restart were not attempted on the engine already hosting that installation.
