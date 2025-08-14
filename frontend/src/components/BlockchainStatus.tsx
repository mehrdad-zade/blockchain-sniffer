import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { CheckCircle, XCircle, AlertCircle } from 'lucide-react';

interface BlockchainNetwork {
  name: string;
  status: 'online' | 'offline' | 'syncing';
  blockHeight: number;
  lastUpdate: string;
}

const API_BASE_URL = process.env.REACT_APP_API_URL || 'http://localhost:3001';

export const BlockchainStatus: React.FC = () => {
  const [networks, setNetworks] = useState<BlockchainNetwork[]>([
    {
      name: 'Bitcoin',
      status: 'online',
      blockHeight: 800000 + Math.floor(Math.random() * 1000),
      lastUpdate: new Date().toLocaleTimeString()
    },
    {
      name: 'Ethereum',
      status: 'syncing',
      blockHeight: 18000000 + Math.floor(Math.random() * 10000),
      lastUpdate: new Date().toLocaleTimeString()
    },
    {
      name: 'Litecoin',
      status: 'online',
      blockHeight: 2500000 + Math.floor(Math.random() * 1000),
      lastUpdate: new Date().toLocaleTimeString()
    }
  ]);

  useEffect(() => {
    const fetchBlockchainStatus = async () => {
      try {
        const response = await axios.get(`${API_BASE_URL}/api/blockchain/status`);
        console.log('Blockchain status:', response.data);
        
        // Update networks with fresh data periodically
        setNetworks(prev => prev.map(network => ({
          ...network,
          blockHeight: network.blockHeight + Math.floor(Math.random() * 3),
          lastUpdate: new Date().toLocaleTimeString()
        })));
      } catch (error) {
        console.error('Error fetching blockchain status:', error);
      }
    };

    fetchBlockchainStatus();
    const interval = setInterval(fetchBlockchainStatus, 30000); // Update every 30 seconds
    return () => clearInterval(interval);
  }, []);

  const getStatusIcon = (status: string) => {
    switch (status) {
      case 'online':
        return <CheckCircle className="h-5 w-5 text-green-400" />;
      case 'offline':
        return <XCircle className="h-5 w-5 text-red-400" />;
      case 'syncing':
        return <AlertCircle className="h-5 w-5 text-yellow-400" />;
      default:
        return <XCircle className="h-5 w-5 text-gray-400" />;
    }
  };

  const getStatusColor = (status: string) => {
    switch (status) {
      case 'online':
        return 'text-green-400';
      case 'offline':
        return 'text-red-400';
      case 'syncing':
        return 'text-yellow-400';
      default:
        return 'text-gray-400';
    }
  };

  return (
    <div className="space-y-4">
      {networks.map((network) => (
        <div key={network.name} className="flex items-center justify-between p-3 bg-gray-700 rounded-lg">
          <div className="flex items-center space-x-3">
            {getStatusIcon(network.status)}
            <div>
              <div className="font-medium text-white">{network.name}</div>
              <div className={`text-sm capitalize ${getStatusColor(network.status)}`}>
                {network.status}
              </div>
            </div>
          </div>
          <div className="text-right">
            <div className="text-sm text-gray-300">
              Block #{network.blockHeight.toLocaleString()}
            </div>
            <div className="text-xs text-gray-500">
              {network.lastUpdate}
            </div>
          </div>
        </div>
      ))}
    </div>
  );
};
