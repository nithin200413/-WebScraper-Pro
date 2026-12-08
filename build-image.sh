#!/usr/bin/env bash
set -eu

cd "$(dirname "$0")"

docker build -t webscraper-pro:latest .
docker image ls webscraper-pro
docker compose -p webscraper-pro up -d --no-build --wait
docker compose -p webscraper-pro ps
app_address=$(docker compose -p webscraper-pro port webscraper 8080)
printf 'WebScraper Pro is available at http://%s/\n' "$app_address"
