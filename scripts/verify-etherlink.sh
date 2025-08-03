#!/bin/bash

# BMN Token Etherlink Chain Verification Script
# Verifies BMN token contract on Etherlink mainnet using Blockscout API

set -e

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== BMN Token Etherlink Chain Verification ===${NC}"
echo ""

# Load environment variables
if [ -f .env ]; then
    source .env
else
    echo -e "${RED}Error: .env file not found${NC}"
    exit 1
fi

# Check for Etherlink API key
if [ -z "$ETHERLINK_API_KEY" ]; then
    echo -e "${YELLOW}Warning: ETHERLINK_API_KEY not found in .env${NC}"
    echo -e "${YELLOW}Blockscout verification will proceed without API key${NC}"
    echo ""
fi

# Etherlink configuration
ETHERLINK_RPC_URL="${ETHERLINK_RPC_URL:-https://node.mainnet.etherlink.com}"
CHAIN_ID="42793"
BMN_TOKEN_ADDRESS="0xe666570DDa40948c6Ba9294440ffD28ab59C8325"
DEPLOYER_ADDRESS="0x5f29827e25dc174a6A51C99e6811Bbd7581285b0"
BLOCKSCOUT_URL="https://explorer.etherlink.com"

echo "Configuration:"
echo "  Chain: Etherlink Mainnet (${CHAIN_ID})"
echo "  Token Address: ${BMN_TOKEN_ADDRESS}"
echo "  Deployer: ${DEPLOYER_ADDRESS}"
echo "  Blockscout URL: ${BLOCKSCOUT_URL}"
if [ -n "$ETHERLINK_API_KEY" ]; then
    echo "  API Key: Configured"
fi
echo ""

# Check verification status first
echo -e "${BLUE}Checking verification status on Etherlink...${NC}"
RESPONSE=$(curl -s "${BLOCKSCOUT_URL}/api?module=contract&action=getsourcecode&address=${BMN_TOKEN_ADDRESS}")

# Check if contract is already verified
SOURCE_CODE=$(echo "$RESPONSE" | grep -o '"SourceCode":"[^"]*"' | cut -d'"' -f4)
if [ -n "$SOURCE_CODE" ] && [ "$SOURCE_CODE" != "" ] && [ "$SOURCE_CODE" != "Contract source code not verified" ]; then
    echo -e "${GREEN}✓ Contract is already verified!${NC}"
    echo ""
    echo "View on Etherlink Explorer: ${BLOCKSCOUT_URL}/address/${BMN_TOKEN_ADDRESS}#code"
    exit 0
fi

echo -e "${YELLOW}Contract not yet verified. Starting verification...${NC}"
echo ""

# Encode constructor arguments
CONSTRUCTOR_ARGS=$(cast abi-encode "constructor(address)" "${DEPLOYER_ADDRESS}")

echo "Constructor arguments encoded: ${CONSTRUCTOR_ARGS}"
echo ""

# Verify the contract using Blockscout
echo -e "${YELLOW}Verifying BMN Token contract on Etherlink...${NC}"

# Build verification command
VERIFY_CMD="forge verify-contract \\
    --chain-id ${CHAIN_ID} \\
    --rpc-url ${ETHERLINK_RPC_URL} \\
    --verifier blockscout \\
    --verifier-url ${BLOCKSCOUT_URL}/api/ \\
    ${BMN_TOKEN_ADDRESS} \\
    src/BMNToken.sol:BMNToken \\
    --constructor-args ${CONSTRUCTOR_ARGS} \\
    --compiler-version \"v0.8.25+commit.b61c2a91\" \\
    --optimizer-runs 200"

# Add API key if available
if [ -n "$ETHERLINK_API_KEY" ]; then
    VERIFY_CMD="${VERIFY_CMD} \\
    --etherscan-api-key ${ETHERLINK_API_KEY}"
fi

VERIFY_CMD="${VERIFY_CMD} \\
    --watch"

echo "Running verification command:"
echo "$VERIFY_CMD"
echo ""

# Execute the verification
eval "$VERIFY_CMD"

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}✓ BMN Token verified successfully on Etherlink!${NC}"
    echo ""
    echo "View on Etherlink Explorer: ${BLOCKSCOUT_URL}/address/${BMN_TOKEN_ADDRESS}#code"
else
    echo ""
    echo -e "${RED}✗ Verification failed${NC}"
    echo ""
    echo "Troubleshooting tips:"
    echo "1. Ensure the compiler version matches exactly (v0.8.25+commit.b61c2a91)"
    echo "2. Check that optimization settings match deployment (200 runs)"
    echo "3. Verify constructor arguments are correct"
    echo "4. Check if the Blockscout API is available"
    echo ""
    echo "If automated verification continues to fail, you can verify manually:"
    echo "1. Navigate to: ${BLOCKSCOUT_URL}/address/${BMN_TOKEN_ADDRESS}"
    echo "2. Click on 'Contract' tab"
    echo "3. Click 'Verify and Publish' button"
    echo "4. Use these settings:"
    echo "   - Contract Name: BMNToken"
    echo "   - Compiler: v0.8.25+commit.b61c2a91"
    echo "   - Optimization: Yes (200 runs)"
    echo "   - Constructor args: ${CONSTRUCTOR_ARGS}"
    echo ""
    
    # Create verification files for manual backup
    echo -e "${YELLOW}Creating verification files for manual verification...${NC}"
    mkdir -p verification/etherlink
    
    # Flatten the contract
    forge flatten src/BMNToken.sol > verification/etherlink/BMNToken_flattened.sol
    
    # Save constructor args
    echo "${CONSTRUCTOR_ARGS}" > verification/etherlink/BMNToken_constructor_args.txt
    
    # Save deployment info
    cat > verification/etherlink/deployment_info.txt << EOF
BMN Token Deployment Information
================================

Contract: BMNToken
Address: ${BMN_TOKEN_ADDRESS}
Deployer: ${DEPLOYER_ADDRESS}
Deployment Method: CREATE3

Constructor Arguments:
${CONSTRUCTOR_ARGS}

Compiler Settings:
- Version: v0.8.25+commit.b61c2a91
- Optimization: Enabled
- Runs: 200
- EVM Version: Paris

Dependencies:
- Solmate 6.8.0 (ERC20)
- Solmate 6.8.0 (Owned)
EOF
    
    echo -e "${GREEN}✓ Verification files created in: verification/etherlink/${NC}"
fi