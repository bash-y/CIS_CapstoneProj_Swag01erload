#!/usr/bin/env python3
"""Generate local TLS and credentials for the optional Wazuh 4.9.2 stack."""

from pathlib import Path
import re
import secrets
import subprocess
import tempfile
from urllib.request import urlopen

UPSTREAM = (
    "https://raw.githubusercontent.com/wazuh/wazuh-docker/"
    "574c7b05c747499e6af31a1ba8a33abebee1f298/single-node/config/"
)
INDEXER_IMAGE = "wazuh/wazuh-indexer:4.9.2@sha256:654bd546b92627974ac65f97836665a387647d6a299bc4c55614620bec1b56de"
CERT_IMAGE = "wazuh/wazuh-certs-generator:0.0.2@sha256:88c4b30ad9b8320ba29f0a891761ad8000866c15c844d27b04974f5cb427c8f0"
OUTPUT = Path(__file__).resolve().parents[1] / ".cafe-wazuh"


def download(name):
    with urlopen(UPSTREAM + name, timeout=30) as response:
        return response.read().decode("utf-8")


def hash_password(password):
    command = [
        "docker", "run", "--rm", "-i", "--network", "none",
        "-e", "OPENSEARCH_JAVA_HOME=/usr/share/wazuh-indexer/jdk",
        "--entrypoint", "/bin/sh", INDEXER_IMAGE, "-c",
        'read -r password; exec /usr/share/wazuh-indexer/plugins/'
        'opensearch-security/tools/hash.sh -p "$password"',
    ]
    result = subprocess.run(command, input=(password + "\n").encode(),
                            capture_output=True, check=True)
    match = re.search(r"\$2[aby]\$\d\d\$[./A-Za-z0-9]{53}", result.stdout.decode())
    if not match:
        raise RuntimeError("Indexer password hashing produced no bcrypt hash")
    return match.group()


def main():
    if OUTPUT.exists():
        print(f"Reusing existing configuration at {OUTPUT}")
        return
    admin, dashboard, api = ("Aa1!" + secrets.token_hex(20) for _ in range(3))
    with tempfile.TemporaryDirectory(prefix=".cafe-wazuh-", dir=OUTPUT.parent) as work:
        stage = Path(work) / "config"
        stage.mkdir(mode=0o700)
        certs = stage / "certs"
        certs.mkdir()
        for source, target in {
            "certs.yml": "certs.yml",
            "wazuh_indexer/wazuh.indexer.yml": "indexer.yml",
            "wazuh_dashboard/opensearch_dashboards.yml": "dashboard.yml",
        }.items():
            (stage / target).write_text(download(source), encoding="utf-8")
        (stage / "internal_users.yml").write_text(
            "_meta:\n  type: internalusers\n  config_version: 2\n"
            f"admin:\n  hash: '{hash_password(admin)}'\n  reserved: true\n"
            "  backend_roles: [admin]\n"
            f"kibanaserver:\n  hash: '{hash_password(dashboard)}'\n  reserved: true\n",
            encoding="utf-8",
        )
        (stage / "wazuh.yml").write_text(
            "hosts:\n  - 1513629884013:\n      url: 'https://wazuh.manager'\n      port: 55000\n"
            f"      username: wazuh-wui\n      password: '{api}'\n      run_as: false\n",
            encoding="utf-8",
        )
        subprocess.run([
            "docker", "run", "--rm",
            "--mount", f"type=bind,source={certs},target=/certificates",
            "--mount", f"type=bind,source={stage / 'certs.yml'},target=/config/certs.yml,readonly",
            CERT_IMAGE,
        ], check=True)
        (stage / "lab.env").write_text(
            f"CAFE_WAZUH_DIR='{OUTPUT.as_posix()}'\n"
            f"CAFE_INDEXER_PASSWORD={admin}\nCAFE_DASHBOARD_PASSWORD={dashboard}\n"
            f"CAFE_WAZUH_API_PASSWORD={api}\n",
            encoding="utf-8",
        )
        (stage / "lab.env").chmod(0o600)
        stage.rename(OUTPUT)
    print(f"Wazuh environment file created at {OUTPUT / 'lab.env'}")


if __name__ == "__main__":
    main()
