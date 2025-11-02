# Ticketing Anti-Scalping System

NFT-based event ticketing system preventing scalping through transfer restrictions and verified resale mechanisms, ensuring fair pricing and authentic tickets.

## Overview

The Ticketing Anti-Scalping System revolutionizes event ticketing by leveraging NFTs to prevent scalping, enforce pricing caps, and verify ticket authenticity. Each ticket is a unique NFT with embedded transfer rules and resale restrictions.

## Features

- **NFT Tickets**: Each ticket is a unique non-fungible token
- **Pricing Caps**: Maximum resale price enforcement
- **Transfer Restrictions**: Controlled secondary market
- **Authenticity Verification**: Cryptographic proof prevents duplication
- **Event Management**: Organizers create and manage events
- **Resale Controls**: Verified resale marketplace

## Getting Started

```bash
git clone https://github.com/eze124120/Ticketing-Anti-Scalping.git
cd Ticketing-Anti-Scalping
npm install
clarinet check
```

## Contract Interface

- `create-event`: Initialize new event with tickets
- `mint-ticket`: Issue ticket NFT to buyer
- `transfer-ticket`: Transfer with price cap validation
- `verify-ticket`: Check authenticity
- `list-for-resale`: List ticket on verified marketplace
- `complete-resale`: Execute verified resale transaction

## Use Cases

- Concert tickets
- Sports events
- Theater performances
- Conferences
- Exclusive events

## Security

- Immutable ticket metadata
- Transfer authorization required
- Price cap enforcement
- Duplicate prevention
- Organizer controls

Built with Clarity on Stacks blockchain.
