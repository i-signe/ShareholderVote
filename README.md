# ShareholderVote Smart Contract

A comprehensive voting system smart contract for corporate shareholder voting on board members, built on the Stacks blockchain using Clarity.

## 📋 Table of Contents

- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions](#contract-functions)
- [Deployment Guide](#deployment-guide)
- [Security Notes](#security-notes)
- [Testing](#testing)
- [Contributing](#contributing)

## ✨ Features

- **Weighted Voting**: Votes are weighted by shareholder ownership (number of shares)
- **Access Control**: Only authorized shareholders can participate in voting
- **Time-bound Voting**: Voting sessions have configurable duration with automatic expiration
- **Multi-candidate Support**: Support for up to 10 board member candidates per election
- **Vote Integrity**: Prevents double voting and ensures one vote per shareholder
- **Real-time Results**: Live vote tallying and results tracking
- **Owner Management**: Contract owner controls voting sessions and shareholder registration
- **Transparent Governance**: All voting data is publicly readable on the blockchain

## 🔧 Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Max Candidates**: 10 per voting session
- **Vote Weight**: Based on shareholder equity (number of shares)
- **Access Pattern**: Owner-managed with authorized voter registry

### Contract Architecture

```
ShareholderVote.clar
├── Constants (Error codes and contract owner)
├── Data Variables (Voting state management)
├── Data Maps (Shareholders, candidates, voting records)
├── Public Functions (Voting operations)
├── Read-only Functions (Data queries)
└── Private Functions (Internal helpers)
```

## 🚀 Installation

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) (latest version)
- [Node.js](https://nodejs.org/) (v16+ recommended)
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/stacks-cli)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ShareholderVote
```

2. Navigate to the contract directory:
```bash
cd ShareholderVote_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## 📖 Usage Examples

### 1. Register Shareholders (Owner Only)

```clarity
;; Register a shareholder with 1000 shares
(contract-call? .ShareholderVote register-shareholder 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KX17ECQJ 1000)

;; Register multiple shareholders
(contract-call? .ShareholderVote register-shareholder 'SP2HTBVD3JG9C05J7HBJTHGR0GGW7KX17ECQK 500)
(contract-call? .ShareholderVote register-shareholder 'SP3HTBVD3JG9C05J7HBJTHGR0GGW7KX17ECQL 2000)
```

### 2. Start a Voting Session (Owner Only)

```clarity
;; Start voting with 3 candidates for 1000 blocks (~1 week)
(contract-call? .ShareholderVote start-voting 
    (list "Alice Johnson" "Bob Smith" "Carol Davis")
    u1000)
```

### 3. Cast Votes (Authorized Shareholders)

```clarity
;; Vote for candidate #1
(contract-call? .ShareholderVote vote u1)

;; Vote for candidate #2
(contract-call? .ShareholderVote vote u2)
```

### 4. Query Voting Status

```clarity
;; Get current voting status
(contract-call? .ShareholderVote get-voting-status)

;; Get candidate information
(contract-call? .ShareholderVote get-candidate u1)

;; Get all candidates
(contract-call? .ShareholderVote get-all-candidates)

;; Get voting results
(contract-call? .ShareholderVote get-results)
```

## 📋 Contract Functions

### Public Functions

#### `start-voting`
**Access**: Owner only  
**Purpose**: Initialize a new voting session  
**Parameters**:
- `candidate-names`: List of candidate names (max 10, string-ascii 50 each)
- `duration-blocks`: Voting duration in blocks

**Returns**: `(ok uint)` on success

#### `register-shareholder`
**Access**: Owner only  
**Purpose**: Register a shareholder and authorize them to vote  
**Parameters**:
- `shareholder`: Principal address of the shareholder
- `shares`: Number of shares owned (voting weight)

**Returns**: `(ok true)` on success

#### `vote`
**Access**: Authorized shareholders only  
**Purpose**: Cast a vote for a candidate  
**Parameters**:
- `candidate-id`: ID of the candidate (1-10)

**Returns**: `(ok true)` on success

#### `end-voting`
**Access**: Owner only  
**Purpose**: Manually end the current voting session  
**Returns**: `(ok true)` on success

### Read-Only Functions

#### `get-voting-status`
**Returns**: Current voting session status including:
- `voting-open`: Whether voting is currently active
- `voting-end-block`: Block number when voting ends
- `current-block`: Current block height
- `total-candidates`: Number of candidates in current session

#### `get-candidate`
**Parameters**: `candidate-id` (uint)  
**Returns**: Candidate information (name and vote count) or `none`

#### `get-all-candidates`
**Returns**: List of all candidates (up to 10) with their information

#### `get-shareholder-info`
**Parameters**: `shareholder` (principal)  
**Returns**: Shareholder details including shares, voting record, and authorization status

#### `get-results`
**Returns**: Complete voting results summary

#### `is-voting-active`
**Returns**: Boolean indicating if voting is currently active and within time bounds

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `ERR-NOT-AUTHORIZED` | Caller not authorized for this operation |
| u101 | `ERR-VOTING-CLOSED` | Voting session is closed or expired |
| u102 | `ERR-ALREADY-VOTED` | Shareholder has already cast their vote |
| u103 | `ERR-INVALID-CANDIDATE` | Specified candidate ID does not exist |
| u104 | `ERR-VOTING-NOT-STARTED` | No active voting session |
| u105 | `ERR-INSUFFICIENT-SHARES` | Shareholder has zero shares |

## 🚀 Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
::deploy_contract ShareholderVote
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments apply --network testnet
```

### Mainnet Deployment

1. **Security Review**: Ensure thorough testing and security audit
2. Configure mainnet settings in `settings/Mainnet.toml`
3. Deploy with sufficient STX for transaction fees:
```bash
clarinet deployments apply --network mainnet
```

## 🔒 Security Notes

### Access Control
- **Owner Privileges**: The contract owner has exclusive rights to:
  - Start/end voting sessions
  - Register shareholders
  - Authorize voters
- **Shareholder Rights**: Authorized shareholders can only vote once per session

### Voting Integrity
- **Double Voting Prevention**: Each shareholder can vote only once per session
- **Time Bounds**: Voting automatically expires after the specified duration
- **Weight Validation**: Votes are weighted by share ownership
- **Authorization Checks**: Only registered shareholders can participate

### Best Practices
1. **Owner Key Security**: Secure the contract owner's private key using hardware wallets or multi-sig
2. **Shareholder Verification**: Verify shareholder identity before registration
3. **Voting Period**: Set appropriate voting durations (recommended: 1008 blocks ≈ 1 week)
4. **Regular Audits**: Conduct periodic security audits of the contract state

### Potential Risks
- **Owner Centralization**: Contract owner has significant control
- **Share Manipulation**: Ensure accurate share counts during registration
- **Block Reorganization**: Consider potential blockchain reorganizations for time-sensitive votes

## 🧪 Testing

The contract includes a comprehensive test suite using Clarinet's testing framework.

### Run Tests
```bash
# Run all tests
clarinet test

# Run with coverage
clarinet test --coverage

# Run specific test file
clarinet test tests/ShareholderVote.test.ts
```

### Test Coverage Areas
- Shareholder registration and authorization
- Voting session lifecycle management
- Vote casting and validation
- Access control enforcement
- Error handling and edge cases
- Time-bound voting expiration

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/new-feature`)
3. Write tests for new functionality
4. Ensure all tests pass (`clarinet test`)
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📞 Support

For questions, issues, or contributions:
- Create an issue in the repository
- Review the Clarity documentation: https://docs.stacks.co/docs/clarity
- Join the Stacks community: https://discord.gg/stacks

---

**Version**: 1.0.0  
**Last Updated**: $(date)  
**Contract Address**: (To be updated after deployment)