# Celestia useful commands

## Node status
```bash
celestia-appd status | jq .SyncInfo
celestia-appd status | jq .NodeInfo
curl -s localhost:26657/status | jq .result.sync_info.catching_up
```

## Validator
```bash
# Create validator
celestia-appd tx staking create-validator \
  --amount 1000000utia \
  --pubkey $(celestia-appd tendermint show-validator) \
  --moniker "YOUR_MONIKER" \
  --chain-id celestia \
  --commission-rate 0.05 \
  --commission-max-rate 0.20 \
  --commission-max-change-rate 0.01 \
  --min-self-delegation 1 \
  --from wallet \
  --gas auto --gas-adjustment 1.5 --fees 5000utia

# Edit validator
celestia-appd tx staking edit-validator \
  --new-moniker "NEW_NAME" \
  --identity "KEYBASE_ID" \
  --website "https://your.site" \
  --details "Description" \
  --from wallet \
  --gas auto --gas-adjustment 1.5 --fees 5000utia

# Unjail
celestia-appd tx slashing unjail --from wallet --gas auto --gas-adjustment 1.5 --fees 5000utia
```

## Delegation
```bash
# Delegate
celestia-appd tx staking delegate <valoper> 1000000utia --from wallet --gas auto --gas-adjustment 1.5 --fees 5000utia

# Redelegate
celestia-appd tx staking redelegate <from-valoper> <to-valoper> 1000000utia --from wallet --gas auto --gas-adjustment 1.5 --fees 5000utia

# Withdraw rewards
celestia-appd tx distribution withdraw-all-rewards --from wallet --gas auto --gas-adjustment 1.5 --fees 5000utia
```

## Governance
```bash
# Vote
celestia-appd tx gov vote <proposal-id> yes --from wallet --gas auto --gas-adjustment 1.5 --fees 5000utia

# List proposals
celestia-appd query gov proposals
```

## Wallet
```bash
# Create wallet
celestia-appd keys add wallet

# Recover wallet
celestia-appd keys add wallet --recover

# Check balance
celestia-appd query bank balances $(celestia-appd keys show wallet -a)
```

## Service management
```bash
sudo systemctl restart celestia-appd
sudo systemctl stop celestia-appd
sudo journalctl -u celestia-appd -f -o cat
```

## Peers
```bash
# Get your peer ID
echo "$(celestia-appd tendermint show-node-id)@$(curl -s ifconfig.me):26656"

# Count connected peers
curl -s localhost:26657/net_info | jq '.result.n_peers'
```
