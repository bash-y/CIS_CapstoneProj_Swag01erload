#!/usr/bin/env bash
set -e

down=(down)
if [ "$#" -eq 1 ] && [ "$1" = --delete-data ]; then
    down+=(--volumes)
elif [ "$#" -ne 0 ]; then
    printf 'Usage: bash scripts/remove-cafe-lab.sh [--delete-data]\n' >&2
    exit 2
fi

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
if [ ! -f .cafe-wazuh/lab.env ]; then
    printf 'The monitoring configuration is missing. Run this from the checkout that started the lab.\n' >&2
    exit 1
fi
export COMPOSE_PROJECT_NAME=swagpc-cafe
compose=(
    docker compose --project-name swagpc-cafe --env-file .cafe-wazuh/lab.env
    -f docker/docker-compose.yml
    -f docker/docker-compose.wazuh.yml
    -f docker/docker-compose.install.yml
    --profile '*'
)
"${compose[@]}" config --quiet
"${compose[@]}" "${down[@]}"
