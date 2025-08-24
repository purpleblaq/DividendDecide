# DividendDecide

**Version:** 1.0.0

DividendDecide is a decentralized voting system smart contract built on the Stacks blockchain using Clarity. It enables eligible stakeholders to create, vote on, and finalize dividend distribution proposals through a transparent and secure governance mechanism.

## Features

- **Proposal Creation**: Eligible voters can create dividend distribution proposals with customizable parameters
- **Democratic Voting**: Secure voting system with one-vote-per-eligible-address mechanism
- **Configurable Thresholds**: Adjustable voting thresholds (default: 51% majority)
- **Time-bound Voting**: Proposals have configurable voting periods with automatic closure
- **Transparent Results**: Public access to proposal details, voting results, and status
- **Access Control**: Owner-managed voter eligibility system
- **Proposal Finalization**: Community-driven proposal finalization after voting periods end

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 2)
- **Epoch**: 2.5
- **Testing Framework**: Vitest with Clarinet SDK
- **Contract Size**: ~217 lines of Clarity code

## Installation

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) - Stacks development toolkit
- [Node.js](https://nodejs.org/) (v16 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd DividendDecide
```

2. Navigate to the contract directory:
```bash
cd DividendDecide_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests to verify setup:
```bash
npm test
```

## Usage Examples

### Creating a Proposal

```clarity
;; Create a dividend proposal for 1000 STX with 144 block voting period (~24 hours)
(contract-call? .DividendDecide create-proposal
    "Q4 2024 Dividend Distribution"
    "Proposal to distribute quarterly profits as dividends to shareholders"
    u1000000000 ;; 1000 STX in microSTX
    u144 ;; Voting duration in blocks
)
```

### Voting on a Proposal

```clarity
;; Vote in favor of proposal #1
(contract-call? .DividendDecide vote u1 true)

;; Vote against proposal #1
(contract-call? .DividendDecide vote u1 false)
```

### Finalizing a Proposal

```clarity
;; Finalize proposal #1 after voting period ends
(contract-call? .DividendDecide finalize-proposal u1)
```

### Reading Proposal Data

```clarity
;; Get proposal details
(contract-call? .DividendDecide get-proposal u1)

;; Get voting results
(contract-call? .DividendDecide get-proposal-results u1)

;; Check if proposal is still active
(contract-call? .DividendDecide is-proposal-active u1)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

- **`add-eligible-voter(voter: principal)`** - Add a voter to the eligible voters list (owner only)
- **`remove-eligible-voter(voter: principal)`** - Remove a voter from eligibility (owner only)
- **`set-voting-threshold(threshold: uint)`** - Set voting threshold percentage (owner only, 1-100)

#### Core Voting Functions

- **`create-proposal(title, description, dividend-amount, voting-duration)`**
  - Creates a new dividend proposal
  - Parameters:
    - `title`: Proposal title (max 100 characters)
    - `description`: Detailed description (max 500 characters)
    - `dividend-amount`: Dividend amount in microSTX
    - `voting-duration`: Voting period in blocks
  - Returns: Proposal ID

- **`vote(proposal-id: uint, vote-for: bool)`**
  - Cast a vote on an active proposal
  - Parameters:
    - `proposal-id`: ID of the proposal to vote on
    - `vote-for`: true for approval, false for rejection
  - Requirements: Must be eligible voter, proposal must be active, one vote per voter

- **`finalize-proposal(proposal-id: uint)`**
  - Finalize a proposal after voting period ends
  - Can be called by anyone
  - Automatically determines pass/fail based on threshold

### Read-Only Functions

- **`get-proposal(proposal-id: uint)`** - Returns complete proposal data
- **`get-vote(proposal-id: uint, voter: principal)`** - Returns voter's vote on a proposal
- **`is-eligible-voter(voter: principal)`** - Check if address can vote
- **`get-proposal-counter()`** - Returns total number of proposals created
- **`get-voting-threshold()`** - Returns current voting threshold percentage
- **`get-contract-owner()`** - Returns contract owner address
- **`is-proposal-active(proposal-id: uint)`** - Check if proposal is currently accepting votes
- **`get-proposal-results(proposal-id: uint)`** - Returns voting statistics and results

### Data Structures

#### Proposal Structure
```clarity
{
    title: (string-ascii 100),
    description: (string-ascii 500),
    dividend-amount: uint,
    creator: principal,
    start-block: uint,
    end-block: uint,
    votes-for: uint,
    votes-against: uint,
    status: (string-ascii 10) ;; "active", "passed", "failed"
}
```

## Testing

Run the test suite:

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Run tests in watch mode
npm run test:watch
```

## Deployment Guide

### Local Development (Clarinet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
::deploy_contracts
```

3. Interact with functions in the console

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments apply -e testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments apply -e mainnet
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Action restricted to contract owner |
| u101 | `err-proposal-not-found` | Proposal ID does not exist |
| u102 | `err-voting-closed` | Voting period has ended or proposal is inactive |
| u103 | `err-already-voted` | Voter has already cast a vote on this proposal |
| u104 | `err-not-eligible` | Address is not authorized to vote |
| u105 | `err-invalid-amount` | Invalid amount or duration provided |
| u106 | `err-proposal-exists` | Proposal already exists (reserved for future use) |

## Security Considerations

### Access Control
- Only eligible voters can create proposals and vote
- Owner privileges are limited to voter management and threshold adjustment
- No funds are held by the contract - it's purely governance-focused

### Voting Integrity
- One vote per address per proposal
- Votes are immutable once cast
- Time-bound voting prevents indefinite proposal states
- Public visibility of all votes and results

### Best Practices
1. **Voter Management**: Regularly review and update eligible voter list
2. **Proposal Review**: Ensure proposals are clear and specific before voting
3. **Threshold Setting**: Choose appropriate voting thresholds for your governance model
4. **Block Time Awareness**: Consider Stacks block times (~10 minutes) when setting voting durations

### Known Limitations
- No vote delegation mechanism
- No proposal amendment process once created
- No emergency pause functionality
- Voting results are final once proposal is finalized

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with detailed description

## License

[Specify your license here]

## Support

For questions, issues, or contributions, please [create an issue](link-to-issues) or [contact the maintainers](contact-info).

---

*This contract is provided as-is. Please conduct thorough testing and security audits before deploying to mainnet.*