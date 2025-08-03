// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {ERC20} from "solmate/tokens/ERC20.sol";
import {Owned} from "solmate/auth/Owned.sol";

contract BMNToken is ERC20, Owned {
    uint256 public constant TOTAL_SUPPLY = 10_000_000 * 10**18;
    
    constructor(address mintTo) ERC20("Bridge Me Not", "BMN", 18) Owned(mintTo) {
        _mint(mintTo, TOTAL_SUPPLY);
    }
    
    function burn(uint256 amount) external {
        _burn(msg.sender, amount);
    }
    
    function burnFrom(address from, uint256 amount) external {
        uint256 allowed = allowance[from][msg.sender];
        if (allowed != type(uint256).max) {
            allowance[from][msg.sender] = allowed - amount;
        }
        _burn(from, amount);
    }
}