import promClient from 'prom-client';

// Create a registry
const register = new promClient.Registry();

// Add default metrics
promClient.collectDefaultMetrics({
  register,
  prefix: 'blockchain_sniffer_',
});

// Custom metrics
const httpRequestDuration = new promClient.Histogram({
  name: 'blockchain_sniffer_http_request_duration_ms',
  help: 'Duration of HTTP requests in ms',
  labelNames: ['method', 'route', 'status_code'],
  buckets: [0.1, 5, 15, 50, 100, 500, 1000, 5000],
  registers: [register],
});

const httpRequestsTotal = new promClient.Counter({
  name: 'blockchain_sniffer_http_requests_total',
  help: 'Total number of HTTP requests',
  labelNames: ['method', 'route', 'status_code'],
  registers: [register],
});

const activeConnections = new promClient.Gauge({
  name: 'blockchain_sniffer_active_connections',
  help: 'Number of active connections',
  registers: [register],
});

const blockchainNodesStatus = new promClient.Gauge({
  name: 'blockchain_sniffer_nodes_status',
  help: 'Status of blockchain nodes (1 = connected, 0 = disconnected)',
  labelNames: ['blockchain', 'node_type'],
  registers: [register],
});

const transactionsProcessed = new promClient.Counter({
  name: 'blockchain_sniffer_transactions_processed_total',
  help: 'Total number of transactions processed',
  labelNames: ['blockchain', 'status'],
  registers: [register],
});

const databaseConnectionPool = new promClient.Gauge({
  name: 'blockchain_sniffer_database_connections',
  help: 'Number of active database connections',
  labelNames: ['pool_name', 'status'],
  registers: [register],
});

const cacheOperations = new promClient.Counter({
  name: 'blockchain_sniffer_cache_operations_total',
  help: 'Total number of cache operations',
  labelNames: ['operation', 'result'],
  registers: [register],
});

export function createPrometheusMetrics() {
  return {
    register,
    httpRequestDuration,
    httpRequestsTotal,
    activeConnections,
    blockchainNodesStatus,
    transactionsProcessed,
    databaseConnectionPool,
    cacheOperations,
  };
}

export {
  register,
  httpRequestDuration,
  httpRequestsTotal,
  activeConnections,
  blockchainNodesStatus,
  transactionsProcessed,
  databaseConnectionPool,
  cacheOperations,
};
