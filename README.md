# IdentityLayer

A decentralized identity protocol smart contract built on the Stacks blockchain, enabling self-sovereign identity management with privacy-preserving features and verifiable credentials.

## Overview

IdentityLayer is a comprehensive digital identity solution that represents decentralized ID protocols, privacy technology, and self-sovereign identity adoption. The contract provides a complete framework for identity registration, verifiable credential issuance, privacy consent management, and reputation tracking, all while maintaining user control over their personal data.

## Features

### Identity Management
- Decentralized identity (DID) registration and management
- Self-sovereign identity control with user-owned data
- Identity activation and deactivation for privacy
- Reputation scoring system for trust building
- Automatic governance token distribution to identity holders

### Verifiable Credentials
- Standards-based credential issuance by authorized entities
- Credential verification and validation
- Expiration management for time-bound credentials
- Credential revocation capabilities
- Hash-based credential integrity verification

### Privacy & Consent
- Granular privacy consent management
- Time-bound consent permissions
- Consent revocation capabilities
- Privacy-preserving data sharing controls

### Governance Token
- Fungible token (IDL) for protocol governance
- Initial token distribution upon identity registration
- Token transfer functionality
- SIP-010 compliant token implementation

### Authorization System
- Multi-level authorization for credential issuers
- Contract owner controls for issuer management
- Issuer activation and revocation
- Access control for sensitive operations

## Technical Specifications

### Blockchain Details
- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Token Standard**: SIP-010 (Fungible Token)

### Token Information
- **Token Name**: IdentityLayer Token
- **Token Symbol**: IDL
- **Decimals**: 6
- **Initial Supply**: 1,000,000 tokens per registered identity
- **Metadata URI**: https://identitylayer.io/token-metadata.json

### Contract Components

#### Data Structures
- **Identities**: Maps principals to DID information, timestamps, status, and reputation
- **Credentials**: Stores verifiable credentials with issuer, holder, and validity data
- **Authorized Issuers**: Registry of entities permitted to issue credentials
- **Privacy Consents**: Tracks user consent for data sharing with verifiers
- **Token Balances**: Maintains governance token balances

