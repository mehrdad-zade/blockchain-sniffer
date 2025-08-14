import app from './app';
import { connectDatabase } from './database/connection';
import { connectRedis } from './database/redis';
import { logger } from './utils/logger';

const PORT = parseInt(process.env.PORT || '3001');
const HOST = process.env.HOST || '0.0.0.0';

async function startServer() {
  try {
    // Initialize database connections
    await connectDatabase();
    logger.info('✅ PostgreSQL connected successfully');
    
    await connectRedis();
    logger.info('✅ Redis connected successfully');
    
    // Start HTTP server
    const server = app.listen(PORT, HOST, () => {
      logger.info(`🚀 Blockchain Sniffer API server running on http://${HOST}:${PORT}`);
      logger.info(`📊 Metrics available at http://${HOST}:${PORT}/metrics`);
      logger.info(`🏥 Health check at http://${HOST}:${PORT}/health`);
    });

    // Graceful shutdown
    const gracefulShutdown = (signal: string) => {
      logger.info(`${signal} received. Starting graceful shutdown...`);
      server.close(() => {
        logger.info('✅ HTTP server closed');
        process.exit(0);
      });
    };

    process.on('SIGTERM', () => gracefulShutdown('SIGTERM'));
    process.on('SIGINT', () => gracefulShutdown('SIGINT'));
    
  } catch (error) {
    logger.error('❌ Failed to start server:', error);
    process.exit(1);
  }
}

startServer();
