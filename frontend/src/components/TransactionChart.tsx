import React, { useState, useEffect } from 'react';
import { LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer } from 'recharts';

interface ChartData {
  time: string;
  transactions: number;
  volume: number;
}

export const TransactionChart: React.FC = () => {
  const [data, setData] = useState<ChartData[]>([]);

  useEffect(() => {
    // Generate mock data for demonstration
    const generateMockData = () => {
      const now = new Date();
      const mockData: ChartData[] = [];
      
      for (let i = 23; i >= 0; i--) {
        const time = new Date(now.getTime() - i * 60 * 60 * 1000);
        mockData.push({
          time: time.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }),
          transactions: Math.floor(Math.random() * 100) + 50,
          volume: Math.floor(Math.random() * 1000) + 500
        });
      }
      
      setData(mockData);
    };

    generateMockData();
    // Update data every 5 minutes
    const interval = setInterval(generateMockData, 5 * 60 * 1000);
    return () => clearInterval(interval);
  }, []);

  return (
    <div className="h-80">
      <ResponsiveContainer width="100%" height="100%">
        <LineChart data={data}>
          <CartesianGrid strokeDasharray="3 3" stroke="#374151" />
          <XAxis 
            dataKey="time" 
            stroke="#9CA3AF"
            fontSize={12}
          />
          <YAxis 
            stroke="#9CA3AF"
            fontSize={12}
          />
          <Tooltip 
            contentStyle={{
              backgroundColor: '#1F2937',
              border: '1px solid #374151',
              borderRadius: '8px',
              color: '#F9FAFB'
            }}
          />
          <Line 
            type="monotone" 
            dataKey="transactions" 
            stroke="#3B82F6" 
            strokeWidth={2}
            name="Transactions"
            dot={{ fill: '#3B82F6', strokeWidth: 2 }}
          />
          <Line 
            type="monotone" 
            dataKey="volume" 
            stroke="#10B981" 
            strokeWidth={2}
            name="Volume"
            dot={{ fill: '#10B981', strokeWidth: 2 }}
          />
        </LineChart>
      </ResponsiveContainer>
    </div>
  );
};
