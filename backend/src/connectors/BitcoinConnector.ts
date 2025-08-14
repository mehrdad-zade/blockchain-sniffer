import { BlockchainConnector, BlockchainConfig, Transaction, Block, Address } from '../types/blockchain';
import axios, { AxiosInstance } from 'axios';

export class BitcoinConnector extends BlockchainConnector {
  private rpcClient: AxiosInstance;
  private isConnectedFlag: boolean = false;

  constructor(config: BlockchainConfig) {
    super(config);
    this.rpcClient = axios.create({
      baseURL: config.rpcEndpoint,
      auth: {
        username: process.env.BITCOIN_RPC_USER || 'bitcoinrpc',
        password: process.env.BITCOIN_RPC_PASS || 'changeme'
      },
      headers: {
        'Content-Type': 'application/json'
      },
      timeout: 30000
    });
  }

  async connect(): Promise<void> {
    try {
      await this.rpcCall('getblockchaininfo');
      this.isConnectedFlag = true;
      console.log(`✅ Connected to Bitcoin node at ${this.config.rpcEndpoint}`);
    } catch (error) {
      this.isConnectedFlag = false;
      throw new Error(`Failed to connect to Bitcoin node: ${error}`);
    }
  }

  async disconnect(): Promise<void> {
    this.isConnectedFlag = false;
  }

  isConnected(): boolean {
    return this.isConnectedFlag;
  }

  async getConnectionStatus() {
    const [blockchainInfo, networkInfo] = await Promise.all([
      this.rpcCall('getblockchaininfo'),
      this.rpcCall('getnetworkinfo')
    ]);

    return {
      connected: true,
      blockHeight: blockchainInfo.blocks,
      syncProgress: blockchainInfo.verificationprogress * 100,
      peerCount: networkInfo.connections,
      lastBlockTime: new Date(blockchainInfo.mediantime * 1000)
    };
  }

  async getLatestBlockHeight(): Promise<number> {
    const info = await this.rpcCall('getblockchaininfo');
    return info.blocks;
  }

  async getBlock(height: number): Promise<Block> {
    const blockHash = await this.rpcCall('getblockhash', [height]);
    const blockData = await this.rpcCall('getblock', [blockHash, 2]); // verbosity 2 includes tx data
    
    return {
      hash: blockData.hash,
      height: blockData.height,
      parentHash: blockData.previousblockhash,
      timestamp: new Date(blockData.time * 1000),
      transactionCount: blockData.nTx,
      size: blockData.size,
      difficulty: blockData.difficulty.toString(),
      nonce: blockData.nonce.toString(),
      minerAddress: this.extractMinerAddress(blockData.tx[0]), // Coinbase tx
      reward: this.calculateBlockReward(blockData.tx[0])
    };
  }

  async getBlockByHash(hash: string): Promise<Block> {
    const blockData = await this.rpcCall('getblock', [hash, 2]);
    return this.normalizeBlock(blockData);
  }

  async getTransaction(hash: string): Promise<Transaction> {
    const txData = await this.rpcCall('getrawtransaction', [hash, true]);
    return this.normalizeTransaction(txData);
  }

  async getTransactionsByBlock(height: number): Promise<Transaction[]> {
    const block = await this.getBlock(height);
    const blockHash = await this.rpcCall('getblockhash', [height]);
    const blockData = await this.rpcCall('getblock', [blockHash, 2]);
    
    return blockData.tx.map((txData: any) => this.normalizeTransaction(txData));
  }

  async getAddressInfo(address: string): Promise<Address> {
    // Bitcoin Core doesn't have built-in address indexing
    // This would require txindex=1 and additional queries
    throw new Error('Address info requires additional indexing - implement with ElectrumX or custom indexer');
  }

  async getAddressTransactions(address: string, limit = 50, offset = 0): Promise<Transaction[]> {
    // This requires address indexing - implement with external service or custom indexer
    throw new Error('Address transactions require additional indexing');
  }

  async validateAddress(address: string): Promise<boolean> {
    try {
      const result = await this.rpcCall('validateaddress', [address]);
      return result.isvalid;
    } catch {
      return false;
    }
  }

  formatAmount(satoshis: string): string {
    return (parseInt(satoshis) / 100000000).toFixed(8);
  }

