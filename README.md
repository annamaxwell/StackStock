# StackStock - Decentralized Inventory Management System

## Overview

StackStock is a comprehensive, decentralized inventory management system built on the Stacks blockchain. It provides businesses with a transparent, immutable, and secure way to manage their inventory operations while leveraging the power of Bitcoin's security through Stacks' unique Proof of Transfer consensus mechanism.

## Features

### **Core Inventory Management**
- Add, update, and track inventory items with detailed metadata
- Unique SKU-based item identification system
- Real-time stock level monitoring
- Comprehensive item information including supplier details and pricing

### **Multi-User Access Control**
- Owner-based authorization system
- Granular user permissions
- Secure role management for team collaboration

### **Movement Tracking**
- Complete audit trail for all stock movements
- Detailed logging of stock additions and removals
- Timestamp and user tracking for accountability
- Customizable movement reasons for better record-keeping

### **Batch Operations**
- Efficient batch stock updates
- Process multiple inventory changes in a single transaction
- Reduced gas costs for bulk operations

### **Advanced Querying**
- Search items by ID or SKU
- Comprehensive movement history
- User authorization status checking

## Technical Specifications

### Smart Contract Details
- **Language**: Clarity
- **Blockchain**: Stacks (Bitcoin Layer 2)
- **Contract Type**: Inventory Management System
- **Security**: Multi-level authorization with owner controls

### Data Structures

#### Inventory Items
```clarity
{
    sku: string-ascii 32,
    name: string-ascii 64,
    description: string-ascii 256,
    quantity: uint,
    unit-price: uint,
    category: string-ascii 32,
    supplier: string-ascii 64,
    created-at: uint,
    updated-at: uint,
    owner: principal
}
```

#### Movement Records
```clarity
{
    item-id: uint,
    movement-type: string-ascii 16,
    quantity: uint,
    reason: string-ascii 128,
    timestamp: uint,
    user: principal
}
```

## Installation & Deployment

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks account with STX tokens for deployment
- Node.js 16+ (for frontend integration)

### Deployment Steps

1. **Clone the Repository**
   ```bash
   git clone https://github.com/annamaxwell/StackStock
   cd StackStock
   ```

2. **Install Dependencies**
   ```bash
   clarinet check
   ```

3. **Run Tests**
   ```bash
   clarinet test
   ```

4. **Deploy to Testnet**
   ```bash
   clarinet deploy --testnet
   ```

5. **Deploy to Mainnet**
   ```bash
   clarinet deploy --mainnet
   ```

## Usage Guide

### Contract Functions

#### Public Functions

##### Authorization Management
- `authorize-user(user: principal)` - Grant inventory access to a user
- `revoke-user(user: principal)` - Remove user access

##### Inventory Operations
- `add-item(...)` - Add new inventory item
- `update-item(...)` - Update existing item details
- `add-stock(item-id, quantity, reason)` - Increase item quantity
- `remove-stock(item-id, quantity, reason)` - Decrease item quantity
- `batch-update-stock(updates)` - Process multiple stock changes

#### Read-Only Functions
- `get-item(item-id)` - Retrieve item by ID
- `get-item-by-sku(sku)` - Retrieve item by SKU
- `get-movement(movement-id)` - Get movement record
- `is-user-authorized(user)` - Check user authorization

### Example Usage

#### Adding a New Item
```clarity
(contract-call? .stackstock add-item
    "LAPTOP001"
    "Gaming Laptop"
    "High-performance gaming laptop with RTX 4080"
    u50
    u150000
    "Electronics"
    "TechSupplier Inc"
)
```

#### Updating Stock
```clarity
(contract-call? .stackstock add-stock u1 u25 "Weekly restock")
```

#### Batch Operations
```clarity
(contract-call? .stackstock batch-update-stock 
    (list 
        {item-id: u1, quantity: u10, operation: "ADD", reason: "Restock"}
        {item-id: u2, quantity: u5, operation: "OUT", reason: "Sale"}
    )
)
```

## Error Codes

| Code | Description |
|------|-------------|
| u100 | Owner only operation |
| u101 | Item not found |
| u102 | Insufficient quantity |
| u103 | Invalid quantity |
| u104 | Unauthorized user |
| u105 | Duplicate SKU |
| u106 | Invalid input parameter |
| u107 | Empty or invalid string |

## Security Considerations

### Access Control
- Only the contract owner can authorize/revoke users
- Authorized users can perform inventory operations
- All operations are logged with user attribution

### Data Integrity
- Immutable audit trail for all movements
- Duplicate SKU prevention
- Quantity validation before stock operations

### Best Practices
- Always check authorization before operations
- Use descriptive reasons for movement tracking
- Regularly audit user permissions
- Monitor movement logs for unusual activity

## Development

### Project Structure
```
stackstock/
├── contracts/
│   └── stackstock.clar
├── tests/
│   └── stackstock_test.ts
├── settings/
│   └── Devnet.toml
├── Clarinet.toml
└── README.md
```

## API Integration

### Frontend Integration Example
```javascript
import { StacksMainnet, StacksTestnet } from '@stacks/network';
import { makeContractCall, broadcastTransaction } from '@stacks/transactions';

const addItem = async (itemData) => {
    const txOptions = {
        contractAddress: 'ST1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE',
        contractName: 'stackstock',
        functionName: 'add-item',
        functionArgs: [
            stringAsciiCV(itemData.sku),
            stringAsciiCV(itemData.name),
            stringAsciiCV(itemData.description),
            uintCV(itemData.quantity),
            uintCV(itemData.unitPrice),
            stringAsciiCV(itemData.category),
            stringAsciiCV(itemData.supplier)
        ],
        senderKey: privateKey,
        network: new StacksTestnet(),
    };
    
    const transaction = await makeContractCall(txOptions);
    return broadcastTransaction(transaction, network);
};
```

## Contributing

We welcome contributions! Please follow these steps:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

### Coding Standards
- Follow Clarity best practices
- Add comprehensive comments
- Include unit tests
- Update documentation


## Support & Community

- **Documentation**: [StackStock Docs](https://stackstock.docs.com)
- **Discord**: [Join our community](https://discord.gg/stackstock)
- **Twitter**: [@StackStockApp](https://twitter.com/stackstockapp)
- **Issues**: [GitHub Issues](https://github.com/yourusername/stackstock/issues)

## Acknowledgments

- Built on [Stacks](https://stacks.co) blockchain
- Inspired by traditional inventory management systems
- Community feedback and contributions