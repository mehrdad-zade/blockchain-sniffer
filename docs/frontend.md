# Frontend Application Documentation

> **Status**: ✅ Active Development
> 
> React-based dashboard for blockchain transaction monitoring and visualization

## Architecture Overview

The frontend is built using modern React with TypeScript, providing a responsive and intuitive interface for blockchain data monitoring.

### Technology Stack
- **Framework**: React 18+ with TypeScript
- **Styling**: Tailwind CSS + CSS Modules
- **Charts**: Recharts for data visualization
- **HTTP Client**: Axios for API communication
- **Icons**: Lucide React for consistent iconography
- **Build Tool**: Create React App (CRA) with TypeScript template

### Project Structure
```
frontend/
├── src/
│   ├── components/
│   │   ├── dashboard/
│   │   │   ├── Dashboard.tsx        # Main dashboard container
│   │   │   ├── TransactionChart.tsx # Transaction volume visualization
│   │   │   ├── BlockchainStatus.tsx # Network status indicators
│   │   │   └── RecentTransactions.tsx # Latest transactions feed
│   │   ├── common/
│   │   │   ├── Header.tsx           # Application header
│   │   │   ├── Loading.tsx          # Loading components
│   │   │   └── ErrorBoundary.tsx    # Error handling
│   │   └── layout/
│   │       └── Layout.tsx           # Main layout wrapper
│   ├── services/
│   │   └── api.ts                   # API service layer
│   ├── types/
│   │   └── blockchain.ts            # TypeScript type definitions
│   ├── styles/
│   │   └── globals.css              # Global styles
│   ├── App.tsx                      # Main application component
│   └── index.tsx                    # Application entry point
├── public/
│   ├── index.html
│   └── manifest.json
└── package.json
```

## Component Architecture

### Dashboard Components

#### `Dashboard.tsx`
Main dashboard container that orchestrates data fetching and layout:
- Manages global dashboard state
- Coordinates real-time data updates
- Handles error states and loading indicators

#### `TransactionChart.tsx`
Interactive transaction volume visualization:
- Real-time transaction volume charts
- Support for multiple blockchain networks
- Time-based filtering (24h, 7d, 30d)
- Responsive design for mobile devices

#### `BlockchainStatus.tsx`
Network status monitoring:
- Real-time blockchain network status
- Block height and sync indicators
- Network health metrics
- Connection status indicators

#### `RecentTransactions.tsx`
Live transaction feed:
- Real-time transaction updates
- Transaction details preview
- Filtering by transaction type
- Pagination for performance

### API Integration

#### Service Layer (`services/api.ts`)
Centralized API communication:
```typescript
const API_BASE_URL = process.env.REACT_APP_API_URL || 'http://localhost:3001';

export const api = {
  getTransactions: () => axios.get(`${API_BASE_URL}/api/transactions`),
  getBlockchainStatus: () => axios.get(`${API_BASE_URL}/api/blockchain/status`),
  getAddressInfo: (address: string) => axios.get(`${API_BASE_URL}/api/addresses/${address}`)
};
```

#### Type Definitions (`types/blockchain.ts`)
TypeScript interfaces for data structures:
```typescript
export interface Transaction {
  id: string;
  hash: string;
  amount: number;
  from: string;
  to: string;
  timestamp: string;
  blockchain: 'bitcoin' | 'ethereum' | 'litecoin';
  status: 'pending' | 'confirmed' | 'failed';
}

export interface BlockchainStatus {
  network: string;
  isConnected: boolean;
  blockHeight: number;
  lastSync: string;
  peers: number;
}
```

## Features Documentation

### Real-time Data Visualization
- **Live Updates**: WebSocket connection for real-time data
- **Interactive Charts**: Recharts integration with hover states
- **Responsive Design**: Mobile-first responsive layout
- **Dark/Light Mode**: Theme switching capability

### Dashboard Features
- **Multi-blockchain Support**: Bitcoin, Ethereum, Litecoin monitoring
- **Transaction Monitoring**: Real-time transaction feed
- **Network Status**: Blockchain network health indicators
- **Search Functionality**: Transaction and address search
- **Filtering Options**: Time-based and type-based filtering

### User Experience
- **Intuitive Navigation**: Clean, minimal interface design
- **Performance Optimized**: Lazy loading and code splitting
- **Accessibility**: WCAG 2.1 AA compliance
- **Mobile Responsive**: Touch-friendly mobile interface

## Development Guide

### Getting Started

1. **Install Dependencies**
   ```bash
   cd frontend
   npm install
   ```

2. **Environment Setup**
   Create `.env` file:
   ```env
   REACT_APP_API_URL=http://localhost:3001
   REACT_APP_WS_URL=ws://localhost:3001
   ```

3. **Development Server**
   ```bash
   npm start
   ```

4. **Build for Production**
   ```bash
   npm run build
   ```

### Code Standards

#### TypeScript Guidelines
- Use strict TypeScript configuration
- Define interfaces for all data structures
- Implement proper error handling
- Use generic types where applicable

#### Component Guidelines
- Functional components with hooks
- Props interface definitions
- Error boundary implementation
- Responsive design patterns

#### Styling Guidelines
- Tailwind CSS utility classes
- CSS Modules for component-specific styles
- Consistent spacing and typography
- Mobile-first responsive design

### Testing Strategy

#### Unit Testing
- Jest + React Testing Library
- Component render testing
- User interaction testing
- API service mocking

#### Integration Testing
- End-to-end testing with Cypress
- Cross-browser compatibility
- Performance testing
- Accessibility testing

### Performance Optimization

#### Code Splitting
- Route-based code splitting
- Component lazy loading
- Dynamic imports for heavy components

#### Data Management
- Efficient state management
- API response caching
- Debounced search inputs
- Optimized re-renders

## Deployment

### Build Process
```bash
# Development build
npm start

# Production build
npm run build

# Serve production build locally
npm run serve
```

### Environment Configuration
- **Development**: `http://localhost:3000`
- **Production**: Docker container with nginx
- **API Endpoint**: Configurable via environment variables

### Docker Integration
Frontend is containerized and integrated with the main docker-compose.yml:
- Built from `frontend/Dockerfile`
- Served via nginx in production
- Hot reload enabled in development mode

## API Endpoints

The frontend connects to these backend endpoints:

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/health` | GET | Backend health check |
| `/api/transactions` | GET | Get transaction list |
| `/api/blockchain/status` | GET | Get blockchain status |
| `/api/addresses/:address` | GET | Get address information |

## Future Enhancements

### Planned Features
- **Advanced Analytics**: Transaction analysis and trends
- **Custom Dashboards**: User-configurable dashboard layouts
- **Alerts System**: Real-time notifications for events
- **Export Features**: Data export functionality
- **Multi-user Support**: User authentication and profiles

### Technical Improvements
- **PWA Support**: Progressive web app capabilities
- **Offline Mode**: Cached data availability
- **Advanced Filtering**: Complex query builders
- **Performance Monitoring**: Real-time performance metrics

---
*Documentation updated: January 2025*
