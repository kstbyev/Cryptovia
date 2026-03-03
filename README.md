# Cryptovia - Secure Crypto Payments iOS App

A SwiftUI-based iOS application for secure cryptocurrency payments through WalletConnect integration.

## Features

### Core Functionality
- **Product Catalog**: Browse available products with pricing
- **Crypto Payment Flow**: Convert fiat to crypto and pay with wallet
- **WalletConnect Integration**: Connect external wallets for transaction signing
- **Transaction Monitoring**: Real-time status tracking with confirmation counter
- **Transaction History**: Local storage with filtering and search
- **Security Features**: Face ID/PIN authentication, trusted address whitelist, gas fee warnings

### Security & Safety
- Face ID / PIN authentication for sensitive operations
- Trusted seller address verification
- Gas fee analysis and high-fee warnings
- Demo mode for testing without real transactions
- Secure Keychain storage for sensitive data

## Architecture

### MVVM Pattern
The app follows MVVM (Model-View-ViewModel) architecture with Swift Concurrency:

- **Models**: Data structures (`Product`, `TxRecord`, `Quote`, etc.)
- **ViewModels**: Business logic and state management
- **Views**: SwiftUI interface components
- **Services**: External integrations and utilities

### Key Components

#### Models
- `Product`: Store items with pricing
- `CartItem`: Shopping cart entries
- `Quote`: Fiat-to-crypto conversion data
- `TxRecord`: Transaction history entries
- `GasOption`: Network fee options

#### Services
- `RateService`: CoinGecko API integration for exchange rates
- `WalletConnectService`: Wallet connection and transaction handling
- `RpcStatusService`: Blockchain transaction status checking
- `SecurityService`: Authentication and secure storage
- `HistoryStore`: Local transaction persistence
- `DemoPaymentService`: Mock transactions for testing

#### Views
- `CatalogView`: Product browsing
- `ProductDetailView`: Item details and quantity selection
- `PaymentConfirmView`: Payment setup with token/gas selection
- `WalletConnectView`: Wallet connection and transaction sending
- `TxStatusView`: Transaction monitoring with progress
- `HistoryView`: Transaction history with filtering
- `SecuritySettingsView`: Security configuration

## Setup & Installation

### Prerequisites
- Xcode 14+
- iOS 15+
- Swift 5.7+

### Installation
1. Clone the repository
2. Open `Cryptovia.xcodeproj` in Xcode
3. Build and run on simulator or device

### API Keys
For production use, add your API keys:
- CoinGecko: No API key required for basic usage
- Infura/Alchemy: Add your RPC provider key in `RpcStatusService`

## User Flow

1. **Browse Catalog**: View available products
2. **Select Product**: Choose quantity and proceed to payment
3. **Configure Payment**: Select crypto token and gas speed
4. **Connect Wallet**: Scan QR code or use deep link
5. **Send Transaction**: Sign and send from connected wallet
6. **Monitor Status**: Track confirmations in real-time
7. **View History**: Access past transactions with filtering

## Security Features

### Authentication
- Optional Face ID/Touch ID or PIN for app access
- Protected transaction history viewing
- Secure credential storage

### Transaction Safety
- Trusted address whitelist prevents unauthorized payments
- Gas fee analysis warns of unusually high costs
- Address verification before payment

### Demo Mode
- Test all features without real blockchain transactions
- Mock wallet connections and transaction flows
- Safe environment for development and demonstration

## Testing

### Demo Mode
Enable demo mode in Security Settings to test without real crypto:
- Mock transactions with fake hashes
- Simulated status updates
- No real wallet connections required

### Test Networks
For real testing with minimal risk:
- Goerli (Ethereum testnet)
- Polygon Mumbai (Polygon testnet)

## API Integrations

### CoinGecko
- Endpoint: `https://api.coingecko.com/api/v3/simple/price`
- Usage: Real-time fiat-to-crypto exchange rates

### RPC Providers
- Infura/Alchemy for transaction status
- JSON-RPC calls for blockchain data
- Support for multiple networks (ETH, Polygon)

### WalletConnect
- v2.0 protocol support
- QR code and deep link wallet connection
- Transaction signing and sending

## Development Notes

### Code Organization
- `Models/`: Data structures
- `ViewModels/`: Business logic
- `Views/`: UI components
- `Services/`: External integrations
- `Utilities/`: Helper functions

### Async Programming
- Swift Concurrency (`async/await`) throughout
- No Combine for reactive programming (kept simple)
- Proper error handling with `Result` types

### Security Considerations
- Keychain for sensitive data storage
- LocalAuthentication for biometric/PIN
- Input validation and sanitization
- No hardcoded secrets

## Future Enhancements

- Push notifications for transaction updates
- Multi-language support
- Dark mode optimization
- Advanced analytics
- Multi-currency support
- Hardware wallet integration

## License

This project is for educational and demonstration purposes.
