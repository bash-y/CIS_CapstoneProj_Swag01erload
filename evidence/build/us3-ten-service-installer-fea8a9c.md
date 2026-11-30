# Ten-service installer preflight

On November 29, 2026 (Central), a fresh Windows checkout of installer revision fea8a9cb79a1a2c8556498bf831e011e673dcb1a generated a new Wazuh configuration using `python scripts/setup-wazuh-indexer.py`. The repository status was clean before and after. Neither generated credentials nor certificates are included here.

With LAB_MODE set to baseline and then defended, the installer’s Compose inputs (base, wazuh and install overlays, project swagpc-cafe and generated lab.env) rendered ten services each time. The resolved firewall mode matched both selections. The stock installer uses the same project name as the active ten-container demo. Starting this checkout on that engine could replace the demo containers and point them at a different set of certificates. No startup or restart was performed. Windows reported only Docker Desktop’s WSL distribution. Both Docker contexts address that same engine.
