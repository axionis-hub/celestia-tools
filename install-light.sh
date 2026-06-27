#!/bin/bash
# Celestia light node install script
# Usage: ./install-light.sh [mainnet|mocha]

set -e

NETWORK="${1:-mainnet}"
NODE_VERSION="v0.21.6"

if [ "$NETWORK" = "mocha" ]; then
  CORE_IP="rpc-mocha.pops.one"
  P2P_NETWORK="mocha"
else
  CORE_IP="celestia-rpc.axionis.space"
  P2P_NETWORK="celestia"
fi

echo "==> Installing dependencies"
sudo apt update && sudo apt install -y curl git build-essential

echo "==> Installing Go 1.23"
GO_VERSION="1.23.4"
if ! command -v go &>/dev/null || [[ "$(go version)" != *"$GO_VERSION"* ]]; then
  wget -q "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz"
  sudo rm -rf /usr/local/go
  sudo tar -C /usr/local -xzf "go${GO_VERSION}.linux-amd64.tar.gz"
  rm "go${GO_VERSION}.linux-amd64.tar.gz"
fi
export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin

echo "==> Building celestia-node $NODE_VERSION"
cd $HOME
git clone https://github.com/celestiaorg/celestia-node.git 2>/dev/null || true
cd celestia-node
git fetch --all --tags
git checkout "tags/$NODE_VERSION" -b "$NODE_VERSION" 2>/dev/null || git checkout "$NODE_VERSION"
make build
make install
echo "celestia version: $(celestia version)"

echo "==> Initializing light node ($NETWORK)"
celestia light init --p2p.network "$P2P_NETWORK"

echo "==> Done. Start with:"
echo "  celestia light start --core.ip $CORE_IP --p2p.network $P2P_NETWORK"
