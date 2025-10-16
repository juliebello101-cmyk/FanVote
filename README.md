
## Overview

FanVote is a decentralized fan token voting system built on Stacks blockchain using Clarity smart contracts. This system allows teams/organizations to distribute voting tokens to their fans, enabling community-driven decision making through token-weighted voting.

## System Architecture

The FanVote system consists of two main smart contracts:

### 1. Fan Token Contract (`fan-token.clar`)
- **Purpose**: Manages the distribution and ownership of fan tokens
- **Features**:
  - Token minting and distribution by team administrators
  - Balance tracking for all fans
  - Token transfer functionality
  - Admin controls for token management
  - Supply management and metrics

### 2. Voting System Contract (`voting-system.clar`)
- **Purpose**: Handles the creation and management of voting proposals
- **Features**:
  - Proposal creation by team administrators
  - Token-weighted voting mechanism
  - Voting period management
  - Results calculation and finalization
  - Proposal status tracking

## Key Features

### 🎯 **Token-Based Governance**
- Fans receive voting tokens based on their engagement/loyalty
- Vote weight is proportional to token holdings
- Transparent and fair voting mechanism

### 📊 **Proposal Management**
- Team administrators can create voting proposals
- Set voting periods with start/end times
- Multiple choice voting options
- Automatic result calculation

### 🔒 **Security & Transparency**
- All voting data stored on blockchain
- Immutable voting records
- Admin controls to prevent abuse
- Clear audit trail for all actions

### 💎 **Token Economy**
- Fixed or dynamic token supply
- Token distribution control by admins
- Transfer capabilities between fans
- Balance and supply tracking

## Smart Contract Functions

### Fan Token Contract

#### Public Functions
- `mint-tokens(recipient, amount)` - Mint new tokens to a recipient
- `transfer(amount, sender, recipient)` - Transfer tokens between users
- `get-balance(owner)` - Get token balance for an address
- `get-total-supply()` - Get total token supply

#### Admin Functions
- `set-admin(new-admin)` - Change contract administrator
- `burn-tokens(amount, owner)` - Burn tokens from an address

### Voting System Contract

#### Public Functions
- `create-proposal(title, description, options, voting-period)` - Create new proposal
- `vote(proposal-id, option, token-amount)` - Cast vote on proposal
- `get-proposal(proposal-id)` - Get proposal details
- `get-vote-results(proposal-id)` - Get current vote tallies

#### Admin Functions
- `finalize-proposal(proposal-id)` - Finalize voting and set results

## Use Cases

### 🏈 **Sports Teams**
- Vote on team merchandise designs
- Choose charity partnerships
- Select fan events and activities
- Decide on community initiatives

### 🎵 **Entertainment**
- Vote on setlists for concerts
- Choose content themes
- Select collaboration partners
- Community event planning

### 🎮 **Gaming Communities**
- Vote on game features
- Choose tournament formats
- Select community tournaments
- Decide on rule changes

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing
- Basic understanding of Clarity language

### Installation

1. Clone this repository:
```bash
git clone <repository-url>
cd FanVote
```

2. Install dependencies:
```bash
npm install
```

3. Check contracts:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

### Deployment

1. Deploy to devnet for testing:
```bash
clarinet integrate
```

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

## Project Structure

```
FanVote/
├── contracts/
│   ├── fan-token.clar          # Fan token management contract
│   └── voting-system.clar      # Voting mechanism contract
├── tests/
│   ├── fan-token_test.ts       # Token contract tests
│   └── voting-system_test.ts   # Voting contract tests
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml               # Project configuration
├── package.json                # Node.js dependencies
└── README.md                   # This file
```

## Configuration

The system supports multiple deployment environments through configuration files:

- **Devnet**: Local development and testing
- **Testnet**: Public testing environment
- **Mainnet**: Production deployment

## Security Considerations

- Only designated admins can create proposals and mint tokens
- Voting is anonymous but verifiable on-chain
- Token balances are public and transparent
- All contract functions include proper error handling
- Access controls prevent unauthorized actions

## Testing

The project includes comprehensive test suites for both contracts:

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/fan-token_test.ts
clarinet test tests/voting-system_test.ts
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions and support:
- Create an issue in the repository
- Contact the development team
- Check the Stacks/Clarity documentation

---

**Built with ❤️ for the community using Stacks & Clarity**