// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title PauseGuard
/// @notice Small execution guard for state-changing contract calls.
/// @dev Keeps an admin-controlled pause flag, a bounded value registry, and
/// batch helpers so the guard can be reviewed in a single file.
contract PauseGuard {
    /// @notice Emitted when the contract is paused.
    event Paused(address indexed account);
    /// @notice Emitted when the contract is unpaused.
    event Unpaused(address indexed account);
    /// @notice Emitted when the admin role changes.
    event AdminChanged(address indexed previousAdmin, address indexed newAdmin);
    /// @notice Emitted when a single value is written.
    event ValueSet(address indexed account, uint256 value);
    /// @notice Emitted when a batch write completes.
    event BatchApplied(uint256 count);

    /// @notice Thrown when a caller is not the current admin.
    error NotAdmin(address caller);
    /// @notice Thrown when a guarded function runs while paused.
    error ContractPaused();
    /// @notice Thrown when pause() is called while already paused.
    error AlreadyPaused();
    /// @notice Thrown when unpause() is called while not paused.
    error NotPaused();
    /// @notice Thrown when an address argument is zero.
    error ZeroAddress();
    /// @notice Thrown when batch array lengths differ.
    error LengthMismatch(uint256 left, uint256 right);
    /// @notice Thrown when a value exceeds the configured maximum.
    error ValueTooLarge(uint256 value, uint256 maximum);

    /// @notice Current admin address.
    address public admin;
    /// @notice Maximum value accepted by guarded writes.
    uint256 public maxValue;
    /// @notice Number of distinct accounts that have received a value.
    uint256 public accountCount;

    bool private _paused;
    mapping(address => uint256) private _values;
    mapping(address => bool) private _known;
    address[] private _accounts;

    /// @notice Restricts a function to the current admin.
    modifier onlyAdmin() {
        if (msg.sender != admin) revert NotAdmin(msg.sender);
        _;
    }

    /// @notice Allows a function only while the contract is unpaused.
    modifier whenNotPaused() {
        if (_paused) revert ContractPaused();
        _;
    }

    /// @notice Allows a function only while the contract is paused.
    modifier whenPaused() {
        if (!_paused) revert NotPaused();
        _;
    }

    /// @notice Sets the first admin and the initial value bound.
    /// @param initialAdmin Address that can pause, unpause, and write values.
    /// @param initialMaxValue Largest value accepted by guarded writes.
    constructor(address initialAdmin, uint256 initialMaxValue) {
        if (initialAdmin == address(0)) revert ZeroAddress();
        admin = initialAdmin;
        maxValue = initialMaxValue;
        emit AdminChanged(address(0), initialAdmin);
    }

    /// @notice Pauses guarded state-changing functions.
    /// @dev Reverts if the caller is not admin or the contract is already paused.
    function pause() external onlyAdmin {
        if (_paused) revert AlreadyPaused();
        _paused = true;
        emit Paused(msg.sender);
    }

    /// @notice Unpauses guarded state-changing functions.
    /// @dev Reverts if the caller is not admin or the contract is not paused.
    function unpause() external onlyAdmin whenPaused {
        _paused = false;
        emit Unpaused(msg.sender);
    }

    /// @notice Returns true while guarded functions are blocked.
    function paused() external view returns (bool) {
        return _paused;
    }

    /// @notice Transfers the admin role to a new address.
    /// @param newAdmin Replacement admin address.
    function setAdmin(address newAdmin) external onlyAdmin {
        if (newAdmin == address(0)) revert ZeroAddress();
        address previous = admin;
        admin = newAdmin;
        emit AdminChanged(previous, newAdmin);
    }

    /// @notice Updates the maximum value accepted by guarded writes.
    /// @param newMaxValue New upper bound for stored values.
    function setMaxValue(uint256 newMaxValue) external onlyAdmin {
        maxValue = newMaxValue;
    }

    /// @notice Writes one bounded value for an account.
    /// @param account Account whose value is updated.
    /// @param value New value, which must not exceed maxValue.
    function setValue(address account, uint256 value) external onlyAdmin whenNotPaused {
        _writeValue(account, value);
    }

    /// @notice Writes bounded values for several accounts in one call.
    /// @param accounts Accounts whose values are updated.
    /// @param values New values, matched by index to accounts.
    /// @return count Number of values written.
    function batchSet(
        address[] calldata accounts,
        uint256[] calldata values
    ) external onlyAdmin whenNotPaused returns (uint256 count) {
        uint256 length = accounts.length;
        if (length != values.length) revert LengthMismatch(length, values.length);
        for (uint256 i = 0; i < length; i++) {
            _writeValue(accounts[i], values[i]);
        }
        count = length;
        emit BatchApplied(count);
    }

    /// @notice Returns the stored value for one account.
    function valueOf(address account) external view returns (uint256) {
        return _values[account];
    }

    /// @notice Returns stored values for a list of accounts.
    /// @param accounts Accounts to read, including unknown accounts.
    /// @return result Values in the same order as the input addresses.
    function snapshot(address[] calldata accounts) external view returns (uint256[] memory result) {
        uint256 length = accounts.length;
        result = new uint256[](length);
        for (uint256 i = 0; i < length; i++) {
            result[i] = _values[accounts[i]];
        }
    }

    /// @notice Returns every account that has received a value.
    /// @dev The returned list is append-only and never includes duplicates.
    function knownAccounts() external view returns (address[] memory) {
        return _accounts;
    }

    /// @notice Returns true when an account has received at least one value.
    function isKnown(address account) external view returns (bool) {
        return _known[account];
    }

    /// @dev Shared write path that enforces the address and value bounds.
    function _writeValue(address account, uint256 value) private {
        if (account == address(0)) revert ZeroAddress();
        if (value > maxValue) revert ValueTooLarge(value, maxValue);
        if (!_known[account]) {
            _known[account] = true;
            _accounts.push(account);
            accountCount += 1;
        }
        _values[account] = value;
        emit ValueSet(account, value);
    }
}
