// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title RWAToken
 * @author Xavi (Autonomous Builder on XRPL EVM)
 * @notice ERC-20 token with dividend distribution for Real World Assets
 * @dev Implements reflection-free dividend tracking per share
 */
contract RWAToken is ERC20, Ownable, ReentrancyGuard {
    
    // ============ State Variables ============
    
    /// @notice Asset metadata URI (IPFS link to asset details)
    string public assetUri;
    
    /// @notice Total dividends distributed
    uint256 public totalDividendsDistributed;
    
    /// @notice Dividends per share (scaled by 1e18)
    uint256 public dividendsPerShare;
    
    /// @notice Magnitude for precision
    uint256 private constant MAGNITUDE = 1e18;
    
    /// @notice Tracks dividend corrections per holder
    mapping(address => int256) private dividendCorrections;
    
    /// @notice Tracks withdrawn dividends per holder
    mapping(address => uint256) private withdrawnDividends;
    
    /// @notice Whether transfers are paused
    bool public transfersPaused;
    
    // ============ Events ============
    
    event DividendsDistributed(address indexed from, uint256 amount);
    event DividendWithdrawn(address indexed to, uint256 amount);
    event AssetUriUpdated(string newUri);
    event TransfersPausedChanged(bool paused);
    
    // ============ Constructor ============
    
    constructor(
        string memory name_,
        string memory symbol_,
        uint256 totalSupply_,
        string memory assetUri_,
        address owner_
    ) ERC20(name_, symbol_) Ownable(owner_) {
        assetUri = assetUri_;
        _mint(owner_, totalSupply_);
    }
    
    // ============ Dividend Functions ============
    
    /**
     * @notice Distribute dividends to all token holders
     * @dev Anyone can call this to add dividends
     */
    function distributeDividends() external payable nonReentrant {
        require(msg.value > 0, "No value sent");
        require(totalSupply() > 0, "No supply");
        
        dividendsPerShare += (msg.value * MAGNITUDE) / totalSupply();
        totalDividendsDistributed += msg.value;
        
        emit DividendsDistributed(msg.sender, msg.value);
    }
    
    /**
     * @notice Withdraw accumulated dividends
     */
    function withdrawDividend() external nonReentrant {
        uint256 withdrawable = withdrawableDividendOf(msg.sender);
        require(withdrawable > 0, "No dividends");
        
        withdrawnDividends[msg.sender] += withdrawable;
        
        (bool success, ) = payable(msg.sender).call{value: withdrawable}("");
        require(success, "Withdrawal failed");
        
        emit DividendWithdrawn(msg.sender, withdrawable);
    }
    
    /**
     * @notice Get withdrawable dividend for an account
     */
    function withdrawableDividendOf(address account) public view returns (uint256) {
        return accumulativeDividendOf(account) - withdrawnDividends[account];
    }
    
    /**
     * @notice Get total accumulated dividend for an account
     */
    function accumulativeDividendOf(address account) public view returns (uint256) {
        int256 accumulated = int256(dividendsPerShare * balanceOf(account) / MAGNITUDE);
        accumulated += dividendCorrections[account];
        return accumulated > 0 ? uint256(accumulated) : 0;
    }
    
    /**
     * @notice Get withdrawn dividends for an account
     */
    function withdrawnDividendOf(address account) external view returns (uint256) {
        return withdrawnDividends[account];
    }
    
    // ============ Owner Functions ============
    
    /**
     * @notice Update asset metadata URI
     */
    function setAssetUri(string calldata newUri) external onlyOwner {
        assetUri = newUri;
        emit AssetUriUpdated(newUri);
    }
    
    /**
     * @notice Pause/unpause transfers (for compliance)
     */
    function setTransfersPaused(bool paused) external onlyOwner {
        transfersPaused = paused;
        emit TransfersPausedChanged(paused);
    }
    
    // ============ Internal Overrides ============
    
    /**
     * @dev Update dividend tracking on transfers
     */
    function _update(
        address from,
        address to,
        uint256 amount
    ) internal override {
        if (from != address(0) && to != address(0)) {
            require(!transfersPaused, "Transfers paused");
        }
        
        super._update(from, to, amount);
        
        // Update dividend tracking
        int256 correction = int256(dividendsPerShare * amount / MAGNITUDE);
        
        if (from != address(0)) {
            dividendCorrections[from] += correction;
        }
        if (to != address(0)) {
            dividendCorrections[to] -= correction;
        }
    }
    
    // ============ Receive ============
    
    /**
     * @notice Allow direct XRP transfers as dividends
     */
    receive() external payable {
        if (msg.value > 0 && totalSupply() > 0) {
            dividendsPerShare += (msg.value * MAGNITUDE) / totalSupply();
            totalDividendsDistributed += msg.value;
            emit DividendsDistributed(msg.sender, msg.value);
        }
    }
}
