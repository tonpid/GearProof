# GearProof

GearProof is a Clarity smart contract that issues NFTs for tools and equipment, serving as an immutable, on-chain certificate of authenticity and provenance. Built on the Stacks blockchain, it provides manufacturers and equipment owners with a decentralized solution for tracking ownership, verifying authenticity, and maintaining complete provenance history.

## Overview

GearProof implements the SIP-009 NFT standard to create digital certificates for physical equipment. Each certificate is a non-fungible token that contains detailed metadata about the equipment, including manufacturer information, serial numbers, and manufacturing dates. The contract maintains a complete, immutable history of ownership transfers, creating a transparent chain of custody for valuable tools and equipment.

## Features

### Core Functionality
- **NFT-Based Certificates**: Each piece of equipment receives a unique, non-fungible token representing its certificate of authenticity
- **SIP-009 Compliance**: Fully implements the Stacks Improvement Proposal 009 NFT standard
- **On-Chain Metadata**: Equipment details stored directly on-chain for permanent availability and immutability
- **Provenance Tracking**: Complete ownership history recorded with block heights and timestamps
- **Manufacturer Authorization**: Role-based access control for authorized manufacturers to mint certificates
- **Transfer Mechanism**: Secure transfer function with automatic provenance recording
- **Certificate Burning**: Equipment owners can permanently retire certificates when needed

### Equipment Data Storage
Each certificate contains comprehensive metadata:
- Equipment name (up to 50 characters)
- Manufacturer name (up to 50 characters)
- Model designation (up to 50 characters)
- Serial number (up to 50 characters)
- Manufacturing date (10 characters, e.g., YYYY-MM-DD)
- Equipment category (up to 30 characters)
- Optional URI for additional off-chain metadata or images (up to 256 characters)

### Provenance History
Every ownership transfer is recorded with:
- Previous owner (from address)
- New owner (to address)
- Stacks block height at time of transfer
- Bitcoin burn block height (timestamp proxy)
- Capacity to track up to 50 ownership changes per certificate

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Contract Standard**: SIP-009 NFT
- **Token Type**: Non-fungible token (NFT)
- **Token Identifier**: gear-proof

### Error Codes
- `u100` - err-owner-only: Action requires contract owner privileges
- `u101` - err-not-token-owner: Caller is not the token owner
- `u102` - err-token-exists: Token ID already exists
- `u103` - err-token-not-found: Token ID does not exist
- `u104` - err-not-authorized: Caller lacks required authorization
- `u105` - err-invalid-manufacturer: Manufacturer is not authorized

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher) - For running tests
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/) - Package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GearProof
```

2. Install dependencies:
```bash
cd GearProof_contract
npm install
```

3. Verify Clarinet installation:
```bash
clarinet --version
```

## Usage Examples

### Running Tests

Execute the test suite:
```bash
npm test
```

Run tests with coverage report and cost analysis:
```bash
npm run test:report
```

Enable watch mode for continuous testing during development:
```bash
npm run test:watch
```

### Contract Interaction Examples

#### Minting a Certificate (Contract Owner)

```clarity
;; Mint a certificate for a power drill
(contract-call? .GearProof mint-certificate
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; recipient address
  "Professional Cordless Drill"                     ;; name
  "DeWalt Industrial"                               ;; manufacturer
  "DCD996B"                                         ;; model
  "SN-2024-001234"                                  ;; serial-number
  "2024-01-15"                                      ;; manufacture-date
  "Power Tools"                                     ;; category
  (some u"ipfs://Qm...")                            ;; optional URI
)
;; Returns: (ok u1) - token ID
```

#### Authorizing a Manufacturer

```clarity
;; Contract owner authorizes a manufacturer
(contract-call? .GearProof authorize-manufacturer
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
)
;; Returns: (ok true)
```

#### Transferring a Certificate

```clarity
;; Transfer certificate from current owner to new owner
(contract-call? .GearProof transfer
  u1                                               ;; token-id
  tx-sender                                        ;; sender (must be current owner)
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7     ;; recipient
)
;; Returns: (ok true)
```

#### Querying Equipment Data

```clarity
;; Get complete equipment metadata
(contract-call? .GearProof get-equipment-data u1)
;; Returns: (ok (some {...equipment data...}))

;; Get provenance history
(contract-call? .GearProof get-provenance-history u1)
;; Returns: (ok (some [...transfer history...]))

