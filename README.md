# SonicDAO

A listener-driven sonic governance protocol enabling collaborative collection creation and token-weighted composition ranking with automated reward distribution to artists.

## Overview

SonicDAO is a decentralized autonomous organization (DAO) built on the Stacks blockchain that revolutionizes music collection curation and artist compensation. It empowers listeners to create themed collections with reward pools, allows artists to submit compositions, and enables token-weighted community voting to determine reward distribution.

## Features

### Governance Token System
- **sonic-token**: Fungible token providing voting power and governance rights
- Initial supply of 1,000,000 tokens with 6 decimal precision
- Token distribution controlled by contract owner
- Balance-weighted voting mechanism

### Collection Management
- Listeners create themed collections with dedicated reward pools
- Collections include name, description, and configurable rewards
- Active/closed state management for submission and voting periods
- Creator maintains control over collection lifecycle

### Composition Submissions
- Artists submit compositions with title and metadata URI
- Each composition linked to a specific collection
- Metadata stored off-chain via URI reference
- Support for up to 100 compositions per collection

### Token-Weighted Voting
- Community members vote using token holdings as weight
- One vote per user per composition
- Vote weight cannot exceed voter's token balance
- Transparent vote tracking and aggregation

### Automated Reward Distribution
- Proportional reward calculation based on vote weights
- Artists claim rewards after collection closes
- Anti-double-claim protection
- Formula: `(composition_weight / total_collection_weight) * reward_pool`

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 3.0
- **Token Standard**: SIP-010 Fungible Token
- **Testing Framework**: Vitest with Clarinet SDK
- **Development Tools**: Clarinet, TypeScript

### Smart Contract Details

**Contract Name**: SonicDAO
**Version**: 1.0.0
**File Location**: `SonicDAO_contract/contracts/SonicDAO.clar`

**Token Configuration**:
- Token Name: sonic-token
- Initial Supply: 1,000,000,000,000 (1M tokens with 6 decimals)
- Decimal Precision: 6

**Data Structures**:
- Collections: Stores collection metadata and reward pools
- Compositions: Tracks submissions with vote statistics
- Votes: Records individual votes with weights
- Rewards Claims: Prevents double-claiming

## Installation

### Prerequisites

- Node.js v16 or higher
- Clarinet CLI tool
- Git

### Setup Instructions

1. Clone the repository:
```bash
git clone <repository-url>
cd SonicDAO
```

2. Navigate to the contract directory:
```bash
cd SonicDAO_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract compilation:
```bash
clarinet check
```

5. Run tests:
```bash
npm test
```

## Usage Examples

### Initializing the Contract

The contract owner must initialize the token supply:

```clarity
(contract-call? .SonicDAO initialize)
```

### Distributing Tokens to Listeners

Owner distributes tokens to community members:

```clarity
(contract-call? .SonicDAO distribute-tokens 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u100000000)
```

### Creating a Collection

Listener creates a collection with a 10,000 token reward pool:

```clarity
(contract-call? .SonicDAO create-collection
    "Summer Vibes 2026"
    "A collection of uplifting summer tracks"
    u10000000000)
```

### Submitting a Composition

Artist submits a composition to collection #1:

```clarity
(contract-call? .SonicDAO submit-composition
    u1
    "Sunset Dreams"
    "ipfs://QmXxxx...")
