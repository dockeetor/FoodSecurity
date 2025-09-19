# FoodSecurity Smart Contract

FoodSecurity is a comprehensive synthetic assets smart contract built on the Stacks blockchain using Clarity. It enables the creation, trading, and tracking of synthetic assets representing investments in revolutionary food technologies including vertical farming, lab-grown meat, and food innovation.

## 🌟 Features

- **Multi-Asset Support**: Create and manage three types of food innovation assets:
  - Vertical Farming (Asset Type 1)
  - Lab-Grown Meat (Asset Type 2)
  - Food Innovation (Asset Type 3)
- **Asset Creation**: Contract owner can create new synthetic assets with custom parameters
- **Token Trading**: Users can purchase and transfer synthetic asset tokens
- **Performance Tracking**: Real-time monitoring of asset performance with percentage calculations
- **Balance Management**: Track user balances across all asset types
- **Asset Lifecycle**: Activate/deactivate assets as needed
- **Access Control**: Owner-only functions for asset management and performance updates

## 🔧 Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Contract Version**: 1.0.0
- **Architecture**: Map-based storage with modular functions

### Data Structures

#### Assets Map
```clarity
{
  name: (string-ascii 50),
  asset-type: uint,
  total-supply: uint,
  price-per-unit: uint,
  creator: principal,
  created-at: uint,
  is-active: bool
}
```

#### Balance Map
```clarity
{
  owner: principal,
  asset-id: uint,
  balance: uint
}
```

#### Performance Map
```clarity
{
  current-value: uint,
  performance-percentage: uint,
  is-positive: bool,
  last-updated: uint
}
```

## 📦 Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) CLI tool
- Node.js (for development tools)
- Stacks wallet for deployment

### Setup
1. Clone the repository:
```bash
git clone <repository-url>
cd FoodSecurity
```

2. Install Clarinet (if not already installed):
```bash
curl -L https://github.com/hirosystems/clarinet/releases/latest/download/clarinet-linux-x64.tar.gz | tar xz
sudo mv clarinet /usr/local/bin
```

3. Navigate to the contract directory:
```bash
cd FoodSecurity_contract
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## 🚀 Usage Examples

### Creating a New Asset (Owner Only)
```clarity
(contract-call? .FoodSecurity create-asset
  "VegTech Innovations"
  u1  ;; Vertical Farming type
  u1000000  ;; 1 million tokens
  u100)     ;; 100 microSTX per token
```

### Purchasing Tokens
```clarity
(contract-call? .FoodSecurity purchase-tokens
  u1    ;; Asset ID
  u100) ;; Amount to purchase
```

### Transferring Tokens
```clarity
(contract-call? .FoodSecurity transfer-tokens
  u1                           ;; Asset ID
  u50                          ;; Amount
  'SP1K1A1PMGW2BV4WE7ZQ7HPFZ7FWCN2GD3T4R5S6) ;; Recipient
```

### Checking Asset Performance
```clarity
(contract-call? .FoodSecurity get-asset-performance u1)
```

### Getting User Balance
```clarity
(contract-call? .FoodSecurity get-balance
  'SP1K1A1PMGW2BV4WE7ZQ7HPFZ7FWCN2GD3T4R5S6
  u1)
```

## 📋 Contract Functions Documentation

### Public Functions

#### `create-asset`
Creates a new synthetic asset (owner only).
- **Parameters**:
  - `name`: Asset name (max 50 characters)
  - `asset-type`: 1=Vertical Farming, 2=Lab-Grown Meat, 3=Food Innovation
  - `total-supply`: Total token supply
  - `initial-price`: Price per token in microSTX
- **Returns**: Asset ID
- **Access**: Contract owner only

#### `purchase-tokens`
Purchase tokens of an existing asset.
- **Parameters**:
  - `asset-id`: ID of the asset
  - `amount`: Number of tokens to purchase
- **Returns**: Amount purchased
- **Access**: Public

#### `transfer-tokens`
Transfer tokens between users.
- **Parameters**:
  - `asset-id`: ID of the asset
  - `amount`: Number of tokens to transfer
  - `recipient`: Recipient's principal address
- **Returns**: Amount transferred
- **Access**: Public

#### `update-asset-performance`
Update asset performance metrics (owner only).
- **Parameters**:
  - `asset-id`: ID of the asset
  - `new-value`: New asset value
- **Returns**: Success boolean
- **Access**: Contract owner only

#### `deactivate-asset`
Deactivate an asset (owner only).
- **Parameters**:
  - `asset-id`: ID of the asset to deactivate
- **Returns**: Success boolean
- **Access**: Contract owner only

### Read-Only Functions

#### `get-asset`
Retrieve asset details.
- **Parameters**: `asset-id`
- **Returns**: Asset data or none

#### `get-balance`
Get user's token balance for specific asset.
- **Parameters**: `owner`, `asset-id`
- **Returns**: Balance data

#### `get-asset-performance`
Get asset performance data.
- **Parameters**: `asset-id`
- **Returns**: Performance data or none

#### `get-total-assets`
Get total number of created assets.
- **Returns**: Total asset count

#### `get-contract-owner`
Get contract owner address.
- **Returns**: Owner principal

#### `get-asset-type-name`
Get human-readable asset type name.
- **Parameters**: `asset-type`
- **Returns**: Asset type string

#### `has-tokens`
Check if user owns tokens of specific asset.
- **Parameters**: `owner`, `asset-id`
- **Returns**: Boolean

## 🌐 Deployment Guide

### Local Development (Devnet)
```bash
clarinet integrate
```

### Testnet Deployment
1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment
1. Configure mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing on testnet
3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## 🔒 Security Considerations

### Access Control
- **Owner Privileges**: Only contract owner can create assets, update performance, and deactivate assets
- **Validation**: All functions include comprehensive input validation
- **Balance Checks**: Insufficient balance protection prevents over-spending

### Error Handling
- `ERR-NOT-AUTHORIZED (u401)`: Unauthorized access attempt
- `ERR-ASSET-NOT-FOUND (u404)`: Asset doesn't exist or is inactive
- `ERR-INVALID-AMOUNT (u400)`: Invalid amount provided
- `ERR-INSUFFICIENT-BALANCE (u402)`: Insufficient token balance
- `ERR-ASSET-EXISTS (u409)`: Asset already exists

### Best Practices
- Always validate asset existence before operations
- Check asset active status before trading
- Verify sufficient balances before transfers
- Use read-only functions for data queries to avoid gas costs

### Audit Recommendations
- Test all edge cases thoroughly
- Verify arithmetic operations don't overflow
- Ensure proper access control implementation
- Validate all user inputs

## 📊 Asset Types

| Type ID | Name | Description |
|---------|------|-------------|
| 1 | Vertical Farming | Indoor agriculture and hydroponic systems |
| 2 | Lab-Grown Meat | Cultured meat and cellular agriculture |
| 3 | Food Innovation | General food technology and innovation |

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Test your changes with Clarinet
4. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🔗 Resources

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)
- [Stacks Explorer](https://explorer.stacks.co/)

---

**Disclaimer**: This smart contract is for educational and demonstration purposes. Always conduct thorough testing and security audits before deploying to mainnet with real value.