  normalizeTransaction(txData: any): Transaction {
    const inputs = txData.vin || [];
    const outputs = txData.vout || [];
    
    // Calculate total input and output values
    const totalOutput = outputs.reduce((sum: number, out: any) => sum + (out.value * 100000000), 0);
    const fee = this.calculateTransactionFee(txData);
    
    return {
      hash: txData.txid,
      blockHeight: txData.blockheight || 0,
      blockHash: txData.blockhash || '',
      txIndex: txData.n || 0,
      fromAddress: this.extractFromAddress(inputs[0]),
      toAddress: this.extractToAddress(outputs[0]),
      amount: totalOutput.toString(),
      fee: fee.toString(),
      txType: inputs[0]?.coinbase ? 5 : 0, // COINBASE or TRANSFER
      status: txData.confirmations > 0 ? 1 : 2, // SUCCESS or PENDING
      timestamp: txData.blocktime ? new Date(txData.blocktime * 1000) : new Date(),
      confirmations: txData.confirmations || 0
    };
  }

  async subscribeToNewBlocks(callback: (block: Block) => void): Promise<void> {
    // Implement polling or ZMQ subscription
    const pollInterval = setInterval(async () => {
      try {
        const currentHeight = await this.getLatestBlockHeight();
        // Store last known height and only process new blocks
        // Implementation depends on state management
      } catch (error) {
        console.error('Error polling for new blocks:', error);
      }
    }, 10000); // Poll every 10 seconds
  }

  async subscribeToNewTransactions(callback: (tx: Transaction) => void): Promise<void> {
    // Implementation would use ZMQ or mempool polling
    throw new Error('Transaction subscription not implemented - use ZMQ or mempool polling');
  }

  async subscribeToAddressTransactions(address: string, callback: (tx: Transaction) => void): Promise<void> {
    throw new Error('Address subscription not implemented');
  }

  async estimateFee(): Promise<string> {
    const feeRate = await this.rpcCall('estimatesmartfee', [6]); // 6 blocks
    return (feeRate.feerate * 100000000).toString(); // Convert to satoshis
  }

  async healthCheck() {
    try {
      const [blockchainInfo, networkInfo, uptime] = await Promise.all([
        this.rpcCall('getblockchaininfo'),
        this.rpcCall('getnetworkinfo'),
        this.rpcCall('uptime')
      ]);

      return {
        healthy: true,
        syncStatus: (blockchainInfo.verificationprogress >= 0.999 ? 'synced' : 'syncing') as 'synced' | 'syncing' | 'error',
        errors: [],
        metrics: {
          uptime: uptime,
          memoryUsage: 0, // Not available via RPC
          diskUsage: blockchainInfo.size_on_disk,
          networkLatency: 0 // Would need to measure
        }
      };
    } catch (error: any) {
      return {
        healthy: false,
        syncStatus: 'error' as 'synced' | 'syncing' | 'error',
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

  // Private helper methods
  private async rpcCall(method: string, params: any[] = []): Promise<any> {
    const response = await this.rpcClient.post('/', {
      jsonrpc: '2.0',
      id: Date.now(),
      method,
      params
    });

    if (response.data.error) {
      throw new Error(`Bitcoin RPC Error: ${response.data.error.message}`);
    }

    return response.data.result;
  }

  private normalizeBlock(blockData: any): Block {
    return {
      hash: blockData.hash,
      height: blockData.height,
      parentHash: blockData.previousblockhash,
      timestamp: new Date(blockData.time * 1000),
      transactionCount: blockData.nTx,
      size: blockData.size,
      difficulty: blockData.difficulty.toString(),
      nonce: blockData.nonce.toString(),
      minerAddress: this.extractMinerAddress(blockData.tx?.[0]),
      reward: this.calculateBlockReward(blockData.tx?.[0])
    };
  }

  private extractMinerAddress(coinbaseTx: any): string {
    if (!coinbaseTx || !coinbaseTx.vout || coinbaseTx.vout.length === 0) {
      return '';
    }
    
    const firstOutput = coinbaseTx.vout[0];
    return firstOutput.scriptPubKey?.addresses?.[0] || '';
  }

  private calculateBlockReward(coinbaseTx: any): string {
    if (!coinbaseTx || !coinbaseTx.vout) {
      return '0';
    }
    
    const totalReward = coinbaseTx.vout.reduce((sum: number, out: any) => sum + out.value, 0);
    return (totalReward * 100000000).toString(); // Convert to satoshis
  }

  private extractFromAddress(input: any): string {
    if (!input || input.coinbase) {
      return ''; // Coinbase transaction
    }
    
    // For Bitcoin, we need to look up the previous output
    // This is simplified - real implementation needs prevout lookup
    return input.prevout?.scriptPubKey?.addresses?.[0] || '';
  }

  private extractToAddress(output: any): string {
    if (!output || !output.scriptPubKey) {
      return '';
    }
    
    return output.scriptPubKey.addresses?.[0] || '';
  }

  private calculateTransactionFee(txData: any): number {
    // Simplified fee calculation
    // Real implementation needs input value lookup
    return 0; // Would need to calculate: input_sum - output_sum
  }
}
