#!/bin/bash
# Celestia consensus node install script (mainnet)
# Tested on Ubuntu 22.04 / 24.04

set -e

APP_VERSION="${1:-v9.0.4}"
CHAIN_ID="celestia"
MONIKER="${MONIKER:-my-node}"

echo "==> Installing dependencies"
sudo apt update && sudo apt install -y curl git build-essential jq lz4

echo "==> Installing Go 1.23"
GO_VERSION="1.23.4"
if ! command -v go &>/dev/null || [[ "$(go version)" != *"$GO_VERSION"* ]]; then
  wget -q "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz"
  sudo rm -rf /usr/local/go
  sudo tar -C /usr/local -xzf "go${GO_VERSION}.linux-amd64.tar.gz"
  rm "go${GO_VERSION}.linux-amd64.tar.gz"
fi
export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin
echo 'export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin' >> ~/.bashrc

echo "==> Building celestia-app $APP_VERSION"
cd $HOME
git clone https://github.com/celestiaorg/celestia-app.git 2>/dev/null || true
cd celestia-app
git fetch --all --tags
git checkout "tags/$APP_VERSION" -b "$APP_VERSION" 2>/dev/null || git checkout "$APP_VERSION"
make install
echo "celestia-appd version: $(celestia-appd version)"

echo "==> Initializing node"
celestia-appd init "$MONIKER" --chain-id "$CHAIN_ID"

echo "==> Downloading genesis"
wget -qO $HOME/.celestia-app/config/genesis.json \
  https://snapshots.axionis.space/celestia/genesis.json

echo "==> Setting seeds and peers"
SEEDS="e6116822e1a5e283d8a85d3ec38f4d232274f571@consensus-full-seed-1.celestia-bootstrap.net:26656,cf7ac8b19ff56a9d47c75571c4f9e7e0250f5e44@consensus-full-seed-2.celestia-bootstrap.net:26656"
sed -i "s/^seeds *=.*/seeds = \"$SEEDS\"/" $HOME/.celestia-app/config/config.toml

echo "==> Setting minimum gas price"
sed -i 's/^minimum-gas-prices *=.*/minimum-gas-prices = "0.002utia"/' $HOME/.celestia-app/config/app.toml

echo "==> Done. Next steps:"
echo "  1. (Optional) Apply a snapshot for fast sync"
echo "  2. Create a systemd service"
echo "  3. Start: celestia-appd start"
