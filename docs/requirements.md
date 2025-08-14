# Blockchain Sniffer - Technical Requirements

## Project Overview
A comprehensive blockchain transaction monitoring system with a modern web interface that displays real-time transaction data, price charts, and detailed transaction information using self-hosted full blockchain nodes.

## Functional Requirements

### 1. Transaction Monitoring Dashboard
**Priority: High**
- **Top 10 Transactions Display**: Show the highest value transactions per day for each blockchain
- **Real-time Updates**: Live transaction feed with automatic refresh via WebSocket
- **Multi-Blockchain Support**: Switch between Bitcoin, Ethereum, and Litecoin
- **Transaction Details**:
  - Transaction hash and block number
  - Sender and receiver addresses
  - Transaction amount in native currency and USD
  - Transaction fees and gas costs
  - Timestamp and confirmation status
  - Block height and transaction index

### 2. Price Tracking & USD Conversion
**Priority: High**
- **Real-time USD Conversion**: Convert all cryptocurrency amounts to USD using live market rates
- **Multi-Source Price Feeds**: Aggregate from CoinGecko, Binance, Kraken for redundancy
- **Interactive Price Charts**: 1H, 24H, 7D, 30D timeframes with candlestick/line options
- **Historical Price Data**: Backfill USD values for historical transactions
- **Price Alert System**: Configurable alerts for significant price movements (>10%, >20%)

### 3. Address Analytics
**Priority: Medium**
- **Address Search**: Search by wallet address across all supported blockchains
- **Transaction History**: Complete transaction history for any address
- **Balance Tracking**: Current and historical balance information
- **Address Labels**: User-defined labels for frequently monitored addresses
- **Whale Detection**: Identify and track high-value addresses

### 4. Modern Web Interface
**Priority: High**
- **Responsive Design**: Mobile-first approach with desktop optimization
- **Real-time Updates**: WebSocket connections for live data streaming
- **Interactive Charts**: Using Chart.js for data visualization
- **Dark/Light Theme**: User preference toggle with system detection
- **Search Functionality**: Global search by address, transaction hash, or block number
- **Data Export**: CSV/JSON export for transaction data

## Technical Architecture Requirements

### 1. Multi-Blockchain Node Infrastructure
**Priority: High**
- **Modular Design**: Plugin-based architecture for easy blockchain addition
- **Self-Hosted Nodes**: No reliance on third-party APIs for blockchain data
- **Supported Blockchains**:
  - ✅ **Bitcoin Core**: Full node with RPC and ZMQ notifications
  - ✅ **Ethereum Geth**: Full node with WebSocket and HTTP RPC
  - ✅ **Litecoin Core**: Full node with RPC access
  - 🔄 **Future**: Bitcoin Cash, Dogecoin, Polygon, BSC

### 2. Database Requirements
**Priority: High**
- **Blockchain-Agnostic Schema**: Universal table structure supporting any blockchain
- **High Performance**: Optimized for high-volume transaction data
- **Data Partitioning**: Date-based partitioning for efficient queries
- **Real-time Statistics**: Automated daily/weekly/monthly aggregations
- **Data Retention**: Configurable retention policies for old data

### 3. Backend API Requirements
**Priority: High**
- **RESTful Design**: Consistent API endpoints for all blockchains
- **GraphQL Support**: Flexible querying for complex data relationships
- **Rate Limiting**: Protection against API abuse (100 requests/minute per IP)
- **Authentication**: JWT-based authentication for admin functions
- **WebSocket API**: Real-time data streaming to connected clients
- **API Documentation**: Auto-generated Swagger/OpenAPI documentation

### 4. Frontend Application Requirements
**Priority: High**
- **React 18+**: Modern React with TypeScript for type safety
- **State Management**: Redux Toolkit for complex state handling
- **Component Library**: Material-UI for consistent design system
- **Real-time Data**: WebSocket integration for live updates
- **Performance**: Code splitting and lazy loading for optimal performance
- **PWA Features**: Service worker for offline functionality

