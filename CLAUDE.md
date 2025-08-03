# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Foundry-based EVM/Solidity smart contract project for the BMN (Bridge Me Not) token. The project implements an ERC20 token with CREATE2 deployment for deterministic cross-chain addresses.

## Development Commands

### Project Setup
```bash
# Build contracts
forge build

# Run tests
forge test

# Run tests with gas reporting
forge test --gas-report

# Run specific test
forge test --match-test <TestName>

# Run tests with verbosity for debugging
forge test -vvv
```

### Linting and Formatting
```bash
# Format Solidity code
forge fmt

# Check formatting without making changes
forge fmt --check

# Lint code for security and style issues
forge lint
```

### Testing Commands
```bash
# Run unit tests
forge test

# Run fuzz tests with custom runs
forge test --fuzz-runs 10000

# Run invariant tests
forge test --match-test invariant

# Generate coverage report
forge coverage

# Run fork tests
forge test --fork-url <RPC_URL>
```

### Deployment
```bash
# Deploy contracts
forge script script/Deploy.s.sol --broadcast --verify

# Deploy to specific network
forge script script/Deploy.s.sol --rpc-url <NETWORK> --broadcast --verify
```

## Architecture Overview

### Project Structure
The project follows standard Foundry conventions:
- `src/` - Smart contracts (BMNToken.sol)
- `test/` - Test files (unit, fuzz, invariant tests)
- `script/` - Deployment and interaction scripts
- `lib/` - Git submodule dependencies (forge-std)
- `dependencies/` - Vendored dependencies:
  - **solmate-6.8.0**: Gas-optimized Solidity building blocks (ERC20, Owned patterns)
  - **create2-helpers-0.5.0**: Utilities for CREATE2 deployments

### Key Dependencies
1. **Forge Standard Library** (`lib/forge-std`): Testing framework and utilities
2. **Solmate**: Gas-efficient ERC20 and Owned implementations
3. **CREATE2 Helpers**: Utilities for deterministic cross-chain deployments

### Foundry Configuration
The project uses `foundry.toml` configuration including:
- Solidity version 0.8.25 with optimizer enabled
- Test configuration for comprehensive testing
- RPC endpoints for Base and Etherlink networks
- API keys for contract verification
- Remappings for dependency imports

### Testing Strategy
Follow Foundry testing conventions:
- Unit tests: `test_FunctionName_Condition`
- Revert tests: `test_RevertWhen_Condition`
- Fuzz tests: `testFuzz_FunctionName`
- Invariant tests: `invariant_PropertyName`

### Security Considerations
- Always run `forge lint` before committing
- Implement reentrancy guards where needed
- Follow CEI (Checks-Effects-Interactions) pattern
- Use proper access controls (Owned, Auth patterns from solmate)

## Development Workflow

1. Write comprehensive tests in `test/` directory
2. Create deployment scripts in `script/` directory
3. Configure environment variables for sensitive data
4. Deploy using forge scripts with verification
5. Verify contracts on block explorers

## BMN Token Details

- **Token Name**: Bridge Me Not (BMN)
- **Contract Address**: `0x8287CD2aC7E227D9D927F998EB600a0683a832A1`
- **Total Supply**: 10,000,000 BMN
- **Deployed Networks**: Base Mainnet, Etherlink Mainnet
- **Deployment Method**: CREATE2 for deterministic addresses