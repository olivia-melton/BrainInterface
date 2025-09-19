# BrainInterface

**Synthetic Assets Smart Contract for Brain-Computer Interface and Neurotechnology Development**

BrainInterface is a decentralized platform built on the Stacks blockchain that enables the creation, tracking, and trading of synthetic assets representing various brain-computer interface (BCI) and neurotechnology projects. The platform provides a comprehensive framework for monitoring development progress, milestones, and market valuation of cutting-edge neurotechnology initiatives.

## Features

### 🧠 Project Management
- **Create BCI Projects**: Register new brain-computer interface and neurotechnology projects
- **Development Tracking**: Monitor projects through 5 distinct development stages (Concept → Prototype → Testing → Pilot → Production)
- **Progress Monitoring**: Track percentage-based progress from 0-100%
- **Milestone Management**: Set, track, and complete project milestones with target dates

### 💰 Synthetic Asset Trading
- **Fungible Tokens**: Each project issues fungible brain-tokens representing ownership/investment
- **Market Valuation**: Dynamic pricing mechanism for project tokens
- **Trading System**: Peer-to-peer token trading between users
- **Portfolio Management**: Track user holdings across multiple projects

### 📊 Analytics & Metrics
- **Performance Scoring**: Algorithmic scoring based on progress, stage, and milestones
- **Market Capitalization**: Real-time calculation of project market caps
- **Trading Volume**: Track total trading activity per project
- **Holder Analytics**: Monitor total number of token holders per project

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Token Standard**: Fungible Token (SIP-010 compatible)
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks CLI](https://docs.stacks.co/references/stacks-cli)

### Setup
1. Clone the repository:
```bash
git clone <repository-url>
cd BrainInterface
```

2. Navigate to the contract directory:
```bash
cd BrainInterface_contract
```

3. Install dependencies:
```bash
npm install
```

4. Initialize Clarinet (if not already done):
```bash
clarinet check
```

## Usage Examples

### Creating a New BCI Project
```clarity
;; Create a new neurotechnology project
(contract-call? .BrainInterface create-project
  "NeuroLink Pro"
  "Advanced brain-computer interface for motor control rehabilitation"
  u1000000  ;; Initial supply: 1M tokens
  u100)     ;; Initial price: 100 microSTX per token
```

### Updating Project Progress
```clarity
;; Update project to testing stage with 75% progress
(contract-call? .BrainInterface update-project-progress
  u1        ;; Project ID
  u2        ;; Stage: Testing
  u75)      ;; Progress: 75%
```

### Adding Project Milestones
```clarity
;; Add a milestone for FDA approval
(contract-call? .BrainInterface add-milestone
  u1        ;; Project ID
  u1        ;; Milestone ID
  "FDA Approval"
  "Obtain FDA clearance for clinical trials"
  u1000)    ;; Target date (block height)
```

### Trading Tokens
```clarity
;; Trade 100 tokens between users
(contract-call? .BrainInterface trade-tokens
  u1                    ;; Project ID
  'SP1HTBVD3S...        ;; From address
  'SP2J6ZY48G...        ;; To address
  u100)                 ;; Amount
```

## Contract Functions Documentation

### Public Functions

#### `create-project`
Creates a new BCI/neurotechnology project and issues initial tokens.
- **Parameters**: `name`, `description`, `initial-supply`, `initial-price`
- **Returns**: Project ID
- **Access**: Anyone

#### `update-project-progress`
Updates the development stage and progress percentage of a project.
- **Parameters**: `project-id`, `new-stage`, `new-progress`
- **Returns**: Success boolean
- **Access**: Project creator only

#### `add-milestone`
Adds a new milestone to a project.
- **Parameters**: `project-id`, `milestone-id`, `title`, `description`, `target-date`
- **Returns**: Success boolean
- **Access**: Project creator only

#### `complete-milestone`
Marks a milestone as completed.
- **Parameters**: `project-id`, `milestone-id`
- **Returns**: Success boolean
- **Access**: Project creator only

#### `trade-tokens`
Facilitates token trading between users.
- **Parameters**: `project-id`, `from`, `to`, `amount`
- **Returns**: Success boolean
- **Access**: Token sender only

#### `update-token-price`
Updates the market price of project tokens.
- **Parameters**: `project-id`, `new-price`
- **Returns**: Success boolean
- **Access**: Contract owner only

### Read-Only Functions

#### `get-project`
Retrieves complete project information.
- **Parameters**: `project-id`
- **Returns**: Project details or none

#### `get-project-metrics`
Gets project performance metrics.
- **Parameters**: `project-id`
- **Returns**: Metrics data or none

#### `get-milestone`
Retrieves milestone information.
- **Parameters**: `project-id`, `milestone-id`
- **Returns**: Milestone details or none

#### `get-user-holdings`
Gets user's token balance for a specific project.
- **Parameters**: `user`, `project-id`
- **Returns**: Token balance

#### `get-total-projects`
Returns the total number of registered projects.
- **Returns**: Project count

#### `get-project-market-cap`
Calculates the market capitalization of a project.
- **Parameters**: `project-id`
- **Returns**: Market cap in microSTX

#### `get-stage-name`
Converts stage number to human-readable name.
- **Parameters**: `stage`
- **Returns**: Stage name string

## Development Stages

The platform tracks projects through five distinct stages:

| Stage | ID | Description |
|-------|----|-----------  |
| Concept | 0 | Initial idea and research phase |
| Prototype | 1 | Working prototype development |
| Testing | 2 | Clinical and technical testing |
| Pilot | 3 | Limited deployment and validation |
| Production | 4 | Full market deployment |

## Data Structures

### Project Data
- Name and description
- Creator address
- Development stage (0-4)
- Progress percentage (0-100)
- Token supply and current price
- Creation and last update timestamps

### Milestone Data
- Title and description
- Target completion date
- Completion status and date
- Associated project ID

### User Holdings
- Token balance per user per project
- Trading volume tracking
- Holder count analytics

## Deployment Guide

### Local Development
1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contract BrainInterface ./contracts/BrainInterface.clar
```

3. Test contract functions:
```clarity
(contract-call? .BrainInterface create-project "Test Project" "Description" u1000 u50)
```

### Testnet Deployment
1. Configure your Stacks address in `Clarinet.toml`
2. Deploy using Clarinet:
```bash
clarinet publish --testnet
```

### Mainnet Deployment
1. Update network configuration
2. Deploy with proper gas fees:
```bash
clarinet publish --mainnet
```

## Security Notes

### Access Controls
- **Project Creation**: Open to all users
- **Project Updates**: Restricted to project creators
- **Price Updates**: Restricted to contract owner
- **Trading**: Users can only trade their own tokens

### Validation Checks
- ✅ Amount validations (non-zero, sufficient balance)
- ✅ Progress bounds checking (0-100%, valid stages)
- ✅ Duplicate prevention (unique project/milestone IDs)
- ✅ Authorization checks (owner-only functions)

### Best Practices
- Always validate user inputs
- Use proper error handling with descriptive error codes
- Implement comprehensive testing before mainnet deployment
- Monitor contract interactions and token economics
- Regular security audits recommended for production use

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-OWNER-ONLY | Action restricted to owner |
| u101 | ERR-NOT-FOUND | Resource not found |
| u102 | ERR-ALREADY-EXISTS | Resource already exists |
| u103 | ERR-INVALID-AMOUNT | Invalid amount specified |
| u104 | ERR-INSUFFICIENT-BALANCE | Insufficient token balance |
| u105 | ERR-INVALID-PROGRESS | Invalid progress value |

## Contributing

We welcome contributions to the BrainInterface platform! Please ensure:
- Code follows Clarity best practices
- Comprehensive testing of new features
- Documentation updates for any API changes
- Security considerations for all modifications

## License

This project is licensed under the MIT License - see the LICENSE file for details.

---

**Disclaimer**: This smart contract is for educational and experimental purposes. Brain-computer interface technology involves complex regulatory and safety considerations. Always consult with medical and legal professionals before implementing any actual neurotechnology projects.
