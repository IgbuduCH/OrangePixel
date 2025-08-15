# 🎮 OrangePixel Gaming Platform

A decentralized gaming platform built on the Stacks blockchain that enables true ownership of in-game assets, player achievements, and cross-game progression while leveraging Bitcoin's security.

## 🌟 Features

### 🎯 Core Gaming Features
- **Player Profiles**: Create unique gaming identities with cross-game statistics
- **Score Tracking**: Submit and track high scores across all platform games
- **Achievement System**: Earn blockchain-verified achievements with STX rewards
- **Cross-Game Progress**: Maintain your gaming reputation across all OrangePixel games

### 🎨 NFT Gaming Assets
- **In-Game Items**: Purchase, own, and trade NFT items across games
- **Rarity System**: Items with different rarity levels (Common, Rare, Epic, Legendary)
- **True Ownership**: Your items are stored on-chain and truly belong to you
- **Marketplace Ready**: Items can be traded on secondary markets

### 🔗 Blockchain Integration
- **Stacks Smart Contracts**: Built with Clarity for security and transparency
- **Bitcoin Security**: Leverages Bitcoin's security through Stacks' Proof of Transfer
- **STX Integration**: Use STX tokens for purchases and receive rewards
- **Decentralized**: No central authority controls your assets or progress

## 🏗️ Smart Contract Architecture

The OrangePixel platform consists of a main smart contract that manages:

- **Games Registry**: Developers can register games on the platform
- **Player Management**: User profiles, scores, and achievement tracking
- **Item System**: NFT creation, minting, and ownership
- **Achievement Engine**: Verifiable achievement distribution with rewards

## 🚀 Quick Start

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) for local development
- [Stacks Wallet](https://www.hiro.so/wallet) for testnet interaction
- Node.js 16+ for frontend development (if applicable)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/IgbuduCH/orangepixel
   cd orangepixel
   ```

2. **Install Clarinet**
   ```bash
   # macOS
   brew install clarinet

   # Windows/Linux
   curl --proto '=https' --tlsv1.2 -sSf https://sh.clarinet.io | sh
   ```

3. **Initialize the project**
   ```bash
   clarinet new orangepixel-contract
   cd orangepixel-contract
   ```

4. **Deploy to testnet**
   ```bash
   clarinet integrate
   ```

### Basic Usage

#### Create a Player Profile
```clarity
(contract-call? .orangepixel create-profile "PlayerUsername")
```

#### Submit a Game Score
```clarity
(contract-call? .orangepixel submit-score u1 u1500)
```

#### Purchase an In-Game Item
```clarity
(contract-call? .orangepixel purchase-item u1)
```

## 🎮 For Game Developers

### Integrating Your Game

1. **Register Your Game**
   ```clarity
   (contract-call? .orangepixel register-game "Your Awesome Game")
   ```

2. **Create Game Items**
   ```clarity
   (contract-call? .orangepixel create-item game-id "Epic Sword" "Epic" u1000 u100)
   ```

3. **Award Achievements**
   ```clarity
   (contract-call? .orangepixel award-achievement player-principal achievement-id)
   ```

### SDK Integration (Coming Soon)
We're working on JavaScript and Unity SDKs to make integration seamless for game developers.

## 📊 Platform Statistics

- **Games Supported**: Unlimited (register your game today!)
- **Player Profiles**: Cross-game identity and progression
- **Achievement Types**: Custom achievements with STX rewards
- **Item Rarities**: Common, Rare, Epic, Legendary
- **Blockchain**: Stacks (secured by Bitcoin)

## 🛣️ Roadmap

### Phase 1: Core Platform (Current)
- [x] Smart contract development
- [x] Basic player profiles
- [x] Score tracking system
- [x] NFT item creation
- [ ] Achievement system

### Phase 2: Developer Tools
- [ ] Game developer SDK
- [ ] Unity plugin
- [ ] JavaScript integration library
- [ ] Testing framework

### Phase 3: Platform Expansion
- [ ] NFT marketplace integration
- [ ] Cross-game item compatibility
- [ ] Tournament system
- [ ] Social features

### Phase 4: Advanced Features
- [ ] Gaming guilds/clans
- [ ] Governance token
- [ ] Advanced analytics
- [ ] Mobile app

## 🤝 Contributing

We welcome contributions from developers, gamers, and blockchain enthusiasts!

### How to Contribute
1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Commit your changes: `git commit -m 'Add amazing feature'`
4. Push to the branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

## 📋 Contract Functions

### Public Functions
- `register-game(name)` - Register a new game
- `create-profile(username)` - Create player profile
- `submit-score(game-id, score)` - Submit game score
- `create-item(game-id, name, rarity, price, supply)` - Create NFT item
- `purchase-item(item-id)` - Purchase game item
- `award-achievement(player, achievement-id)` - Award achievement

### Read-Only Functions
- `get-game(game-id)` - Get game information
- `get-player-profile(player)` - Get player profile
- `get-player-score(player, game-id)` - Get player's score
- `get-item(item-id)` - Get item details
- `has-achievement(player, achievement-id)` - Check achievement status

## 🔒 Security

- Smart contracts audited for common vulnerabilities
- Built with Clarity for predictable execution
- Leverages Bitcoin's security through Stacks PoX
