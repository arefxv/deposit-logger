// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;


/**
 * @title DepositLogger
 * @author ArefXV
 * @notice This contract logs user deposits for both ETH and ERC20 tokens
 * @dev Tracks all deposits with token information and emits events for each deposit
 * @custom:github https://github.com/arefxv
 * @custom:github https://github.com/secudityLabs
 * //////////////////////////////////////////////////////////////////////////////////
 * /////////////check README to see HOW THE MAIN CONTRACT SHOULD CALL IT/////////////
 * //////////////////////////////////////////////////////////////////////////////////
 */

interface IERC20 {
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

contract DepositLogger {
    struct Deposit {
        address user;
        address token; 
        uint256 amount;
        uint256 timestamp;
    }
    
    address public owner;
    
    address public authorizedCaller;
    
    Deposit[] public deposits;
    
    mapping(address => uint256[]) public userDepositIndices;
    
    event DepositMade(
        address indexed user,
        address indexed token,
        uint256 amount,
        uint256 timestamp,
        uint256 depositIndex
    );
    
    event AuthorizedCallerUpdated(address indexed oldCaller, address indexed newCaller);
    
    
    modifier onlyAuthorized() {
        require(msg.sender == authorizedCaller, "Only authorized caller can execute this");
        _;
    }
    
  
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can execute this");
        _;
    }
    
    
    constructor() {
        owner = msg.sender;
    }
    
    /**
     * @notice Set the authorized caller contract address
     * @param _authorizedCaller Address of the contract allowed to write to this database
     */
    function setAuthorizedCaller(address _authorizedCaller) external onlyOwner {
        require(_authorizedCaller != address(0), "Invalid address");
        address oldCaller = authorizedCaller;
        authorizedCaller = _authorizedCaller;
        emit AuthorizedCallerUpdated(oldCaller, _authorizedCaller);
    }
    
    /**
     * @notice Log a deposit (only callable by authorized contract)
     * @param user Address of the user making the deposit
     * @param token Address of the token (address(0) for ETH)
     * @param amount Amount deposited
     */
    function logDeposit(address user, address token, uint256 amount) external onlyAuthorized {
        require(user != address(0), "Invalid user address");
        require(amount > 0, "Amount must be greater than 0");
        
        Deposit memory newDeposit = Deposit({
            user: user,
            token: token,
            amount: amount,
            timestamp: block.timestamp
        });
        
        deposits.push(newDeposit);
        uint256 depositIndex = deposits.length - 1;
        
        userDepositIndices[user].push(depositIndex);
        
        emit DepositMade(user, token, amount, block.timestamp, depositIndex);
    }
    
    
    function getUserDeposits(address user) public view returns (Deposit[] memory) {
        uint256[] memory indices = userDepositIndices[user];
        Deposit[] memory userDeposits = new Deposit[](indices.length);
        
        for (uint256 i = 0; i < indices.length; i++) {
            userDeposits[i] = deposits[indices[i]];
        }
        
        return userDeposits;
    }
    
   
    function getAllDeposits() public view returns (Deposit[] memory) {
        return deposits;
    }
    
    
    function getDepositsByToken(address tokenAddress) public view returns (Deposit[] memory) {
        uint256 count = 0;
        
        for (uint256 i = 0; i < deposits.length; i++) {
            if (deposits[i].token == tokenAddress) {
                count++;
            }
        }
        
        Deposit[] memory tokenDeposits = new Deposit[](count);
        uint256 index = 0;
        
        for (uint256 i = 0; i < deposits.length; i++) {
            if (deposits[i].token == tokenAddress) {
                tokenDeposits[index] = deposits[i];
                index++;
            }
        }
        
        return tokenDeposits;
    }
    
 
    function getTotalDeposits() public view returns (uint256) {
        return deposits.length;
    }
    
   
    function getDeposit(uint256 index) public view returns (Deposit memory) {
        require(index < deposits.length, "Invalid deposit index");
        return deposits[index];
    }
    
    
    function getUserTotalDepositedByToken(address user, address tokenAddress) public view returns (uint256) {
        uint256 total = 0;
        uint256[] memory indices = userDepositIndices[user];
        
        for (uint256 i = 0; i < indices.length; i++) {
            if (deposits[indices[i]].token == tokenAddress) {
                total += deposits[indices[i]].amount;
            }
        }
        
        return total;
    }
    
    
    function getUserDepositCount(address user) public view returns (uint256) {
        return userDepositIndices[user].length;
    }
    
   
    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "Invalid address");
        owner = newOwner;
    }
}



