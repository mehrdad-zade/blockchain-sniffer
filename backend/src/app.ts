import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import compression from 'compression';
import dotenv from 'dotenv';
import { createPrometheusMetrics } from './middleware/metrics';
import transactionRoutes from './routes/transactions';
import blockchainRoutes from './routes/blockchain';
import addressRoutes from './routes/addresses';
import { errorHandler } from './middleware/errorHandler';
import { requestLogger } from './middleware/logger';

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

// Request logging
app.use(requestLogger);

// Prometheus metrics
const { register, httpRequestDuration } = createPrometheusMetrics();
app.use((req, res, next) => {
  const end = httpRequestDuration.startTimer({
    method: req.method,
    route: req.route?.path || req.path,
  });
  
  res.on('finish', () => {
    end({ status_code: res.statusCode });
  });
  
  next();
});

// Health check endpoint
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
    environment: process.env.NODE_ENV || 'development'
  });
});

// Metrics endpoint for Prometheus
app.get('/metrics', async (req, res) => {
  res.set('Content-Type', register.contentType);
  res.end(await register.metrics());
});

// API Routes
app.use('/api/transactions', transactionRoutes);
app.use('/api/blockchain', blockchainRoutes);
app.use('/api/addresses', addressRoutes);

// Root endpoint
app.get('/', (req, res) => {
  res.json({
    name: 'Blockchain Sniffer API',
    version: '1.0.0',
    description: 'Multi-blockchain transaction monitoring API',
    endpoints: {
      health: '/health',
      metrics: '/metrics',
      transactions: '/api/transactions',
      blockchain: '/api/blockchain',
      addresses: '/api/addresses'
    }
  });
});

// Error handling
app.use(errorHandler);

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    error: 'Not Found',
    message: `Route ${req.method} ${req.path} not found`,
    timestamp: new Date().toISOString()
  });
});

export default app;