## Non-Functional Requirements

### 1. Performance Requirements
**Priority: High**
- **API Response Time**: <200ms for 95th percentile of requests
- **Real-time Updates**: <2 second latency for WebSocket data
- **Database Query Performance**: <50ms for standard transaction lookups
- **Concurrent Users**: Support 1000+ simultaneous WebSocket connections
- **Data Processing**: Handle 1000+ transactions per second during peak times

### 2. Scalability Requirements
**Priority: Medium**
- **Horizontal Scaling**: Support for multiple backend instances
- **Database Scaling**: Read replicas and connection pooling
- **Blockchain Node Scaling**: Independent scaling of different blockchain connectors
- **Cache Layer**: Redis for high-frequency data caching
- **Load Balancing**: Support for load balancer deployment

### 3. Security Requirements
**Priority: High**
- **Input Validation**: Strict validation of all user inputs
- **SQL Injection Prevention**: Parameterized queries and ORM protection
- **XSS Protection**: Content Security Policy and input sanitization
- **HTTPS Enforcement**: SSL/TLS termination for all connections
- **Rate Limiting**: Per-IP and per-user request limits
- **Container Security**: Non-root containers with minimal attack surface

### 4. Reliability Requirements
**Priority: High**
- **System Uptime**: >99.5% availability target
- **Data Accuracy**: >99.9% accuracy for transaction data
- **Error Handling**: Graceful degradation when nodes are unavailable
- **Health Monitoring**: Automated health checks for all services
- **Backup and Recovery**: Automated daily backups with point-in-time recovery

### 5. Monitoring Requirements
**Priority: Medium**
- **System Metrics**: CPU, memory, disk usage across all services
- **Application Metrics**: API response times, error rates, active connections
- **Blockchain Metrics**: Node sync status, block processing rates
- **Business Metrics**: Daily transaction volumes, user engagement
- **Alerting**: Automated alerts for system failures and performance degradation

## Infrastructure Requirements

### 1. Containerization
**Priority: High**
- **Docker Containerization**: All services running in Docker containers
- **Docker Compose**: Development environment orchestration
- **Multi-Environment**: Separate configurations for dev/UAT/production
- **Health Checks**: Container health monitoring and auto-restart
- **Resource Limits**: Memory and CPU limits for stable operations

### 2. Storage Requirements
**Priority: High**
- **Blockchain Data Storage**: 2TB+ SSD for multi-blockchain setup
- **Database Storage**: High-IOPS storage for PostgreSQL
- **Backup Storage**: Separate storage for automated backups
- **Log Storage**: Centralized logging with rotation policies

### 3. Network Requirements
**Priority: Medium**
- **Bandwidth**: 1Gbps+ for initial blockchain synchronization
- **Port Management**: Secure port configuration for all services
- **Network Isolation**: Container network segmentation
- **Load Balancing**: Support for reverse proxy deployment

### 4. Resource Requirements
**Priority: High**

#### Minimum (Single Blockchain - Development)
- **CPU**: 4 cores
- **RAM**: 16GB
- **Storage**: 1TB SSD
- **Network**: 100Mbps

#### Recommended (Multi-Blockchain - Production)
- **CPU**: 8+ cores
- **RAM**: 32GB+
- **Storage**: 2TB+ NVMe SSD
- **Network**: 1Gbps unlimited

## Compliance and Standards

### 1. Code Quality
**Priority: Medium**
- **TypeScript**: Type safety across frontend and backend
- **ESLint/Prettier**: Consistent code formatting and quality
- **Unit Testing**: >80% code coverage with Jest
- **Integration Testing**: API and database integration tests
- **Code Reviews**: Mandatory peer review for all changes

### 2. Documentation Standards
**Priority: Medium**
- **API Documentation**: Complete Swagger/OpenAPI specifications
- **Code Documentation**: JSDoc comments for all public APIs
- **Architecture Documentation**: System design and data flow diagrams
- **Deployment Documentation**: Step-by-step deployment guides
- **User Documentation**: End-user guides and tutorials

