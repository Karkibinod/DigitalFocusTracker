import React from 'react';

/**
 * Header Card Component
 * Displays summary statistics for the current view
 */
const HeaderCard = ({ title, value, subtitle, icon, color = 'blue' }) => {
  const colorClasses = {
    blue: 'bg-blue-500',
    green: 'bg-green-500',
    red: 'bg-red-500',
    purple: 'bg-purple-500',
    orange: 'bg-orange-500'
  };
  
  return (
    <div className="header-card">
      <div className={`card-icon ${colorClasses[color]}`}>
        {icon || '📊'}
      </div>
      <div className="card-content">
        <h4 className="card-title">{title}</h4>
        <p className="card-value">{value}</p>
        {subtitle && <p className="card-subtitle">{subtitle}</p>}
      </div>
    </div>
  );
};

export default HeaderCard;

