# celestia-tools

Scripts and guides we use to run Celestia nodes, made public for other operators.

> **Live services page:** [axionis.space/services/mainnet/celestia](https://axionis.space/services/mainnet/celestia)

---

## Endpoints

| Service | Mainnet | Mocha testnet |
|---------|---------|---------------|
| **RPC** | `https://celestia-rpc.axionis.space:443` | `https://celestia-testnet-rpc.axionis.space:443` |
| **REST** | `https://celestia-api.axionis.space` | `https://celestia-testnet-api.axionis.space` |
| **gRPC** | `celestia-grpc.axionis.space:443` | `celestia-testnet-grpc.axionis.space:443` |
| **WSS** | `wss://celestia-rpc.axionis.space:443/websocket` | — |
| **Snapshots** | [celestia_latest.tar.lz4](https://snapshots.axionis.space/celestia/celestia_latest.tar.lz4) | — |
| **Seeds** | `12ad7c823c22...@celestia-seed.axionis.space:26656` | — |

---

## Current versions

| Network | celestia-app | celestia-node |
|---------|-------------|---------------|
| **Mainnet** | `v9.0.4` | `v0.21.6` |
| **Mocha** | `v9.0.4-mocha` | `v0.21.6` |

---

## Scripts

### Install consensus node

```bash
chmod +x install-consensus.sh
./install-consensus.sh           # defaults to v9.0.4
./install-consensus.sh v9.0.4    # or specify version
```

Installs Go, builds `celestia-appd`, initializes the node with mainnet genesis, seeds, and peers.

### Install light node

```bash
chmod +x install-light.sh
./install-light.sh mainnet    # mainnet light node
./install-light.sh mocha      # mocha testnet
```

Builds `celestia-node`, initializes and provides the start command.

### Upgrade

```bash
chmod +x upgrade.sh
./upgrade.sh v9.0.4                    # upgrade celestia-appd
./upgrade.sh v9.0.4 celestia-appd      # custom service name
```

Stops the service, builds the new version, restarts.

---

## Snapshot

Pruned snapshot refreshed daily at **04:00 UTC**.

```bash
sudo systemctl stop celestia-appd

# Backup validator state
cp $HOME/.celestia-app/data/priv_validator_state.json \
   $HOME/.celestia-app/priv_validator_state.json.backup

# Reset and apply snapshot
celestia-appd tendermint unsafe-reset-all --home $HOME/.celestia-app --keep-addr-book

curl -L https://snapshots.axionis.space/celestia/celestia_latest.tar.lz4 | \
  lz4 -dc - | tar -xf - -C $HOME/.celestia-app

# Restore validator state
mv $HOME/.celestia-app/priv_validator_state.json.backup \
   $HOME/.celestia-app/data/priv_validator_state.json

sudo systemctl restart celestia-appd
```

---

## State sync

```bash
sudo systemctl stop celestia-appd

cp $HOME/.celestia-app/data/priv_validator_state.json \
   $HOME/.celestia-app/priv_validator_state.json.backup
celestia-appd tendermint unsafe-reset-all --home $HOME/.celestia-app --keep-addr-book

SNAP_RPC="https://celestia-rpc.axionis.space:443"

LATEST_HEIGHT=$(curl -s $SNAP_RPC/block | jq -r .result.block.header.height)
BLOCK_HEIGHT=$((LATEST_HEIGHT - 2000))
TRUST_HASH=$(curl -s "$SNAP_RPC/block?height=$BLOCK_HEIGHT" | jq -r .result.block_id.hash)

sed -i \
  -e "s|^enable *=.*|enable = true|" \
  -e "s|^rpc_servers *=.*|rpc_servers = \"$SNAP_RPC,$SNAP_RPC\"|" \
  -e "s|^trust_height *=.*|trust_height = $BLOCK_HEIGHT|" \
  -e "s|^trust_hash *=.*|trust_hash = \"$TRUST_HASH\"|" \
  $HOME/.celestia-app/config/config.toml

mv $HOME/.celestia-app/priv_validator_state.json.backup \
   $HOME/.celestia-app/data/priv_validator_state.json
sudo systemctl restart celestia-appd
```

---

## Live peers

```bash
PEERS="$(curl -sL https://files.axionis.space/celestia/peers.txt)"
sed -i.bak -e "s|^persistent_peers *=.*|persistent_peers = \"$PEERS\"|" \
  $HOME/.celestia-app/config/config.toml
sudo systemctl restart celestia-appd
```

---

## Addrbook

```bash
wget -O $HOME/.celestia-app/config/addrbook.json \
  https://files.axionis.space/celestia/addrbook.json
sudo systemctl restart celestia-appd
```

---

## Cheatsheet

See [cheatsheet.md](cheatsheet.md) for validator operations, delegation, governance, and wallet commands.

---

**Axionis** — [axionis.space](https://axionis.space) · [X](https://x.com/axionishub) · [GitHub](https://github.com/axionis-hub)
