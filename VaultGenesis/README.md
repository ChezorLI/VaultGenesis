# VaultGenesis

A Bitcoin-native savings and yield farming platform built on the Stacks ecosystem that brings decentralized financial strategies and real passive income to blockchain investors.

## Overview

VaultGenesis is a Web3 DeFi protocol that enables investors to deposit capital, allocate funds to diverse yield-generating strategies, earn loyalty rewards, and claim Bitcoin-backed returns. The platform leverages Stacks' settlement on Bitcoin to provide true Bitcoin-native asset security and transparent, immutable yield mechanics.

## Features

- **Depositor Tier System**: Track tier levels, loyalty points, and total capital deployed
- **Strategy Management**: Create, deploy, and manage diverse yield-generating strategies
- **Loyalty Rewards**: Earn loyalty points through consistent participation to unlock higher tiers
- **Yield Distribution**: Harvest earnings from strategies and claim STX rewards
- **Transparent Mechanics**: All yield calculations are on-chain and verifiable
- **Bitcoin Settlement**: All returns ultimately settle on Bitcoin through Stacks

## How It Works

1. **Register Account**: New investors call `initialize-depositor` to create their vault profile
2. **Create Strategies**: Admin deploys yield strategies with configurable rates and risk profiles
3. **Allocate Capital**: Investors allocate funds to strategies that align with their goals
4. **Harvest Yield**: Claim periodic yield distributions from active strategies
5. **Withdraw Returns**: Transfer accumulated vault balance to their wallet

## Smart Contract Architecture

### Data Maps

- **depositors**: Stores investor stats (tier-level, loyalty-points, vault-balance, deposits-total)
- **strategies**: Contains strategy metadata (name, yield-rate, risk-profile, is-enabled)
- **depositor-strategy-record**: Tracks individual strategy allocations and yield claims per depositor

### Key Functions

#### Public Functions

- `initialize-depositor`: Register as a new investor
- `create-strategy(name, yield-rate, risk-profile)`: Create a new yield strategy (admin only)
- `allocate-to-strategy(strategy-id)`: Allocate capital to a strategy
- `harvest-yield(strategy-id, harvest-amount)`: Claim yield from an active strategy
- `withdraw-vault-funds()`: Withdraw accumulated vault balance

#### Read-Only Functions

- `get-depositor-profile(depositor)`: View an investor's vault profile and stats
- `get-strategy-details(strategy-id)`: Get strategy information and parameters
- `get-depositor-strategy-record(depositor, strategy-id)`: Check strategy allocation history
- `get-total-yield-distributed()`: View total yield distributed across all depositors

## Getting Started

### Prerequisites

- Stacks wallet (Hiro Wallet recommended)
- STX testnet tokens for transactions
- Clarity contract deployment tool (Clarinet)

### Deployment

```bash
# Install Clarinet
npm install -g clarinet

# Create a new project
clarinet create vaultgenesis

# Deploy to testnet
clarinet deploy --testnet
```

### Usage Example

```clarity
;; Register as a depositor
(contract-call? .vaultgenesis initialize-depositor)

;; Allocate to a strategy (assuming strategy-id 0 exists)
(contract-call? .vaultgenesis allocate-to-strategy u0)

;; Harvest yield from the strategy
(contract-call? .vaultgenesis harvest-yield u0 u500)

;; Check your depositor profile
(contract-call? .vaultgenesis get-depositor-profile tx-sender)
```

## Roadmap

- Phase 1: Core yield farming and strategy system (Current)
- Phase 2: Advanced portfolio management and rebalancing
- Phase 3: Dynamic APY adjustments based on market conditions
- Phase 4: Cross-chain yield aggregation
- Phase 5: Decentralized governance for strategy creation

## Technical Stack

- **Smart Contracts**: Clarity (Stacks)
- **Settlement Layer**: Bitcoin
- **Blockchain Platform**: Stacks 2.0

## Security Considerations

- Admin-only functions are protected with authorization checks
- Strategy validation prevents invalid allocation claims
- Yield verification prevents duplicate distributions
- Error codes provide clear feedback for all interactions
- All state changes are atomic and verifiable on-chain

## Contributing

We welcome contributions! Please open an issue or submit a pull request with improvements.
