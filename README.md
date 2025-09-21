# SupplierVote

SupplierVote is a decentralized voting system smart contract built on the Stacks blockchain for supplier and vendor selection. The contract enables organizations to conduct transparent, tamper-proof voting processes for selecting suppliers through a secure and auditable blockchain-based system.

## Features

- **Decentralized Voting**: Conduct supplier selection votes on the Stacks blockchain
- **Access Control**: Owner-managed authorization system for voter registration
- **Supplier Management**: Register and manage supplier information with detailed descriptions
- **One Vote Per Voter**: Ensures voting integrity with single vote restriction per authorized voter
- **Vote Tracking**: Transparent vote counting and result verification
- **Voting Control**: Admin ability to open/close voting periods
- **Supplier Status Management**: Activate or deactivate suppliers as needed
- **Read-Only Queries**: Public access to voting results and supplier information

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Test Framework**: Vitest with Clarinet SDK
- **TypeScript Support**: Full TypeScript integration for testing

## Installation

### Prerequisites

- Node.js (v16 or higher)
- Clarinet CLI
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd SupplierVote
```

2. Install dependencies:
```bash
cd SupplierVote_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Run tests with coverage:
```bash
npm run test:report
```

5. Watch mode for development:
```bash
npm run test:watch
```

## Usage Examples

### Initialize Contract
```clarity
(contract-call? .SupplierVote initialize)
```

### Add Authorized Voter (Owner Only)
```clarity
(contract-call? .SupplierVote add-authorized-voter 'SP1234567890ABCDEF...)
```

### Register a Supplier
```clarity
(contract-call? .SupplierVote register-supplier "ABC Corp" "Leading technology supplier with 10+ years experience")
```

### Vote for a Supplier
```clarity
(contract-call? .SupplierVote vote-for-supplier u1)
```

### Query Supplier Information
```clarity
(contract-call? .SupplierVote get-supplier u1)
```

### Check Voting Status
```clarity
(contract-call? .SupplierVote is-voting-active)
```

## Contract Functions

### Public Functions

#### Administrative Functions
- **`initialize()`**: Initialize contract and set deployer as first authorized voter
- **`add-authorized-voter(voter: principal)`**: Add a new authorized voter (owner only)
- **`remove-authorized-voter(voter: principal)`**: Remove an authorized voter (owner only)
- **`toggle-voting()`**: Open or close voting period (owner only)
- **`deactivate-supplier(supplier-id: uint)`**: Deactivate a supplier (owner only)

#### Voting Functions
- **`register-supplier(name: string-ascii 64, description: string-ascii 256)`**: Register a new supplier (authorized voters only)
- **`vote-for-supplier(supplier-id: uint)`**: Cast a vote for a supplier (authorized voters only, one vote per voter)

### Read-Only Functions

- **`get-supplier(supplier-id: uint)`**: Retrieve supplier information by ID
- **`is-voting-active()`**: Check if voting is currently active
- **`is-authorized-voter(voter: principal)`**: Check if a principal is authorized to vote
- **`has-voter-participated(voter: principal)`**: Check if a voter has already cast their vote
- **`get-next-supplier-id()`**: Get the next available supplier ID
- **`get-contract-owner()`**: Get the contract owner address
- **`get-vote(voter: principal, supplier-id: uint)`**: Check if a specific vote exists

### Error Codes

- **ERR_UNAUTHORIZED (u100)**: Caller is not authorized for this action
- **ERR_SUPPLIER_EXISTS (u101)**: Supplier already exists
- **ERR_SUPPLIER_NOT_FOUND (u102)**: Supplier not found
- **ERR_VOTING_CLOSED (u103)**: Voting period is closed
- **ERR_ALREADY_VOTED (u104)**: Voter has already participated
- **ERR_INVALID_VOTE (u105)**: Invalid vote submitted

## Data Structures

### Supplier Record
```clarity
{
  name: (string-ascii 64),
  description: (string-ascii 256),
  registered-by: principal,
  vote-count: uint,
  active: bool
}
```

### Vote Record
```clarity
{
  voter: principal,
  supplier-id: uint
}
```

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
::deploy_contracts
```

3. Test contract functions:
```clarity
(contract-call? .SupplierVote initialize)
```

### Testnet Deployment

1. Configure Clarinet.toml with testnet settings
2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure mainnet deployment settings
2. Ensure thorough testing on testnet
3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Security Notes

### Access Control
- Contract owner has administrative privileges including voter management and voting control
- Only authorized voters can register suppliers and cast votes
- Voting participation is limited to one vote per authorized voter

### Voting Integrity
- Once a voter participates, they cannot vote again
- Vote counts are immutable once cast
- Supplier information can only be modified by the contract owner

### Best Practices
- Regularly audit authorized voter list
- Monitor voting activity for unusual patterns
- Implement proper key management for contract owner
- Consider implementing time-based voting periods for enhanced security

### Considerations
- Contract owner has significant control over the voting process
- No built-in time limits on voting periods (manual control required)
- Supplier registration is open to all authorized voters
- Vote results are permanently stored on the blockchain

## Development

### Project Structure
```
SupplierVote/
├── SupplierVote_contract/
│   ├── contracts/
│   │   └── SupplierVote.clar
│   ├── tests/
│   │   └── SupplierVote.test.ts
│   ├── package.json
│   ├── vitest.config.js
│   └── tsconfig.json
└── README.md
```

### Testing

The project uses Vitest with Clarinet SDK for comprehensive testing. Test files are located in the `tests/` directory and can be run with:

```bash
npm test              # Run tests once
npm run test:report   # Run with coverage
npm run test:watch    # Watch mode for development
```

### Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

ISC License

## Support

For questions or issues, please create an issue in the repository or contact the development team.