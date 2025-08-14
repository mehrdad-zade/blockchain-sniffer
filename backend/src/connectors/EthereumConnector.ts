import { BlockchainConnector, BlockchainConfig, Transaction, Block, Address, TransactionType, TransactionStatus, AddressType } from '../types/blockchain';
import axios, { AxiosInstance } from 'axios';
import WebSocket from 'ws';

export class EthereumConnector extends BlockchainConnector {
  private rpcClient: AxiosInstance;
  private wsClient?: WebSocket;
  private isConnectedFlag: boolean = false;

  constructor(config: BlockchainConfig) {
    super(config);
    this.rpcClient = axios.create({
      baseURL: config.rpcEndpoint,
      headers: {
        'Content-Type': 'application/json'
      },
      timeout: 30000
    });
  }

  async connect(): Promise<void> {
    try {
      await this.rpcCall('eth_chainId');
      this.isConnectedFlag = true;
      console.log(`✅ Connected to Ethereum node at ${this.config.rpcEndpoint}`);
      
      // Initialize WebSocket connection if available
      if (this.config.wsEndpoint) {
        await this.connectWebSocket();
      }
    } catch (error) {
      this.isConnectedFlag = false;
      throw new Error(`Failed to connect to Ethereum node: ${error}`);
    }
  }

  async disconnect(): Promise<void> {
    this.isConnectedFlag = false;
    if (this.wsClient) {
      this.wsClient.close();
    }
  }

  isConnected(): boolean {
    return this.isConnectedFlag;
  }

  async getConnectionStatus() {
    const [chainId, blockNumber, peerCount, syncing] = await Promise.all([
      this.rpcCall('eth_chainId'),
      this.rpcCall('eth_blockNumber'),
      this.rpcCall('net_peerCount'),
      this.rpcCall('eth_syncing')
    ]);

    const latestBlock = await this.rpcCall('eth_getBlockByNumber', ['latest', false]);

    return {
      connected: true,
      blockHeight: parseInt(blockNumber, 16),
      syncProgress: syncing === false ? 100 : ((syncing.currentBlock - syncing.startingBlock) / (syncing.highestBlock - syncing.startingBlock)) * 100,
      peerCount: parseInt(peerCount, 16),
      lastBlockTime: new Date(parseInt(latestBlock.timestamp, 16) * 1000)
    };
  }

  async getLatestBlockHeight(): Promise<number> {
    const blockNumber = await this.rpcCall('eth_blockNumber');
    return parseInt(blockNumber, 16);
  }

  async getBlock(height: number): Promise<Block> {
    const blockData = await this.rpcCall('eth_getBlockByNumber', [`0x${height.toString(16)}`, true]);
    return this.normalizeBlock(blockData);
  }

  async getBlockByHash(hash: string): Promise<Block> {
    const blockData = await this.rpcCall('eth_getBlockByHash', [hash, true]);
    return this.normalizeBlock(blockData);
  }

  async getTransaction(hash: string): Promise<Transaction> {
    const [txData, receipt] = await Promise.all([
      this.rpcCall('eth_getTransactionByHash', [hash]),
      this.rpcCall('eth_getTransactionReceipt', [hash]).catch(() => null)
    ]);
    
    return this.normalizeTransaction(txData, receipt);
  }

  async getTransactionsByBlock(height: number): Promise<Transaction[]> {
    const blockData = await this.rpcCall('eth_getBlockByNumber', [`0x${height.toString(16)}`, true]);
    
    const transactions = await Promise.all(
      blockData.transactions.map(async (txHash: string) => {
        const [txData, receipt] = await Promise.all([
          this.rpcCall('eth_getTransactionByHash', [txHash]),
          this.rpcCall('eth_getTransactionReceipt', [txHash]).catch(() => null)
        ]);
        return this.normalizeTransaction(txData, receipt);
      })
    );

    return transactions;
  }

  async getAddressInfo(address: string): Promise<Address> {
    const [balance, txCount, code] = await Promise.all([
      this.rpcCall('eth_getBalance', [address, 'latest']),
      this.rpcCall('eth_getTransactionCount', [address, 'latest']),
      this.rpcCall('eth_getCode', [address, 'latest'])
    ]);

    const isContract = code !== '0x';

    return {
      address,
      type: isContract ? AddressType.CONTRACT : AddressType.EOA,
      balance: parseInt(balance, 16).toString(),
      totalReceived: '0', // Would need transaction history analysis
      totalSent: '0', // Would need transaction history analysis
      transactionCount: parseInt(txCount, 16),
      firstSeen: new Date(), // Would need indexing
      lastSeen: new Date(), // Would need indexing
      isContract
    };
  }

  async getAddressTransactions(address: string, limit = 50, offset = 0): Promise<Transaction[]> {
    // Ethereum nodes don't provide address transaction history by default
    // This would require external indexing service or custom implementation
    throw new Error('Address transactions require external indexing service');
  }

  async subscribeToNewBlocks(callback: (block: Block) => void): Promise<void> {
    if (!this.wsClient) {
      throw new Error('WebSocket connection not available');
    }

    const subscription = {
      id: Date.now(),
      jsonrpc: '2.0',
      method: 'eth_subscribe',
      params: ['newHeads']
    };

    this.wsClient.send(JSON.stringify(subscription));

    this.wsClient.on('message', async (data: string) => {
      const response = JSON.parse(data);
      if (response.method === 'eth_subscription' && response.params.subscription) {
        const blockHeader = response.params.result;
        const fullBlock = await this.getBlockByHash(blockHeader.hash);
        callback(fullBlock);
      }
    });
  }

