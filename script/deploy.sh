#!/bin/bash

# BMNToken Deployment Script
# This script deploys the BMNToken to Base and Etherlink using CREATE3 for deterministic addresses

set -e

echo "========================================="
echo "BMNToken Deployment Script"
echo "========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if .env file exists
if [ ! -f .env ]; then
    echo -e "${RED}Error: .env file not found!${NC}"
    echo "Please create a .env file with the following variables:"
    echo "  DEPLOYER_PRIVATE_KEY=<your-private-key>"
    echo "  BASE_RPC_URL=<base-mainnet-rpc-url>"
    echo "  BASESCAN_API_KEY=<basescan-api-key>"
    echo "  ETHERSCAN_API_KEY=<etherscan-api-key>"
    echo "  ETHERLINK_RPC_URL=<etherlink-rpc-url> (optional)"
    exit 1
fi

# Load environment variables
source .env

# Check required environment variables
if [ -z "$DEPLOYER_PRIVATE_KEY" ]; then
    echo -e "${RED}Error: DEPLOYER_PRIVATE_KEY not set in .env file!${NC}"
    exit 1
fi

if [ -z "$BASE_RPC_URL" ]; then
    echo -e "${RED}Error: BASE_RPC_URL not set in .env file!${NC}"
    exit 1
fi

if [ -z "$BASESCAN_API_KEY" ]; then
    echo -e "${YELLOW}Warning: BASESCAN_API_KEY not set. Contract verification will be skipped.${NC}"
fi

# Function to deploy and verify
deploy_and_verify() {
    local chain_name=$1
    local rpc_url=$2
    local etherscan_api_key=$3
    local verify_flag=""
    
    echo -e "\n${GREEN}Deploying to $chain_name...${NC}"
    echo "RPC URL: $rpc_url"
    
    # Add verification flag if API key is available
    if [ ! -z "$etherscan_api_key" ]; then
        verify_flag="--verify --etherscan-api-key $etherscan_api_key"
        echo "Verification enabled"
    else
        echo "Verification disabled (no API key)"
    fi
    
    # Run deployment
    forge script script/Deploy.s.sol:DeployBMNToken \
        --rpc-url $rpc_url \
        --broadcast \
        $verify_flag \
        -vvv
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Deployment to $chain_name successful!${NC}"
    else
        echo -e "${RED}✗ Deployment to $chain_name failed!${NC}"
        return 1
    fi
}

# Build contracts first
echo -e "\n${YELLOW}Building contracts...${NC}"
forge build

if [ $? -ne 0 ]; then
    echo -e "${RED}Build failed!${NC}"
    exit 1
fi

# Deploy to Base
deploy_and_verify "Base" "$BASE_RPC_URL" "$BASESCAN_API_KEY"

# Deploy to Etherlink if RPC URL is provided
if [ ! -z "$ETHERLINK_RPC_URL" ]; then
    # Note: You may need a different API key for Etherlink block explorer
    deploy_and_verify "Etherlink" "$ETHERLINK_RPC_URL" "$ETHERSCAN_API_KEY"
else
    echo -e "\n${YELLOW}Skipping Etherlink deployment (ETHERLINK_RPC_URL not set)${NC}"
fi

echo -e "\n${GREEN}=========================================${NC}"
echo -e "${GREEN}Deployment completed!${NC}"
echo -e "${GREEN}=========================================${NC}"

# Show deployment addresses
echo -e "\n${YELLOW}Computing deployment addresses...${NC}"
forge script script/Deploy.s.sol:DeployBMNToken \
    --sig "computeDeploymentAddress()" \
    --rpc-url $BASE_RPC_URL