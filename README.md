# Vehicle Mint - NFT Vehicle Minting Platform

A Clarity smart contract for minting unique vehicle NFTs with randomized or custom attributes on the Stacks blockchain.

## Overview

Vehicle Mint allows users to mint vehicle NFTs with four core attributes: speed, handling, acceleration, and durability. Each vehicle is assigned a type based on its speed rating and can be minted with either randomly generated attributes or custom-defined values.

## Features

- **NFT Standard Compliance**: Implements SIP-009 NFT standard
- **Two Minting Options**: Random generation or custom attributes
- **Unique Vehicle Types**: Automatically categorized as Sports Car, Sedan, SUV, or Truck
- **Attribute System**: Four performance metrics (1-100 scale)
- **Supply Management**: Configurable maximum supply (default: 10,000)
- **Payment Required**: STX payment for minting
- **Transfer Support**: Standard NFT transfer functionality
- **Admin Controls**: Owner can adjust pricing and supply limits

## Vehicle Attributes

Each vehicle NFT contains the following attributes:

- **Speed** (1-100): Top speed capability
- **Handling** (1-100): Cornering and maneuverability
- **Acceleration** (1-100): 0-60 performance
- **Durability** (1-100): Damage resistance and longevity

### Vehicle Types

Vehicles are automatically categorized based on speed:

- **Sports Car**: Speed ≥ 80
- **Sedan**: Speed ≥ 60
- **SUV**: Speed ≥ 40
- **Truck**: Speed < 40

## Contract Functions

### Public Functions

#### `mint-random-vehicle`
```clarity
(mint-random-vehicle (name (string-ascii 50)))
```
Mints a vehicle with randomly generated attributes.
- **Cost**: 1 STX (1,000,000 microSTX)
- **Parameters**: Vehicle name (max 50 characters)
- **Returns**: Token ID of the minted vehicle

#### `mint-custom-vehicle`
```clarity
(mint-custom-vehicle (name (string-ascii 50)) (speed uint) (handling uint) (acceleration uint) (durability uint))
```
Mints a vehicle with custom-defined attributes.
- **Cost**: 2 STX (2,000,000 microSTX)
- **Parameters**: 
  - Vehicle name (max 50 characters)
  - Speed, handling, acceleration, durability (each 1-100)
- **Returns**: Token ID of the minted vehicle
- **Note**: All attributes must be between 1 and 100

#### `transfer`
```clarity
(transfer (token-id uint) (sender principal) (recipient principal))
```
Transfers a vehicle NFT to another address.
- **Parameters**: Token ID, sender address, recipient address
- **Authorization**: Must be called by the token owner

### Read-Only Functions

#### `get-last-token-id`
Returns the ID of the most recently minted token.

#### `get-token-uri`
Returns the base metadata URI for tokens.

#### `get-owner`
Returns the owner of a specific token ID.

#### `get-vehicle-attributes`
Returns all attributes for a specific vehicle.

#### `get-vehicle-metadata`
Returns metadata (name, mint time) for a specific vehicle.

#### `get-mint-price`
Returns the current minting price in microSTX.

#### `get-max-supply`
Returns the maximum supply of vehicles.

### Admin Functions

#### `set-mint-price`
```clarity
(set-mint-price (new-price uint))
```
Updates the minting price (owner only).

#### `set-max-supply`
```clarity
(set-max-supply (new-max uint))
```
Updates the maximum supply limit (owner only).

## Usage Examples

### Minting a Random Vehicle

```clarity
(contract-call? .vehicle-mint mint-random-vehicle "Lightning Bolt")
```

### Minting a Custom Vehicle

```clarity
(contract-call? .vehicle-mint mint-custom-vehicle 
  "Speed Demon" 
  u95  ;; speed
  u85  ;; handling
  u90  ;; acceleration
  u70  ;; durability
)
```

### Querying Vehicle Attributes

```clarity
(contract-call? .vehicle-mint get-vehicle-attributes u1)
```

### Transferring a Vehicle

```clarity
(contract-call? .vehicle-mint transfer u1 tx-sender 'SP2ABC...)
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Function can only be called by contract owner |
| u101 | `err-not-token-owner` | Caller is not the token owner |
| u102 | `err-invalid-attributes` | Attribute values are out of valid range (1-100) |
| u103 | `err-mint-limit-reached` | Maximum supply has been reached |

## Configuration

### Default Settings

- **Mint Price**: 1 STX (1,000,000 microSTX)
- **Custom Mint Price**: 2 STX (2,000,000 microSTX)
- **Max Supply**: 10,000 vehicles
- **Base URI**: `ipfs://vehicle-metadata/`

### Modifying Settings

Only the contract owner can modify these settings after deployment using the admin functions.

## Deployment

1. Deploy the contract to the Stacks blockchain
2. The deployer becomes the contract owner
3. All minting payments go to the contract owner address
4. Optionally adjust mint price and max supply using admin functions

## Technical Details

- **Language**: Clarity
- **Blockchain**: Stacks
- **NFT Standard**: SIP-009
- **Randomness**: Generated using block height and token ID
- **Storage**: On-chain attributes and metadata

## Security Considerations

- Contract owner is set at deployment and cannot be changed
- All attribute validations are enforced on-chain
- Payment is required before minting
- Token ownership is verified before transfers
- Supply limits are enforced

## License

This smart contract is provided as-is for educational and commercial use.

## Support

For issues, questions, or contributions, please refer to the project repository or contact the contract owner.