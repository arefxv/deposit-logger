# Quick Commands Reference

## Testing
```bash
# Run all tests
forge test

# Run with verbosity
forge test -vvv

# Run specific test
forge test --match-test testLogDeposit

# Run with gas report
forge test --gas-report

# Generate coverage
forge coverage

# Watch mode (auto-run on changes)
forge test --watch
```

## Building
```bash
# Build contracts
forge build

# Build with sizes
forge build --sizes

# Clean and rebuild
forge clean && forge build
```

## Deployment
```bash
# Local (Anvil)
anvil  # In one terminal
forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast

# Sepolia Testnet
forge script script/Deploy.s.sol --rpc-url $SEPOLIA_RPC_URL --broadcast --verify -vvvv

# Mainnet (with dry-run first)
forge script script/Deploy.s.sol --rpc-url $MAINNET_RPC_URL -vvvv
forge script script/Deploy.s.sol --rpc-url $MAINNET_RPC_URL --broadcast --verify -vvvv
```

## Contract Interaction (using cast)
```bash
# Read functions
cast call ADDRESS "owner()" --rpc-url $RPC_URL
cast call ADDRESS "authorizedCaller()" --rpc-url $RPC_URL
cast call ADDRESS "getTotalDeposits()" --rpc-url $RPC_URL

# Write functions (requires private key)
cast send ADDRESS "setAuthorizedCaller(address)" CALLER_ADDRESS --rpc-url $RPC_URL --private-key $PRIVATE_KEY
```

## Verification
```bash
# Verify on Etherscan
forge verify-contract \
  --chain-id 1 \
  --compiler-version v0.8.20 \
  CONTRACT_ADDRESS \
  src/DepositLogger.sol:DepositLogger \
  --etherscan-api-key $ETHERSCAN_API_KEY
```

## Formatting
```bash
# Format code
forge fmt

# Check formatting
forge fmt --check
```

## Dependencies
```bash
# Install dependencies
forge install

# Update dependencies
forge update

# Install specific dependency
forge install OpenZeppelin/openzeppelin-contracts
```

## Git Commands for GitHub Push
```bash
# Initialize repository
git init
git add .
git commit -m "Initial commit: DepositLogger smart contract"

# Add remote (replace with your repo URL)
git remote add origin https://github.com/arefxv/DepositLogger.git

# Push to GitHub
git branch -M main
git push -u origin main
```