#### Error Codes
- `u100` - Owner-only operation
- `u101` - Not authorized
- `u102` - Identity already exists
- `u103` - Identity not found
- `u104` - Invalid credential
- `u105` - Credential expired
- `u106` - Already verified
- `u107` - Invalid issuer

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- [Stacks CLI](https://docs.stacks.co/docs/stacks-cli) (for deployment)
- Node.js v14+ (optional, for testing)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd IdentityLayer
```

2. Navigate to the contract directory:
```bash
cd IdentityLayer_contract
```

3. Verify the installation:
```bash
clarinet check
```

4. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Register a New Identity

```clarity
;; Register a decentralized identity
(contract-call? .IdentityLayer register-identity "did:stack:example123")
```

This function:
- Creates a new identity record for the caller
- Sets initial reputation score to 100
- Mints 1,000,000 IDL governance tokens
- Returns `(ok true)` on success

### Issue a Verifiable Credential

```clarity
;; Issue a credential (must be an authorized issuer)
(contract-call? .IdentityLayer issue-credential
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; holder
    "ProofOfIdentity"                               ;; credential type
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; credential hash
    u1000000)                                       ;; expires at block height
```

### Grant Privacy Consent

```clarity
;; Grant consent to a verifier for data access
(contract-call? .IdentityLayer grant-consent
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; verifier
    u1000000)                                     ;; consent expires at block height
```

### Verify a Credential

```clarity
;; Verify if a credential is valid
(contract-call? .IdentityLayer verify-credential u1)
```

Returns credential validation status with holder, issuer, and type information.

### Check Identity Information

```clarity
;; Get identity details
(contract-call? .IdentityLayer get-identity 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Transfer Governance Tokens

```clarity
;; Transfer IDL tokens
(contract-call? .IdentityLayer transfer
    u10000                                        ;; amount
    tx-sender                                     ;; sender
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7) ;; recipient
```

## Contract Functions Documentation

### Public Functions

#### Identity Management

**`register-identity`**
```clarity
(define-public (register-identity (did (string-ascii 128))))
```
Registers a new decentralized identity for the caller. Mints initial governance tokens and sets up identity record.

**`update-identity`**
```clarity
(define-public (update-identity (did (string-ascii 128))))
```
Updates the DID information for an existing identity.

**`deactivate-identity`**
```clarity
(define-public (deactivate-identity))
```
Deactivates the caller's identity (soft delete for privacy preservation).

#### Credential Management

**`authorize-issuer`**
```clarity
(define-public (authorize-issuer (issuer principal) (name (string-ascii 64))))
```
Authorizes an entity to issue credentials. Owner-only function.

**`revoke-issuer`**
```clarity
(define-public (revoke-issuer (issuer principal)))
```
Revokes an issuer's authorization. Owner-only function.

**`issue-credential`**
```clarity
(define-public (issue-credential
    (holder principal)
    (credential-type (string-ascii 64))
    (credential-hash (buff 32))
    (expires-at uint)))
```
Issues a verifiable credential to an identity holder. Requires authorized issuer status.

**`revoke-credential`**
```clarity
(define-public (revoke-credential (credential-id uint)))
```
Revokes a previously issued credential. Only the original issuer can revoke.

#### Privacy & Consent

**`grant-consent`**
```clarity
(define-public (grant-consent (verifier principal) (expires-at uint)))
```
Grants time-bound consent for a verifier to access identity data.

**`revoke-consent`**
```clarity
(define-public (revoke-consent (verifier principal)))
```
Revokes previously granted consent.

#### Token Functions

**`transfer`**
```clarity
(define-public (transfer (amount uint) (sender principal) (recipient principal)))
```
Transfers IDL governance tokens between accounts.

**`increase-reputation`**
```clarity
(define-public (increase-reputation (user principal) (amount uint)))
```
Increases a user's reputation score.

### Read-Only Functions

**`get-identity`** - Retrieves identity information for a principal
**`get-credential`** - Retrieves credential information by ID
**`verify-credential`** - Validates credential status and expiration
**`has-consent`** - Checks if active consent exists between holder and verifier
**`is-authorized-issuer`** - Verifies if a principal is an authorized issuer
**`get-total-identities`** - Returns the total number of registered identities
**`get-total-credentials`** - Returns the total number of issued credentials
**`get-balance`** - Returns token balance for an account
**`get-total-supply`** - Returns total token supply
**`get-token-info`** - Returns token metadata
**`get-reputation`** - Returns reputation score for a user
**`owns-credential`** - Checks if a holder owns a specific credential

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

3. Verify the deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Update mainnet configuration in `settings/Mainnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

### Post-Deployment Steps

1. Authorize initial credential issuers:
```clarity
(contract-call? .IdentityLayer authorize-issuer '<issuer-principal> "Issuer Name")
```

2. Verify contract initialization:
```clarity
(contract-call? .IdentityLayer get-total-identities)
(contract-call? .IdentityLayer is-authorized-issuer '<owner-principal>)
```

3. Test core functionality with a test identity registration

## Security Notes

### Best Practices

1. **Identity Management**
   - Always verify identity existence before operations
   - Use deactivation instead of deletion for privacy preservation
   - Monitor reputation scores for unusual patterns

2. **Credential Issuance**
   - Only authorize trusted entities as credential issuers
   - Validate credential expiration dates before issuance
   - Use cryptographic hashes for credential integrity
   - Regularly audit authorized issuers

3. **Privacy & Consent**
   - Always check consent before accessing identity data
   - Implement time-bound consents with reasonable expiration
   - Respect consent revocation immediately
   - Never share data without explicit consent

4. **Token Security**
   - Verify sender authorization in all transfer operations
   - Check balance sufficiency before transfers
   - Monitor for unusual token transfer patterns

5. **Access Control**
   - Protect owner-only functions from unauthorized access
   - Validate all input parameters
   - Use error codes consistently for proper error handling

### Known Limitations

- The contract owner has privileged access to authorize/revoke issuers
- Token transfers do not emit events (consider adding event logging)
- Reputation increases are not access-controlled beyond identity existence
- No built-in mechanism for identity recovery if keys are lost

### Audit Recommendations

Before mainnet deployment, consider:
- Third-party security audit of the contract code
- Stress testing with high transaction volumes
- Edge case testing for all public functions
- Gas optimization review
- Multi-signature implementation for owner functions

## License

This project is licensed under the terms specified in the LICENSE file.

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description

## Support

For questions, issues, or feature requests:
- Open an issue in the repository
- Review existing documentation
- Check the Clarity language reference: https://docs.stacks.co/clarity

## Resources

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity)
- [SIP-010 Token Standard](https://github.com/stacksgov/sips/blob/main/sips/sip-010/sip-010-fungible-token-standard.md)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)
- [Decentralized Identity Foundation](https://identity.foundation/)
