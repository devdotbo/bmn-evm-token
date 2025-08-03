#!/bin/bash

# Simplified BMN Token Etherlink Verification Script
# Based on Blockscout documentation

set -e

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== BMN Token Etherlink Verification (Simplified) ===${NC}"
echo ""

# Load environment variables
if [ -f .env ]; then
    source .env
else
    echo -e "${RED}Error: .env file not found${NC}"
    exit 1
fi

# Contract details
BMN_TOKEN_ADDRESS="0xe666570DDa40948c6Ba9294440ffD28ab59C8325"
DEPLOYER_ADDRESS="0x5f29827e25dc174a6A51C99e6811Bbd7581285b0"
ETHERLINK_RPC_URL="${ETHERLINK_RPC_URL:-https://node.mainnet.etherlink.com}"
BLOCKSCOUT_URL="https://explorer.etherlink.com"

echo "Configuration:"
echo "  Token Address: ${BMN_TOKEN_ADDRESS}"
echo "  RPC URL: ${ETHERLINK_RPC_URL}"
echo "  Blockscout URL: ${BLOCKSCOUT_URL}"
echo ""

# Encode constructor arguments
CONSTRUCTOR_ARGS=$(cast abi-encode "constructor(address)" "${DEPLOYER_ADDRESS}")
echo "Constructor args: ${CONSTRUCTOR_ARGS}"
echo ""

# Try 1: Minimal verification without API key
echo -e "${BLUE}Attempt 1: Minimal verification without API key${NC}"
forge verify-contract \
    --rpc-url ${ETHERLINK_RPC_URL} \
    ${BMN_TOKEN_ADDRESS} \
    src/BMNToken.sol:BMNToken \
    --verifier blockscout \
    --verifier-url ${BLOCKSCOUT_URL}/api/ \
    --constructor-args ${CONSTRUCTOR_ARGS} \
    --watch || {
        echo -e "${YELLOW}Attempt 1 failed. Trying with skip-is-verified-check...${NC}"
        
        # Try 2: With skip-is-verified-check
        echo -e "${BLUE}Attempt 2: With skip-is-verified-check flag${NC}"
        forge verify-contract \
            --rpc-url ${ETHERLINK_RPC_URL} \
            ${BMN_TOKEN_ADDRESS} \
            src/BMNToken.sol:BMNToken \
            --verifier blockscout \
            --verifier-url ${BLOCKSCOUT_URL}/api/ \
            --constructor-args ${CONSTRUCTOR_ARGS} \
            --skip-is-verified-check \
            --watch || {
                echo -e "${YELLOW}Attempt 2 failed. Trying with API key...${NC}"
                
                # Try 3: With API key
                echo -e "${BLUE}Attempt 3: With API key${NC}"
                forge verify-contract \
                    --rpc-url ${ETHERLINK_RPC_URL} \
                    ${BMN_TOKEN_ADDRESS} \
                    src/BMNToken.sol:BMNToken \
                    --verifier blockscout \
                    --verifier-url ${BLOCKSCOUT_URL}/api/ \
                    --constructor-args ${CONSTRUCTOR_ARGS} \
                    --etherscan-api-key ${ETHERLINK_API_KEY} \
                    --skip-is-verified-check \
                    --watch || {
                        echo -e "${RED}All verification attempts failed${NC}"
                        echo ""
                        echo "The contract may need manual verification:"
                        echo "1. Go to: ${BLOCKSCOUT_URL}/address/${BMN_TOKEN_ADDRESS}"
                        echo "2. Click 'Verify & Publish'"
                        echo "3. Use the flattened source from verification/etherlink/BMNToken_flattened.sol"
                        exit 1
                    }
            }
    }

echo ""
echo -e "${GREEN}✓ Verification successful!${NC}"
echo "View at: ${BLOCKSCOUT_URL}/address/${BMN_TOKEN_ADDRESS}#code"