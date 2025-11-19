import React from 'react';
import ReactDOM from 'react-dom/client';
import './index.css';
import AppUsageTracker from './AppUsageTracker';

const root = ReactDOM.createRoot(document.getElementById('root'));
root.render(
  <React.StrictMode>
    <AppUsageTracker />
  </React.StrictMode>
);

