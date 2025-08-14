// Multi-Blockchain Architecture Types
export interface BlockchainConfig {
  id: string;
  name: string;
  symbol: string;
  network: string;
  chainId?: number;
  rpcEndpoint: string;
  wsEndpoint?: string;
  explorerUrl: string;
  decimals: number;
  addressLength: number;
  blockTime: number; // seconds
  confirmations: number; // required confirmations
  feeUnit: string; // 'sat', 'gwei', etc.
}

export interface Transaction {
  hash: string;
  blockHeight: number;
  blockHash: string;
  txIndex?: number;
  fromAddress?: string;
  toAddress?: string;
  amount: string; // BigNumber string
  fee: string;
  gasLimit?: string;
  gasUsed?: string;
  gasPrice?: string;
  nonce?: number;
  txType: TransactionType;
  inputData?: string;
  status: TransactionStatus;
  timestamp: Date;
  confirmations: number;
}

export interface Block {
  hash: string;
  height: number;
  parentHash: string;
  timestamp: Date;
  transactionCount: number;
  size?: number;
  gasLimit?: string;
  gasUsed?: string;
  difficulty?: string;
  nonce?: string;
  minerAddress?: string;
  reward?: string;
}

export interface Address {
  address: string;
  type: AddressType;
  balance: string;
  totalReceived: string;
  totalSent: string;
  transactionCount: number;
  firstSeen: Date;
  lastSeen: Date;
  isContract?: boolean;
  contractCreator?: string;
}

export enum TransactionType {
  TRANSFER = 0,
  CONTRACT_CREATION = 1,
  CONTRACT_CALL = 2,
  TOKEN_TRANSFER = 3,
  NFT_TRANSFER = 4,
  COINBASE = 5
}

export enum TransactionStatus {
  FAILED = 0,
  SUCCESS = 1,
  PENDING = 2
}

export enum AddressType {
  LEGACY = 'legacy',
  SEGWIT = 'segwit',
  TAPROOT = 'taproot',
  CONTRACT = 'contract',
  EOA = 'eoa'
}

// Blockchain Connector Interface
export abstract class BlockchainConnector {
  protected config: BlockchainConfig;

  constructor(config: BlockchainConfig) {
    this.config = config;
  }

  // Connection methods
  abstract connect(): Promise<void>;
  abstract disconnect(): Promise<void>;
  abstract isConnected(): boolean;
  abstract getConnectionStatus(): Promise<ConnectionStatus>;

  // Block methods
  abstract getLatestBlockHeight(): Promise<number>;
  abstract getBlock(height: number): Promise<Block>;
  abstract getBlockByHash(hash: string): Promise<Block>;
  abstract subscribeToNewBlocks(callback: (block: Block) => void): Promise<void>;

  // Transaction methods
  abstract getTransaction(hash: string): Promise<Transaction>;
  abstract getTransactionsByBlock(height: number): Promise<Transaction[]>;
  abstract subscribeToNewTransactions(callback: (tx: Transaction) => void): Promise<void>;

  // Address methods
  abstract getAddressInfo(address: string): Promise<Address>;
  abstract getAddressTransactions(address: string, limit?: number, offset?: number): Promise<Transaction[]>;
  abstract subscribeToAddressTransactions(address: string, callback: (tx: Transaction) => void): Promise<void>;

  // Utility methods
  abstract validateAddress(address: string): Promise<boolean>;
  abstract formatAmount(amount: string): string;
  abstract normalizeTransaction(rawTx: any): Transaction;
  abstract estimateFee(): Promise<string>;

  // Health check
  abstract healthCheck(): Promise<HealthStatus>;
}

export interface ConnectionStatus {
  connected: boolean;
  blockHeight: number;
  syncProgress: number;
  peerCount: number;
  lastBlockTime: Date;
}

export interface HealthStatus {
  healthy: boolean;
  syncStatus: 'synced' | 'syncing' | 'error';
  errors: string[];
  metrics: {
    uptime: number;
    memoryUsage: number;
    diskUsage: number;
    networkLatency: number;
  };
}
