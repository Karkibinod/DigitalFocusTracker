import React, { useMemo } from 'react';

/**
 * 24-Hour Calendar View Component
 * Displays app usage sessions from 00:00 to 24:00 with optimized rendering
 */
const CalendarView = ({ sessions = [] }) => {
  // Memoize hour blocks to prevent unnecessary re-renders
  const hourBlocks = useMemo(() => {
    const blocks = [];
    
    // Create 24 hour blocks (00:00 to 23:59)
    for (let hour = 0; hour < 24; hour++) {
      const hourStart = hour * 60; // minutes from midnight
      const hourEnd = (hour + 1) * 60;
      
      // Find sessions that overlap with this hour
      const hourSessions = sessions.filter(session => {
        const sessionStart = getMinutesFromMidnight(session.startTime);
        const sessionEnd = getMinutesFromMidnight(session.endTime);
        
        // Check if session overlaps with this hour block
        return sessionStart < hourEnd && sessionEnd > hourStart;
      });
      
      // Calculate productive vs unproductive time in this hour
      let productiveMinutes = 0;
      let unproductiveMinutes = 0;
      
      hourSessions.forEach(session => {
        const sessionStart = getMinutesFromMidnight(session.startTime);
        const sessionEnd = getMinutesFromMidnight(session.endTime);
        
        // Calculate overlap with this hour
        const overlapStart = Math.max(sessionStart, hourStart);
        const overlapEnd = Math.min(sessionEnd, hourEnd);
        const overlapMinutes = Math.max(0, overlapEnd - overlapStart);
        
        if (session.isProductive) {
          productiveMinutes += overlapMinutes;
        } else {
          unproductiveMinutes += overlapMinutes;
        }
      });
      
      blocks.push({
        hour,
        hourLabel: formatHour(hour),
        productiveMinutes,
        unproductiveMinutes,
        totalMinutes: productiveMinutes + unproductiveMinutes,
        sessions: hourSessions
      });
    }
    
    return blocks;
  }, [sessions]);
  
  return (
    <div className="calendar-view">
      <div className="calendar-header">
        <h3 className="text-xl font-semibold mb-4">24-Hour Activity Calendar</h3>
        <div className="flex gap-4 mb-4">
          <div className="flex items-center gap-2">
            <div className="w-4 h-4 bg-green-500 rounded"></div>
            <span className="text-sm">Productive</span>
          </div>
          <div className="flex items-center gap-2">
            <div className="w-4 h-4 bg-red-500 rounded"></div>
            <span className="text-sm">Unproductive</span>
          </div>
        </div>
      </div>
      
      <div className="calendar-grid">
        {hourBlocks.map((block) => (
          <HourBlock key={block.hour} block={block} />
        ))}
      </div>
    </div>
  );
};

/**
 * Individual hour block component
 */
const HourBlock = ({ block }) => {
  const { hour, hourLabel, productiveMinutes, unproductiveMinutes, totalMinutes } = block;
  const maxMinutes = 60;
  
  // Calculate percentages
  const productivePercent = (productiveMinutes / maxMinutes) * 100;
  const unproductivePercent = (unproductiveMinutes / maxMinutes) * 100;
  
  return (
    <div className="hour-block">
      <div className="hour-label">{hourLabel}</div>
      <div className="hour-bar-container">
        {totalMinutes > 0 ? (
          <div className="hour-bar">
            {productiveMinutes > 0 && (
              <div
                className="bar-segment productive"
                style={{ width: `${productivePercent}%` }}
                title={`${Math.round(productiveMinutes)} min productive`}
              />
            )}
            {unproductiveMinutes > 0 && (
              <div
                className="bar-segment unproductive"
                style={{ width: `${unproductivePercent}%` }}
                title={`${Math.round(unproductiveMinutes)} min unproductive`}
              />
            )}
          </div>
        ) : (
          <div className="hour-bar empty" />
        )}
      </div>
      {totalMinutes > 0 && (
        <div className="hour-stats">
          {productiveMinutes > 0 && (
            <span className="text-green-600 text-xs">{Math.round(productiveMinutes)}m</span>
          )}
          {unproductiveMinutes > 0 && (
            <span className="text-red-600 text-xs">{Math.round(unproductiveMinutes)}m</span>
          )}
        </div>
      )}
    </div>
  );
};

/**
 * Convert date/time string to minutes from midnight
 */
const getMinutesFromMidnight = (dateTime) => {
  const date = new Date(dateTime);
  return date.getHours() * 60 + date.getMinutes();
};

/**
 * Format hour for display (e.g., "12:00 AM", "1:00 PM")
 */
const formatHour = (hour) => {
  const period = hour >= 12 ? 'PM' : 'AM';
  const displayHour = hour === 0 ? 12 : hour > 12 ? hour - 12 : hour;
  return `${displayHour}:00 ${period}`;
};

export default CalendarView;