### 3. Version Control
**Priority: High**
- **Git Workflow**: Feature branch workflow with pull requests
- **Semantic Versioning**: Standard versioning for releases
- **Changelog**: Detailed changelog for all releases
- **Branch Protection**: Protected main branch with review requirements

### 2. Scalable Backend Services
- **Node.js/Express API Server** with TypeScript:
  - Modular blockchain adapters/connectors
  - RESTful API endpoints with blockchain abstraction
  - WebSocket server for real-time updates
  - Rate limiting and caching per blockchain
  - Plugin system for new blockchain integration

- **Multi-Blockchain Database Layer**:
  - **PostgreSQL 15**: Primary database with blockchain-agnostic schema
  - **Redis 7**: Distributed caching and job queues per blockchain
  - **ClickHouse** (Optional): Time-series analytics for high-volume chains
  - **Database Partitioning**: By blockchain and date for optimal performance

- **Scalable Data Processing Pipeline**:
  - **Blockchain Connectors**: Modular RPC/WebSocket clients
  - **Universal Block Parser**: Abstract interface for different chain types
  - **Price Aggregator**: Multi-exchange, multi-coin price fetching
  - **Queue System**: Separate queues per blockchain (Redis Bull)
  - **Event Streaming**: Real-time blockchain event processing

### 3. Frontend Application
- **React.js** with TypeScript
- **State Management**: Redux Toolkit or Zustand
- **UI Components**: Material-UI or Tailwind CSS
- **Charts**: Chart.js or Recharts
- **WebSocket Client**: Real-time data updates

### 4. Infrastructure & DevOps
- **Docker Containers**: Containerized services for easy deployment
- **Docker Compose**: Local development environment
- **Monitoring**: Prometheus + Grafana for system monitoring
- **Logging**: Structured logging with Winston
- **Health Checks**: API and service health monitoring

## Project Structure

```
blockchain-sniffer/
├── docs/
│   ├── requirements.md
│   ├── api-documentation.md
│   └── deployment-guide.md
├── backend/
│   ├── src/
│   │   ├── api/
│   │   ├── services/
│   │   ├── models/
│   │   ├── utils/
│   │   └── config/
│   ├── package.json
│   └── Dockerfile
├── frontend/
│   ├── src/
│   │   ├── components/
│   │   ├── pages/
│   │   ├── hooks/
│   │   ├── services/
│   │   └── utils/
│   ├── package.json
│   └── Dockerfile
├── blockchain-nodes/
│   ├── bitcoin/
│   │   └── docker-compose.yml
│   └── ethereum/ (optional)
│       └── docker-compose.yml
├── database/
│   ├── migrations/
│   └── seeds/
├── monitoring/
│   ├── prometheus/
│   └── grafana/
├── docker-compose.yml
└── README.md
```

## Implementation Phases

### Phase 1: Infrastructure Setup (Weeks 1-2)
1. **Blockchain Node Setup**:
   - Install and sync Bitcoin Core node
   - Configure RPC access and security
   - Set up monitoring and health checks

2. **Database Setup**:
   - PostgreSQL installation and configuration
   - Redis setup for caching
   - Database schema design and migration scripts

3. **Development Environment**:
   - Docker and Docker Compose setup
   - Basic project structure creation
   - CI/CD pipeline setup (GitHub Actions)

### Phase 2: Backend Development (Weeks 3-5)
1. **Core Services**:
   - Block parsing service
   - Transaction data extraction
   - Database models and repositories

2. **API Development**:
   - REST API endpoints
   - WebSocket implementation
   - Authentication and rate limiting

3. **Data Processing**:
   - Price fetching service
   - USD conversion logic
   - Daily statistics calculation

### Phase 3: Frontend Development (Weeks 6-8)
1. **UI Components**:
   - Transaction list component
   - Price chart component
   - Dashboard layout

