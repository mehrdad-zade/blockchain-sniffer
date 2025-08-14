import { BlockchainConnector, BlockchainConfig } from '../types/blockchain';
import { BitcoinConnector } from '../connectors/BitcoinConnector';
import { EthereumConnector } from '../connectors/EthereumConnector';

export class BlockchainFactory {
  private static connectors = new Map<string, BlockchainConnector>();
  
  private static readonly BLOCKCHAIN_CONFIGS: Record<string, BlockchainConfig> = {
    bitcoin: {
      id: 'bitcoin',
      name: 'Bitcoin',
      symbol: 'BTC',
      network: 'mainnet',
      rpcEndpoint: process.env.BITCOIN_RPC_URL || 'http://localhost:8332',
      explorerUrl: 'https://blockstream.info',
      decimals: 8,
      addressLength: 62,
      blockTime: 600, // 10 minutes
      confirmations: 6,
      feeUnit: 'sat'
    },
    ethereum: {
      id: 'ethereum',
      name: 'Ethereum',
      symbol: 'ETH',
      network: 'mainnet',
      chainId: 1,
      rpcEndpoint: process.env.ETHEREUM_RPC_URL || 'http://localhost:8545',
      wsEndpoint: process.env.ETHEREUM_WS_URL || 'ws://localhost:8546',
      explorerUrl: 'https://etherscan.io',
      decimals: 18,
      addressLength: 42,
      blockTime: 12, // ~12 seconds
      confirmations: 12,
      feeUnit: 'gwei'
    },
    litecoin: {
      id: 'litecoin',
      name: 'Litecoin',
      symbol: 'LTC',
      network: 'mainnet',
      rpcEndpoint: process.env.LITECOIN_RPC_URL || 'http://localhost:9332',
      explorerUrl: 'https://blockchair.com/litecoin',
      decimals: 8,
      addressLength: 62,
      blockTime: 150, // 2.5 minutes
      confirmations: 6,
      feeUnit: 'lit'
    }
  };

  static async createConnector(blockchainId: string): Promise<BlockchainConnector> {
    // Return existing connector if already created
    if (this.connectors.has(blockchainId)) {
      return this.connectors.get(blockchainId)!;
    }

    const config = this.BLOCKCHAIN_CONFIGS[blockchainId];
    if (!config) {
      throw new Error(`Unsupported blockchain: ${blockchainId}`);
    }

    let connector: BlockchainConnector;

    switch (blockchainId) {
      case 'bitcoin':
        connector = new BitcoinConnector(config);
        break;
      case 'ethereum':
        connector = new EthereumConnector(config);
        break;
      case 'litecoin':
        // Litecoin uses similar protocol to Bitcoin
        connector = new BitcoinConnector({
          ...config,
          rpcEndpoint: process.env.LITECOIN_RPC_URL || 'http://localhost:9332'
        });
        break;
      default:
        throw new Error(`No connector implementation for blockchain: ${blockchainId}`);
    }

    // Connect and store the connector
    await connector.connect();
    this.connectors.set(blockchainId, connector);
    
    return connector;
  }

  static async getAllConnectors(): Promise<Map<string, BlockchainConnector>> {
    const enabledChains = this.getEnabledChains();
    
    for (const chainId of enabledChains) {
      if (!this.connectors.has(chainId)) {
        try {
          await this.createConnector(chainId);
        } catch (error) {
          console.error(`Failed to create connector for ${chainId}:`, error);
        }
      }
    }
    
    return this.connectors;
  }

  static getConnector(blockchainId: string): BlockchainConnector | undefined {
    return this.connectors.get(blockchainId);
  }

  static async disconnectAll(): Promise<void> {
    for (const [chainId, connector] of this.connectors) {
      try {
        await connector.disconnect();
        console.log(`✅ Disconnected from ${chainId}`);
      } catch (error) {
        console.error(`❌ Error disconnecting from ${chainId}:`, error);
      }
    }
    this.connectors.clear();
  }

  static getBlockchainConfig(blockchainId: string): BlockchainConfig | undefined {
    return this.BLOCKCHAIN_CONFIGS[blockchainId];
  }

  static getAllBlockchainConfigs(): Record<string, BlockchainConfig> {
    return this.BLOCKCHAIN_CONFIGS;
  }

  static getSupportedBlockchains(): string[] {
    return Object.keys(this.BLOCKCHAIN_CONFIGS);
  }

