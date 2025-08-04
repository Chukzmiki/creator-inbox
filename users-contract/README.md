# Web3 Monetized Messaging Protocol

A blockchain-based messaging platform built on Stacks that enables creators to monetize their communications through paid messages, subscriptions, NFTs, and tips.

## 🌟 Features

### Creator Economy
- **Paid Messaging**: Set custom prices for receiving messages
- **Creator Profiles**: Customizable profiles with verification levels
- **Revenue Tracking**: Detailed analytics and earnings reports
- **Subscription Tiers**: Multiple subscription levels (Basic, Premium, VIP)
- **Tip System**: Direct creator support with optional anonymity

### NFT Marketplace
- **Message NFTs**: Convert exclusive messages into collectible NFTs
- **Resale Market**: Secondary marketplace for message NFTs
- **Royalty System**: Creators earn 10% royalties on all resales
- **Exclusive Access**: Premium content accessible only to purchasers

### Premium Features
- **Verification System**: Multi-level creator verification (Basic, Verified, Celebrity)
- **Custom Emojis**: Personalized creator branding
- **Priority Messaging**: Fast-track message delivery for subscribers
- **Analytics Dashboard**: Comprehensive creator insights

## 💰 Economics

### Fee Structure
- **Platform Fee**: 5% on all transactions
- **Minimum Message Price**: 0.1 STX
- **Premium Subscription**: 10 STX monthly
- **Creator Royalties**: 10% on NFT resales

### Subscription Pricing
- **Basic Tier**: 2 STX
- **Premium Tier**: 5 STX
- **Custom Duration**: Flexible subscription periods

## 🏗️ Smart Contract Architecture

### Core Data Structures

#### Creator Profiles
```clarity
{
  display-name: string,
  bio: optional string,
  message-price: uint,
  reply-price: uint,
  premium-tier: bool,
  subscriber-count: uint,
  total-earned: uint,
  verification-level: uint,
  custom-emoji: optional string
}
```

#### Paid Messages
```clarity
{
  sender: principal,
  recipient: principal,
  content-hash: buff,
  price-paid: uint,
  platform-fee: uint,
  creator-earnings: uint,
  timestamp: uint,
  message-type: string,
  exclusive: bool,
  resellable: bool,
  royalty-percent: uint
}
```

#### Message NFTs
```clarity
{
  message-id: uint,
  owner: principal,
  creator: principal,
  mint-price: uint,
  current-value: uint,
  transfer-count: uint,
  royalty-earnings: uint,
  metadata-uri: optional string
}
```

## 🚀 Getting Started

### Prerequisites
- Stacks blockchain access
- STX tokens for transactions
- Compatible Stacks wallet

### Deployment
1. Deploy the smart contract to Stacks blockchain
2. Initialize platform treasury address
3. Configure minimum pricing parameters

### For Creators
1. **Create Profile**
   ```clarity
   (create-creator-profile "Your Name" (some "Bio") u100000 u50000)
   ```

2. **Set Message Pricing**
   - Minimum: 0.1 STX
   - Customize based on your content value

3. **Enable Subscriptions**
   - Choose tier pricing
   - Set subscription benefits

### For Users
1. **Send Paid Messages**
   ```clarity
   (send-paid-message recipient content-hash exclusive? resellable? tip-amount)
   ```

2. **Subscribe to Creators**
   ```clarity
   (subscribe-to-creator creator-address "premium" duration-blocks)
   ```

3. **Purchase NFT Messages**
   ```clarity
   (purchase-marketplace-message message-id)
   ```

## 📋 API Reference

### Public Functions

#### Creator Management
- `create-creator-profile` - Initialize creator profile
- `send-paid-message` - Send monetized message
- `mint-message-nft` - Convert message to NFT
- `subscribe-to-creator` - Purchase creator subscription

#### Marketplace
- `list-message-for-sale` - List NFT message for resale
- `purchase-marketplace-message` - Buy from marketplace
- `send-tip` - Send direct tip to creator

### Read-Only Functions
- `get-creator-profile` - Fetch creator information
- `get-paid-message` - Retrieve message details
- `get-subscription` - Check subscription status
- `get-marketplace-listing` - View marketplace item
- `get-creator-revenue` - Access earnings data
- `calculate-message-cost` - Preview message pricing
- `is-subscribed` - Verify subscription validity

## 🔧 Configuration

### Platform Settings
```clarity
PLATFORM_FEE_PERCENT: 5%
MIN_MESSAGE_PRICE: 0.1 STX
PREMIUM_SUBSCRIPTION_PRICE: 10 STX
```

### Verification Levels
- `0` - Unverified
- `1` - Basic verification
- `2` - Verified creator
- `3` - Celebrity/VIP status

## 🛡️ Security Features

- **Access Control**: Sender verification for all transactions
- **Payment Validation**: Automatic fee calculation and distribution
- **Ownership Verification**: NFT minting restricted to message senders
- **Subscription Validation**: Time-based access control
- **Marketplace Protection**: Secure resale mechanisms

## 📊 Revenue Streams

### For Creators
1. **Message Fees** - Primary income from paid messages
2. **Subscriptions** - Recurring revenue from subscribers  
3. **NFT Royalties** - 10% on all secondary sales
4. **Tips** - Direct fan support
5. **Premium Content** - Exclusive subscriber benefits

### For Platform
1. **Transaction Fees** - 5% platform commission
2. **Marketplace Fees** - Secondary market transactions
3. **Premium Features** - Enhanced functionality subscriptions

## 🔮 Future Enhancements

- **Multi-chain Support** - Expand beyond Stacks
- **Content Encryption** - Enhanced privacy features
- **Advanced Analytics** - Detailed creator insights
- **Governance Token** - Community-driven platform decisions
- **Mobile SDK** - Native mobile app integration
- **Creator Grants** - Platform incentive programs

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open Pull Request

## 📞 Support

- **Documentation**: [Link to docs]
- **Discord**: [Community server]
- **Twitter**: [@Web3Messaging]
- **Email**: support@web3messaging.com

## ⚠️ Disclaimer

This is experimental software. Use at your own risk. The smart contract handles real STX tokens - please review all code before deployment and ensure proper testing on testnet before mainnet use.

---

**Built with ❤️ for the creator economy on Stacks blockchain**