2. **Real-time Features**:
   - WebSocket integration
   - Live transaction updates
   - Price chart updates

3. **User Experience**:
   - Responsive design implementation
   - Search and filtering
   - Theme switching

### Phase 4: Integration & Testing (Weeks 9-10)
1. **System Integration**:
   - End-to-end testing
   - Performance optimization
   - Security auditing

2. **Monitoring & Alerting**:
   - Grafana dashboard setup
   - Alert configuration
   - Log aggregation

### Phase 5: Deployment & Optimization (Weeks 11-12)
1. **Production Deployment**:
   - Server provisioning
   - SSL certificate setup
   - Domain configuration

2. **Performance Optimization**:
   - Caching strategies
   - Database indexing
   - API response optimization

## Technical Specifications

### Blockchain Node Requirements
- **Bitcoin Core**: Latest stable version (25.0+)
- **Storage**: 500GB+ SSD (blockchain size grows ~50GB/year)
- **Memory**: 8GB RAM minimum, 16GB recommended
- **Network**: 1TB+ monthly bandwidth
- **RPC Configuration**: Secure authentication and limited access

### Database Schema Design (Multi-Blockchain)

```sql
-- Core blockchain metadata
CREATE TABLE blockchains (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL, -- 'bitcoin', 'ethereum', 'litecoin'
    symbol VARCHAR(10) NOT NULL, -- 'BTC', 'ETH', 'LTC'
    network VARCHAR(20) NOT NULL, -- 'mainnet', 'testnet'
    chain_id INTEGER, -- For EVM chains
    rpc_endpoint VARCHAR(255),
    explorer_url VARCHAR(255),
    decimals INTEGER NOT NULL DEFAULT 8,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Blockchain-agnostic blocks table
CREATE TABLE blocks (
    id BIGSERIAL PRIMARY KEY,
    blockchain_id INTEGER REFERENCES blockchains(id),
    hash VARCHAR(66) NOT NULL, -- Support both Bitcoin (64) and Ethereum (66) hashes
    height BIGINT NOT NULL,
    parent_hash VARCHAR(66),
    timestamp TIMESTAMP NOT NULL,
    transaction_count INTEGER NOT NULL DEFAULT 0,
    size_bytes INTEGER,
    gas_limit BIGINT, -- For EVM chains
    gas_used BIGINT, -- For EVM chains
    difficulty NUMERIC,
    nonce VARCHAR(32), -- For PoW chains
    miner_address VARCHAR(128), -- Flexible address length
    reward BIGINT DEFAULT 0, -- Block reward in smallest unit
    created_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(blockchain_id, hash),
    UNIQUE(blockchain_id, height)
);

-- Universal transactions table
CREATE TABLE transactions (
    id BIGSERIAL PRIMARY KEY,
    blockchain_id INTEGER REFERENCES blockchains(id),
    hash VARCHAR(66) UNIQUE NOT NULL,
    block_id BIGINT REFERENCES blocks(id),
    block_height BIGINT,
    tx_index INTEGER, -- Position in block
    from_address VARCHAR(128), -- Flexible for different address formats
    to_address VARCHAR(128),
    amount NUMERIC(36, 18) NOT NULL DEFAULT 0, -- Support high precision
    fee NUMERIC(36, 18) NOT NULL DEFAULT 0,
    gas_limit BIGINT, -- For EVM chains
    gas_used BIGINT, -- For EVM chains
    gas_price BIGINT, -- For EVM chains
    nonce BIGINT, -- For account-based chains
    tx_type INTEGER DEFAULT 0, -- 0=transfer, 1=contract, 2=token, etc.
    input_data TEXT, -- Contract call data
    status INTEGER DEFAULT 1, -- 0=failed, 1=success, 2=pending
    confirmations INTEGER DEFAULT 0,
    timestamp TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    INDEX idx_blockchain_timestamp (blockchain_id, timestamp),
    INDEX idx_blockchain_amount (blockchain_id, amount DESC),
    INDEX idx_addresses (from_address, to_address),
    INDEX idx_block_height (blockchain_id, block_height)
);

-- Multi-blockchain addresses
CREATE TABLE addresses (
    id BIGSERIAL PRIMARY KEY,
    blockchain_id INTEGER REFERENCES blockchains(id),
    address VARCHAR(128) NOT NULL,
    address_type VARCHAR(20), -- 'legacy', 'segwit', 'contract', 'eoa'
    first_seen TIMESTAMP NOT NULL,
    last_seen TIMESTAMP NOT NULL,
    total_received NUMERIC(36, 18) DEFAULT 0,
    total_sent NUMERIC(36, 18) DEFAULT 0,
    current_balance NUMERIC(36, 18) DEFAULT 0,
    transaction_count INTEGER DEFAULT 0,
    is_contract BOOLEAN DEFAULT false,
    contract_creator VARCHAR(128), -- For contract addresses
    metadata JSONB, -- Flexible metadata storage
    created_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(blockchain_id, address),
    INDEX idx_blockchain_balance (blockchain_id, current_balance DESC)
);

-- Token transactions (for Ethereum/EVM chains)
CREATE TABLE token_transactions (
    id BIGSERIAL PRIMARY KEY,
    blockchain_id INTEGER REFERENCES blockchains(id),
    transaction_hash VARCHAR(66) REFERENCES transactions(hash),
    contract_address VARCHAR(128) NOT NULL,
    from_address VARCHAR(128),
    to_address VARCHAR(128),
    amount NUMERIC(36, 18) NOT NULL,
    token_id NUMERIC(78, 0), -- For NFTs
    log_index INTEGER,
    created_at TIMESTAMP DEFAULT NOW(),
    INDEX idx_contract_addr (blockchain_id, contract_address),
    INDEX idx_token_addresses (from_address, to_address)
);

-- Universal price history
CREATE TABLE price_history (
    id BIGSERIAL PRIMARY KEY,
    blockchain_id INTEGER REFERENCES blockchains(id),
    price_usd NUMERIC(20, 8) NOT NULL,
    price_btc NUMERIC(20, 8), -- Price in BTC for altcoins
    market_cap_usd NUMERIC(20, 2),
    volume_24h_usd NUMERIC(20, 2),
    timestamp TIMESTAMP NOT NULL,
    source VARCHAR(50) NOT NULL, -- 'coingecko', 'binance', 'kraken'
    created_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(blockchain_id, timestamp, source),
    INDEX idx_blockchain_timestamp (blockchain_id, timestamp DESC)
);

-- Daily statistics per blockchain
CREATE TABLE daily_stats (
    id BIGSERIAL PRIMARY KEY,
    blockchain_id INTEGER REFERENCES blockchains(id),
    date DATE NOT NULL,
    total_transactions INTEGER NOT NULL DEFAULT 0,
    total_volume NUMERIC(36, 18) NOT NULL DEFAULT 0,
    total_fees NUMERIC(36, 18) NOT NULL DEFAULT 0,
    avg_fee NUMERIC(36, 18) NOT NULL DEFAULT 0,
    avg_tx_size NUMERIC(10, 2),
    active_addresses INTEGER DEFAULT 0,
    new_addresses INTEGER DEFAULT 0,
    blocks_mined INTEGER DEFAULT 0,
    top_transaction_hash VARCHAR(66),
    top_transaction_amount NUMERIC(36, 18),
    price_open NUMERIC(20, 8),
    price_high NUMERIC(20, 8),
    price_low NUMERIC(20, 8),
    price_close NUMERIC(20, 8),
    created_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(blockchain_id, date),
    INDEX idx_date_blockchain (date, blockchain_id)
);

-- Blockchain sync status tracking
CREATE TABLE sync_status (
    blockchain_id INTEGER PRIMARY KEY REFERENCES blockchains(id),
    current_block_height BIGINT NOT NULL DEFAULT 0,
    target_block_height BIGINT NOT NULL DEFAULT 0,
    last_block_hash VARCHAR(66),
    last_sync_timestamp TIMESTAMP,
    sync_progress DECIMAL(5, 2) DEFAULT 0.0, -- Percentage
    is_syncing BOOLEAN DEFAULT false,
    error_count INTEGER DEFAULT 0,
    last_error TEXT,
    updated_at TIMESTAMP DEFAULT NOW()
);
```