;; Get complete certificate information
(contract-call? .GearProof get-certificate-info u1)
;; Returns: (ok {owner: ..., data: ..., history: ...})
```

#### Checking Authorization Status

```clarity
;; Check if an address is an authorized manufacturer
(contract-call? .GearProof is-authorized-manufacturer
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
)
;; Returns: true or false
```

#### Burning a Certificate

```clarity
;; Equipment owner permanently burns their certificate
(contract-call? .GearProof burn u1)
;; Returns: (ok true)
```

## Contract Functions Documentation

### Public Functions

#### `mint-certificate`
Mints a new equipment certificate NFT with associated metadata.

**Access**: Contract owner or authorized manufacturers only

**Parameters**:
- `recipient` (principal): Address to receive the certificate
- `name` (string-ascii 50): Equipment name
- `manufacturer` (string-ascii 50): Manufacturer name
- `model` (string-ascii 50): Model designation
- `serial-number` (string-ascii 50): Unique serial number
- `manufacture-date` (string-ascii 10): Date of manufacture
- `category` (string-ascii 30): Equipment category
- `uri` (optional string-utf8 256): Optional metadata URI

**Returns**: `(ok uint)` - Token ID of minted certificate

#### `transfer`
Transfers certificate ownership and records the transfer in provenance history.

**Access**: Current token owner only

**Parameters**:
- `token-id` (uint): ID of certificate to transfer
- `sender` (principal): Current owner address
- `recipient` (principal): New owner address

**Returns**: `(ok true)` on success

#### `authorize-manufacturer`
Grants minting privileges to a manufacturer address.

**Access**: Contract owner only

**Parameters**:
- `manufacturer` (principal): Address to authorize

**Returns**: `(ok true)` on success

#### `revoke-manufacturer`
Removes minting privileges from a manufacturer address.

**Access**: Contract owner only

**Parameters**:
- `manufacturer` (principal): Address to revoke

**Returns**: `(ok true)` on success

#### `burn`
Permanently destroys a certificate NFT.

**Access**: Token owner only

**Parameters**:
- `token-id` (uint): ID of certificate to burn

**Returns**: `(ok true)` on success

### Read-Only Functions

#### `get-last-token-id`
Returns the ID of the most recently minted certificate.

**Returns**: `(ok uint)` - Last token ID

#### `get-token-uri`
Retrieves the metadata URI for a certificate.

**Parameters**:
- `token-id` (uint): Certificate ID

**Returns**: `(ok (optional string-utf8))` - URI or none

#### `get-owner`
Returns the current owner of a certificate.

**Parameters**:
- `token-id` (uint): Certificate ID

**Returns**: `(ok (optional principal))` - Owner address or none

#### `get-equipment-data`
Retrieves complete metadata for a piece of equipment.

**Parameters**:
- `token-id` (uint): Certificate ID

**Returns**: `(ok (optional {...}))` - Equipment data or none

#### `get-provenance-history`
Returns the complete ownership transfer history.

**Parameters**:
- `token-id` (uint): Certificate ID

**Returns**: `(ok (optional (list {...})))` - Transfer history or none

#### `is-authorized-manufacturer`
Checks if an address has manufacturer authorization.

**Parameters**:
- `manufacturer` (principal): Address to check

**Returns**: `bool` - Authorization status

#### `get-certificate-info`
Retrieves all information about a certificate (owner, data, and history).

**Parameters**:
- `token-id` (uint): Certificate ID

**Returns**: `(ok {owner: ..., data: ..., history: ...})`

## Deployment Guide

### Local Development (Devnet)

1. Navigate to the contract directory:
```bash
cd GearProof_contract
```

2. Start a local Clarinet console:
```bash
clarinet console
```

3. The contract will be automatically deployed to the local environment.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply -p testnet
```

3. Verify deployment and note the contract address

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml` with production configuration

2. Conduct thorough testing on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments apply -p mainnet
```

4. Verify contract deployment on a Stacks blockchain explorer

5. Document the deployed contract address for production use

### Post-Deployment Steps

1. **Authorize Manufacturers**: Use the `authorize-manufacturer` function to grant minting privileges to verified manufacturers

2. **Test Core Functions**: Mint a test certificate to verify all functions work correctly

3. **Set Up Monitoring**: Implement monitoring for contract events and transactions

4. **Document Contract Address**: Share the deployed contract address with authorized parties

## Security Notes

### Access Control
- **Contract Owner Privileges**: Only the contract deployer can authorize/revoke manufacturers
- **Manufacturer Authorization**: Only authorized manufacturers and the contract owner can mint certificates
- **Transfer Restrictions**: Only the current token owner can initiate transfers
- **Burn Restrictions**: Only the token owner can burn their own certificates

### Data Integrity
- **Immutable Metadata**: Once minted, equipment metadata cannot be modified
- **Provenance Guarantees**: Ownership history is append-only and cannot be altered or deleted
- **On-Chain Storage**: All critical data stored directly on blockchain for permanence
- **Maximum History**: Provenance history limited to 50 entries per certificate to prevent unbounded storage growth

### Best Practices
1. **Manufacturer Verification**: Thoroughly vet manufacturers before granting authorization
2. **Serial Number Uniqueness**: Implement off-chain validation to prevent duplicate serial numbers
3. **URI Validation**: Verify URIs point to legitimate metadata sources (IPFS recommended)
4. **Regular Audits**: Periodically review authorized manufacturers list
5. **Backup Data**: Maintain off-chain records of on-chain data for redundancy
6. **Testing**: Always test on devnet and testnet before mainnet deployment
7. **Key Management**: Secure contract owner private keys using hardware wallets or multi-sig solutions

### Known Limitations
- Equipment metadata cannot be updated after minting - ensure accuracy before minting
- Provenance history limited to 50 transfers per certificate
- String length restrictions on metadata fields - plan data accordingly
- No built-in duplicate serial number prevention - requires off-chain validation

### Audit Recommendations
Before production deployment, consider:
- Professional smart contract audit by qualified security firm
- Formal verification of critical functions
- Stress testing with high transaction volumes
- Review of economic incentives and potential attack vectors

## License

Please refer to the LICENSE file in the repository for licensing information.

## Support and Contact

For questions, issues, or contributions, please open an issue in the repository or contact the development team.

## Version History

- **v1.0.0** - Initial release
  - SIP-009 NFT implementation
  - Equipment metadata storage
  - Provenance tracking
  - Manufacturer authorization system
  - Certificate burning functionality
