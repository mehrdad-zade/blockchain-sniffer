import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Activity, Database, TrendingUp, Wallet } from 'lucide-react';
// import { TransactionChart } from './TransactionChart';
// import { BlockchainStatus } from './BlockchainStatus';
// import { RecentTransactions } from './RecentTransactions';

interface DashboardStats {
  totalTransactions: number;
  activeDatabases: number;
  performanceScore: number;
  connectedWallets: number;
}

const API_BASE_URL = process.env.REACT_APP_API_URL || 'http://localhost:3001';

export const Dashboard: React.FC = () => {
  const [stats, setStats] = useState<DashboardStats>({
    totalTransactions: 0,
    activeDatabases: 0,
    performanceScore: 0,
    connectedWallets: 0
  });
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    fetchDashboardData();
    // Set up polling for real-time updates
    const interval = setInterval(fetchDashboardData, 30000); // Update every 30 seconds
    return () => clearInterval(interval);
  }, []);

  const fetchDashboardData = async () => {
    try {
      setError(null);
      
      // Fetch multiple endpoints in parallel
      const responses = await Promise.all([
        axios.get(`${API_BASE_URL}/health`),
        axios.get(`${API_BASE_URL}/api/transactions`),
        axios.get(`${API_BASE_URL}/api/blockchain/status`)
      ]);

      console.log('API responses:', responses.map(r => ({ status: r.status, data: r.data })));

      // Mock stats for now - in real implementation, these would come from the API
      setStats({
        totalTransactions: Math.floor(Math.random() * 10000) + 1000,
        activeDatabases: 3,
        performanceScore: Math.floor(Math.random() * 40) + 60,
        connectedWallets: Math.floor(Math.random() * 50) + 10
      });
      
      setLoading(false);
    } catch (err) {
      console.error('Error fetching dashboard data:', err);
      setError('Failed to fetch dashboard data. Make sure the backend is running.');
      setLoading(false);
    }
  };

  if (loading) {
    return (
      <div className="dashboard">
        <div className="loading">Loading dashboard...</div>
      </div>
    );
  }

  if (error) {
    return (
      <div className="dashboard">
        <div className="error">
          <div>⚠️ {error}</div>
          <button onClick={fetchDashboardData} className="retry-button">
            Retry
          </button>
        </div>
      </div>
    );
  }

  return (
    <div className="dashboard">
      <div className="dashboard-container">
        {/* Header */}
        <div className="dashboard-header">
          <h1>🔗 Blockchain Sniffer Dashboard</h1>
          <p>Real-time blockchain transaction monitoring and analysis</p>
        </div>

        {/* Stats Cards */}
        <div className="stats-grid">
          <StatCard
            title="Total Transactions"
            value={stats.totalTransactions.toLocaleString()}
            icon={<Activity size={24} />}
            color="blue"
          />
          <StatCard
            title="Active Databases"
            value={stats.activeDatabases.toString()}
            icon={<Database size={24} />}
            color="green"
          />
          <StatCard
            title="Performance Score"
            value={`${stats.performanceScore}%`}
            icon={<TrendingUp size={24} />}
            color="yellow"
          />
          <StatCard
            title="Connected Wallets"
            value={stats.connectedWallets.toString()}
            icon={<Wallet size={24} />}
            color="purple"
          />
        </div>

        {/* Main Content Grid */}
        <div className="content-grid">
          {/* Transaction Chart */}
          <div className="chart-container">
            <h2 className="section-title">Transaction Volume</h2>
            <p>📈 Transaction chart component will be displayed here</p>
          </div>

          {/* Blockchain Status */}
          <div className="status-container">
            <h2 className="section-title">Blockchain Status</h2>
            <p>🔗 Blockchain status component will be displayed here</p>
          </div>
        </div>

        {/* Recent Transactions */}
        <div className="transactions-container full-width">
          <h2 className="section-title">Recent Transactions</h2>
          <p>📋 Recent transactions component will be displayed here</p>
        </div>
      </div>
    </div>
  );
};

interface StatCardProps {
  title: string;
  value: string;
  icon: React.ReactNode;
  color: 'blue' | 'green' | 'yellow' | 'purple';
}

const StatCard: React.FC<StatCardProps> = ({ title, value, icon, color }) => {
  return (
    <div className="stat-card">
      <div className="stat-info">
        <h3>{title}</h3>
        <p>{value}</p>
      </div>
      <div className={`stat-icon ${color}`}>
        {icon}
      </div>
    </div>
  );
};
