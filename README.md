
A blockchain-based platform enabling restaurants to provide verifiable, tamper-proof allergen information for their menu items. This system ensures transparency and trust between food establishments and customers with dietary restrictions or allergies.

## Overview

The Food Allergy Alert System allows restaurants to register on the blockchain and maintain detailed allergen profiles for each dish they serve. Customers can verify allergen information directly on-chain, creating an immutable record that builds trust and accountability.

## Core Features

### Restaurant Management
- Register restaurants with verifiable contact information
- Update restaurant status (active/inactive)
- Track registration timestamps and operator details

### Dish Registration
- Add menu items with comprehensive details
- Associate dishes with specific restaurants
- Include pricing, descriptions, and availability status

### Allergen Tracking
- Record detailed allergen information for each dish
- Support for severity levels (low, medium, high, severe)
- Track contamination risk and cross-contact warnings
- Include preparation notes and safety information

### Verification System
- Customers can verify allergen information on-chain
- Track verification requests with timestamps
- Build trust through transparency

### Alert System
- Generate allergen alerts for specific dishes
- Include severity classifications
- Maintain alert history for auditing

## Data Structure

The contract maintains several data maps:
- **Restaurants**: Core restaurant information and status
- **Dishes**: Menu items with pricing and descriptions
- **Allergen Records**: Detailed allergen profiles per dish
- **Verifications**: Customer verification requests
- **Alerts**: Generated allergen warnings

## Security Features

- Owner-only administrative functions
- Restaurant-specific update permissions
- Immutable verification records
- Timestamp tracking for all transactions

## Use Cases

1. **For Restaurants**: Demonstrate commitment to customer safety by maintaining transparent allergen records
2. **For Customers**: Access verified allergen information before ordering
3. **For Health Authorities**: Audit allergen disclosure compliance
4. **For Insurance**: Reference verified records in case of incidents

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
clarinet check
```

### Running Tests

```bash
npm test
```

## Contract Functions

### Public Functions
- `register-restaurant`: Register a new restaurant
- `add-dish`: Add a menu item
- `record-allergen-info`: Add allergen information for a dish
- `verify-allergen-info`: Customer verification request
- `generate-alert`: Create an allergen alert
- `update-restaurant-status`: Toggle restaurant active status
- `update-dish-availability`: Toggle dish availability

### Read-Only Functions
- `get-restaurant`: Retrieve restaurant details
- `get-dish`: Retrieve dish information
- `get-allergen-info`: Get allergen details for a dish
- `get-verification`: Check verification record
- `get-alert`: Retrieve alert information
- `is-restaurant-active`: Check restaurant status
- `is-dish-available`: Check dish availability

## Technical Details

- Built with Clarity smart contract language
- Designed for Stacks blockchain
- No external dependencies or cross-contract calls
- Simple, clean implementation focused on core functionality

## License

MIT License
