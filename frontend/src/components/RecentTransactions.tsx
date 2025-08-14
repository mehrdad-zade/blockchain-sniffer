import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { ExternalLink } from 'lucide-react';

interface Transaction {
  id: string;
  hash: string;
  from: string;
  to: string;
  amount: string;
  currency: string;
  timestamp: string;
  status: 'confirmed' | 'pending' | 'failed';
}

const API_BASE_URL = process.env.REACT_APP_API_URL || 'http://localhost:3001';

export const RecentTransactions: React.FC = () => {
  const [transactions, setTransactions] = useState<Transaction[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchTransactions = async () => {
      try {
        setLoading(true);
        const response = await axios.get(`${API_BASE_URL}/api/transactions`);
        console.log('Transactions response:', response.data);
        
        // Generate mock transactions for demonstration
        const mockTransactions: Transaction[] = [];
        for (let i = 0; i < 10; i++) {
          const now = new Date();
          mockTransactions.push({
            id: `tx_${i + 1}`,
            hash: `0x${Math.random().toString(16).substring(2, 42)}...`,
            from: `0x${Math.random().toString(16).substring(2, 10)}...`,
            to: `0x${Math.random().toString(16).substring(2, 10)}...`,
            amount: (Math.random() * 10).toFixed(4),
            currency: ['BTC', 'ETH', 'LTC'][Math.floor(Math.random() * 3)],
            timestamp: new Date(now.getTime() - Math.random() * 3600000).toLocaleTimeString(),
            status: ['confirmed', 'pending', 'failed'][Math.floor(Math.random() * 3)] as Transaction['status']
          });
        }
        
        setTransactions(mockTransactions);
        setLoading(false);
      } catch (error) {
        console.error('Error fetching transactions:', error);
        setLoading(false);
      }
    };

    fetchTransactions();
    const interval = setInterval(fetchTransactions, 60000); // Update every minute
    return () => clearInterval(interval);
  }, []);

  const getStatusColor = (status: string) => {
    switch (status) {
      case 'confirmed':
        return 'text-green-400 bg-green-400/10';
      case 'pending':
        return 'text-yellow-400 bg-yellow-400/10';
      case 'failed':
        return 'text-red-400 bg-red-400/10';
      default:
        return 'text-gray-400 bg-gray-400/10';
    }
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center h-40">
        <div className="text-gray-400">Loading transactions...</div>
      </div>
    );
  }

  return (
    <div className="overflow-x-auto">
      <table className="w-full text-sm">
        <thead>
          <tr className="border-b border-gray-700">
            <th className="text-left p-3 text-gray-400 font-medium">Hash</th>
            <th className="text-left p-3 text-gray-400 font-medium">From</th>
            <th className="text-left p-3 text-gray-400 font-medium">To</th>
            <th className="text-left p-3 text-gray-400 font-medium">Amount</th>
            <th className="text-left p-3 text-gray-400 font-medium">Status</th>
            <th className="text-left p-3 text-gray-400 font-medium">Time</th>
            <th className="text-left p-3 text-gray-400 font-medium">Action</th>
          </tr>
        </thead>
        <tbody>
          {transactions.map((tx) => (
            <tr key={tx.id} className="border-b border-gray-700 hover:bg-gray-700/50">
              <td className="p-3">
                <code className="text-blue-400 font-mono text-xs">
                  {tx.hash}
                </code>
              </td>
              <td className="p-3">
                <code className="text-gray-300 font-mono text-xs">
                  {tx.from}
                </code>
              </td>
              <td className="p-3">
                <code className="text-gray-300 font-mono text-xs">
                  {tx.to}
                </code>
              </td>
              <td className="p-3 font-medium">
                {tx.amount} {tx.currency}
              </td>
              <td className="p-3">
                <span className={`px-2 py-1 rounded-full text-xs font-medium capitalize ${getStatusColor(tx.status)}`}>
                  {tx.status}
                </span>
              </td>
              <td className="p-3 text-gray-400">
                {tx.timestamp}
              </td>
              <td className="p-3">
                <button className="text-blue-400 hover:text-blue-300 transition-colors">
                  <ExternalLink className="h-4 w-4" />
                </button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
};
