//Line 81

// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IERC20Metadata} from "@openzeppelin/contracts/token/ERC20/extensions/IERC20Metadata.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

// A Wrapped Token is a token that is wrapped around another token.
// You wrap a token by calling wrap() and it will mint you the wrapped token.
// You redeem the wrapped token by calling unwrap() and it will burn the wrapped token
// and transfer the underlying token to you.

// Override the name and symbol to be "Wrapped <name>" and "w<symbol>" of
// the underlying token that is being wrapped by this contract.
// You need to handle cases where the underlying token has no name or symbol or the function reverts
// In that case, you should return a default name and symbol of "Wrapped" and "w"
// If the decimals function does not exist, you should return 0 for decimals
// Example: Name = "RareSkills" -> Name = "Wrapped RareSkills"
// Example: Symbol = "RSK" -> Symbol = "wRSK"
// Example: Decimals = 18 -> Decimals = 18

contract TokenWrapper is ERC20 {
    using SafeERC20 for IERC20;

    IERC20 public immutable token;

    uint8 internal immutable decimalsInternal;
    string internal nameInternal;
    string internal symbolInternal;

    event Wrap(address indexed from, uint256 amount);
    event Unwrap(address indexed to, uint256 amount);

    constructor(address _token) ERC20("", "") {
        token = IERC20(_token);

        string memory _name = "Wrapped"; //First we set some standard values in case the token does not have metadata functions.
        string memory _symbol = "w";
        uint8 _decimals = 0;

        // Then we try to read metadata, it it has some values we just string concat them to change the name, symbol. And read the decimals to update our _decimals
        try IERC20Metadata(_token).name() returns (string memory n) {
            _name = string.concat("Wrapped ", n);
        } catch {}
        try IERC20Metadata(_token).symbol() returns (string memory s) {
            _symbol = string.concat("w", s);
        } catch {}
        try IERC20Metadata(_token).decimals() returns (uint8 d) {
            _decimals = d;
        } catch {}
        nameInternal = _name;
        symbolInternal = _symbol;
        decimalsInternal = _decimals;
    }

    function name() public view override returns (string memory) {
        return nameInternal;
    }

    function symbol() public view override returns (string memory) {
        return symbolInternal;
    }

    function decimals() public view override returns (uint8) {
        return decimalsInternal;
    }

    /**
     * @notice Wraps the amount of tokens from the caller's account to the contract
     * @notice The tokens of the underlying are transferred from the caller's account to the contract
     * @param amount The amount of tokens to wrap
     */
    function wrap(uint256 amount) external {
        token.safeTransferFrom(msg.sender, address(this), amount); //Message sender needs to approve the contract for amount before interacting with the wrap function. Is it possible to design it atomically the approval and transfer on one function?
        _mint(msg.sender, amount);
        emit Wrap(msg.sender, amount);
    }

    /**
     * @notice Unwraps the amount of tokens from the caller's account. Transfers the tokens of the underlying to the caller's account.
     * @notice the wrapped tokens are burned from the caller's account.
     * @param amount The amount of tokens to unwrap
     */
    function unwrap(uint256 amount) external {
        _burn(msg.sender, amount);
        token.safeTransfer(msg.sender, amount);
        emit Unwrap(msg.sender, amount);
    }
}
