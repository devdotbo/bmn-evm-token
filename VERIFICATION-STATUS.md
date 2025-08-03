# BMN Token Verification Status

## Overview
This document tracks the verification status of the BMN Token contract across different chains.

## Contract Details
- **Token Name**: Bridge Me Not (BMN)
- **Contract Address**: `0x8287CD2aC7E227D9D927F998EB600a0683a832A1`
- **Deployment Method**: CREATE2 (deterministic across chains)
- **Compiler Version**: v0.8.25+commit.b61c2a91
- **Optimization**: Enabled (200 runs)

## Verification Status

### Base (Chain ID: 8453)
- **Status**: ✅ VERIFIED
- **Verification Date**: 2025-08-03
- **API Key Used**: Universal Etherscan API key
- **View Contract**: https://basescan.org/address/0x8287CD2aC7E227D9D927F998EB600a0683a832A1#code
- **Verification Method**: Automated via `forge verify-contract`

### Etherlink (Chain ID: 42793)
- **Status**: ✅ VERIFIED
- **Verification Date**: 2025-08-03
- **Explorer**: https://explorer.etherlink.com/address/0x8287CD2aC7E227D9D927F998EB600a0683a832A1
- **Verification Method**: Manual through explorer interface

## API Keys Configuration
The project uses multiple API keys for different block explorers:

### Universal Etherscan API Key
- **Key**: Stored in `.env` as `ETHERSCAN_API_KEY` and `BASESCAN_API_KEY`
- **Supported Chains**: Ethereum, Base, and most other EVM chains
- **Note**: This universal key leverages Etherscan v2 API capabilities

### Etherlink API Key
- **Key**: Stored in `.env` as `ETHERLINK_API_KEY`
- **Purpose**: For Etherlink Blockscout verification

## Verification Scripts
- `scripts/verify-base.sh`: Automated verification for Base chain
- `scripts/verify-etherlink.sh`: Verification for Etherlink chain