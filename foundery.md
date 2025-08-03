# BMN Token Testing Guide

## Overview
This document outlines the testing strategy for the BMN Token project using Foundry.

## Test Structure

### Unit Tests
Located in `test/` directory:
- `BMNToken.t.sol` - Core ERC20 functionality tests
- Test naming: `test_FunctionName_Condition`
- Revert tests: `test_RevertWhen_Condition`

### Test Commands
```bash
# Run all tests
forge test

# Run tests with gas reporting
forge test --gas-report

# Run specific test
forge test --match-test test_Transfer

# Run tests with verbosity
forge test -vvv

# Generate coverage report
forge coverage
```

## Key Test Areas

### ERC20 Functionality
- Token transfers and approvals
- Balance tracking
- Total supply verification

### Ownership
- Owner-only functions
- Ownership transfer

### Burning
- Token burning functionality
- Burn from approved addresses

### Deployment
- CREATE2 deterministic deployment
- Constructor parameters
- Initial token distribution

## Security Testing
- Run `forge lint` for security analysis
- Test edge cases and overflow conditions
- Verify access controls

## Testing Best Practices
1. Test both success and failure scenarios
2. Use descriptive test names
3. Include setup functions for test state
4. Use `vm.expectRevert()` for expected failures
5. Test state changes and event emissions