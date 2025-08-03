# BMN Token Deployment Scripts

This directory contains deployment scripts for the BMN Token contract using CREATE2 for deterministic cross-chain addresses.

## Scripts

### Deploy.s.sol
Main deployment script that:
- Deploys BMN Token using CREATE2 Factory for deterministic addresses
- Transfers 1M tokens each to Alice and Bob
- Handles contract verification
- Supports multiple chains (Base, Etherlink)

### DeployAdvanced.s.sol
Advanced deployment script with enhanced features:
- Multi-chain deployment support
- Deployment result tracking
- Gas usage reporting
- Fork-based testing capability

### deploy.sh
Bash helper script that:
- Validates environment configuration
- Builds contracts
- Executes deployment with verification
- Provides colored output and error handling

## Setup

1. Copy `.env.example` to `.env`:
```bash
cp .env.example .env
```

2. Configure the required environment variables:
- `DEPLOYER_PRIVATE_KEY`: Private key of the deployer account
- `BASE_RPC_URL`: RPC URL for Base mainnet
- `ETHERLINK_RPC_URL`: RPC URL for Etherlink mainnet
- `BASESCAN_API_KEY`: API key for Base contract verification
- `ETHERLINK_API_KEY`: API key for Etherlink contract verification

3. Ensure the deployer account has sufficient ETH on target chains for:
- Contract deployment gas costs
- Token transfer gas costs

## Usage

### Quick Deployment
```bash
./script/deploy.sh
```

### Manual Deployment
```bash
# Deploy to Base only
forge script script/Deploy.s.sol:DeployBMNToken --rpc-url $BASE_RPC_URL --broadcast --verify

# Deploy without verification
forge script script/Deploy.s.sol:DeployBMNToken --rpc-url $BASE_RPC_URL --broadcast

# Dry run (no broadcast)
forge script script/Deploy.s.sol:DeployBMNToken --rpc-url $BASE_RPC_URL
```

### Advanced Deployment
```bash
# Run advanced deployment
forge script script/DeployAdvanced.s.sol:DeployBMNTokenAdvanced --rpc-url $BASE_RPC_URL --broadcast

# Verify configuration only
forge script script/DeployAdvanced.s.sol:DeployBMNTokenAdvanced --sig "verify()" --rpc-url $BASE_RPC_URL
```

### Compute Deployment Address
```bash
# Get the deterministic address without deploying
forge script script/Deploy.s.sol:DeployBMNToken --sig "computeDeploymentAddress()" --rpc-url $BASE_RPC_URL
```

## Deployment Details

### CREATE2 Factory
- Factory Address: `0x4e59b44847b379578588920cA78FbF26c0B4956C`
- Canonical CREATE2 factory deployed on most EVM chains
- Enables deterministic contract addresses across chains

### Token Distribution
After deployment, the script automatically transfers:
- 1,000,000 BMN to Alice: `0x240E2588e35FB9D3D60B283B45108a49972FFFd8`
- 1,000,000 BMN to Bob: `0xfdF1dDeB176BEA06c7430166e67E615bC312b7B5`

### Deterministic Deployment
The token deploys to the same address on all chains:
- **Salt**: `keccak256("BMNToken-v1.0.0")`
- **Address**: `0x8287CD2aC7E227D9D927F998EB600a0683a832A1`
- Address determined by: factory, salt, deployer, and bytecode

## Troubleshooting

### "Insufficient balance for transfers"
The contract mints all 10M tokens to the deployer in the constructor. Verify the deployer address is correct.

### "Contract already deployed"
The script detects existing deployments and skips to token transfers if the contract is already deployed.

### Verification fails
- Verify API keys are correctly configured in `.env`
- Ensure the block explorer supports the target network
- Wait a few minutes after deployment before attempting verification

### Gas estimation errors
- Verify RPC endpoint connectivity
- Confirm deployer account has sufficient ETH
- Consider increasing gas limits if transactions fail

## Security Notes

1. **Never commit `.env` file** - Contains sensitive private keys
2. **Use dedicated deployer account** - Separate from main wallet
3. **Test on testnets first** - Validate before mainnet deployment
4. **Verify factory addresses** - Confirm CREATE2 Factory is deployed on target chains
5. **Double-check recipient addresses** - Ensure Alice and Bob addresses are correct