// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Test} from "forge-std/Test.sol";
import {DepositLogger} from "../src/DepositLogger.sol";

contract MockERC20 {
    mapping(address => uint256) public balanceOf;
    
    function mint(address to, uint256 amount) external {
        balanceOf[to] = amount;
    }
    
    function transferFrom(address, address, uint256) external pure returns (bool) {
        return true;
    }
}

contract DepositLoggerTest is Test {
    DepositLogger public logger;
    MockERC20 public token;
    
    address public owner;
    address public authorizedContract;
    address public user1;
    address public user2;
    
    event DepositMade(
        address indexed user,
        address indexed token,
        uint256 amount,
        uint256 timestamp,
        uint256 depositIndex
    );
    
    event AuthorizedCallerUpdated(address indexed oldCaller, address indexed newCaller);
    
    function setUp() public {
        owner = address(this);
        authorizedContract = address(0x1234);
        user1 = address(0x5678);
        user2 = address(0x9ABC);
        
        logger = new DepositLogger();
        token = new MockERC20();
    }
    
    // Constructor tests
    function testConstructor() public {
        assertEq(logger.owner(), owner);
        assertEq(logger.authorizedCaller(), address(0));
    }
    
    // Authorization tests
    function testSetAuthorizedCaller() public {
        vm.expectEmit(true, true, false, false);
        emit AuthorizedCallerUpdated(address(0), authorizedContract);
        
        logger.setAuthorizedCaller(authorizedContract);
        assertEq(logger.authorizedCaller(), authorizedContract);
    }
    
    function testSetAuthorizedCallerOnlyOwner() public {
        vm.prank(user1);
        vm.expectRevert("Only owner can execute this");
        logger.setAuthorizedCaller(authorizedContract);
    }
    
    function testSetAuthorizedCallerInvalidAddress() public {
        vm.expectRevert("Invalid address");
        logger.setAuthorizedCaller(address(0));
    }
    
    // Deposit logging tests
    function testLogDeposit() public {
        logger.setAuthorizedCaller(authorizedContract);
        
        vm.prank(authorizedContract);
        vm.expectEmit(true, true, false, true);
        emit DepositMade(user1, address(0), 1 ether, block.timestamp, 0);
        
        logger.logDeposit(user1, address(0), 1 ether);
        
        assertEq(logger.getTotalDeposits(), 1);
        assertEq(logger.getUserDepositCount(user1), 1);
    }
    
    function testLogDepositOnlyAuthorized() public {
        logger.setAuthorizedCaller(authorizedContract);
        
        vm.prank(user1);
        vm.expectRevert("Only authorized caller can execute this");
        logger.logDeposit(user1, address(0), 1 ether);
    }
    
    function testLogDepositInvalidUser() public {
        logger.setAuthorizedCaller(authorizedContract);
        
        vm.prank(authorizedContract);
        vm.expectRevert("Invalid user address");
        logger.logDeposit(address(0), address(0), 1 ether);
    }
    
    function testLogDepositZeroAmount() public {
        logger.setAuthorizedCaller(authorizedContract);
        
        vm.prank(authorizedContract);
        vm.expectRevert("Amount must be greater than 0");
        logger.logDeposit(user1, address(0), 0);
    }
    
    function testLogMultipleDeposits() public {
        logger.setAuthorizedCaller(authorizedContract);
        
        vm.startPrank(authorizedContract);
        logger.logDeposit(user1, address(0), 1 ether);
        logger.logDeposit(user1, address(token), 100);
        logger.logDeposit(user2, address(0), 2 ether);
        vm.stopPrank();
        
        assertEq(logger.getTotalDeposits(), 3);
        assertEq(logger.getUserDepositCount(user1), 2);
        assertEq(logger.getUserDepositCount(user2), 1);
    }
    
    // Query tests
    function testGetUserDeposits() public {
        logger.setAuthorizedCaller(authorizedContract);
        
        vm.startPrank(authorizedContract);
        logger.logDeposit(user1, address(0), 1 ether);
        logger.logDeposit(user1, address(token), 100);
        vm.stopPrank();
        
        DepositLogger.Deposit[] memory deposits = logger.getUserDeposits(user1);
        assertEq(deposits.length, 2);
        assertEq(deposits[0].user, user1);
        assertEq(deposits[0].token, address(0));
        assertEq(deposits[0].amount, 1 ether);
        assertEq(deposits[1].token, address(token));
        assertEq(deposits[1].amount, 100);
    }
    
    function testGetAllDeposits() public {
        logger.setAuthorizedCaller(authorizedContract);
        
        vm.startPrank(authorizedContract);
        logger.logDeposit(user1, address(0), 1 ether);
        logger.logDeposit(user2, address(token), 200);
        vm.stopPrank();
        
        DepositLogger.Deposit[] memory deposits = logger.getAllDeposits();
        assertEq(deposits.length, 2);
    }
    
    function testGetDepositsByToken() public {
        logger.setAuthorizedCaller(authorizedContract);
        
        vm.startPrank(authorizedContract);
        logger.logDeposit(user1, address(0), 1 ether);
        logger.logDeposit(user2, address(0), 2 ether);
        logger.logDeposit(user1, address(token), 100);
        vm.stopPrank();
        
        DepositLogger.Deposit[] memory ethDeposits = logger.getDepositsByToken(address(0));
        assertEq(ethDeposits.length, 2);
        
        DepositLogger.Deposit[] memory tokenDeposits = logger.getDepositsByToken(address(token));
        assertEq(tokenDeposits.length, 1);
    }
    
    function testGetDeposit() public {
        logger.setAuthorizedCaller(authorizedContract);
        
        vm.prank(authorizedContract);
        logger.logDeposit(user1, address(0), 1 ether);
        
        DepositLogger.Deposit memory deposit = logger.getDeposit(0);
        assertEq(deposit.user, user1);
        assertEq(deposit.token, address(0));
        assertEq(deposit.amount, 1 ether);
    }
    
    function testGetDepositInvalidIndex() public {
        vm.expectRevert("Invalid deposit index");
        logger.getDeposit(0);
    }
    
    function testGetUserTotalDepositedByToken() public {
        logger.setAuthorizedCaller(authorizedContract);
        
        vm.startPrank(authorizedContract);
        logger.logDeposit(user1, address(0), 1 ether);
        logger.logDeposit(user1, address(0), 2 ether);
        logger.logDeposit(user1, address(token), 100);
        vm.stopPrank();
        
        uint256 totalEth = logger.getUserTotalDepositedByToken(user1, address(0));
        assertEq(totalEth, 3 ether);
        
        uint256 totalToken = logger.getUserTotalDepositedByToken(user1, address(token));
        assertEq(totalToken, 100);
    }
    
    function testGetUserDepositCount() public {
        logger.setAuthorizedCaller(authorizedContract);
        
        assertEq(logger.getUserDepositCount(user1), 0);
        
        vm.startPrank(authorizedContract);
        logger.logDeposit(user1, address(0), 1 ether);
        logger.logDeposit(user1, address(token), 100);
        vm.stopPrank();
        
        assertEq(logger.getUserDepositCount(user1), 2);
    }
    
    // Ownership tests
    function testTransferOwnership() public {
        address newOwner = address(0xDEAD);
        logger.transferOwnership(newOwner);
        assertEq(logger.owner(), newOwner);
    }
    
    function testTransferOwnershipOnlyOwner() public {
        vm.prank(user1);
        vm.expectRevert("Only owner can execute this");
        logger.transferOwnership(user1);
    }
    
    function testTransferOwnershipInvalidAddress() public {
        vm.expectRevert("Invalid address");
        logger.transferOwnership(address(0));
    }
    
    // Fuzz testing
    function testFuzzLogDeposit(address user, uint256 amount) public {
        vm.assume(user != address(0));
        vm.assume(amount > 0);
        
        logger.setAuthorizedCaller(authorizedContract);
        
        vm.prank(authorizedContract);
        logger.logDeposit(user, address(0), amount);
        
        assertEq(logger.getTotalDeposits(), 1);
        assertEq(logger.getUserDepositCount(user), 1);
    }
    
    function testFuzzMultipleDeposits(uint8 depositCount) public {
        vm.assume(depositCount > 0 && depositCount < 50);
        
        logger.setAuthorizedCaller(authorizedContract);
        
        vm.startPrank(authorizedContract);
        for (uint8 i = 0; i < depositCount; i++) {
            logger.logDeposit(user1, address(0), 1 ether);
        }
        vm.stopPrank();
        
        assertEq(logger.getTotalDeposits(), depositCount);
        assertEq(logger.getUserDepositCount(user1), depositCount);
    }
}
