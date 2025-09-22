# Lumina Canvas - Art Genesis Contract

A sophisticated generative art NFT smart contract built on Stacks blockchain using Clarity language. The Art Genesis contract creates unique, algorithmically-generated digital art pieces with built-in rarity mechanics and full NFT functionality.

## Overview

Lumina Canvas revolutionizes digital art creation by combining blockchain technology with algorithmic art generation. Each minted NFT is unique, with art parameters generated pseudorandomly based on block data and user addresses, ensuring no two pieces are identical.

## Features

### 🎨 Generative Art Engine
- **Algorithmic Generation**: Each NFT has unique parameters including color palette, complexity level, pattern type, and symmetry
- **Pseudorandom Seeding**: Uses block height and sender address to generate truly unique seeds
- **Rarity Scoring**: Automatic rarity calculation based on generated parameters

### 🏆 NFT Standard Compliance
- **Full Transfer Support**: Standard NFT transfer, approve, and ownership functions
- **Operator Approvals**: Support for marketplace integrations and batch operations
- **Metadata URIs**: Configurable base URI for off-chain metadata

### 💰 Economic Model
- **Fixed Mint Price**: 1 STX per artwork (1,000,000 microSTX)
- **Limited Supply**: Maximum 10,000 unique artworks
- **Owner Controls**: Admin functions for managing minting and metadata

## Art Parameters

Each generated artwork includes:

- **Color Palette** (0-7): Determines the color scheme used
- **Complexity** (1-5): Controls the intricacy of patterns
- **Pattern Type** (0-11): Defines the base pattern structure
- **Symmetry** (boolean): Whether the piece has symmetrical properties

## Rarity System

Rarity scores are calculated using:
- Base score: 100 points
- Color palette bonus: parameter × 10 points
- Complexity bonus: parameter × 15 points
- Pattern bonus: parameter × 5 points
- Symmetry bonus: 50 points if symmetrical

Higher scores indicate rarer pieces.

## Contract Functions

### Public Functions

#### `mint-artwork()`
Mint a new generative art NFT
- **Cost**: 1 STX
- **Returns**: Token ID of minted artwork
- **Requirements**: Minting must be enabled, supply limit not reached

#### `transfer(token-id, sender, recipient)`
Transfer an NFT between addresses
- **Requirements**: Must be token owner or approved

#### `approve(token-id, spender)`
Approve another address to transfer a specific token

#### `set-approved-for-all(operator, approved)`
Set approval for all tokens to an operator

### Admin Functions (Owner Only)

#### `set-base-uri(new-base-uri)`
Update the base URI for token metadata

#### `toggle-mint()`
Enable or disable minting functionality

### Read-Only Functions

#### `get-artwork-details(token-id)`
Returns complete artwork information including:
- Owner address
- Generation seed
- Art parameters
- Creation block
- Rarity score

#### `get-total-supply()`
Returns the current number of minted artworks

#### `is-approved(token-id, spender)`
Check if an address is approved to transfer a token

#### `get-mint-enabled()`
Check if minting is currently enabled

## Deployment

### Prerequisites
- Stacks CLI installed
- Testnet/Mainnet STX for deployment
- Clarinet for local testing (optional)

### Deploy Steps

```bash
# Deploy to testnet
stx deploy_contract art-genesis art-genesis.clar --testnet

# Deploy to mainnet
stx deploy_contract art-genesis art-genesis.clar --mainnet
```

## Usage Examples

### Minting an Artwork

```clarity
;; Mint a new artwork (costs 1 STX)
(contract-call? .art-genesis mint-artwork)
```

### Viewing Artwork Details

```clarity
;; Get details for token ID 1
(contract-call? .art-genesis get-artwork-details u1)
```

### Transferring an NFT

```clarity
;; Transfer token ID 1 from current owner to recipient
(contract-call? .art-genesis transfer u1 tx-sender 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Project Structure

```
lumina-canvas/
├── contracts/
│   └── art-genesis.clar          # Main contract file
├── tests/
│   ├── art-genesis.test.ts       # Contract tests
│   └── utils.ts                  # Test utilities
├── scripts/
│   ├── deploy.ts                 # Deployment script
│   └── mint.ts                   # Minting utilities
├── frontend/
│   ├── src/                      # Frontend application
│   └── public/                   # Static assets
├── metadata/
│   └── api/                      # Metadata API endpoints
└── README.md
```

## Development

### Local Testing with Clarinet

```bash
# Initialize Clarinet project
clarinet new lumina-canvas
cd lumina-canvas

# Add the contract
cp art-genesis.clar contracts/

# Run tests
clarinet test

# Check contract
clarinet check
```

### Running Tests

```bash
npm test
# or
yarn test
```

## Frontend Integration

Example integration with Stacks.js:

```javascript
import { ContractCallRegularOptions, makeContractCall } from '@stacks/transactions';

// Mint artwork
const mintArtwork = async () => {
  const contractCallOptions = {
    contractAddress: 'SP...',  // Your deployed contract address
    contractName: 'art-genesis',
    functionName: 'mint-artwork',
    functionArgs: [],
    senderKey: 'your-private-key',
    fee: 1000,
    network: 'testnet' // or 'mainnet'
  };
  
  const transaction = await makeContractCall(contractCallOptions);
  // Broadcast transaction...
};
```

## Security Considerations

- Contract owner has administrative privileges (toggle minting, set URIs)
- Payment is automatically transferred to contract owner on minting
- No withdrawal function implemented - payments are immediate
- Pseudorandom generation is deterministic but unpredictable

## Roadmap

- [ ] Add breeding/evolution mechanics
- [ ] Implement artist royalty system
- [ ] Add collaborative artwork creation
- [ ] Dynamic trait modification
- [ ] Marketplace integration
- [ ] Mobile app development

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

For questions or support:
- Create an issue on GitHub
- Join our Discord community
- Email: support@lumina-canvas.art

## Acknowledgments

Built with love for the Stacks ecosystem and digital art community.