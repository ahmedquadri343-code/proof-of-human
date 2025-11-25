# Proof of Humanity Credits System

A decentralized identity verification and credit allocation system designed to establish and reward verified human participants in blockchain ecosystems.

## Overview

Proof of Humanity creates a trustless registry where verified humans can receive universal basic income-style credit distributions. The system prevents sybil attacks through multi-method identity verification while preserving user privacy.

## Core Concept

The protocol enables:
- Identity verification through multiple trusted methods
- Equitable credit distribution to verified humans
- Sybil-resistant registration system
- Privacy-preserving attestation mechanisms
- Fair resource allocation across the network

## Features

- **Multi-Method Verification**: Support various identity verification approaches
- **Verifier Network**: Decentralized network of trusted identity validators
- **Proof Submission**: Users submit cryptographic proofs of humanity
- **Credit Allocation**: Automated distribution to verified participants
- **Round-Based Distribution**: Periodic allocation cycles
- **Privacy Focused**: Minimal personal data stored on-chain

## Token Details

- **Name**: HumanityCredits
- **Symbol**: HUMAN
- **Decimals**: 6
- **Maximum Supply**: 3,000,000,000 HUMAN
- **Initial Allocation**: 1,500,000,000 HUMAN to registry admin

## User Roles

### Registry Admin
- Register and unregister verifiers
- Control verification system state
- Mint initial credit supply
- Update registry metadata
- Emergency system controls

### Identity Verifiers
- Review submitted proofs
- Allocate credits to verified humans
- Maintain system integrity
- Process verification requests

### Participants
- Submit proof of humanity
- Receive allocated credits
- Transfer credits freely
- Participate in verified ecosystem

## Verification Methods

The system supports multiple verification approaches (method-type parameter):

1. **Biometric Verification** (type: 1): Facial recognition or fingerprints
2. **Social Graph** (type: 2): Network analysis of social connections
3. **Video Interview** (type: 3): Live verification with trusted verifier
4. **Government ID** (type: 4): Document verification (minimal data stored)
5. **Vouching System** (type: 5): Existing verified humans vouch for newcomers
6. **Behavioral Analysis** (type: 6): AI-based pattern recognition
7. **Custom Methods** (type: 7+): Community-defined verification approaches

## Key Functions

### For Participants
```clarity
;; Submit proof of humanity
(submit-proof credits-requested verification-method attestation-data)

;; Transfer credits
(transfer amount sender recipient memo)
```

### For Verifiers
```clarity
;; Allocate credits to verified human
(allocate-credits amount human-address round-number verification-reference)
```

### For Administrators
```clarity
;; Register new verifier
(register-verifier verifier-address)

;; Toggle verification system
(toggle-verification)
```

## Distribution Rounds

Credits are allocated in periodic rounds to ensure fair distribution:

- **Round 1**: Initial registry participants
- **Round 2+**: Ongoing verification batches
- Each round tracked independently
- Prevents double-allocation
- Transparent distribution history

## Security Model

### Anti-Sybil Mechanisms
- Unique proof hashing prevents duplicates
- Multiple verification methods required
- Verifier consensus for suspicious cases
- Time-based rate limiting per address

### Privacy Preservation
- Attestation data as opaque buffers
- No personal identifiable information on-chain
- Zero-knowledge proof compatible
- Minimal storage footprint

## Integration Example

```clarity
;; Admin registers verifiers
(contract-call? .proof-of-humanity register-verifier 'SP2...)

;; User submits verification proof
(contract-call? .proof-of-humanity submit-proof u1000000 u3 0xabc...)

;; Verifier allocates credits after review
(contract-call? .proof-of-humanity allocate-credits u1000000 'SP3... u1 0xdef...)
```

## Use Cases

1. **Universal Basic Income**: Fair distribution to all verified humans
2. **Governance Systems**: One-human-one-vote mechanisms
3. **Airdrop Distribution**: Sybil-resistant token launches
4. **Access Control**: Human-only platform access
5. **Reputation Systems**: Build on verified identity foundation
6. **Grant Programs**: Equitable funding allocation
7. **Social Networks**: Authentic human-only communities

## Event Logging

All significant actions emit events:

```clarity
{
  event: "proof-submitted",
  proof-id: (buff 32),
  applicant: principal,
  credits-requested: uint,
  method-type: uint
}

{
  event: "credits-allocated",
  verification-ref: (buff 32),
  human: principal,
  credit-amount: uint,
  round-number: uint
}
```

## Testing

Comprehensive test coverage:
- Proof submission validation
- Verifier authorization
- Credit allocation flows
- Duplicate prevention
- Access control
- Round tracking
- System pause functionality

## Deployment Guide

```bash
# Verify contract
clarinet check

# Run test suite
clarinet test

# Deploy to testnet
clarinet deploy --testnet

# Register initial verifiers
clarinet console

# Deploy to mainnet
clarinet deploy --mainnet
```

## Best Practices

### For Verifiers
- Thoroughly review attestation data
- Maintain consistent standards
- Document verification decisions
- Report suspicious patterns
- Participate in verifier governance

### For Participants
- Use strongest verification method available
- Keep attestation data secure
- Participate honestly
- Report system issues
- Engage with community

## Roadmap

- [ ] Multi-signature verifier decisions
- [ ] Reputation scoring for verifiers
- [ ] Appeal mechanism for rejected proofs
- [ ] Integration with existing identity protocols
- [ ] Cross-chain verification bridges
- [ ] Automated renewal system
- [ ] Decentralized verifier elections

## Economic Model

The system implements sustainable tokenomics:
- Fixed maximum supply prevents inflation
- Periodic distribution maintains engagement
- Burned tokens on proof submission create scarcity
- Transfer freedom enables market pricing
- Verifier incentives through fees (future)

## Privacy Considerations

The protocol prioritizes user privacy:
- No KYC data stored on-chain
- Attestation buffers are opaque
- Verification methods abstracted
- Personal details kept off-ledger
- Compatible with ZK proofs

## Governance

Future decentralization path:
1. Registry admin maintains emergency controls
2. Verifier set expands through community nomination
3. On-chain governance for parameter updates
4. Eventually transition to DAO control
5. Community-driven verification standards

## Contributing

We welcome contributions in:
- Additional verification methods
- Security audits
- Integration tools
- Documentation improvements
- Community building