```

### Voting for a Composition

Listener votes with 500 tokens of weight:

```clarity
(contract-call? .SonicDAO vote-composition u1 u500000000)
```

### Closing a Collection

Creator closes the collection to enable reward claims:

```clarity
(contract-call? .SonicDAO close-collection u1)
```

### Claiming Rewards

Artist claims their proportional rewards:

```clarity
(contract-call? .SonicDAO claim-rewards u1)
```

### Reading Collection Information

Query collection details:

```clarity
(contract-call? .SonicDAO get-collection u1)
```

### Checking Token Balance

View token balance for an account:

```clarity
(contract-call? .SonicDAO get-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions

#### Token Management

**initialize**
- **Description**: Mints initial token supply to contract owner
- **Access**: Owner only
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only (u100)`

**distribute-tokens**
- **Parameters**:
  - `recipient`: Principal address
  - `amount`: Token amount (uint)
- **Description**: Distributes tokens from owner to recipient
- **Access**: Owner only
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`, `err-invalid-amount`

#### Collection Management

**create-collection**
- **Parameters**:
  - `name`: Collection name (max 50 chars)
  - `description`: Description (max 500 chars)
  - `reward-pool`: Token amount for rewards (uint)
- **Description**: Creates new collection with reward pool
- **Returns**: Collection ID (uint)
- **Errors**: `err-invalid-amount`

**close-collection**
- **Parameters**: `collection-id` (uint)
- **Description**: Closes collection for voting, enables reward claims
- **Access**: Collection creator only
- **Returns**: `(ok true)` on success
- **Errors**: `err-not-found`, `err-unauthorized`, `err-collection-closed`

#### Composition Management

**submit-composition**
- **Parameters**:
  - `collection-id`: Target collection (uint)
  - `title`: Composition title (max 100 chars)
  - `metadata-uri`: URI for metadata (max 256 chars)
- **Description**: Submits composition to active collection
- **Returns**: Composition ID (uint)
- **Errors**: `err-not-found`, `err-collection-closed`

**vote-composition**
- **Parameters**:
  - `composition-id`: Target composition (uint)
  - `weight`: Vote weight in tokens (uint)
- **Description**: Casts weighted vote for composition
- **Returns**: `(ok true)` on success
- **Errors**: `err-not-found`, `err-already-voted`, `err-insufficient-balance`, `err-invalid-amount`

**claim-rewards**
- **Parameters**: `composition-id` (uint)
- **Description**: Claims proportional rewards for composition
- **Access**: Composition artist only
- **Returns**: Reward amount (uint)
- **Errors**: `err-not-found`, `err-unauthorized`, `err-collection-closed`, `err-rewards-claimed`

### Read-Only Functions

**get-collection**
- **Parameters**: `collection-id` (uint)
- **Returns**: Collection details or none

**get-composition**
- **Parameters**: `composition-id` (uint)
- **Returns**: Composition details or none

**get-vote**
- **Parameters**: `voter` (principal), `composition-id` (uint)
- **Returns**: Vote details or none

**get-balance**
- **Parameters**: `account` (principal)
- **Returns**: Token balance (uint)

**get-total-supply**
- **Returns**: Total token supply (uint)

**get-collection-nonce**
- **Returns**: Current collection counter (uint)

**get-composition-nonce**
- **Returns**: Current composition counter (uint)

**has-claimed-rewards**
- **Parameters**: `artist` (principal), `composition-id` (uint)
- **Returns**: Boolean indicating claim status

**get-collection-total-weight**
- **Parameters**: `collection-id` (uint)
- **Returns**: Total vote weight for all compositions in collection

### Error Codes

- `u100`: err-owner-only - Function restricted to contract owner
- `u101`: err-not-found - Resource not found
- `u102`: err-unauthorized - Unauthorized access
- `u103`: err-already-exists - Resource already exists
- `u104`: err-insufficient-balance - Insufficient token balance
- `u105`: err-invalid-amount - Invalid amount provided
- `u106`: err-collection-closed - Collection is closed
- `u107`: err-already-voted - User already voted for composition
- `u108`: err-rewards-claimed - Rewards already claimed

## Deployment Guide

### Local Development Deployment

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy and initialize:
```clarity
(contract-call? .SonicDAO initialize)
```

### Testnet Deployment

1. Configure deployment settings in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

3. Initialize contract:
```bash
clarinet deployments execute testnet init-contract.ts
```

### Mainnet Deployment

1. Review and audit contract code thoroughly

2. Configure mainnet deployment:
```bash
clarinet deployments generate --mainnet
```

3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

4. Initialize and verify:
```bash
# Initialize contract
# Distribute initial tokens
# Verify all functions work as expected
```

## Workflow

The typical SonicDAO workflow follows these steps:

1. **Initialization**: Contract owner deploys and initializes the contract, minting initial token supply

2. **Token Distribution**: Owner distributes sonic-tokens to community members (listeners and artists)

3. **Collection Creation**: Listener creates a themed collection and commits a reward pool from their tokens

4. **Composition Submission**: Artists discover the collection and submit their compositions with metadata URIs

5. **Community Voting**: Token holders vote on compositions they appreciate, using their tokens as voting weight

6. **Collection Closure**: Collection creator closes the collection when the voting period ends

7. **Reward Distribution**: Artists claim their proportional share of the reward pool based on votes received

8. **Repeat**: New collections are created, continuing the cycle

## Security Considerations

### Access Control
- Owner-only functions protected by sender verification
- Collection creators maintain control over closure
- Artists maintain exclusive claim rights to their rewards

### State Validation
- Collection state (active/closed) enforced at multiple checkpoints
- Balance verification before voting
- Double-vote prevention through vote mapping
- Double-claim prevention through rewards tracking

### Integer Arithmetic
- All token amounts use uint type to prevent overflow
- Division-by-zero protection in reward calculations
- Proportional calculations preserve precision

### Known Limitations
- Maximum 100 compositions per collection due to fold operation limit
- Reward calculations truncate rather than round
- No mechanism for collection creator to recover unclaimed rewards

### Best Practices
- Always initialize contract before other operations
- Verify collection is active before submitting compositions
- Ensure sufficient token balance before voting
- Close collections promptly to enable reward claims
- Artists should claim rewards promptly after closure

### Audit Recommendations
- Third-party security audit recommended before mainnet deployment
- Comprehensive test coverage for edge cases
- Gas cost analysis for large collections
- Upgrade mechanism consideration for future improvements

## Testing

### Run All Tests
```bash
npm test
```

### Run Tests with Coverage
```bash
npm run test:report
```

### Watch Mode for Development
```bash
npm run test:watch
```

### Test Structure
Tests are located in `tests/` directory and use Vitest with Clarinet SDK for comprehensive contract testing.

## Project Structure

```
SonicDAO/
├── README.md                          # This file
├── SonicDAO_contract/
│   ├── Clarinet.toml                  # Clarinet configuration
│   ├── package.json                   # Node dependencies
│   ├── tsconfig.json                  # TypeScript configuration
│   ├── vitest.config.js              # Test configuration
│   ├── CONTRACT_SUMMARY.md           # Technical contract summary
│   ├── contracts/
│   │   └── SonicDAO.clar             # Main smart contract
│   ├── tests/                        # Test files
│   └── settings/                     # Clarinet settings
└── .gitignore
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Make your changes with appropriate tests
4. Ensure all tests pass
5. Submit a pull request with clear description

## License

ISC

## Support

For questions, issues, or discussions:
- Open an issue on GitHub
- Review existing documentation
- Check contract code comments for implementation details

## Version History

**v1.0.0** - Initial release
- Core governance token implementation
- Collection and composition management
- Token-weighted voting system
- Automated reward distribution
- Comprehensive test suite
