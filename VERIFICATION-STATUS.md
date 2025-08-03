# BMN Token Verification Status

## Overview
This document tracks the verification status of the BMN Token contract across different chains.

## Contract Details
- **Token Name**: Bridge Me Not (BMN)
- **Contract Address**: `0xe666570DDa40948c6Ba9294440ffD28ab59C8325`
- **Deployment Method**: CREATE3 (deterministic across chains)
- **Compiler Version**: v0.8.25+commit.b61c2a91
- **Optimization**: Enabled (200 runs)

## Verification Status

### Base (Chain ID: 8453)
- **Status**: ✅ VERIFIED
- **Verification Date**: 2025-08-03
- **API Key Used**: Universal Etherscan API key (B2B3VF9X59E6AU82BGNBYUQ25PPPEYWSHR)
- **View Contract**: https://basescan.org/address/0xe666570DDa40948c6Ba9294440ffD28ab59C8325#code
- **Verification Method**: Automated via `forge verify-contract`

### Etherlink (Chain ID: 42793)
- **Status**: ⏳ MANUAL VERIFICATION REQUIRED
- **Explorer**: https://explorer.etherlink.com/address/0xe666570DDa40948c6Ba9294440ffD28ab59C8325
- **API Key Added**: Yes (b513a742-de2c-4248-9e7a-e16b30b3a79d)
- **API Verification Attempted**: Yes - Failed with deployment detection errors
- **Verification Method**: Manual through explorer interface required
- **Reason**: Etherlink's Blockscout instance has limited API support for Foundry verification

#### API Verification Attempt:
- **Date**: 2025-08-03
- **Result**: Failed - "Could not detect the deployment" error
- **Issue**: Incompatibility between Foundry's verification process and Etherlink's RPC/API
- **Verification materials prepared**: Yes (in `verification/etherlink/`)

#### Manual Verification Steps for Etherlink:
1. Navigate to the contract on Etherlink explorer
2. Click "Verify and Publish" in the Contract tab
3. Use the flattened source from `verification/etherlink/BMNToken_flattened.sol`
4. Constructor args: `0x0000000000000000000000005f29827e25dc174a6a51c99e6811bbd7581285b0`
5. Compiler settings: v0.8.25+commit.b61c2a91, Optimization 200 runs
6. License: MIT

## API Keys Configuration
The project uses multiple API keys for different block explorers:

### Universal Etherscan API Key
- **Key**: Stored in `.env` as `ETHERSCAN_API_KEY` and `BASESCAN_API_KEY`
- **Supported Chains**: Ethereum, Base, and most other EVM chains
- **Note**: This universal key leverages Etherscan v2 API capabilities

### Etherlink Blockscout API Key
- **Key**: Stored in `.env` as `ETHERLINK_API_KEY`
- **Purpose**: For Etherlink Blockscout verification attempts
- **Note**: API verification has compatibility issues with Foundry; manual verification recommended

## Verification Scripts
- `scripts/verify-base.sh`: Automated verification for Base chain (✅ Working)
- `scripts/verify-etherlink.sh`: Attempts API verification via Blockscout, then prepares materials for manual verification if needed