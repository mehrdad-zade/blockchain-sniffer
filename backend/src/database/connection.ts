import { PrismaClient } from '@prisma/client';
import { logger } from '../utils/logger';

export const prisma = new PrismaClient({
  log: process.env.NODE_ENV === 'development' 
    ? ['query', 'info', 'warn', 'error'] 
    : ['warn', 'error'],
});

export async function connectDatabase(): Promise<void> {
  try {
    // Test the connection
    await prisma.$connect();
    
    // Verify database is accessible
    await prisma.$queryRaw`SELECT 1`;
    
    logger.info('✅ PostgreSQL database connected successfully');
  } catch (error) {
    logger.error('❌ Failed to connect to PostgreSQL database:', error);
    throw new Error('Database connection failed');
  }
}

export async function disconnectDatabase(): Promise<void> {
  try {
    await prisma.$disconnect();
    logger.info('✅ PostgreSQL database disconnected successfully');
  } catch (error) {
    logger.error('❌ Error disconnecting from PostgreSQL database:', error);
  }
}

// Handle application shutdown
process.on('beforeExit', async () => {
  await disconnectDatabase();
});

process.on('SIGINT', async () => {
  await disconnectDatabase();
  process.exit(0);
});

process.on('SIGTERM', async () => {
  await disconnectDatabase();
  process.exit(0);
});
