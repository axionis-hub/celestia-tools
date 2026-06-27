#!/bin/bash
# Upgrade celestia-appd to a new version
# Usage: ./upgrade.sh v9.0.4

set -e

NEW_VERSION="${1:?Usage: ./upgrade.sh <version>}"
SERVICE_NAME="${2:-celestia-appd}"

echo "==> Current version: $(celestia-appd version)"
echo "==> Upgrading to: $NEW_VERSION"

echo "==> Stopping $SERVICE_NAME"
sudo systemctl stop "$SERVICE_NAME"

echo "==> Building new version"
cd $HOME/celestia-app
git fetch --all --tags
git checkout "tags/$NEW_VERSION" -b "$NEW_VERSION" 2>/dev/null || git checkout "$NEW_VERSION"
make install

echo "==> New version: $(celestia-appd version)"

echo "==> Starting $SERVICE_NAME"
sudo systemctl start "$SERVICE_NAME"
sleep 3
sudo systemctl status "$SERVICE_NAME" --no-pager -l

echo "==> Upgrade complete"
