#!/usr/bin/env bash
set -e

action=${1:-start}
mode=defended
if [ "$action" = start ]; then mode=${2:-defended}; fi

usage() {
    printf 'Usage: bash scripts/start-cafe-lab.sh [start [defended|baseline]|status|stop|uninstall|reset --delete-data]\n' >&2
    exit 2
}

case "$action" in
    start) [ "$#" -le 2 ] || usage ;;
    status|stop|uninstall) [ "$#" -eq 1 ] || usage ;;
    reset) [ "$#" -eq 2 ] && [ "$2" = --delete-data ] || usage ;;
    *) usage ;;
esac
case "$mode" in
    defended|baseline) ;;
    *) usage ;;
esac

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
export COMPOSE_PROJECT_NAME=swagpc-cafe
compose=(
    docker compose --project-name swagpc-cafe --env-file .cafe-wazuh/lab.env
    -f docker/docker-compose.yml
    -f docker/docker-compose.wazuh.yml
    -f docker/docker-compose.install.yml
)

if [ "$action" = start ]; then
    if ! engine=$(docker info --format '{{.OSType}}') || [ "$engine" != linux ]; then
        printf 'Start a local Docker engine with Linux containers.\n' >&2
        exit 1
    fi
    if [ ! -f .cafe-wazuh/lab.env ]; then
        if ! command -v python3 >/dev/null; then
            printf 'Python 3 is required to generate the monitoring configuration.\n' >&2
            exit 1
        fi
        python3 scripts/setup-wazuh-indexer.py
    fi
    export LAB_MODE="$mode"
    "${compose[@]}" config --quiet
    printf 'Starting the cafe lab in %s mode.\n' "$mode"
    "${compose[@]}" up -d --build
    for ((attempt = 0; attempt < 30; attempt++)); do
        if actual=$("${compose[@]}" exec -T firewall sh /scripts/firewall/firewall-init.sh status 2>/dev/null) &&
            [ "$actual" = "$mode" ]; then
            printf 'Firewall confirmed in %s mode. Check the portal and dashboard separately.\n' "$mode"
            "${compose[@]}" ps -a
            exit
        fi
        sleep 1
    done
    printf 'The firewall did not report %s mode. Inspect the firewall container logs.\n' "$mode" >&2
    exit 1
fi

if [ ! -f .cafe-wazuh/lab.env ]; then
    printf 'No monitoring configuration in this checkout. Start the lab first.\n' >&2
    exit 1
fi
case "$action" in
    stop) "${compose[@]}" stop ;;
    uninstall) "${compose[@]}" --profile '*' config --quiet && "${compose[@]}" --profile '*' down ;;
    reset) "${compose[@]}" --profile '*' config --quiet && "${compose[@]}" --profile '*' down --volumes ;;
    status) "${compose[@]}" ps -a ;;
esac