### API Endpoints
- `GET /api/transactions/top` - Top transactions by day
- `GET /api/transactions/:hash` - Transaction details
- `GET /api/addresses/:address` - Address information
- `GET /api/prices/current` - Current USD prices
- `GET /api/prices/history` - Historical price data
- `WebSocket /ws` - Real-time updates

### Performance Targets
- **API Response Time**: < 200ms for most endpoints
- **WebSocket Latency**: < 100ms for real-time updates
- **Database Queries**: < 50ms for indexed lookups
- **UI Loading Time**: < 3 seconds initial load
- **Real-time Updates**: 1-2 second delay from blockchain confirmation

## Security Considerations

### Node Security
- **Firewall Configuration**: Restrict RPC access to localhost
- **Authentication**: Strong RPC credentials
- **Updates**: Regular node software updates
- **Backup**: Wallet and configuration backups

### Application Security
- **API Security**: Rate limiting, input validation, SQL injection prevention
- **Authentication**: JWT tokens for admin functions
- **HTTPS**: SSL/TLS encryption for all traffic
- **CORS**: Proper cross-origin resource sharing configuration

## Cost Analysis

### Infrastructure Costs (Monthly)
- **VPS/Cloud Server**: $50-100 (4-8 vCPU, 16-32GB RAM, 1TB SSD)
- **Domain & SSL**: $10-20
- **Monitoring Tools**: $0-30 (depending on usage)
- **Total Estimated**: $60-150/month

