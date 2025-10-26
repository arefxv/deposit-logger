# DepositLogger

A Solidity smart contract for logging and tracking user deposits of both ETH and ERC20 tokens on-chain.

## 📋 Overview

DepositLogger is a database contract designed to work alongside main deposit contracts. It provides a centralized, efficient way to track all deposits with comprehensive querying capabilities.

## ✨ Features

- **Multi-token Support**: Track both ETH and ERC20 token deposits
- **Access Control**: Owner-based authorization system for write operations
- **Comprehensive Querying**: Multiple view functions for flexible data retrieval
- **Event Logging**: Emit events for all deposits for off-chain indexing
- **User History**: Track individual user deposit history
- **Token Analytics**: Query deposits by specific token addresses

## 🏗️ Architecture

The contract uses an authorized caller pattern where:
1. The owner sets an authorized caller address (typically your main deposit contract)
2. Only the authorized caller can log deposits
3. Anyone can query the deposit data

## 📦 Installation

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)

### Setup

```bash
# Clone the repository
git clone https://github.com/arefxv/DepositLogger.git
cd DepositLogger

# Install dependencies
forge install

# Build the project
forge build
```

## 🧪 Testing

Run the test suite:

```bash
# Run all tests
forge test

# Run tests with verbosity
forge test -vvv

# Run specific test
forge test --match-test testLogDeposit

# Run tests with gas reporting
forge test --gas-report
```

## 🚀 Deployment

### Local Deployment (Anvil)

```bash
# Start local node
anvil

# Deploy (in another terminal)
forge script script/DeployDepositLogger.s.sol --rpc-url http://localhost:8545 --broadcast
```

### Testnet Deployment (Sepolia)

```bash
# Set environment variables
export PRIVATE_KEY=your_private_key # DO NOT PUT YOUR REAL PRIVATE KEY IN PLAIN TEXT
export SEPOLIA_RPC_URL=your_sepolia_rpc_url
export ETHERSCAN_API_KEY=your_etherscan_api_key

# Deploy
forge script script/DeployDepositLogger.s.sol --rpc-url $SEPOLIA_RPC_URL --broadcast --verify
```

### Mainnet Deployment

```bash
# Set environment variables
export MAINNET_RPC_URL=your_mainnet_rpc_url
export ETHERSCAN_API_KEY=your_etherscan_api_key

# Deploy
forge script script/DeployDepositLogger.s.sol --rpc-url $MAINNET_RPC_URL --broadcast --verify
```

## 💻 Usage

### Integration Example

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IDepositLogger {
    function logDeposit(address user, address token, uint256 amount) external;
}

contract MainContract {
    IDepositLogger public logger;
    
    constructor(address _loggerAddress) {
        logger = IDepositLogger(_loggerAddress);
    }
    
    // ETH Deposit
    function depositETH() public payable {
        require(msg.value > 0, "Must send ETH");
        
        // Your deposit logic here
        
        // Log to database
        logger.logDeposit(msg.sender, address(0), msg.value);
    }
    
    // ERC20 Deposit
    function depositToken(address token, uint256 amount) public {
        require(amount > 0, "Amount must be greater than 0");
        
        // Your deposit logic here (e.g., transferFrom)
        IERC20(token).transferFrom(msg.sender, address(this), amount);
        
        // Log to database
        logger.logDeposit(msg.sender, token, amount);
    }
}
```

### Post-Deployment Setup

After deploying DepositLogger:

1. Call `setAuthorizedCaller(mainContractAddress)` to authorize your main contract
2. Deploy your main contract with the DepositLogger address
3. Your main contract can now log deposits

## 📖 Contract API

### Write Functions (Authorized Only)

#### `logDeposit(address user, address token, uint256 amount)`
Logs a deposit to the database.
- `user`: Address of the depositing user
- `token`: Token address (use `address(0)` for ETH)
- `amount`: Deposit amount

### Admin Functions (Owner Only)

#### `setAuthorizedCaller(address _authorizedCaller)`
Sets the contract authorized to log deposits.

#### `transferOwnership(address newOwner)`
Transfers ownership to a new address.

### View Functions (Public)

#### `getUserDeposits(address user) → Deposit[]`
Returns all deposits made by a specific user.

#### `getAllDeposits() → Deposit[]`
Returns all deposits ever made.

#### `getDepositsByToken(address tokenAddress) → Deposit[]`
Returns all deposits for a specific token.

#### `getTotalDeposits() → uint256`
Returns the total number of deposits.

#### `getDeposit(uint256 index) → Deposit`
Returns a specific deposit by index.

#### `getUserTotalDepositedByToken(address user, address tokenAddress) → uint256`
Returns total amount deposited by a user for a specific token.

#### `getUserDepositCount(address user) → uint256`
Returns the number of deposits made by a user.

## 🔍 Struct: Deposit

```solidity
struct Deposit {
    address user;       // User who made the deposit
    address token;      // Token address (address(0) for ETH)
    uint256 amount;     // Amount deposited
    uint256 timestamp;  // Block timestamp of deposit
}
```

## 📡 Events

### `DepositMade`
```solidity
event DepositMade(
    address indexed user,
    address indexed token,
    uint256 amount,
    uint256 timestamp,
    uint256 depositIndex
);
```

### `AuthorizedCallerUpdated`
```solidity
event AuthorizedCallerUpdated(
    address indexed oldCaller,
    address indexed newCaller
);
```

## ⚠️ Security Considerations

- Only the authorized caller can log deposits (prevents unauthorized entries)
- Owner can update the authorized caller if needed
- All deposit data is immutable once logged
- Use address(0) consistently for ETH to maintain data integrity

## 🛣️ Roadmap

- [ ] Add deposit update/correction mechanism with proper authorization
- [ ] Implement pagination for large query results
- [ ] Add multi-signature support for owner operations
- [ ] Create subgraph for efficient off-chain querying

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👤 Author

**ArefXV**
- GitHub: [@arefxv](https://github.com/arefxv)
- Organization: [secudityLabs](https://github.com/secudityLabs)

## 🙏 Acknowledgments

- Built with [Foundry](https://book.getfoundry.sh/)
- Inspired by the need for efficient on-chain deposit tracking

## 📞 Support

For support, please open an issue in the GitHub repository or reach out through GitHub discussions.

---

**Note**: Always audit smart contracts before deploying to mainnet. This contract has not been formally audited.