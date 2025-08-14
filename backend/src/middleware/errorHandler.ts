import { Request, Response, NextFunction } from 'express';
import { logger } from '../utils/logger';

export interface CustomError extends Error {
  statusCode?: number;
  status?: string;
}

export const errorHandler = (
  error: CustomError,
  req: Request,
  res: Response,
  next: NextFunction
) => {
  let statusCode = error.statusCode || 500;
  let status = error.status || 'error';

  // Handle specific error types
  if (error.name === 'ValidationError') {
    statusCode = 400;
    status = 'fail';
  } else if (error.name === 'CastError') {
    statusCode = 400;
    status = 'fail';
  } else if (error.name === 'MongoError' || error.name === 'PrismaError') {
    statusCode = 500;
    status = 'error';
  } else if (error.name === 'JsonWebTokenError') {
    statusCode = 401;
    status = 'fail';
  } else if (error.name === 'TokenExpiredError') {
    statusCode = 401;
    status = 'fail';
  }

  // Log the error
  logger.error({
    error: error.message,
    stack: error.stack,
    url: req.url,
    method: req.method,
    ip: req.ip,
    statusCode,
  });

  // Don't leak error details in production
  const isDevelopment = process.env.NODE_ENV === 'development';
  
  res.status(statusCode).json({
    status,
    message: error.message,
    ...(isDevelopment && { 
      stack: error.stack,
      error 
    }),
    timestamp: new Date().toISOString(),
    path: req.path,
    method: req.method,
  });
};

// Async error handler wrapper
export const asyncHandler = (fn: Function) => {
  return (req: Request, res: Response, next: NextFunction) => {
    Promise.resolve(fn(req, res, next)).catch(next);
  };
};

// 404 Not Found handler
export const notFoundHandler = (req: Request, res: Response) => {
  res.status(404).json({
    status: 'fail',
    message: `Route ${req.method} ${req.path} not found`,
    timestamp: new Date().toISOString(),
  });
};
