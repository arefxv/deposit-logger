# Deployment Guide

This guide will walk you through deploying the DepositLogger contract to various networks.

## Prerequisites

Install Foundry:
```bash
curl -L https://foundry.paradigm.xyz | bash
foundryup
```


## Network Configurations

### Ethereum Mainnet
- Chain ID: 1
- RPC: Use Alchemy, Infura, or your preferred provider
- Gas: Monitor gas prices on etherscan.io

### Sepolia Testnet (Recommended for testing)
- Chain ID: 11155111
- RPC: https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY
- Faucet: https://sepoliafaucet.com/

### Goerli Testnet
- Chain ID: 5
- RPC: https://eth-goerli.g.alchemy.com/v2/YOUR_API_KEY
- Faucet: https://goerlifaucet.com/

### Polygon
- Chain ID: 137
- RPC: https://polygon-mainnet.g.alchemy.com/v2/YOUR_API_KEY

### Arbitrum
- Chain ID: 42161
- RPC: https://arb-mainnet.g.alchemy.com/v2/YOUR_API_KEY

### Optimism
- Chain ID: 10
- RPC: https://opt-mainnet.g.alchemy.com/v2/YOUR_API_KEY

## Deployment Steps

### 1. Local Deployment (Testing)

Start Anvil (local testnet):
```bash
anvil
```

In a new terminal, deploy:
```bash
forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast
```

### 2. Testnet Deployment (Sepolia)

```bash
forge script script/Deploy.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY \
  -vvvv
```

### 3. Mainnet Deployment

⚠️ **IMPORTANT**: Double-check everything before mainnet deployment!

```bash
# Dry run first (simulation)
forge script script/Deploy.s.sol \
  --rpc-url $MAINNET_RPC_URL \
  -vvvv

# Actual deployment
forge script script/Deploy.s.sol \
  --rpc-url $MAINNET_RPC_URL \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY \
  -vvvv
```

### 4. Deploy with Authorized Caller

If you already know the address of your main contract:

```bash
# Set AUTHORIZED_CALLER in .env file first
forge script script/DeployAndSetup.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  -vvvv
```

## Post-Deployment

### 1. Verify Contract (if not done automatically)

```bash
forge verify-contract \
  --chain-id 11155111 \
  --compiler-version v0.8.20 \
  CONTRACT_ADDRESS \
  src/DepositLogger.sol:DepositLogger \
  --etherscan-api-key $ETHERSCAN_API_KEY
```

### 2. Set Authorized Caller

If you didn't set it during deployment:

```bash
cast send CONTRACT_ADDRESS \
  "setAuthorizedCaller(address)" \
  AUTHORIZED_CALLER_ADDRESS \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

### 3. Verify Setup

```bash
# Check owner
cast call CONTRACT_ADDRESS "owner()" --rpc-url $SEPOLIA_RPC_URL

# Check authorized caller
cast call CONTRACT_ADDRESS "authorizedCaller()" --rpc-url $SEPOLIA_RPC_URL
```

## Gas Optimization Tips

1. Deploy during low gas periods (weekends, late nights UTC)
2. Set reasonable gas price:
```bash
forge script script/Deploy.s.sol \
  --rpc-url $MAINNET_RPC_URL \
  --broadcast \
  --gas-price 20000000000 \
  --legacy
```

3. Use gas estimation:
```bash
forge script script/Deploy.s.sol \
  --rpc-url $MAINNET_RPC_URL \
  --gas-estimate-multiplier 120
```

## Troubleshooting

### "Nonce too low" error
Clear pending transactions or wait for them to complete.

### "Insufficient funds" error
Ensure your wallet has enough ETH for deployment + gas.

### Verification fails
- Check if contract is already verified
- Ensure correct compiler version in foundry.toml
- Verify etherscan API key is correct

### "Replacement transaction underpriced"
Increase gas price or wait for pending transaction to complete.

## Security Checklist

Before mainnet deployment:

- [ ] All tests passing
- [ ] Code audited (for production use)
- [ ] Private key secured (use hardware wallet for production)
- [ ] Correct network selected
- [ ] Environment variables verified
- [ ] Sufficient gas/ETH in deployer wallet
- [ ] Deployment script reviewed
- [ ] Post-deployment actions planned

## Estimated Gas Costs

| Network | Deployment Cost (ETH) | Gas Price | Total Cost |
|---------|----------------------|-----------|------------|
| Mainnet | ~0.005 - 0.02 | 20-100 gwei | $10-$50 |
| Sepolia | 0 (testnet) | - | Free |
| Polygon | ~0.01 MATIC | - | <$0.01 |
| Arbitrum | ~0.0001 ETH | - | <$1 |
| Optimism | ~0.0001 ETH | - | <$1 |

*Costs are approximate and vary with network congestion*

## Support

If you encounter issues:
1. Check Foundry documentation: https://book.getfoundry.sh/
2. Review error messages carefully
3. Search existing GitHub issues
4. Create a new issue with full error logs