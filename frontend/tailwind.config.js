/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    "./src/**/*.{js,jsx,ts,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        gray: {
          900: '#111827',
          800: '#1f2937',
          700: '#374151',
          600: '#4b5563',
          500: '#6b7280',
          400: '#9ca3af',
          300: '#d1d5db',
        },
        blue: {
          400: '#60a5fa',
          500: '#3b82f6',
          600: '#2563eb',
          700: '#1d4ed8',
        },
        green: {
          400: '#4ade80',
          500: '#22c55e',
        },
        yellow: {
          400: '#facc15',
          500: '#eab308',
        },
        red: {
          400: '#f87171',
          500: '#ef4444',
        },
        purple: {
          500: '#8b5cf6',
        }
      }
    },
  },
  plugins: [],
}
