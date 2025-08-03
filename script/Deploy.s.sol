// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {BMNToken} from "../src/BMNToken.sol";
import {ICREATE3Factory} from "create3-factory/ICREATE3Factory.sol";

contract DeployBMNToken is Script {
    // CREATE3 Factory addresses
    address constant CREATE3_FACTORY_MAINNET = 0x9fBB3DF7C40Da2e5A0dE984fFE2CCB7C47cd0ABf;
    address constant CREATE3_FACTORY_BASE = 0x9fBB3DF7C40Da2e5A0dE984fFE2CCB7C47cd0ABf; // Same on Base
    
    // Recipient addresses
    address constant ALICE = 0x240E2588e35FB9D3D60B283B45108a49972FFFd8;
    address constant BOB = 0xfdF1dDeB176BEA06c7430166e67E615bC312b7B5;
    
    // Token amounts
    uint256 constant ALICE_AMOUNT = 1_000_000 * 10**18; // 1 million tokens
    uint256 constant BOB_AMOUNT = 1_000_000 * 10**18; // 1 million tokens
    
    // Salt for deterministic deployment
    bytes32 constant SALT = keccak256("BMNToken-v1.0.0");
    
    function run() external {
        // Load private key from environment
        uint256 deployerPrivateKey = vm.envUint("DEPLOYER_PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        
        console2.log("Deploying BMNToken with deployer:", deployer);
        console2.log("=========================================");
        
        // Deploy to Base
        console2.log("\nDeploying to Base...");
        deployToChain(
            deployerPrivateKey,
            "base",
            CREATE3_FACTORY_BASE
        );
        
        // Deploy to Etherlink (if RPC is available)
        if (bytes(vm.envOr("ETHERLINK_RPC_URL", string(""))).length > 0) {
            console2.log("\nDeploying to Etherlink...");
            // Note: Need to verify the CREATE3 Factory address on Etherlink
            // For now, we assume it's the same address
            deployToChain(
                deployerPrivateKey,
                "etherlink",
                CREATE3_FACTORY_MAINNET
            );
        } else {
            console2.log("\nSkipping Etherlink deployment (ETHERLINK_RPC_URL not set)");
        }
    }
    
    function deployToChain(
        uint256 deployerPrivateKey,
        string memory chainName,
        address create3Factory
    ) internal {
        address deployer = vm.addr(deployerPrivateKey);
        
        // Start broadcast
        vm.startBroadcast(deployerPrivateKey);
        
        // Get the deployment address
        ICREATE3Factory factory = ICREATE3Factory(create3Factory);
        address expectedAddress = factory.getDeployed(deployer, SALT);
        
        console2.log("Expected deployment address:", expectedAddress);
        
        // Check if already deployed
        uint256 codeSize;
        assembly {
            codeSize := extcodesize(expectedAddress)
        }
        
        if (codeSize > 0) {
            console2.log("BMNToken already deployed at:", expectedAddress);
            console2.log("Skipping deployment, proceeding with token transfers...");
            
            // Connect to existing token
            BMNToken token = BMNToken(expectedAddress);
            
            // Perform transfers
            performTokenTransfers(token, chainName);
        } else {
            // Deploy the contract using CREATE3
            bytes memory creationCode = abi.encodePacked(
                type(BMNToken).creationCode,
                abi.encode(deployer)
            );
            
            console2.log("Deploying BMNToken...");
            address deployed = factory.deploy(SALT, creationCode);
            
            require(deployed == expectedAddress, "Deployment address mismatch!");
            
            console2.log("BMNToken deployed successfully at:", deployed);
            
            // Connect to deployed token
            BMNToken token = BMNToken(deployed);
            
            // Verify deployment
            console2.log("Token name:", token.name());
            console2.log("Token symbol:", token.symbol());
            console2.log("Total supply:", token.totalSupply());
            console2.log("Owner:", token.owner());
            
            // Perform transfers
            performTokenTransfers(token, chainName);
        }
        
        vm.stopBroadcast();
        
        console2.log("\nDeployment on", chainName, "completed successfully!");
        console2.log("=========================================");
    }
    
    function performTokenTransfers(BMNToken token, string memory chainName) internal {
        console2.log("\nPerforming token transfers on", chainName, "...");
        
        // Get deployer address
        address deployer = vm.addr(vm.envUint("DEPLOYER_PRIVATE_KEY"));
        
        // Check deployer balance
        uint256 deployerBalance = token.balanceOf(deployer);
        console2.log("Deployer balance:", deployerBalance);
        
        require(
            deployerBalance >= ALICE_AMOUNT + BOB_AMOUNT,
            "Insufficient balance for transfers"
        );
        
        // Transfer to Alice
        console2.log("\nTransferring", ALICE_AMOUNT / 10**18, "BMN to Alice:", ALICE);
        bool aliceSuccess = token.transfer(ALICE, ALICE_AMOUNT);
        require(aliceSuccess, "Transfer to Alice failed");
        console2.log("Transfer to Alice successful. Balance:", token.balanceOf(ALICE));
        
        // Transfer to Bob
        console2.log("\nTransferring", BOB_AMOUNT / 10**18, "BMN to Bob:", BOB);
        bool bobSuccess = token.transfer(BOB, BOB_AMOUNT);
        require(bobSuccess, "Transfer to Bob failed");
        console2.log("Transfer to Bob successful. Balance:", token.balanceOf(BOB));
        
        // Log final deployer balance
        console2.log("\nFinal deployer balance:", token.balanceOf(deployer));
    }
    
    // Helper function to compute deployment address without deployment
    function computeDeploymentAddress() external view {
        address deployer = vm.envAddress("DEPLOYER");
        ICREATE3Factory factory = ICREATE3Factory(CREATE3_FACTORY_MAINNET);
        address expectedAddress = factory.getDeployed(deployer, SALT);
        
        console2.log("BMNToken will be deployed at:", expectedAddress);
        console2.log("(Same address on all chains)");
    }
}