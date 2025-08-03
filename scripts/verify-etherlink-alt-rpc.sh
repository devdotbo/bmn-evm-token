#\!/bin/bash

# Try verification with alternative Etherlink RPC

set -e

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${GREEN}=== BMN Token Etherlink Verification (Alt RPC) ===${NC}"
echo ""

# Load environment
source .env

# Try with the alternative RPC URL
ALT_RPC="https://node.mainnet.etherlink.com"
BMN_TOKEN_ADDRESS="0xe666570DDa40948c6Ba9294440ffD28ab59C8325"
DEPLOYER_ADDRESS="0x5f29827e25dc174a6A51C99e6811Bbd7581285b0"
CONSTRUCTOR_ARGS=$(cast abi-encode "constructor(address)" "${DEPLOYER_ADDRESS}")

echo "Using alternative RPC: ${ALT_RPC}"
echo ""

forge verify-contract \
    --rpc-url ${ALT_RPC} \
    ${BMN_TOKEN_ADDRESS} \
    src/BMNToken.sol:BMNToken \
    --verifier blockscout \
    --verifier-url https://explorer.etherlink.com/api/ \
    --constructor-args ${CONSTRUCTOR_ARGS} \
    --compiler-version "v0.8.25+commit.b61c2a91" \
    --optimizer-runs 200 \
    --etherscan-api-key ${ETHERLINK_API_KEY} \
    --skip-is-verified-check \
    --watch
