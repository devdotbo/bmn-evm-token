// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {BMNToken} from "../src/BMNToken.sol";
import {ICREATE3Factory} from "create3-factory/ICREATE3Factory.sol";

contract DeployBMNTokenAdvanced is Script {
    // CREATE3 Factory addresses by chain
    mapping(string => address) public create3Factories;
    
    // Recipient addresses
    address constant ALICE = 0x240E2588e35FB9D3D60B283B45108a49972FFFd8;
    address constant BOB = 0xfdF1dDeB176BEA06c7430166e67E615bC312b7B5;
    
    // Token amounts
    uint256 constant ALICE_AMOUNT = 1_000_000 * 10**18;
    uint256 constant BOB_AMOUNT = 1_000_000 * 10**18;
    
    // Salt for deterministic deployment
    bytes32 constant SALT = keccak256("BMNToken-v1.0.0");
    
    // Deployment results
    struct DeploymentResult {
        string chainName;
        address tokenAddress;
        bytes32 deployTxHash;
        bool aliceTransferSuccess;
        bool bobTransferSuccess;
        uint256 gasUsed;
    }
    
    DeploymentResult[] public deploymentResults;
    
    constructor() {
        // Initialize CREATE3 factory addresses
        create3Factories["mainnet"] = 0x9fBB3DF7C40Da2e5A0dE984fFE2CCB7C47cd0ABf;
        create3Factories["base"] = 0x9fBB3DF7C40Da2e5A0dE984fFE2CCB7C47cd0ABf;
        create3Factories["optimism"] = 0x9fBB3DF7C40Da2e5A0dE984fFE2CCB7C47cd0ABf;
        create3Factories["arbitrum"] = 0x9fBB3DF7C40Da2e5A0dE984fFE2CCB7C47cd0ABf;
        create3Factories["polygon"] = 0x9fBB3DF7C40Da2e5A0dE984fFE2CCB7C47cd0ABf;
        create3Factories["avalanche"] = 0x9fBB3DF7C40Da2e5A0dE984fFE2CCB7C47cd0ABf;
        create3Factories["bsc"] = 0x9fBB3DF7C40Da2e5A0dE984fFE2CCB7C47cd0ABf;
        create3Factories["gnosis"] = 0x9fBB3DF7C40Da2e5A0dE984fFE2CCB7C47cd0ABf;
        create3Factories["fantom"] = 0x9fBB3DF7C40Da2e5A0dE984fFE2CCB7C47cd0ABf;
        // Add Etherlink when factory address is known
    }
    
    function run() external {
        // Load configuration
        uint256 deployerPrivateKey = vm.envUint("DEPLOYER_PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        
        console2.log("BMNToken Multi-Chain Deployment");
        console2.log("===============================");
        console2.log("Deployer:", deployer);
        console2.log("Salt:", vm.toString(SALT));
        
        // Compute expected address
        address expectedAddress = computeExpectedAddress(deployer);
        console2.log("Expected token address (all chains):", expectedAddress);
        console2.log("");
        
        // Deploy to configured chains
        string[] memory chains = getConfiguredChains();
        
        for (uint256 i = 0; i < chains.length; i++) {
            deployToChain(deployerPrivateKey, chains[i]);
        }
        
        // Print summary
        printDeploymentSummary();
    }
    
    function deployToChain(
        uint256 deployerPrivateKey,
        string memory chainName
    ) internal {
        address deployer = vm.addr(deployerPrivateKey);
        address factoryAddress = create3Factories[chainName];
        
        if (factoryAddress == address(0)) {
            console2.log("Skipping", chainName, "- CREATE3 factory not configured");
            return;
        }
        
        console2.log("\n>>> Deploying to", chainName, "<<<");
        console2.log("Factory address:", factoryAddress);
        
        // Create fork for deployment
        string memory rpcUrl = getRpcUrl(chainName);
        if (bytes(rpcUrl).length == 0) {
            console2.log("Skipping - RPC URL not configured");
            return;
        }
        
        uint256 forkId = vm.createFork(rpcUrl);
        vm.selectFork(forkId);
        
        // Start recording gas
        uint256 gasStart = gasleft();
        
        vm.startBroadcast(deployerPrivateKey);
        
        DeploymentResult memory result;
        result.chainName = chainName;
        
        try this.deployAndTransfer(factoryAddress, deployer) returns (
            address tokenAddress,
            bool aliceSuccess,
            bool bobSuccess
        ) {
            result.tokenAddress = tokenAddress;
            result.aliceTransferSuccess = aliceSuccess;
            result.bobTransferSuccess = bobSuccess;
            result.deployTxHash = bytes32(uint256(1)); // Placeholder for actual tx hash
            result.gasUsed = gasStart - gasleft();
            
            console2.log("[OK] Deployment successful!");
            console2.log("  Token address:", tokenAddress);
            console2.log("  Gas used:", result.gasUsed);
        } catch Error(string memory reason) {
            console2.log("[FAIL] Deployment failed:", reason);
        } catch {
            console2.log("[FAIL] Deployment failed: Unknown error");
        }
        
        vm.stopBroadcast();
        
        deploymentResults.push(result);
    }
    
    function deployAndTransfer(
        address factoryAddress,
        address deployer
    ) external returns (address tokenAddress, bool aliceSuccess, bool bobSuccess) {
        ICREATE3Factory factory = ICREATE3Factory(factoryAddress);
        address expectedAddress = factory.getDeployed(deployer, SALT);
        
        // Check if already deployed
        if (expectedAddress.code.length > 0) {
            console2.log("Token already deployed at:", expectedAddress);
            tokenAddress = expectedAddress;
        } else {
            // Deploy new token
            bytes memory creationCode = abi.encodePacked(
                type(BMNToken).creationCode,
                abi.encode(deployer)
            );
            tokenAddress = factory.deploy(SALT, creationCode);
            require(tokenAddress == expectedAddress, "Address mismatch");
            console2.log("Token deployed at:", tokenAddress);
        }
        
        // Perform transfers
        BMNToken token = BMNToken(tokenAddress);
        
        uint256 balance = token.balanceOf(deployer);
        console2.log("Deployer balance:", balance / 10**18, "BMN");
        
        if (balance >= ALICE_AMOUNT + BOB_AMOUNT) {
            aliceSuccess = token.transfer(ALICE, ALICE_AMOUNT);
            bobSuccess = token.transfer(BOB, BOB_AMOUNT);
            
            console2.log("Transfers completed:");
            console2.log("  Alice:", aliceSuccess ? "[OK]" : "[FAIL]", token.balanceOf(ALICE) / 10**18, "BMN");
            console2.log("  Bob:", bobSuccess ? "[OK]" : "[FAIL]", token.balanceOf(BOB) / 10**18, "BMN");
        } else {
            console2.log("Insufficient balance for transfers");
        }
    }
    
    function computeExpectedAddress(address deployer) internal view returns (address) {
        address factory = create3Factories["mainnet"];
        return ICREATE3Factory(factory).getDeployed(deployer, SALT);
    }
    
    function getConfiguredChains() internal view returns (string[] memory) {
        string[] memory allChains = new string[](2);
        uint256 count = 0;
        
        // Check Base
        if (bytes(vm.envOr("BASE_RPC_URL", string(""))).length > 0) {
            allChains[count++] = "base";
        }
        
        // Check Etherlink
        if (bytes(vm.envOr("ETHERLINK_RPC_URL", string(""))).length > 0) {
            allChains[count++] = "etherlink";
        }
        
        // Return only configured chains
        string[] memory chains = new string[](count);
        for (uint256 i = 0; i < count; i++) {
            chains[i] = allChains[i];
        }
        
        return chains;
    }
    
    function getRpcUrl(string memory chainName) internal view returns (string memory) {
        if (keccak256(bytes(chainName)) == keccak256("base")) {
            return vm.envOr("BASE_RPC_URL", string(""));
        } else if (keccak256(bytes(chainName)) == keccak256("etherlink")) {
            return vm.envOr("ETHERLINK_RPC_URL", string(""));
        }
        return "";
    }
    
    function printDeploymentSummary() internal view {
        console2.log("\n========== DEPLOYMENT SUMMARY ==========");
        console2.log("Total chains attempted:", deploymentResults.length);
        
        uint256 successCount = 0;
        for (uint256 i = 0; i < deploymentResults.length; i++) {
            DeploymentResult memory result = deploymentResults[i];
            if (result.tokenAddress != address(0)) {
                successCount++;
                console2.log("\n", result.chainName, ":");
                console2.log("  Status: [OK] SUCCESS");
                console2.log("  Token:", result.tokenAddress);
                console2.log("  Alice transfer:", result.aliceTransferSuccess ? "[OK]" : "[FAIL]");
                console2.log("  Bob transfer:", result.bobTransferSuccess ? "[OK]" : "[FAIL]");
                console2.log("  Gas used:", result.gasUsed);
            } else {
                console2.log("\n", result.chainName, ":");
                console2.log("  Status: [FAIL] FAILED");
            }
        }
        
        console2.log("\nSuccess rate:", successCount, "/", deploymentResults.length);
        console2.log("=====================================");
    }
    
    // Utility function to verify deployment without executing
    function verify() external view {
        uint256 deployerPrivateKey = vm.envUint("DEPLOYER_PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        
        console2.log("Deployment Verification");
        console2.log("======================");
        console2.log("Deployer:", deployer);
        console2.log("Expected token address:", computeExpectedAddress(deployer));
        
        string[] memory chains = getConfiguredChains();
        console2.log("\nConfigured chains:");
        for (uint256 i = 0; i < chains.length; i++) {
            console2.log(" -", chains[i]);
        }
        
        console2.log("\nRecipients:");
        console2.log(" - Alice:", ALICE, "(1M BMN)");
        console2.log(" - Bob:", BOB, "(1M BMN)");
    }
}