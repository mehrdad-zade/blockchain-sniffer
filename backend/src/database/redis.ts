import Redis from 'ioredis';
import { logger } from '../utils/logger';

let redisClient: Redis | null = null;

export function createRedisClient(): Redis {
  const config = {
    host: process.env.REDIS_HOST || 'localhost',
    port: parseInt(process.env.REDIS_PORT || '6379'),
    password: process.env.REDIS_PASSWORD || undefined,
    retryDelayOnFailover: 100,
    enableOfflineQueue: false,
    maxRetriesPerRequest: 3,
    lazyConnect: true,
    keepAlive: 30000,
    family: 4,
    connectTimeout: 60000,
    commandTimeout: 5000,
  };

  const client = new Redis(config);

  client.on('connect', () => {
    logger.info('✅ Redis connected successfully');
  });

  client.on('error', (error) => {
    logger.error('❌ Redis connection error:', error);
  });

  client.on('close', () => {
    logger.warn('⚠️  Redis connection closed');
  });

  client.on('reconnecting', () => {
    logger.info('🔄 Redis reconnecting...');
  });

  return client;
}

export async function connectRedis(): Promise<Redis> {
  try {
    if (!redisClient) {
      redisClient = createRedisClient();
    }
    
    await redisClient.connect();
    
    // Test the connection
    await redisClient.ping();
    
    logger.info('✅ Redis connection established and tested');
    return redisClient;
  } catch (error) {
    logger.error('❌ Failed to connect to Redis:', error);
    throw new Error('Redis connection failed');
  }
}

export function getRedisClient(): Redis {
  if (!redisClient) {
    throw new Error('Redis client not initialized. Call connectRedis() first.');
  }
  return redisClient;
}

export async function disconnectRedis(): Promise<void> {
  try {
    if (redisClient) {
      await redisClient.quit();
      redisClient = null;
      logger.info('✅ Redis disconnected successfully');
    }
  } catch (error) {
    logger.error('❌ Error disconnecting from Redis:', error);
  }
}

// Handle application shutdown
process.on('beforeExit', async () => {
  await disconnectRedis();
});

process.on('SIGINT', async () => {
  await disconnectRedis();
});

process.on('SIGTERM', async () => {
  await disconnectRedis();
});
