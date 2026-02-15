# SonicDAO Smart Contract

## Overview
A listener-driven sonic governance protocol enabling collaborative collection creation and token-weighted composition ranking with automated reward distribution to artists.

## Key Features

### 1. Governance Token (sonic-token)
- Fungible token for voting power
- Initial supply: 1,000,000 tokens (with 6 decimals precision)
- Used for weighted voting on compositions

### 2. Collections
- Created by listeners with a reward pool
- Contains metadata (name, description)
- Can be opened or closed for submissions
- Tracks creator and creation time

### 3. Compositions
- Submitted by artists to active collections
- Contains title and metadata URI
- Tracks votes and total vote weight
- Each composition is uniquely identified

### 4. Token-Weighted Voting
- Listeners vote using their token holdings
- One vote per composition per user
- Vote weight must not exceed token balance
- Tracks individual votes and aggregates weights

### 5. Reward Distribution
- Proportional to vote weight received
- Automatically calculated based on collection's total weight
- Artists claim rewards after collection closes
- Prevents double-claiming

## Public Functions

### Token Management
- `initialize()` - Mint initial token supply (owner only)
- `distribute-tokens(recipient, amount)` - Distribute tokens to users (owner only)

### Collection Management
- `create-collection(name, description, reward-pool)` - Create new collection with reward pool
- `close-collection(collection-id)` - Close collection for voting (creator only)

### Composition Management
- `submit-composition(collection-id, title, metadata-uri)` - Submit composition to active collection
- `vote-composition(composition-id, weight)` - Vote with token weight
- `claim-rewards(composition-id)` - Claim proportional rewards (artist only, after close)

## Read-Only Functions
- `get-collection(collection-id)` - Get collection details
- `get-composition(composition-id)` - Get composition details
- `get-vote(voter, composition-id)` - Get vote details
- `get-balance(account)` - Get token balance
- `get-total-supply()` - Get total token supply
- `get-collection-nonce()` - Get current collection counter
- `get-composition-nonce()` - Get current composition counter
- `has-claimed-rewards(artist, composition-id)` - Check if rewards claimed
- `get-collection-total-weight(collection-id)` - Get total vote weight for collection

## Workflow

1. **Setup**: Owner initializes contract and distributes tokens to listeners
2. **Collection Creation**: Listener creates collection with reward pool
3. **Composition Submission**: Artists submit compositions to active collection
4. **Voting**: Token holders vote on compositions with weighted votes
5. **Collection Close**: Creator closes collection when voting period ends
6. **Reward Claims**: Artists claim proportional rewards based on votes received

## Technical Notes

- Built for Stacks blockchain using Clarity 3
- Uses `stacks-block-height` for timestamp tracking
- Supports up to 100 compositions per collection (can be extended)
- Reward calculation uses proportional distribution: `(composition_weight / total_weight) * reward_pool`
- All token amounts use micro-units (6 decimal precision)

## Security Features

- Owner-only functions for initialization and distribution
- Creator-only collection closure
- Artist-only reward claims
- Prevention of double voting
- Prevention of double claiming rewards
- Balance checks before voting
- Collection state validation (active/closed)

## Compilation Status
✅ Contract compiles successfully with Clarinet
⚠️ 6 warnings about unchecked user input (expected for string parameters)
