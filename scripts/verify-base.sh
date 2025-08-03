#!/bin/bash

# BMN Token Base Chain Verification Script
# Verifies BMN token contract on Base mainnet

set -e

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== BMN Token Base Chain Verification ===${NC}"
echo ""

# Load environment variables
if [ -f .env ]; then
    source .env
else
    echo -e "${RED}Error: .env file not found${NC}"
    exit 1
fi

# Check for Basescan API key
if [ -z "$BASESCAN_API_KEY" ]; then
    echo -e "${RED}Error: BASESCAN_API_KEY not found in .env${NC}"
    echo -e "${YELLOW}Add the following to your .env file:${NC}"
    echo "BASESCAN_API_KEY=YOUR_API_KEY_HERE"
    echo ""
    echo "Get your API key from: https://basescan.org/myapikey"
    exit 1
fi

# Base mainnet configuration
BASE_RPC_URL="${BASE_RPC_URL:-https://mainnet.base.org}"
CHAIN_ID="8453"
BMN_TOKEN_ADDRESS="0xe666570DDa40948c6Ba9294440ffD28ab59C8325"
DEPLOYER_ADDRESS="0x5f29827e25dc174a6A51C99e6811Bbd7581285b0"

echo "Configuration:"
echo "  Chain: Base Mainnet (${CHAIN_ID})"
echo "  Token Address: ${BMN_TOKEN_ADDRESS}"
echo "  Deployer: ${DEPLOYER_ADDRESS}"
echo ""

# Try Etherscan v2 API first with chainid
echo -e "${BLUE}Trying Etherscan v2 API with chainid...${NC}"
ETHERSCAN_V2_RESPONSE=$(curl -s "https://api.etherscan.io/v2/api?chainid=8453&module=contract&action=getsourcecode&address=${BMN_TOKEN_ADDRESS}&apikey=${ETHERSCAN_API_KEY}")
echo "Etherscan v2 Response: $ETHERSCAN_V2_RESPONSE" | head -c 200
echo ""

if echo "$ETHERSCAN_V2_RESPONSE" | grep -q '"status":"1"'; then
    echo -e "${GREEN}Using Etherscan v2 API${NC}"
    RESPONSE="$ETHERSCAN_V2_RESPONSE"
else
    # Fallback to Basescan API
    echo -e "${BLUE}Checking verification status on Basescan...${NC}"
    RESPONSE=$(curl -s "https://api.basescan.org/api?module=contract&action=getsourcecode&address=${BMN_TOKEN_ADDRESS}&apikey=${BASESCAN_API_KEY}")
    echo "Basescan Response: $RESPONSE" | head -c 200
    echo ""
fi

# Check if API key is valid
if echo "$RESPONSE" | grep -q "Invalid API Key"; then
    echo -e "${RED}Error: Invalid Basescan API key${NC}"
    echo "Please register at https://basescan.org/myapikey to get a valid API key"
    exit 1
fi

# Check if contract is verified
SOURCE_CODE=$(echo "$RESPONSE" | grep -o '"SourceCode":"[^"]*"' | cut -d'"' -f4)
if [ -n "$SOURCE_CODE" ] && [ "$SOURCE_CODE" != "" ] && [ "$SOURCE_CODE" != "Contract source code not verified" ]; then
    echo -e "${GREEN}✓ Contract is already verified!${NC}"
    echo ""
    echo "View on Basescan: https://basescan.org/address/${BMN_TOKEN_ADDRESS}#code"
    exit 0
fi

echo -e "${YELLOW}Contract not yet verified. Starting verification...${NC}"
echo ""

# Encode constructor arguments
# BMNToken constructor takes address mintTo parameter
CONSTRUCTOR_ARGS=$(cast abi-encode "constructor(address)" "${DEPLOYER_ADDRESS}")

echo "Constructor arguments encoded: ${CONSTRUCTOR_ARGS}"
echo ""

# Verify the contract
echo -e "${YELLOW}Verifying BMN Token contract...${NC}"

# Try verification with standard forge command for Base
echo -e "${BLUE}Attempting verification on Base...${NC}"
forge verify-contract \
    --chain base \
    --etherscan-api-key ${ETHERSCAN_API_KEY} \
    ${BMN_TOKEN_ADDRESS} \
    src/BMNToken.sol:BMNToken \
    --constructor-args ${CONSTRUCTOR_ARGS} \
    --compiler-version "v0.8.25+commit.b61c2a91" \
    --optimizer-runs 200 \
    --watch || {
        echo ""
        echo -e "${YELLOW}Etherscan v2 verification failed. Trying Basescan...${NC}"
        forge verify-contract \
            --chain-id ${CHAIN_ID} \
            --rpc-url ${BASE_RPC_URL} \
            --etherscan-api-key ${BASESCAN_API_KEY} \
            --verifier-url https://api.basescan.org/api \
            ${BMN_TOKEN_ADDRESS} \
            src/BMNToken.sol:BMNToken \
            --constructor-args ${CONSTRUCTOR_ARGS} \
            --compiler-version "v0.8.25+commit.b61c2a91" \
            --optimizer-runs 200 \
            --watch
    }

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}✓ BMN Token verified successfully!${NC}"
    echo ""
    echo "View on Basescan: https://basescan.org/address/${BMN_TOKEN_ADDRESS}#code"
else
    echo ""
    echo -e "${RED}✗ Verification failed${NC}"
    echo ""
    echo "Troubleshooting tips:"
    echo "1. Ensure the compiler version matches exactly"
    echo "2. Check that optimization settings match deployment"
    echo "3. Verify constructor arguments are correct"
    echo ""
    echo "Manual verification: https://basescan.org/verifyContract"
fi