  private static getEnabledChains(): string[] {
    const enabledChains = process.env.ENABLED_BLOCKCHAINS?.split(',') || ['bitcoin'];
    return enabledChains.filter(chain => this.BLOCKCHAIN_CONFIGS[chain]);
  }

  static isBlockchainSupported(blockchainId: string): boolean {
    return blockchainId in this.BLOCKCHAIN_CONFIGS;
  }

  static async healthCheckAll(): Promise<Record<string, any>> {
    const results: Record<string, any> = {};
    
    for (const [chainId, connector] of this.connectors) {
      try {
        results[chainId] = await connector.healthCheck();
      } catch (error: any) {
        results[chainId] = {
          healthy: false,
          syncStatus: 'error',
          errors: [error?.message || 'Unknown error'],
          metrics: {
            uptime: 0,
            memoryUsage: 0,
            diskUsage: 0,
            networkLatency: 0
          }
        };
      }
    }
    
    return results;
  }
}

// Service class for managing blockchain operations
export class BlockchainService {
  private static instance: BlockchainService;
  
  private constructor() {}
  
  static getInstance(): BlockchainService {
    if (!BlockchainService.instance) {
      BlockchainService.instance = new BlockchainService();
    }
    return BlockchainService.instance;
  }

  async initializeBlockchains(): Promise<void> {
    console.log('🚀 Initializing blockchain connections...');
    
    const enabledChains = process.env.ENABLED_BLOCKCHAINS?.split(',') || ['bitcoin'];
    
    for (const chainId of enabledChains) {
      try {
        const connector = await BlockchainFactory.createConnector(chainId);
        console.log(`✅ ${chainId} connector initialized`);
        
        // Start block monitoring for each chain
        await this.startBlockMonitoring(chainId, connector);
      } catch (error) {
        console.error(`❌ Failed to initialize ${chainId}:`, error);
      }
    }
  }

  async getBlockchainStatus(blockchainId: string) {
    const connector = BlockchainFactory.getConnector(blockchainId);
    if (!connector) {
      throw new Error(`Blockchain ${blockchainId} not initialized`);
    }
    
    return await connector.getConnectionStatus();
  }

  async getAllBlockchainStatuses() {
    const statuses: Record<string, any> = {};
    const connectors = await BlockchainFactory.getAllConnectors();
    
    for (const [chainId, connector] of connectors) {
      try {
        statuses[chainId] = await connector.getConnectionStatus();
      } catch (error: any) {
        statuses[chainId] = {
          connected: false,
          error: error?.message || 'Unknown error'
        };
      }
    }
    
    return statuses;
  }

  async getTransaction(blockchainId: string, txHash: string) {
    const connector = BlockchainFactory.getConnector(blockchainId);
    if (!connector) {
      throw new Error(`Blockchain ${blockchainId} not initialized`);
    }
    
    return await connector.getTransaction(txHash);
  }

  async getBlock(blockchainId: string, height: number) {
    const connector = BlockchainFactory.getConnector(blockchainId);
    if (!connector) {
      throw new Error(`Blockchain ${blockchainId} not initialized`);
    }
    
    return await connector.getBlock(height);
  }

  async getAddressInfo(blockchainId: string, address: string) {
    const connector = BlockchainFactory.getConnector(blockchainId);
    if (!connector) {
      throw new Error(`Blockchain ${blockchainId} not initialized`);
    }
    
    if (!connector.validateAddress(address)) {
      throw new Error(`Invalid ${blockchainId} address format`);
    }
    
    return await connector.getAddressInfo(address);
  }

  private async startBlockMonitoring(chainId: string, connector: BlockchainConnector): Promise<void> {
    try {
      await connector.subscribeToNewBlocks(async (block) => {
        console.log(`📦 New ${chainId} block: ${block.height} (${block.hash})`);
        
        // Emit event for real-time updates
        // EventEmitter.emit('new-block', { chainId, block });
        
        // Process block for database storage
        // await this.processNewBlock(chainId, block);
      });
      
      console.log(`🔔 Block monitoring started for ${chainId}`);
    } catch (error) {
      console.error(`❌ Failed to start block monitoring for ${chainId}:`, error);
    }
  }

  async shutdown(): Promise<void> {
    console.log('🛑 Shutting down blockchain connections...');
    await BlockchainFactory.disconnectAll();
    console.log('✅ All blockchain connections closed');
  }
}
