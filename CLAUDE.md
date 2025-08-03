# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Foundry-based EVM/Solidity smart contract project. The project is currently in its initial setup phase and needs proper initialization.

## Development Commands

### Initial Setup
```bash
# Initialize Foundry project structure (if not already done)
forge init --no-commit

# Install dependencies
forge install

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
- `src/` - Smart contracts
- `test/` - Test files (unit, fuzz, invariant tests)
- `script/` - Deployment and interaction scripts
- `lib/` - Git submodule dependencies (forge-std)
- `dependencies/` - Vendored dependencies:
  - **solmate-6.8.0**: Gas-optimized Solidity building blocks (ERC20, ERC721, auth patterns)
  - **CREATE3 Factory**: For deterministic cross-chain deployments

### Key Dependencies
1. **Forge Standard Library** (`lib/forge-std`): Testing framework and utilities
2. **Solmate**: Modern, gas-efficient implementations of common patterns
3. **CREATE3 Factory**: Enables same-address deployments across multiple chains

### Foundry Configuration
The project needs a `foundry.toml` file in the root directory. Key configuration includes:
- Solidity version and optimizer settings
- Test configuration (fuzz runs, invariant settings)
- RPC endpoints and API keys for deployments
- Remappings for imports

### Testing Strategy
Follow the Foundry testing conventions detailed in `foundery.md`:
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

1. Create contracts in `src/` directory
2. Write comprehensive tests in `test/`
3. Create deployment scripts in `script/`
4. Configure `foundry.toml` for project needs
5. Use environment variables for sensitive data (private keys, RPC URLs)
6. Deploy using forge scripts with verification

## Next Steps

Since this is a new project, the following structure should be created:
1. Initialize with `forge init --no-commit` if not done
2. Create `foundry.toml` configuration
3. Set up `src/`, `test/`, and `script/` directories
4. Configure remappings for the vendored dependencies