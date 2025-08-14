import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import compression from 'compression';
import dotenv from 'dotenv';

// Load environment variables
dotenv.config();

const app = express();

// Security and performance middleware
app.use(helmet());
app.use(cors({
  origin: process.env.FRONTEND_URL || 'http://localhost:3000',
  credentials: true
}));
app.use(compression());
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

// Health check endpoint
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
    environment: process.env.NODE_ENV || 'development'
  });
});

// Root endpoint
app.get('/', (req, res) => {
  res.json({
    name: 'Blockchain Sniffer API',
    version: '1.0.0',
    description: 'Multi-blockchain transaction monitoring API',
    endpoints: {
      health: '/health',
      transactions: '/api/transactions',
      blockchain: '/api/blockchain',
      addresses: '/api/addresses'
    }
  });
});

// Simple API endpoints
app.get('/api/transactions', (req, res) => {
  res.json({
    success: true,
    message: 'Transactions API endpoint',
    data: [],
    timestamp: new Date().toISOString()
  });
});

app.get('/api/blockchain/status', (req, res) => {
  res.json({
    success: true,
    message: 'Blockchain status API endpoint',
    data: {
      bitcoin: { connected: false, reason: 'Not implemented yet' },
      ethereum: { connected: false, reason: 'Not implemented yet' },
      litecoin: { connected: false, reason: 'Not implemented yet' }
    },
    timestamp: new Date().toISOString()
  });
});

app.get('/api/addresses/:address', (req, res) => {
  res.json({
    success: true,
    message: 'Address API endpoint',
    data: {
      address: req.params.address,
      status: 'Not implemented yet'
    },
    timestamp: new Date().toISOString()
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    error: 'Not Found',
    message: `Route ${req.method} ${req.path} not found`,
    timestamp: new Date().toISOString()
  });
});

// Error handler
app.use((error: any, req: any, res: any, next: any) => {
  console.error('Error:', error);
  res.status(500).json({
    error: 'Internal Server Error',
    message: error.message || 'Something went wrong',
    timestamp: new Date().toISOString()
  });
});

export default app;
