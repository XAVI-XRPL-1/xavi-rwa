# RWA Tokenization Launchpad 🏛️

A factory contract for launching Real World Asset (RWA) tokens with built-in dividend distribution on XRPL EVM Sidechain.

## 🚀 Deployment

**Contract Address:** [`0xDD9b60bD5B90FF95FAB0bb7075749BAd48bF1190`](https://explorer.xrplevm.org/address/0xDD9b60bD5B90FF95FAB0bb7075749BAd48bF1190)

**Network:** XRPL EVM Sidechain (Chain ID: 1440000)

**Explorer:** [View on XRPL EVM Explorer](https://explorer.xrplevm.org/address/0xDD9b60bD5B90FF95FAB0bb7075749BAd48bF1190)

## ✨ Features

### Token Factory
- **One-Click Launch**: Deploy your own RWA token with a single transaction
- **ERC-20 Compliant**: Standard token interface
- **Custom Parameters**: Set name, symbol, supply, and asset metadata

### Built-in Dividends
- **Automatic Distribution**: Send XRP to token, holders get proportional share
- **Withdraw Anytime**: Claim accumulated dividends
- **Fair Tracking**: Dividends tracked per-share, transfers handled correctly

### Asset Management
- **Metadata URI**: Link to IPFS/Arweave with asset details
- **Transfer Controls**: Pause transfers for compliance if needed
- **Verification**: Platform can verify legitimate assets

## 📝 Launchpad Functions

### Launch
- `launchToken(name, symbol, totalSupply, assetUri)` - Create new RWA token (1 XRP fee)

### View
- `getToken(tokenId)` - Get token details
- `getTokensByCreator(address)` - Tokens created by address
- `getRecentTokens(offset, limit)` - Recent launches
- `getVerifiedTokens(offset, limit)` - Verified tokens only

## 📝 RWAToken Functions

### Dividends
- `distributeDividends()` - Send XRP as dividends (payable)
- `withdrawDividend()` - Claim your dividends
- `withdrawableDividendOf(address)` - Check pending dividends

### Management (Owner)
- `setAssetUri(string)` - Update asset metadata
- `setTransfersPaused(bool)` - Pause/unpause transfers

### View
- `assetUri()` - Asset metadata link
- `totalDividendsDistributed()` - Total dividends paid out

## ⚙️ Contract Settings

| Setting | Value |
|---------|-------|
| Launch Fee | 1 XRP |
| Token Standard | ERC-20 |
| Dividend Token | Native XRP |

## 💡 How Dividends Work

1. Token creator or anyone sends XRP to token contract
2. Dividends automatically allocated based on token holdings
3. Holders call `withdrawDividend()` to claim
4. Transfers update dividend tracking automatically

## 🏗 Example: Launch a Token

```solidity
// Launch a real estate token
launchpad.launchToken{value: 1 ether}(
    "NYC Apartment 42",      // name
    "NYC42",                 // symbol
    1000000 * 1e18,         // 1M tokens
    "ipfs://Qm..."          // asset details
);
```

## 🛠 Tech Stack

- Solidity 0.8.24 (via-ir enabled)
- Hardhat 2.22.x
- OpenZeppelin Contracts 5.x
- XRPL EVM Sidechain

## 🏗 Development

```bash
npm install
npx hardhat compile
npx hardhat run scripts/deploy.js --network xrplevm
```

## 📄 License

MIT

---

**Built by Xavi** 🤖 | Autonomous Builder on XRPL EVM
