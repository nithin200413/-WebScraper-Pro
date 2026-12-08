#!/bin/bash

set -e

echo "Building WebScraper Pro Docker image..."
docker build -t webscraper-pro:latest .

echo "Verifying Docker image..."
docker images webscraper-pro

echo "Starting application and MySQL..."
docker compose up -d

echo "Checking container status..."
docker compose ps

echo "Application URL: http://localhost:8080"