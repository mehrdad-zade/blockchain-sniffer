import app from './app-simple';

const PORT = parseInt(process.env.PORT || '3001');
const HOST = process.env.HOST || '0.0.0.0';

async function startServer() {
  try {
    // Start HTTP server
    const server = app.listen(PORT, HOST, () => {
      console.log(`🚀 Blockchain Sniffer API server running on http://${HOST}:${PORT}`);
      console.log(`🏥 Health check at http://${HOST}:${PORT}/health`);
      console.log(`📡 API endpoints at http://${HOST}:${PORT}/api/*`);
    });

    // Graceful shutdown
    const gracefulShutdown = (signal: string) => {
      console.log(`${signal} received. Starting graceful shutdown...`);
      server.close(() => {
        console.log('✅ HTTP server closed');
        process.exit(0);
      });
    };

    process.on('SIGTERM', () => gracefulShutdown('SIGTERM'));
    process.on('SIGINT', () => gracefulShutdown('SIGINT'));
    
  } catch (error) {
    console.error('❌ Failed to start server:', error);
    process.exit(1);
  }
}

startServer();