### Development Costs (One-time)
- **Development Time**: 10-12 weeks
- **Third-party Services**: Minimal (using free price APIs)
- **Tools & Licenses**: $0-100

## Free Price Data Sources
- **CoinGecko API**: 50 calls/minute free tier
- **CoinAPI**: 100 requests/day free tier
- **Binance Public API**: No rate limits for price data
- **Kraken API**: Public market data
- **CryptoCompare API**: Free tier with limitations

## Monitoring & Maintenance

### System Monitoring
- **Node Health**: Block sync status, connection count, disk usage
- **API Performance**: Response times, error rates, throughput
- **Database Performance**: Query performance, connection pool status
- **Price Feed Status**: API availability, data freshness

### Regular Maintenance
- **Node Updates**: Monthly security and feature updates
- **Database Optimization**: Weekly index analysis and cleanup
- **Log Rotation**: Daily log cleanup and archiving
- **Backup Verification**: Weekly backup testing
- **Security Patches**: Immediate critical security updates

## Success Metrics
- **System Uptime**: > 99.5%
- **Data Accuracy**: > 99.9% transaction capture rate
- **User Experience**: < 3 second page load times
- **Real-time Performance**: < 2 second update latency
- **Cost Efficiency**: < $150/month operational costs

## Risks & Mitigation
- **Node Sync Issues**: Implement automatic restart and health checks
- **High Storage Growth**: Regular cleanup and archival strategies
- **Price API Limits**: Multiple backup APIs and caching
- **High Traffic**: Load balancing and CDN implementation
- **Security Breaches**: Regular security audits and updates

## Future Enhancements
- **Multi-blockchain Support**: Ethereum, Litecoin, Bitcoin Cash
- **Advanced Analytics**: Transaction pattern analysis, whale tracking
- **Mobile App**: React Native mobile application
- **API Access**: Public API with authentication
- **Machine Learning**: Anomaly detection and trend prediction
