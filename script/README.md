# BMNToken Deployment Scripts

This directory contains deployment scripts for the BMNToken contract using CREATE3 for deterministic cross-chain addresses.

## Scripts

### Deploy.s.sol
Main deployment script that:
- Deploys BMNToken to Base and Etherlink using CREATE3 Factory
- Transfers 1M tokens each to Alice and Bob
- Handles contract verification
- Provides clear logging of deployment process

### DeployAdvanced.s.sol
Advanced deployment script with additional features:
- Multi-chain deployment support
- Deployment result tracking
- Gas usage reporting
- Fork-based testing capability
- Verification mode

### deploy.sh
Bash helper script that:
- Checks environment configuration
- Builds contracts
- Runs deployment with verification
- Provides colored output for better readability

## Setup

1. Copy `.env.example` to `.env`:
```bash
cp .env.example .env
```

2. Fill in the required environment variables:
- `DEPLOYER_PRIVATE_KEY`: Private key of the deployer account
- `BASE_RPC_URL`: RPC URL for Base mainnet
- `BASESCAN_API_KEY`: API key for Base contract verification
- `ETHERLINK_RPC_URL`: (Optional) RPC URL for Etherlink
- `ETHERSCAN_API_KEY`: API key for Etherscan verification

3. Ensure the deployer account has sufficient ETH on target chains for:
- Contract deployment gas costs
- Token transfer gas costs
- Contract verification (if enabled)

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

### CREATE3 Factory Addresses
- Mainnet: `0x9fBB3DF7C40Da2e5A0dE984fFE2CCB7C47cd0ABf`
- Base: `0x9fBB3DF7C40Da2e5A0dE984fFE2CCB7C47cd0ABf`
- Other chains: Same address (CREATE3 Factory is deployed at the same address across chains)

### Token Distribution
After deployment, the script automatically transfers:
- 1,000,000 BMN to Alice: `0x240E2588e35FB9D3D60B283B45108a49972FFFd8`
- 1,000,000 BMN to Bob: `0xfdF1dDeB176BEA06c7430166e67E615bC312b7B5`

### Deterministic Address
The token will be deployed to the same address on all chains due to CREATE3:
- Salt: `keccak256("BMNToken-v1.0.0")`
- The final address depends on the deployer address and salt

## Troubleshooting

### "Insufficient balance for transfers"
Ensure the deployer account receives the initial 10M token supply. The contract mints all tokens to the deployer in the constructor.

### "Contract already deployed"
The script checks if a contract exists at the expected address. If it does, it skips deployment and proceeds with transfers.

### Verification fails
- Ensure your API keys are correctly set in `.env`
- Check that the network is supported by the block explorer
- Wait a few minutes after deployment before verification

### Gas estimation errors
- Ensure your RPC endpoint is working correctly
- Check that the deployer account has sufficient ETH
- Try increasing gas limits in the script if needed

## Security Notes

1. **Never commit `.env` file** - It contains private keys
2. **Use a dedicated deployer account** - Don't use your main wallet
3. **Test on testnets first** - Ensure everything works before mainnet
4. **Verify factory addresses** - Confirm CREATE3 Factory addresses for new chains
5. **Check recipient addresses** - Ensure Alice and Bob addresses are correct