# Cryptovia Documentation

## Screen Flow & User Journey

### Complete User Flow
```
Catalog → Product Details → Payment Confirmation → Wallet Connect → Transaction Status → History
```

#### Screen Details

### 1. Catalog View (`CatalogView`)
**Purpose**: Display available products for purchase
**Components**:
- Product grid with images, names, descriptions, prices
- Navigation to product details and transaction history
- Loading states and error handling

**ViewModel**: `CatalogViewModel`
- Loads product data (currently mock data)
- Handles product selection navigation

### 2. Product Details (`ProductDetailView`)
**Purpose**: Allow quantity selection and proceed to payment
**Components**:
- Product image, description, pricing
- Quantity selector (+/- buttons)
- Total calculation display
- "Pay with Crypto" button

**ViewModel**: `ProductDetailViewModel`
- Manages quantity state
- Calculates totals
- Creates cart item for payment flow

### 3. Payment Confirmation (`PaymentConfirmView`)
**Purpose**: Set up payment parameters before wallet connection
**Components**:
- Order summary with totals
- Crypto token selection (ETH/USDT)
- Real-time exchange rate display (CoinGecko integration)
- Gas speed options (Slow/Medium/Fast)
- Trusted address warnings
- Proceed to payment button

**ViewModel**: `PaymentConfirmViewModel`
- Fetches exchange rates from CoinGecko
- Loads gas price options
- Validates trusted addresses
- Creates payment quote

### 4. Wallet Connect (`WalletConnectView`)
**Purpose**: Connect external wallet and send transaction
**Components**:
- QR code for WalletConnect pairing
- Connection status indicators
- Transaction details display
- Send transaction button
- Progress indicators

**ViewModel**: `WalletConnectViewModel`
- Generates WalletConnect QR codes
- Manages connection lifecycle
- Handles transaction sending
- Routes to status monitoring

### 5. Transaction Status (`TxStatusView`)
**Purpose**: Monitor transaction progress and confirmations
**Components**:
- Status icons (pending/success/failed)
- Confirmation progress bar (0/12)
- Transaction hash display
- Copy hash functionality
- Navigation to history

**ViewModel**: `TxStatusViewModel`
- Polls RPC for transaction status
- Tracks confirmation count
- Updates status in history store
- Manages monitoring lifecycle

### 6. History (`HistoryView`)
**Purpose**: View past transactions with filtering
**Components**:
- Authentication gate (Face ID/PIN)
- Status filter buttons (All/Pending/Success/Failed)
- Transaction list with details
- Navigation to security settings

**ViewModel**: `HistoryViewModel`
- Manages authentication state
- Handles transaction filtering
- Loads and displays history

### 7. Security Settings (`SecuritySettingsView`)
**Purpose**: Configure security and demo options
**Components**:
- Biometric authentication toggle
- Demo mode toggle
- Trusted addresses management

**ViewModel**: `SecurityViewModel`
- Manages security preferences
- Handles trusted address CRUD operations

## API Specifications

### CoinGecko Integration
**Service**: `RateService`
**Endpoint**: `https://api.coingecko.com/api/v3/simple/price`
**Method**: GET
**Parameters**:
- `ids`: crypto symbol (e.g., "ethereum")
- `vs_currencies`: fiat currency (e.g., "usd")

**Response Format**:
```json
{
  "ethereum": {
    "usd": 1850.45
  }
}
```

### RPC Provider Integration
**Service**: `RpcStatusService`
**Method**: `eth_getTransactionReceipt`
**Parameters**: `[transactionHash]`

**Response Format**:
```json
{
  "jsonrpc": "2.0",
  "result": {
    "status": "0x1"
  }
}
```

## Data Models

### Product
```swift
struct Product {
    let id: UUID
    let name: String
    let description: String
    let fiatPrice: Double
    let imageURL: URL?
}
```

### TxRecord
```swift
struct TxRecord {
    let id: UUID
    let amount: Double
    let token: String
    let address: String
    let status: TxStatus
    let timestamp: Date
    let txHash: String?
    let isDemo: Bool
}
```

### Quote
```swift
struct Quote {
    let fiatAmount: Double
    let cryptoSymbol: String
    let cryptoAmount: Double
    let exchangeRate: Double
    let lastUpdated: Date
}
```

## Error Handling

### Service Errors
- Network connectivity issues
- API rate limiting
- Invalid responses
- Authentication failures

### User-Facing Errors
- Exchange rate loading failures
- Wallet connection issues
- Transaction sending errors
- Status checking failures

## Testing Strategy

### Demo Mode Features
- Mock transactions with generated hashes
- Simulated wallet connections
- Fake status updates with timers
- No real blockchain interactions

### Unit Testing
- ViewModel business logic
- Service layer functionality
- Data model validations
- Error handling paths

### Integration Testing
- API integrations (mocked)
- Navigation flows
- State management
- Authentication flows

## Security Implementation

### Keychain Storage
- API keys and sensitive configuration
- User preferences
- Trusted address lists

### Authentication
- LocalAuthentication framework
- Face ID / Touch ID support
- Fallback to device PIN

### Address Verification
- Whitelist of trusted seller addresses
- Warning dialogs for untrusted addresses
- User confirmation required for new addresses

### Gas Fee Analysis
- Dynamic gas price fetching
- High fee warnings
- Speed vs cost options (Slow/Medium/Fast)

## Performance Considerations

### Network Optimization
- Cached exchange rates (short TTL)
- Efficient RPC polling
- Background status updates

### Memory Management
- Proper ViewModel lifecycle
- Image loading optimization
- List virtualization for history

### Battery Optimization
- Controlled polling intervals
- Background task management
- User-initiated updates

## Accessibility

### VoiceOver Support
- Proper label assignments
- Semantic button roles
- Status announcements

### Dynamic Type
- Responsive text sizing
- Readable font hierarchies
- Scalable UI elements

### Color Accessibility
- High contrast support
- Color-blind friendly indicators
- Semantic color usage

## Localization

### Supported Languages
- English (base)
- Ready for internationalization

### Localizable Strings
- Error messages
- Status descriptions
- Button labels
- Screen titles

## Deployment Checklist

- [ ] API keys configured
- [ ] Demo mode disabled for production
- [ ] Security settings tested
- [ ] Authentication flows verified
- [ ] Network error handling confirmed
- [ ] UI tested on multiple devices
- [ ] Accessibility features validated
