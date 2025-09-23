# TokenForge

A comprehensive multi-token standard smart contract built with Clarity, enabling the creation and management of multiple token types within a single contract. Inspired by the ERC1155 standard, TokenForge provides efficient batch operations and flexible token management for diverse use cases.

## Overview

TokenForge revolutionizes token management by allowing developers to create, mint, and transfer multiple token types through a unified interface. Whether you're building gaming assets, digital collectibles, or utility tokens, TokenForge provides the foundation for sophisticated token ecosystems.

## Features

### 🎮 Multi-Token Support
- **Unlimited Token Types**: Create as many different token types as needed
- **Fungible & Non-Fungible**: Support both FT and NFT tokens in one contract
- **Custom Metadata**: Define name, symbol, decimals, and supply for each token type
- **Creator Controls**: Original token creators retain minting privileges

### ⚡ Batch Operations
- **Efficient Transfers**: Transfer multiple token types in single transactions
- **Batch Balance Queries**: Check balances for multiple tokens simultaneously
- **Gas Optimization**: Reduce transaction costs through batching

### 🔒 Security & Permissions
- **Operator Approvals**: Allow trusted third parties to manage tokens
- **Balance Validation**: Comprehensive checks prevent invalid transfers
- **Creator Authorization**: Only token creators can mint additional supply
- **Ownership Controls**: Secure permission system throughout

### 📊 Analytics & Tracking
- **Event Logging**: Complete transaction history through print statements
- **Supply Tracking**: Real-time total supply monitoring
- **Balance Management**: Accurate balance tracking across all accounts
- **Metadata Queries**: Easy access to token information

## Smart Contract Functions

### Token Creation

#### `create-token`
```clarity
(create-token 
  (name (string-ascii 50))
  (symbol (string-ascii 10)) 
  (decimals uint)
  (initial-supply uint)
  (is-fungible bool))
```
Create a new token type with custom properties and initial supply.

**Example:**
```clarity
;; Create a gaming sword token (NFT)
(contract-call? .multi-token-vault create-token "Epic Sword" "SWORD" u0 u100 false)

;; Create a game currency (Fungible)
(contract-call? .multi-token-vault create-token "Gold Coins" "GOLD" u18 u1000000 true)
```

### Transfer Operations

#### `transfer`
```clarity
(transfer (recipient principal) (token-id uint) (amount uint))
```
Transfer tokens from sender to recipient.

#### `transfer-from`
```clarity
(transfer-from (sender principal) (recipient principal) (token-id uint) (amount uint))
```
Transfer tokens on behalf of another user (requires approval).

#### `batch-transfer-two`
```clarity
(batch-transfer-two 
  (recipient principal)
  (token-id-1 uint) (amount-1 uint)
  (token-id-2 uint) (amount-2 uint))
```
Transfer two different token types in a single transaction.

#### `batch-transfer-three`
```clarity
(batch-transfer-three 
  (recipient principal)
  (token-id-1 uint) (amount-1 uint)
  (token-id-2 uint) (amount-2 uint)
  (token-id-3 uint) (amount-3 uint))
```
Transfer three different token types in a single transaction.

### Approval System

#### `set-approval-for-all`
```clarity
(set-approval-for-all (operator principal) (approved bool))
```
Grant or revoke permission for an operator to manage all your tokens.

### Minting

#### `mint`
```clarity
(mint (recipient principal) (token-id uint) (amount uint))
```
Mint additional tokens (creator only).

### Query Functions

#### `balance-of`
```clarity
(balance-of (account principal) (token-id uint))
```
Get token balance for a specific account and token type.

#### `balance-of-two`
```clarity
(balance-of-two (account principal) (token-id-1 uint) (token-id-2 uint))
```
Get balances for two token types simultaneously.

#### `get-token-metadata`
```clarity
(get-token-metadata (token-id uint))
```
Retrieve complete metadata for a token type.

#### `is-approved-for-all`
```clarity
(is-approved-for-all (owner principal) (operator principal))
```
Check if an operator is approved to manage tokens.

## Contract Architecture

### Data Structures

**Token Metadata**
```clarity
{
  name: (string-ascii 50),
  symbol: (string-ascii 10),
  decimals: uint,
  total-supply: uint,
  is-fungible: bool,
  creator: principal
}
```

**Token Balances**
```clarity
{
  account: principal,
  token-id: uint
} -> {
  balance: uint
}
```

**Operator Approvals**
```clarity
{
  owner: principal,
  operator: principal
} -> {
  approved: bool
}
```

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR_UNAUTHORIZED | Insufficient permissions for operation |
| 101 | ERR_INSUFFICIENT_BALANCE | Not enough tokens for transfer |
| 102 | ERR_INVALID_TOKEN_ID | Token ID doesn't exist |
| 103 | ERR_INVALID_AMOUNT | Amount must be greater than zero |
| 104 | ERR_TOKEN_NOT_FOUND | Requested token doesn't exist |
| 105 | ERR_APPROVAL_DENIED | Operator not approved for action |

