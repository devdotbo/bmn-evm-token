# BMN Token Deployment Information

## Contract Details
- **Token Name**: Bridge Me Not
- **Symbol**: BMN
- **Decimals**: 18
- **Total Supply**: 10,000,000 BMN
- **Contract Address**: `0x8287CD2aC7E227D9D927F998EB600a0683a832A1` (same on all chains via CREATE2)

## Deployed Networks

### Base Mainnet
- **Chain ID**: 8453
- **Contract**: `0x8287CD2aC7E227D9D927F998EB600a0683a832A1`
- **Block Explorer**: https://basescan.org/address/0x8287CD2aC7E227D9D927F998EB600a0683a832A1
- **Status**: ✅ Deployed & Verified

### Etherlink Mainnet
- **Chain ID**: 42793
- **Contract**: `0x8287CD2aC7E227D9D927F998EB600a0683a832A1`
- **Block Explorer**: https://explorer.etherlink.com/address/0x8287CD2aC7E227D9D927F998EB600a0683a832A1
- **Status**: ✅ Deployed & Verified

## Token Distribution
- **Deployer**: `0x5f29827e25dc174a6A51C99e6811Bbd7581285b0` (6M BMN remaining)
- **Alice**: `0x240E2588e35FB9D3D60B283B45108a49972FFFd8` (1M BMN on each chain)
- **Bob**: `0xfdF1dDeB176BEA06c7430166e67E615bC312b7B5` (1M BMN on each chain)

## Deployment Method
- **Factory**: CREATE2 Factory at `0x4e59b44847b379578588920cA78FbF26c0B4956C`
- **Salt**: `keccak256("BMNToken-v1.0.0")` = `0xf0d2f6a281372302f359e4a5d5b40d9e2a6e23348557493e660dcdef35ae2024`
- **Deterministic**: Yes - same address on all EVM chains

## Technical Details
- **Solidity Version**: 0.8.25
- **Framework**: Foundry
- **Dependencies**: Solmate 6.8.0 (ERC20 + Owned)
- **Deployment Date**: August 3, 2025

## Important Notes
1. The token contract uses Solmate's gas-optimized ERC20 implementation
2. Ownership can be transferred via the `transferOwnership()` function
3. No minting function - fixed supply of 10M tokens
4. CREATE2 ensures the same deployment address across all EVM chains
5. The deployer retains 6M tokens after initial distribution

## Contract Verification
Both deployments are verified and source code is available on the respective block explorers.

For detailed verification status and processes, see [VERIFICATION-STATUS.md](./VERIFICATION-STATUS.md).

## For Bridge Development
When implementing the bridge:
- Use the same contract address on both chains: `0x8287CD2aC7E227D9D927F998EB600a0683a832A1`
- Standard ERC20 interface for approvals and transfers
- Consider implementing a burn/mint or lock/unlock mechanism for the bridge