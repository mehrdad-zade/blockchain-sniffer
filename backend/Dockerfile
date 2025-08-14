# Multi-stage Dockerfile for scalable blockchain backend
FROM node:18-alpine AS base

# Install required system dependencies including OpenSSL
RUN apk add --no-cache \
    python3 \
    make \
    g++ \
    git \
    curl \
    openssl \
    && ln -sf python3 /usr/bin/python

WORKDIR /app

# Copy package files first for better Docker layer caching
COPY package*.json ./
COPY tsconfig.json ./

# Development stage
FROM base AS development

# Install all dependencies (including dev dependencies)
RUN npm ci

# Copy Prisma schema first (explicit copy for clarity)
COPY prisma/ ./prisma/

# Generate Prisma client (now that schema is available)
RUN npx prisma generate

# Copy rest of source code
COPY . .

EXPOSE 3001
CMD ["npm", "run", "dev"]

# Build stage
FROM base AS build

# Install all dependencies
RUN npm ci

# Copy Prisma schema first (explicit copy for clarity)
COPY prisma/ ./prisma/

# Generate Prisma client (now that schema is available)
RUN npx prisma generate

# Copy rest of source code
COPY . .

# Build the application
RUN npm run build

# Production stage
FROM node:18-alpine AS production

RUN apk add --no-cache dumb-init curl

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install only production dependencies
RUN npm ci --only=production && npm cache clean --force

# Copy built application
COPY --from=build /app/dist ./dist
COPY --from=build /app/prisma ./prisma
COPY --from=build /app/node_modules/.prisma ./node_modules/.prisma

# Create non-root user
RUN addgroup -g 1001 -S nodejs && \
    adduser -S blockchain -u 1001

# Change ownership of the app directory
RUN chown -R blockchain:nodejs /app
USER blockchain

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:3001/health || exit 1

EXPOSE 3001

CMD ["dumb-init", "node", "dist/index.js"]