## Use Cases

### 🎮 Gaming Ecosystems
Create comprehensive gaming economies with weapons, armor, consumables, and currencies all managed through one contract.

```clarity
;; Create weapon NFT
(create-token "Legendary Axe" "LAXE" u0 u1 false)
;; Create game currency
(create-token "Battle Points" "BP" u18 u1000000 true)
;; Create consumable items
(create-token "Health Potions" "HP" u0 u500 true)
```

### 🎨 Digital Art Collections
Manage mixed collections of unique artworks and limited edition prints.

```clarity
;; Unique artwork
(create-token "Genesis #001" "GEN1" u0 u1 false)
;; Limited edition prints
(create-token "Print Series A" "PSA" u0 u100 false)
```

### 🎫 Event Management
Handle different ticket types and access levels for events.

```clarity
;; VIP tickets
(create-token "VIP Access" "VIP" u0 u50 false)
;; General admission
(create-token "General Ticket" "GEN" u0 u1000 false)
;; Merchandise vouchers
(create-token "Merch Voucher" "MERCH" u2 u500 true)
```

### 💼 Corporate Tokens
Manage utility tokens, access tokens, and reward systems.

```clarity
;; Access tokens
(create-token "Premium Access" "PREM" u0 u100 false)
;; Reward points
(create-token "Loyalty Points" "LP" u18 u10000000 true)
```

## Getting Started

### Prerequisites
- Blockchain wallet with sufficient funds
- Access to Clarity-compatible blockchain network
- Basic understanding of smart contracts

### Deployment

1. **Clone Repository**
   ```bash
   git clone https://github.com/yourusername/tokenforge-ecosystem.git
   cd tokenforge-ecosystem
   ```

2. **Deploy Contract**
   Deploy `multi-token-vault.clar` to your chosen network

3. **Initialize Tokens**
   Create your first token types using the `create-token` function

### Usage Examples

**Create Gaming Assets:**
```clarity
;; Create a rare weapon (NFT)
(contract-call? .multi-token-vault create-token "Dragon Sword" "DSWD" u0 u1 false)

;; Create game currency (Fungible)
(contract-call? .multi-token-vault create-token "Dragon Coins" "DC" u8 u1000000 true)
```

**Batch Transfer:**
```clarity
;; Transfer sword and coins together
(contract-call? .multi-token-vault batch-transfer-two 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 
  u1 u1    ;; 1 Dragon Sword
  u2 u100  ;; 100 Dragon Coins
)
```

**Check Balances:**
```clarity
;; Check multiple token balances
(contract-call? .multi-token-vault balance-of-two 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 
  u1 u2)
```

## Security Considerations

### ✅ Built-in Protections
- **Balance Validation**: Prevents overdrafts and invalid transfers
- **Permission Checks**: Ensures only authorized operations
- **Creator Controls**: Protects minting privileges
- **Approval System**: Secure delegation of token management

### 🔒 Best Practices
- Always validate token IDs before operations
- Use batch functions to reduce transaction costs
- Implement frontend validation for better UX
- Monitor token supplies and balance changes
- Test thoroughly before mainnet deployment

## Gas Optimization

### Efficient Operations
- **Batch Transfers**: Combine multiple transfers into single transactions
- **Batch Queries**: Check multiple balances simultaneously
- **Minimal Storage**: Optimized data structures reduce storage costs

### Cost Comparison
| Operation | Single | Batch (2 tokens) | Batch (3 tokens) |
|-----------|--------|------------------|------------------|
| Transfer | 1x | ~1.6x | ~2.1x |
| Balance Query | 1x | ~1.3x | ~1.5x |

## Development Roadmap

### ✅ Phase 1 (Complete)
- [x] Core multi-token functionality
- [x] Transfer and minting systems
- [x] Operator approval mechanism
- [x] Batch operations for efficiency
- [x] Comprehensive metadata support

### 🚧 Phase 2 (In Progress)
- [ ] URI-based metadata system
- [ ] Token burning functionality
- [ ] Advanced batch operations
- [ ] Role-based access control

### 🔮 Phase 3 (Planned)
- [ ] Cross-contract token interactions
- [ ] Marketplace integration
- [ ] Token locking/staking features
- [ ] Governance token integration

## Contributing

We welcome contributions to TokenForge! Please follow these steps:

1. **Fork the Repository**
2. **Create Feature Branch** (`git checkout -b feature/amazing-feature`)
3. **Commit Changes** (`git commit -m 'Add amazing feature'`)
4. **Push to Branch** (`git push origin feature/amazing-feature`)
5. **Open Pull Request**

### Development Guidelines
- Follow Clarity best practices
- Add comprehensive tests
- Update documentation
- Ensure gas efficiency
- Maintain security standards

## Testing

Run the test suite to ensure contract functionality:

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/multi-token-vault_test.ts
```
**TokenForge** - Forging the future of multi-token ecosystems on blockchain.