  async subscribeToNewTransactions(callback: (tx: Transaction) => void): Promise<void> {
    if (!this.wsClient) {
      throw new Error('WebSocket connection not available');
    }

    const subscription = {
      id: Date.now(),
      jsonrpc: '2.0',
      method: 'eth_subscribe',
      params: ['newPendingTransactions']
    };

    this.wsClient.send(JSON.stringify(subscription));

    this.wsClient.on('message', async (data: string) => {
      const response = JSON.parse(data);
      if (response.method === 'eth_subscription' && response.params.subscription) {
        const txHash = response.params.result;
        const tx = await this.getTransaction(txHash);
        callback(tx);
      }
    });
  }

  async subscribeToAddressTransactions(address: string, callback: (tx: Transaction) => void): Promise<void> {
    // Would need to filter all transactions or use external service
    throw new Error('Address transaction subscription not implemented');
  }

  async validateAddress(address: string): Promise<boolean> {
    return /^0x[a-fA-F0-9]{40}$/.test(address);
  }

  formatAmount(wei: string): string {
    const weiAmount = BigInt(wei);
    const eth = Number(weiAmount) / Math.pow(10, 18);
    return eth.toFixed(18);
  }

  normalizeTransaction(txData: any, receipt?: any): Transaction {
    const gasUsed = receipt?.gasUsed ? parseInt(receipt.gasUsed, 16) : 0;
    const gasPrice = txData.gasPrice ? parseInt(txData.gasPrice, 16) : 0;
    const fee = (gasUsed * gasPrice).toString();

    let txType = TransactionType.TRANSFER;
    if (txData.to === null) {
      txType = TransactionType.CONTRACT_CREATION;
    } else if (txData.input && txData.input !== '0x') {
      txType = TransactionType.CONTRACT_CALL;
    }

    return {
      hash: txData.hash,
      blockHeight: txData.blockNumber ? parseInt(txData.blockNumber, 16) : 0,
      blockHash: txData.blockHash || '',
      txIndex: txData.transactionIndex ? parseInt(txData.transactionIndex, 16) : 0,
      fromAddress: txData.from,
      toAddress: txData.to,
      amount: parseInt(txData.value, 16).toString(),
      fee,
      gasLimit: txData.gas ? parseInt(txData.gas, 16).toString() : '0',
      gasUsed: gasUsed.toString(),
      gasPrice: gasPrice.toString(),
      nonce: txData.nonce ? parseInt(txData.nonce, 16) : 0,
      txType,
      inputData: txData.input,
      status: receipt?.status ? (receipt.status === '0x1' ? TransactionStatus.SUCCESS : TransactionStatus.FAILED) : TransactionStatus.PENDING,
      timestamp: new Date(),
      confirmations: 0 // Would need current block height
    };
  }

  async estimateFee(): Promise<string> {
    const gasPrice = await this.rpcCall('eth_gasPrice');
    return parseInt(gasPrice, 16).toString();
  }

  async healthCheck() {
    try {
      const [chainId, blockNumber, syncing] = await Promise.all([
        this.rpcCall('eth_chainId'),
        this.rpcCall('eth_blockNumber'),
        this.rpcCall('eth_syncing')
      ]);

      return {
        healthy: true,
        syncStatus: syncing === false ? 'synced' as const : 'syncing' as const,
        errors: [],
        metrics: {
          uptime: 0, // Not available via RPC
          memoryUsage: 0, // Not available via RPC
          diskUsage: 0, // Not available via RPC
          networkLatency: 0 // Would need to measure
        }
      };
    } catch (error: any) {
      return {
        healthy: false,
        syncStatus: 'error' as const,
        errors: [error.message],
        metrics: {
          uptime: 0,
          memoryUsage: 0,
          diskUsage: 0,
          networkLatency: 0
        }
      };
    }
  }

  // Private helper methods
  private async rpcCall(method: string, params: any[] = []): Promise<any> {
    const response = await this.rpcClient.post('/', {
      jsonrpc: '2.0',
      id: Date.now(),
      method,
      params
    });

    if (response.data.error) {
      throw new Error(`Ethereum RPC Error: ${response.data.error.message}`);
    }

    return response.data.result;
  }

  private async connectWebSocket(): Promise<void> {
    return new Promise((resolve, reject) => {
      this.wsClient = new WebSocket(this.config.wsEndpoint!);
      
      this.wsClient.on('open', () => {
        console.log('✅ Ethereum WebSocket connected');
        resolve();
      });

      this.wsClient.on('error', (error) => {
        console.error('❌ Ethereum WebSocket error:', error);
        reject(error);
      });

      this.wsClient.on('close', () => {
        console.log('🔌 Ethereum WebSocket disconnected');
        // Attempt to reconnect after delay
        setTimeout(() => {
          if (this.isConnectedFlag) {
            this.connectWebSocket().catch(console.error);
          }
        }, 5000);
      });
    });
  }

  private normalizeBlock(blockData: any): Block {
    return {
      hash: blockData.hash,
      height: parseInt(blockData.number, 16),
      parentHash: blockData.parentHash,
      timestamp: new Date(parseInt(blockData.timestamp, 16) * 1000),
      transactionCount: blockData.transactions.length,
      size: parseInt(blockData.size, 16),
      gasLimit: parseInt(blockData.gasLimit, 16).toString(),
      gasUsed: parseInt(blockData.gasUsed, 16).toString(),
      difficulty: parseInt(blockData.difficulty, 16).toString(),
      nonce: blockData.nonce,
      minerAddress: blockData.miner,
      reward: '0' // Would need to calculate block reward + fees
    };
  }
}
