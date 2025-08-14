-- Multi-blockchain database initialization
-- This script sets up the database schema for supporting multiple blockchains

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_stat_statements";

-- Create database if it doesn't exist
SELECT 'CREATE DATABASE blockchain_sniffer'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'blockchain_sniffer');

-- Connect to the blockchain_sniffer database
\c blockchain_sniffer;

-- ================================
-- CORE BLOCKCHAIN METADATA
-- ================================

-- Table to store supported blockchain configurations
CREATE TABLE IF NOT EXISTS blockchains (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL, -- 'bitcoin', 'ethereum', 'litecoin'
    symbol VARCHAR(10) NOT NULL, -- 'BTC', 'ETH', 'LTC'
    network VARCHAR(20) NOT NULL DEFAULT 'mainnet', -- 'mainnet', 'testnet'
    chain_id INTEGER, -- For EVM chains
    rpc_endpoint VARCHAR(255),
    ws_endpoint VARCHAR(255),
    explorer_url VARCHAR(255),
    decimals INTEGER NOT NULL DEFAULT 8,
    block_time_seconds INTEGER NOT NULL DEFAULT 600, -- Average block time
    required_confirmations INTEGER NOT NULL DEFAULT 6,
    fee_unit VARCHAR(10) NOT NULL DEFAULT 'sat', -- 'sat', 'gwei', 'lit'
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert default blockchain configurations
INSERT INTO blockchains (name, symbol, network, decimals, block_time_seconds, required_confirmations, fee_unit) 
VALUES 
    ('bitcoin', 'BTC', 'mainnet', 8, 600, 6, 'sat'),
    ('ethereum', 'ETH', 'mainnet', 18, 12, 12, 'gwei'),
    ('litecoin', 'LTC', 'mainnet', 8, 150, 6, 'lit')
ON CONFLICT (name) DO NOTHING;

-- ================================
-- BLOCKCHAIN DATA TABLES
-- ================================

-- Blockchain-agnostic blocks table
CREATE TABLE IF NOT EXISTS blocks (
    id BIGSERIAL PRIMARY KEY,
    blockchain_id INTEGER NOT NULL REFERENCES blockchains(id) ON DELETE CASCADE,
    hash VARCHAR(66) NOT NULL, -- Support both Bitcoin (64) and Ethereum (66) hashes
    height BIGINT NOT NULL,
    parent_hash VARCHAR(66),
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    transaction_count INTEGER NOT NULL DEFAULT 0,
    size_bytes INTEGER,
    gas_limit BIGINT, -- For EVM chains
    gas_used BIGINT, -- For EVM chains
    difficulty NUMERIC(50, 0), -- Large number support
    nonce VARCHAR(32), -- For PoW chains
    miner_address VARCHAR(128), -- Flexible address length
    block_reward NUMERIC(36, 18) DEFAULT 0, -- Block reward in native currency
    total_fees NUMERIC(36, 18) DEFAULT 0, -- Total fees in block
    merkle_root VARCHAR(66), -- Block merkle root
    state_root VARCHAR(66), -- For Ethereum
    receipts_root VARCHAR(66), -- For Ethereum
    extra_data TEXT, -- Additional blockchain-specific data
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT blocks_blockchain_hash_unique UNIQUE(blockchain_id, hash),
    CONSTRAINT blocks_blockchain_height_unique UNIQUE(blockchain_id, height)
);

-- Indexes for blocks table
CREATE INDEX IF NOT EXISTS idx_blocks_blockchain_height ON blocks(blockchain_id, height DESC);
CREATE INDEX IF NOT EXISTS idx_blocks_blockchain_timestamp ON blocks(blockchain_id, timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_blocks_miner ON blocks(blockchain_id, miner_address);

-- Universal transactions table
CREATE TABLE IF NOT EXISTS transactions (
    id BIGSERIAL PRIMARY KEY,
    blockchain_id INTEGER NOT NULL REFERENCES blockchains(id) ON DELETE CASCADE,
    hash VARCHAR(66) UNIQUE NOT NULL,
    block_id BIGINT REFERENCES blocks(id) ON DELETE CASCADE,
    block_height BIGINT,
    tx_index INTEGER DEFAULT 0, -- Position in block
    from_address VARCHAR(128), -- Flexible for different address formats
    to_address VARCHAR(128),
    amount NUMERIC(36, 18) NOT NULL DEFAULT 0, -- Support high precision
    fee NUMERIC(36, 18) NOT NULL DEFAULT 0,
    gas_limit BIGINT, -- For EVM chains
    gas_used BIGINT, -- For EVM chains
    gas_price BIGINT, -- For EVM chains
    max_fee_per_gas BIGINT, -- For EIP-1559 transactions
    max_priority_fee_per_gas BIGINT, -- For EIP-1559 transactions
    nonce BIGINT, -- For account-based chains
    tx_type INTEGER DEFAULT 0, -- 0=legacy, 1=access_list, 2=dynamic_fee, etc.
    input_data TEXT, -- Contract call data or OP_RETURN data
    logs_bloom TEXT, -- For Ethereum transaction receipts
    status INTEGER DEFAULT 1, -- 0=failed, 1=success, 2=pending
    confirmations INTEGER DEFAULT 0,
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT tx_hash_unique UNIQUE(hash)
);

-- Indexes for transactions table  
CREATE INDEX IF NOT EXISTS idx_tx_blockchain_timestamp ON transactions(blockchain_id, timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_tx_blockchain_amount ON transactions(blockchain_id, amount DESC);
CREATE INDEX IF NOT EXISTS idx_tx_from_address ON transactions(blockchain_id, from_address);
CREATE INDEX IF NOT EXISTS idx_tx_to_address ON transactions(blockchain_id, to_address);
CREATE INDEX IF NOT EXISTS idx_tx_block_height ON transactions(blockchain_id, block_height DESC);
CREATE INDEX IF NOT EXISTS idx_tx_status ON transactions(blockchain_id, status);

-- Multi-blockchain addresses
CREATE TABLE IF NOT EXISTS addresses (
    id BIGSERIAL PRIMARY KEY,
    blockchain_id INTEGER NOT NULL REFERENCES blockchains(id) ON DELETE CASCADE,
    address VARCHAR(128) NOT NULL,
    address_type VARCHAR(20) DEFAULT 'unknown', -- 'legacy', 'segwit', 'contract', 'eoa'
    first_seen TIMESTAMP WITH TIME ZONE NOT NULL,
    last_seen TIMESTAMP WITH TIME ZONE NOT NULL,
    total_received NUMERIC(36, 18) DEFAULT 0,
    total_sent NUMERIC(36, 18) DEFAULT 0,
    current_balance NUMERIC(36, 18) DEFAULT 0,
    transaction_count INTEGER DEFAULT 0,
    is_contract BOOLEAN DEFAULT false,
    contract_creator VARCHAR(128), -- For contract addresses
    contract_creation_tx VARCHAR(66), -- Transaction that created the contract
    tags JSONB DEFAULT '[]'::jsonb, -- Address tags (exchange, mixer, etc.)
    metadata JSONB DEFAULT '{}'::jsonb, -- Flexible metadata storage
    risk_score INTEGER DEFAULT 0, -- Risk assessment score (0-100)
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT addresses_blockchain_addr_unique UNIQUE(blockchain_id, address)
);

-- Indexes for addresses table
CREATE INDEX IF NOT EXISTS idx_addr_blockchain_balance ON addresses(blockchain_id, current_balance DESC);
CREATE INDEX IF NOT EXISTS idx_addr_blockchain_tx_count ON addresses(blockchain_id, transaction_count DESC);
CREATE INDEX IF NOT EXISTS idx_addr_contract ON addresses(blockchain_id, is_contract);
CREATE INDEX IF NOT EXISTS idx_addr_risk_score ON addresses(blockchain_id, risk_score DESC);

-- Token/Asset transactions (for Ethereum/EVM chains and colored coins)
CREATE TABLE IF NOT EXISTS token_transactions (
    id BIGSERIAL PRIMARY KEY,
    blockchain_id INTEGER NOT NULL REFERENCES blockchains(id) ON DELETE CASCADE,
    transaction_hash VARCHAR(66) NOT NULL,
    contract_address VARCHAR(128), -- Token contract address
    token_symbol VARCHAR(20),
    token_name VARCHAR(100),
    token_decimals INTEGER DEFAULT 18,
    from_address VARCHAR(128),
    to_address VARCHAR(128),
    amount NUMERIC(36, 18) NOT NULL,
    token_id NUMERIC(78, 0), -- For NFTs (ERC-721, ERC-1155)
    token_type VARCHAR(20) DEFAULT 'ERC-20', -- ERC-20, ERC-721, ERC-1155, etc.
    log_index INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    FOREIGN KEY (blockchain_id, transaction_hash) REFERENCES transactions(blockchain_id, hash) ON DELETE CASCADE
);

-- Indexes for token_transactions table
CREATE INDEX IF NOT EXISTS idx_token_tx_contract ON token_transactions(blockchain_id, contract_address);
CREATE INDEX IF NOT EXISTS idx_token_tx_addresses ON token_transactions(from_address, to_address);
CREATE INDEX IF NOT EXISTS idx_token_tx_hash ON token_transactions(blockchain_id, transaction_hash);

-- ================================
-- PRICE AND MARKET DATA
-- ================================

-- Universal price history
CREATE TABLE IF NOT EXISTS price_history (
    id BIGSERIAL PRIMARY KEY,
    blockchain_id INTEGER NOT NULL REFERENCES blockchains(id) ON DELETE CASCADE,
    price_usd NUMERIC(20, 8) NOT NULL,
    price_btc NUMERIC(20, 8), -- Price in BTC for altcoins
    market_cap_usd NUMERIC(20, 2),
    volume_24h_usd NUMERIC(20, 2),
    circulating_supply NUMERIC(20, 2),
    total_supply NUMERIC(20, 2),
    max_supply NUMERIC(20, 2),
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    source VARCHAR(50) NOT NULL, -- 'coingecko', 'binance', 'kraken', 'aggregated'
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT price_blockchain_timestamp_source_unique UNIQUE(blockchain_id, timestamp, source)
);

-- Indexes for price_history table
CREATE INDEX IF NOT EXISTS idx_price_blockchain_timestamp ON price_history(blockchain_id, timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_price_source ON price_history(source, timestamp DESC);

-- ================================
-- STATISTICS AND AGGREGATIONS
-- ================================

-- Daily statistics per blockchain
CREATE TABLE IF NOT EXISTS daily_stats (
    id BIGSERIAL PRIMARY KEY,
    blockchain_id INTEGER NOT NULL REFERENCES blockchains(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    total_transactions INTEGER NOT NULL DEFAULT 0,
    total_volume NUMERIC(36, 18) NOT NULL DEFAULT 0,
    total_fees NUMERIC(36, 18) NOT NULL DEFAULT 0,
    avg_fee NUMERIC(36, 18) NOT NULL DEFAULT 0,
    median_fee NUMERIC(36, 18) NOT NULL DEFAULT 0,
    avg_tx_size NUMERIC(10, 2),
    median_tx_size NUMERIC(10, 2),
    active_addresses INTEGER DEFAULT 0,
    new_addresses INTEGER DEFAULT 0,
    blocks_mined INTEGER DEFAULT 0,
    avg_block_time NUMERIC(10, 2), -- In seconds
    top_transaction_hash VARCHAR(66),
    top_transaction_amount NUMERIC(36, 18),
    hashrate NUMERIC(30, 2), -- Network hashrate
    difficulty NUMERIC(50, 0),
    price_open NUMERIC(20, 8),
    price_high NUMERIC(20, 8),
    price_low NUMERIC(20, 8),
    price_close NUMERIC(20, 8),
    market_cap_usd NUMERIC(20, 2),
    volume_24h_usd NUMERIC(20, 2),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT daily_stats_blockchain_date_unique UNIQUE(blockchain_id, date)
);

-- Indexes for daily_stats table
CREATE INDEX IF NOT EXISTS idx_daily_stats_date ON daily_stats(date DESC);
CREATE INDEX IF NOT EXISTS idx_daily_stats_blockchain_date ON daily_stats(blockchain_id, date DESC);

-- ================================
-- MONITORING AND SYNC STATUS
-- ================================

-- Blockchain sync status tracking
CREATE TABLE IF NOT EXISTS sync_status (
    blockchain_id INTEGER PRIMARY KEY REFERENCES blockchains(id) ON DELETE CASCADE,
    current_block_height BIGINT NOT NULL DEFAULT 0,
    target_block_height BIGINT NOT NULL DEFAULT 0,
    last_block_hash VARCHAR(66),
    last_sync_timestamp TIMESTAMP WITH TIME ZONE,
    sync_progress DECIMAL(5, 2) DEFAULT 0.0, -- Percentage
    is_syncing BOOLEAN DEFAULT false,
    is_connected BOOLEAN DEFAULT false,
    peer_count INTEGER DEFAULT 0,
    error_count INTEGER DEFAULT 0,
    last_error TEXT,
    last_successful_sync TIMESTAMP WITH TIME ZONE,
    sync_speed_blocks_per_minute DECIMAL(10, 2) DEFAULT 0,
    estimated_sync_completion TIMESTAMP WITH TIME ZONE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- System health and performance metrics
CREATE TABLE IF NOT EXISTS system_metrics (
    id BIGSERIAL PRIMARY KEY,
    blockchain_id INTEGER REFERENCES blockchains(id) ON DELETE CASCADE,
    metric_name VARCHAR(100) NOT NULL,
    metric_value NUMERIC(20, 8),
    metric_unit VARCHAR(20),
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    tags JSONB DEFAULT '{}'::jsonb
);

-- Indexes for system_metrics table
CREATE INDEX IF NOT EXISTS idx_metrics_blockchain_timestamp ON system_metrics(blockchain_id, timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_metrics_name_timestamp ON system_metrics(metric_name, timestamp DESC);

-- ================================
-- FUNCTIONS AND TRIGGERS
-- ================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Trigger for blockchains table
CREATE TRIGGER update_blockchains_updated_at 
    BEFORE UPDATE ON blockchains 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

-- Trigger for addresses table
CREATE TRIGGER update_addresses_updated_at 
    BEFORE UPDATE ON addresses 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

-- Trigger for sync_status table
CREATE TRIGGER update_sync_status_updated_at 
    BEFORE UPDATE ON sync_status 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

-- Function to calculate address statistics
CREATE OR REPLACE FUNCTION update_address_stats()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        -- Update sender address statistics
        IF NEW.from_address IS NOT NULL THEN
            INSERT INTO addresses (blockchain_id, address, first_seen, last_seen, total_sent, transaction_count)
            VALUES (NEW.blockchain_id, NEW.from_address, NEW.timestamp, NEW.timestamp, NEW.amount + NEW.fee, 1)
            ON CONFLICT (blockchain_id, address)
            DO UPDATE SET
                last_seen = NEW.timestamp,
                total_sent = addresses.total_sent + NEW.amount + NEW.fee,
                transaction_count = addresses.transaction_count + 1,
                updated_at = NOW();
        END IF;

        -- Update receiver address statistics
        IF NEW.to_address IS NOT NULL THEN
            INSERT INTO addresses (blockchain_id, address, first_seen, last_seen, total_received, transaction_count)
            VALUES (NEW.blockchain_id, NEW.to_address, NEW.timestamp, NEW.timestamp, NEW.amount, 1)
            ON CONFLICT (blockchain_id, address)
            DO UPDATE SET
                last_seen = NEW.timestamp,
                total_received = addresses.total_received + NEW.amount,
                transaction_count = addresses.transaction_count + 1,
                updated_at = NOW();
        END IF;
    END IF;
    
    RETURN COALESCE(NEW, OLD);
END;
$$ language 'plpgsql';

-- Trigger to update address statistics when transactions are inserted
CREATE TRIGGER update_address_stats_trigger
    AFTER INSERT OR UPDATE ON transactions
    FOR EACH ROW
    EXECUTE FUNCTION update_address_stats();

-- ================================
-- VIEWS FOR COMMON QUERIES
-- ================================

-- View for latest block information per blockchain
CREATE OR REPLACE VIEW latest_blocks AS
SELECT DISTINCT ON (b.blockchain_id)
    bc.name as blockchain_name,
    bc.symbol,
    b.blockchain_id,
    b.height,
    b.hash,
    b.timestamp,
    b.transaction_count,
    b.miner_address,
    b.block_reward,
    b.total_fees
FROM blocks b
JOIN blockchains bc ON b.blockchain_id = bc.id
WHERE bc.is_active = true
ORDER BY b.blockchain_id, b.height DESC;

-- View for top transactions per blockchain (last 24 hours)
CREATE OR REPLACE VIEW top_transactions_24h AS
SELECT 
    bc.name as blockchain_name,
    bc.symbol,
    t.hash,
    t.from_address,
    t.to_address,
    t.amount,
    t.fee,
    t.timestamp,
    t.block_height,
    RANK() OVER (PARTITION BY t.blockchain_id ORDER BY t.amount DESC) as rank
FROM transactions t
JOIN blockchains bc ON t.blockchain_id = bc.id
WHERE t.timestamp > NOW() - INTERVAL '24 hours'
  AND bc.is_active = true
  AND t.status = 1;

-- View for blockchain health status
CREATE OR REPLACE VIEW blockchain_health AS
SELECT 
    bc.name,
    bc.symbol,
    bc.is_active,
    ss.is_connected,
    ss.is_syncing,
    ss.sync_progress,
    ss.current_block_height,
    ss.target_block_height,
    ss.peer_count,
    ss.last_successful_sync,
    ss.error_count,
    ss.last_error
FROM blockchains bc
LEFT JOIN sync_status ss ON bc.id = ss.blockchain_id;

-- Grant necessary permissions
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO admin;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO admin;
