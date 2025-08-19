// tailwind.config.js
module.exports = {
  content: [
    './app/views/**/*.{html,html.erb,erb,slim,rb}',
    './app/helpers/**/*.rb',
    './app/javascript/**/*.js'
  ],
  safelist: [
    'from-green-500',
    'to-blue-500', 
    'from-orange-500',
    'to-red-500',
    'from-blue-500',
    'to-purple-500',
    'from-purple-500',
    'to-pink-500',
    'from-red-500',
    'to-yellow-500',
    'from-gray-500',
    'from-purple-600'
  ],
  theme: {
    extend: {
      colors: {
        gray: {
          500: '#6b7280', // Ajouté
          700: '#374151',
          800: '#1f2937',
          900: '#111827',
        },
        purple: {
          400: '#a78bfa',
          500: '#8b5cf6',
          600: '#7c3aed',
          700: '#6d28d9',
          800: '#5b21b6',
          900: '#4c1d95',
        },
        cyan: {
          300: '#67e8f9',
          400: '#22d3ee',
          500: '#06b6d4',
        },
        blue: {
          400: '#60a5fa',
          500: '#3b82f6',
          600: '#2563eb',
        },
        // Ajout des couleurs manquantes
        green: {
          500: '#10b981',
        },
        orange: {
          500: '#f97316',
        },
        red: {
          500: '#ef4444',
        },
        pink: {
          500: '#ec4899',
        },
        yellow: {
          500: '#eab308',
        },
      },
    },
  },
  plugins: [],
}