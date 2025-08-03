# BMN Token - Technical Reference for AI Agents

## Overview
BMN (Bridge Me Not) is an ERC20 token deployed using CREATE2 for deterministic cross-chain addresses. This document provides essential information for AI agents working with the BMN token.

## Token Details
- **Name**: Bridge Me Not
- **Symbol**: BMN
- **Decimals**: 18
- **Total Supply**: 10,000,000 BMN (10 million)
- **Contract Address**: `0x8287CD2aC7E227D9D927F998EB600a0683a832A1` (same on all chains via CREATE2)

## Deployment Information
- **Deployment Method**: CREATE2 Factory
- **CREATE2 Factory Address**: `0x4e59b44847b379578588920cA78FbF26c0B4956C`
- **Salt**: `keccak256("BMNToken-v1.0.0")` = `0xf0d2f6a281372302f359e4a5d5b40d9e2a6e23348557493e660dcdef35ae2024`
- **Deployed Chains**: Base Mainnet (Chain ID: 8453), Etherlink Mainnet (Chain ID: 42793)

## Key Addresses
- **Deployer/Owner**: `0x5f29827e25dc174a6A51C99e6811Bbd7581285b0`
- **Alice (User)**: `0x240E2588e35FB9D3D60B283B45108a49972FFFd8`
- **Bob (Resolver)**: `0xfdF1dDeB176BEA06c7430166e67E615bC312b7B5`

## Initial Token Distribution
- Alice: 1,000,000 BMN (1 million)
- Bob: 1,000,000 BMN (1 million)
- Deployer: 8,000,000 BMN (8 million)

## Contract Features
1. **Standard ERC20**: Full ERC20 compatibility (transfer, approve, transferFrom)
2. **Burnable**: Users can burn their own tokens via `burn(uint256 amount)`
3. **Burn From**: Approved addresses can burn tokens via `burnFrom(address from, uint256 amount)`
4. **Ownership**: Uses Solmate's `Owned` pattern for owner-only functions

## Technical Implementation
- **Solidity Version**: 0.8.25
- **Framework**: Foundry
- **Dependencies**: 
  - Solmate 6.8.0 (gas-optimized ERC20 implementation)
  - CREATE2 Factory (deterministic deployment)

## Working with BMN Token

### Reading Balance
```solidity
uint256 balance = BMNToken(0x8287CD2aC7E227D9D927F998EB600a0683a832A1).balanceOf(address);
```

### Transferring Tokens
```solidity
bool success = BMNToken(0x8287CD2aC7E227D9D927F998EB600a0683a832A1).transfer(recipient, amount);
```

### Approving Spending
```solidity
bool success = BMNToken(0x8287CD2aC7E227D9D927F998EB600a0683a832A1).approve(spender, amount);
```

## Environment Variables
When working with BMN token deployments, these environment variables are used:
- `DEPLOYER_PRIVATE_KEY`: Private key for deployment and transfers
- `BASE_RPC_URL`: RPC endpoint for Base mainnet
- `ETHERLINK_RPC_URL`: RPC endpoint for Etherlink mainnet
- `BASESCAN_API_KEY`: API key for Base contract verification
- `ETHERLINK_API_KEY`: API key for Etherlink contract verification

## Contract Source Location
- Main contract: `/src/BMNToken.sol`
- Deployment script: `/script/Deploy.s.sol`

## Important Notes for Agents
1. The token uses CREATE2 for deployment, ensuring the same address across all EVM chains
2. The owner can only transfer ownership, not mint new tokens (fixed supply)
3. All tokens were minted at deployment to the deployer address
4. The contract is immutable - no proxy patterns or upgradability
5. Standard 18 decimals means 1 BMN = 1e18 wei

## Verification
The contract is verified on both Base and Etherlink block explorers:
- **Base**: https://basescan.org/address/0x8287CD2aC7E227D9D927F998EB600a0683a832A1
- **Etherlink**: https://explorer.etherlink.com/address/0x8287CD2aC7E227D9D927F998EB600a0683a832A1

The constructor argument is the deployer address encoded as: `abi.encode(0x5f29827e25dc174a6A51C99e6811Bbd7581285b0)`