
## Overview

This smart contract system enables schools to participate in an environmental sustainability program by earning digital tokens for their recycling efforts. Schools register with the platform, submit recycling collections (categorized by material type and weight), and accumulate tokens that can be redeemed for educational resources, equipment, or converted to funding.

## Core Features

### School Management
- Schools register on the platform with unique identifiers
- Track total recycling contributions per institution
- Monitor token balances and redemption history
- Maintain participation status and enrollment dates

### Recycling Submissions
- Submit collections with material type (plastic, paper, metal, glass, e-waste)
- Record weight in kilograms for accurate token calculation
- Automatic token rewards based on material value multipliers
- Immutable submission history with timestamps

### Token Economics
- Different materials earn different token rates
- Dynamic reward multipliers can be adjusted by administrators
- Token balances accumulate across all submissions
- Redemption system tracks token spending

### Redemption System
- Schools redeem tokens for rewards catalog items
- Flexible redemption amounts
- Transaction history maintained on-chain
- Balance verification prevents overspending

### Administrative Controls
- Platform administrators manage reward rates
- Ability to pause/resume platform operations
- Update material-specific token multipliers
- Emergency controls for system management

## Material Types & Base Rates

- **Plastic**: 10 tokens per kg
- **Paper**: 5 tokens per kg
- **Metal**: 15 tokens per kg
- **Glass**: 8 tokens per kg
- **E-Waste**: 20 tokens per kg

## Technical Architecture

Built on Stacks blockchain using Clarity smart contract language. The contract uses secure data structures including:
- Principal-based school registry
- Unique submission tracking with sequential IDs
- Redemption history with verification
- Role-based access control for administrators

## Use Cases

1. **Elementary Schools**: Organize recycling drives, teach environmental responsibility
2. **High Schools**: Fund clubs and programs through recycling initiatives
3. **District Programs**: Coordinate multi-school competitions and campaigns
4. **Environmental Education**: Tangible rewards for sustainability lessons
5. **Community Partnerships**: Connect schools with local recycling facilities

## Security Features

- Principal-based authentication
- Owner-only administrative functions
- Balance verification on all token operations
- Immutable submission records
- Emergency pause functionality

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for deployment
- Understanding of Clarity syntax

### Installation

```bash
clarinet check
clarinet test
clarinet deploy
```

### Basic Usage

1. **Register School**: School principal calls registration function
2. **Submit Recycling**: Report collected materials with type and weight
3. **Earn Tokens**: Automatic token calculation and distribution
4. **Redeem Rewards**: Exchange tokens for catalog items
5. **Track Progress**: View submission history and token balance

## Contract Functions

### Public Functions
- `register-school`: Enroll new educational institution
- `submit-recycling`: Record material collection and award tokens
- `redeem-tokens`: Exchange tokens for rewards
- `update-material-rate`: Admin function to modify reward multipliers

### Read-Only Functions
- `get-school-info`: Retrieve school registration and statistics
- `get-token-balance`: Check current token balance
- `get-submission-details`: View specific recycling submission
- `get-material-rate`: Check current token rate for material type
- `get-redemption-record`: Review redemption transaction history

## Development

Built with:
- Clarity smart contract language
- Clarinet development environment
- Stacks blockchain

## License

MIT License - Educational and environmental sustainability purposes
