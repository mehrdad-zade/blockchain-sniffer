import morgan from 'morgan';
import { Request } from 'express';
import { loggerStream } from '../utils/logger';

// Extend Request interface to include startTime
interface RequestWithStartTime extends Request {
  startTime?: number;
}

// Custom token for response time
morgan.token('response-time', (req: RequestWithStartTime, res) => {
  if (!req.startTime) return '-';
  const ms = Date.now() - req.startTime;
  return `${ms}ms`;
});

// Custom token for request ID (if available)
morgan.token('req-id', (req: any) => {
  return req.id || req.headers['x-request-id'] || '-';
});

// Development format - detailed
const developmentFormat = '🔵 :method :url :status :res[content-length] - :response-time [:req-id]';

// Production format - JSON structured
const productionFormat = JSON.stringify({
  method: ':method',
  url: ':url',
  status: ':status',
  contentLength: ':res[content-length]',
  responseTime: ':response-time',
  userAgent: ':user-agent',
  ip: ':remote-addr',
  requestId: ':req-id',
  timestamp: ':date[iso]'
});

// Request logger middleware
export const requestLogger = morgan(
  process.env.NODE_ENV === 'development' ? developmentFormat : productionFormat,
  {
    stream: loggerStream,
    // Skip logging for health checks and metrics in production
    skip: (req) => {
      if (process.env.NODE_ENV === 'production') {
        return req.url === '/health' || req.url === '/metrics';
      }
      return false;
    }
  }
);

// Add start time to request for response time calculation
export const addRequestStartTime = (req: any, res: any, next: any) => {
  req.startTime = Date.now();
  next();
};

export default requestLogger;
