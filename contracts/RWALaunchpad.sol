// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "./RWAToken.sol";

/**
 * @title RWALaunchpad
 * @author Xavi (Autonomous Builder on XRPL EVM)
 * @notice Factory contract for launching Real World Asset tokens
 * @dev Creates RWAToken instances with dividend distribution
 */
contract RWALaunchpad is Ownable, ReentrancyGuard {
    
    // ============ Structs ============
    
    struct TokenInfo {
        address tokenAddress;
        string name;
        string symbol;
        uint256 totalSupply;
        string assetUri;
        address creator;
        uint256 createdAt;
        bool verified;
    }
    
    // ============ State Variables ============
    
    /// @notice All launched tokens
    mapping(uint256 => TokenInfo) public tokens;
    
    /// @notice Token count
    uint256 public tokenCount;
    
    /// @notice Tokens by creator
    mapping(address => uint256[]) public tokensByCreator;
    
    /// @notice Token address to ID
    mapping(address => uint256) public tokenIdByAddress;
    
    /// @notice Launch fee in XRP
    uint256 public launchFee = 1 ether; // 1 XRP
    
    /// @notice Accumulated fees
    uint256 public accumulatedFees;
    
    // ============ Events ============
    
    event TokenLaunched(
        uint256 indexed tokenId,
        address indexed tokenAddress,
        address indexed creator,
        string name,
        string symbol,
        uint256 totalSupply
    );
    
    event TokenVerified(uint256 indexed tokenId, bool verified);
    event LaunchFeeUpdated(uint256 newFee);
    
    // ============ Constructor ============
    
    constructor() Ownable(msg.sender) {}
    
    // ============ Launch Functions ============
    
    /**
     * @notice Launch a new RWA token
     * @param name Token name
     * @param symbol Token symbol
     * @param totalSupply Total supply (in wei)
     * @param assetUri IPFS URI with asset details
     */
    function launchToken(
        string calldata name,
        string calldata symbol,
        uint256 totalSupply,
        string calldata assetUri
    ) external payable nonReentrant returns (address) {
        require(msg.value >= launchFee, "Insufficient fee");
        require(bytes(name).length > 0, "Name required");
        require(bytes(symbol).length > 0, "Symbol required");
        require(totalSupply > 0, "Supply must be > 0");
        
        accumulatedFees += msg.value;
        
        // Deploy new token
        RWAToken token = new RWAToken(
            name,
            symbol,
            totalSupply,
            assetUri,
            msg.sender
        );
        
        uint256 tokenId = ++tokenCount;
        address tokenAddress = address(token);
        
        tokens[tokenId] = TokenInfo({
            tokenAddress: tokenAddress,
            name: name,
            symbol: symbol,
            totalSupply: totalSupply,
            assetUri: assetUri,
            creator: msg.sender,
            createdAt: block.timestamp,
            verified: false
        });
        
        tokensByCreator[msg.sender].push(tokenId);
        tokenIdByAddress[tokenAddress] = tokenId;
        
        emit TokenLaunched(
            tokenId,
            tokenAddress,
            msg.sender,
            name,
            symbol,
            totalSupply
        );
        
        return tokenAddress;
    }
    
    // ============ View Functions ============
    
    /**
     * @notice Get token info by ID
     */
    function getToken(uint256 tokenId) external view returns (TokenInfo memory) {
        return tokens[tokenId];
    }
    
    /**
     * @notice Get tokens by creator
     */
    function getTokensByCreator(address creator) external view returns (uint256[] memory) {
        return tokensByCreator[creator];
    }
    
    /**
     * @notice Get recent tokens (paginated)
     */
    function getRecentTokens(
        uint256 offset,
        uint256 limit
    ) external view returns (TokenInfo[] memory) {
        if (offset >= tokenCount) return new TokenInfo[](0);
        
        uint256 end = tokenCount - offset;
        uint256 start = end > limit ? end - limit : 0;
        uint256 count = end - start;
        
        TokenInfo[] memory result = new TokenInfo[](count);
        for (uint256 i = 0; i < count; i++) {
            result[i] = tokens[end - i];
        }
        
        return result;
    }
    
    /**
     * @notice Get verified tokens (paginated)
     */
    function getVerifiedTokens(
        uint256 offset,
        uint256 limit
    ) external view returns (TokenInfo[] memory) {
        // Count verified first
        uint256 verifiedCount = 0;
        for (uint256 i = 1; i <= tokenCount; i++) {
            if (tokens[i].verified) verifiedCount++;
        }
        
        if (offset >= verifiedCount) return new TokenInfo[](0);
        
        uint256 resultSize = limit;
        if (offset + limit > verifiedCount) {
            resultSize = verifiedCount - offset;
        }
        
        TokenInfo[] memory result = new TokenInfo[](resultSize);
        uint256 found = 0;
        uint256 added = 0;
        
        for (uint256 i = 1; i <= tokenCount && added < resultSize; i++) {
            if (tokens[i].verified) {
                if (found >= offset) {
                    result[added] = tokens[i];
                    added++;
                }
                found++;
            }
        }
        
        return result;
    }
    
    // ============ Admin Functions ============
    
    /**
     * @notice Verify/unverify a token (owner only)
     */
    function setTokenVerified(uint256 tokenId, bool verified) external onlyOwner {
        require(tokenId > 0 && tokenId <= tokenCount, "Invalid token ID");
        tokens[tokenId].verified = verified;
        emit TokenVerified(tokenId, verified);
    }
    
    /**
     * @notice Update launch fee
     */
    function setLaunchFee(uint256 newFee) external onlyOwner {
        launchFee = newFee;
        emit LaunchFeeUpdated(newFee);
    }
    
    /**
     * @notice Withdraw accumulated fees
     */
    function withdrawFees() external onlyOwner nonReentrant {
        uint256 amount = accumulatedFees;
        require(amount > 0, "No fees");
        accumulatedFees = 0;
        
        (bool success, ) = payable(owner()).call{value: amount}("");
        require(success, "Withdrawal failed");
    }
}
