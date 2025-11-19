import React, { useState, useEffect, useMemo } from 'react';
import { 
  collection, 
  query, 
  where, 
  getDocs, 
  orderBy,
  startAt,
  endAt 
} from 'firebase/firestore';
import { auth, db, signIn, signUp, logout, onAuthChange } from './utils/authService';
import CalendarView from './components/CalendarView';
import HeaderCard from './components/HeaderCard';

// EXTERNAL_API_KEY placeholder for potential external calendar integration
const EXTERNAL_API_KEY = process.env.REACT_APP_EXTERNAL_API_KEY || 'YOUR_EXTERNAL_API_KEY_HERE';

/**
 * Main Application Component - AppUsageTracker
 * Handles authentication and displays the productivity tracking dashboard
 */
function AppUsageTracker() {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);
  const [sessions, setSessions] = useState([]);
  const [loginEmail, setLoginEmail] = useState('');
  const [loginPassword, setLoginPassword] = useState('');
  const [signupEmail, setSignupEmail] = useState('');
  const [signupPassword, setSignupPassword] = useState('');
  const [authError, setAuthError] = useState('');
  const [activeTab, setActiveTab] = useState('daily'); // daily, weekly, monthly
  
  // Listen to authentication state changes
  useEffect(() => {
    const unsubscribe = onAuthChange((currentUser) => {
      setUser(currentUser);
      setLoading(false);
      
      if (currentUser) {
        loadUserSessions(currentUser.uid);
      } else {
        setSessions([]);
      }
    });
    
    return () => unsubscribe();
  }, []);
  
  // Load sessions from Firestore
  const loadUserSessions = async (userId) => {
    try {
      const today = new Date();
      today.setHours(0, 0, 0, 0);
      
      const tomorrow = new Date(today);
      tomorrow.setDate(tomorrow.getDate() + 1);
      
      // Query today's sessions
      const sessionsRef = collection(db, 'appSessions');
      const q = query(
        sessionsRef,
        where('userId', '==', userId),
        where('startTime', '>=', today),
        where('startTime', '<', tomorrow),
        orderBy('startTime', 'asc')
      );
      
      const querySnapshot = await getDocs(q);
      const loadedSessions = [];
      
      querySnapshot.forEach((doc) => {
        const data = doc.data();
        loadedSessions.push({
          id: doc.id,
          ...data,
          startTime: data.startTime?.toDate ? data.startTime.toDate() : new Date(data.startTime),
          endTime: data.endTime?.toDate ? data.endTime.toDate() : new Date(data.endTime)
        });
      });
      
      setSessions(loadedSessions);
    } catch (error) {
      console.error('Error loading sessions:', error);
    }
  };
  
  // Handle login
  const handleLogin = async (e) => {
    e.preventDefault();
    setAuthError('');
    
    const result = await signIn(loginEmail, loginPassword);
    if (!result.success) {
      setAuthError(result.error);
    }
  };
  
  // Handle signup
  const handleSignup = async (e) => {
    e.preventDefault();
    setAuthError('');
    
    const result = await signUp(signupEmail, signupPassword);
    if (!result.success) {
      setAuthError(result.error);
    }
  };
  
  // Handle logout
  const handleLogout = async () => {
    await logout();
    setSessions([]);
  };
  
  // Memoized calculations for performance
  const dailyStats = useMemo(() => {
    const productiveSessions = sessions.filter(s => s.isProductive);
    const unproductiveSessions = sessions.filter(s => !s.isProductive);
    
    const productiveTime = productiveSessions.reduce((sum, s) => {
      return sum + (s.duration || (s.endTime - s.startTime) / 1000);
    }, 0);
    
    const unproductiveTime = unproductiveSessions.reduce((sum, s) => {
      return sum + (s.duration || (s.endTime - s.startTime) / 1000);
    }, 0);
    
    const totalTime = productiveTime + unproductiveTime;
    const productivityScore = totalTime > 0 
      ? Math.round((productiveTime / totalTime) * 100) 
      : 0;
    
    return {
      productiveTime: Math.round(productiveTime / 60), // minutes
      unproductiveTime: Math.round(unproductiveTime / 60), // minutes
      totalTime: Math.round(totalTime / 60), // minutes
      productivityScore,
      sessionCount: sessions.length
    };
  }, [sessions]);
  
  // Weekly stats (placeholder - would need to load weekly data)
  const weeklyStats = useMemo(() => {
    // In production, load last 7 days of data
    return {
      productiveTime: Math.round(dailyStats.productiveTime * 7), // estimate
      goalProgress: 75, // percentage
      daysTracked: 1
    };
  }, [dailyStats]);
  
  // Monthly stats (placeholder - would need to load monthly data)
  const monthlyStats = useMemo(() => {
    // In production, load current month's data
    return {
      productiveTime: Math.round(dailyStats.productiveTime * 30), // estimate
      goalProgress: 68, // percentage
      daysTracked: 1
    };
  }, [dailyStats]);
  
  // Loading state
  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-gray-100">
        <div className="text-center">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-500 mx-auto"></div>
          <p className="mt-4 text-gray-600">Loading...</p>
        </div>
      </div>
    );
  }
  
  // Login screen
  if (!user) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-blue-50 to-indigo-100">
        <div className="bg-white p-8 rounded-lg shadow-xl w-full max-w-md">
          <h1 className="text-3xl font-bold text-center mb-8 text-gray-800">
            Digital Focus Tracker
          </h1>
          
          <div className="space-y-6">
            {/* Login Form */}
            <div>
              <h2 className="text-xl font-semibold mb-4">Sign In</h2>
              <form onSubmit={handleLogin} className="space-y-4">
                <input
                  type="email"
                  placeholder="Email"
                  value={loginEmail}
                  onChange={(e) => setLoginEmail(e.target.value)}
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                  required
                />
                <input
                  type="password"
                  placeholder="Password"
                  value={loginPassword}
                  onChange={(e) => setLoginPassword(e.target.value)}
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                  required
                />
                <button
                  type="submit"
                  className="w-full bg-blue-500 text-white py-2 rounded-lg hover:bg-blue-600 transition-colors font-semibold"
                >
                  Sign In
                </button>
              </form>
            </div>
            
            <div className="border-t pt-6">
              <h2 className="text-xl font-semibold mb-4">Sign Up</h2>
              <form onSubmit={handleSignup} className="space-y-4">
                <input
                  type="email"
                  placeholder="Email"
                  value={signupEmail}
                  onChange={(e) => setSignupEmail(e.target.value)}
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                  required
                />
                <input
                  type="password"
                  placeholder="Password"
                  value={signupPassword}
                  onChange={(e) => setSignupPassword(e.target.value)}
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                  required
                />
                <button
                  type="submit"
                  className="w-full bg-green-500 text-white py-2 rounded-lg hover:bg-green-600 transition-colors font-semibold"
                >
                  Sign Up
                </button>
              </form>
            </div>
            
            {authError && (
              <div className="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded">
                {authError}
              </div>
            )}
          </div>
        </div>
      </div>
    );
  }
  
  // Main dashboard
  return (
    <div className="min-h-screen bg-gray-50">
      {/* Header */}
      <header className="bg-white shadow-sm border-b">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4">
          <div className="flex justify-between items-center">
            <h1 className="text-2xl font-bold text-gray-800">Digital Focus Tracker</h1>
            <div className="flex items-center gap-4">
              <span className="text-sm text-gray-600">{user.email}</span>
              <button
                onClick={handleLogout}
                className="px-4 py-2 bg-red-500 text-white rounded-lg hover:bg-red-600 transition-colors text-sm font-semibold"
              >
                Logout
              </button>
            </div>
          </div>
        </div>
      </header>
      
      {/* Main Content */}
      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        {/* Report Tabs */}
        <div className="mb-6">
          <div className="flex gap-2 border-b">
            <button
              onClick={() => setActiveTab('daily')}
              className={`px-6 py-3 font-semibold transition-colors ${
                activeTab === 'daily'
                  ? 'border-b-2 border-blue-500 text-blue-600'
                  : 'text-gray-600 hover:text-gray-800'
              }`}
            >
              Daily Report
            </button>
            <button
              onClick={() => setActiveTab('weekly')}
              className={`px-6 py-3 font-semibold transition-colors ${
                activeTab === 'weekly'
                  ? 'border-b-2 border-blue-500 text-blue-600'
                  : 'text-gray-600 hover:text-gray-800'
              }`}
            >
              Weekly Report
            </button>
            <button
              onClick={() => setActiveTab('monthly')}
              className={`px-6 py-3 font-semibold transition-colors ${
                activeTab === 'monthly'
                  ? 'border-b-2 border-blue-500 text-blue-600'
                  : 'text-gray-600 hover:text-gray-800'
              }`}
            >
              Monthly Report
            </button>
          </div>
        </div>
        
        {/* Daily Report */}
        {activeTab === 'daily' && (
          <>
            {/* Summary Cards */}
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
              <HeaderCard
                title="Productive Time"
                value={`${dailyStats.productiveTime} min`}
                subtitle="Today"
                icon="✅"
                color="green"
              />
              <HeaderCard
                title="Unproductive Time"
                value={`${dailyStats.unproductiveTime} min`}
                subtitle="Today"
                icon="❌"
                color="red"
              />
              <HeaderCard
                title="Productivity Score"
                value={`${dailyStats.productivityScore}%`}
                subtitle="Today"
                icon="📊"
                color="blue"
              />
              <HeaderCard
                title="Total Sessions"
                value={dailyStats.sessionCount}
                subtitle="Today"
                icon="📱"
                color="purple"
              />
            </div>
            
            {/* 24-Hour Calendar */}
            <div className="bg-white rounded-lg shadow p-6 mb-8">
              <CalendarView sessions={sessions} />
            </div>
          </>
        )}
        
        {/* Weekly Report */}
        {activeTab === 'weekly' && (
          <div className="bg-white rounded-lg shadow p-6">
            <h2 className="text-2xl font-bold mb-6">Weekly Goal Progress</h2>
            <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
              <HeaderCard
                title="Weekly Productive Time"
                value={`${weeklyStats.productiveTime} min`}
                subtitle={`${weeklyStats.daysTracked} days tracked`}
                icon="📅"
                color="blue"
              />
              <HeaderCard
                title="Goal Progress"
                value={`${weeklyStats.goalProgress}%`}
                subtitle="This week"
                icon="🎯"
                color="green"
              />
              <HeaderCard
                title="Days Active"
                value={weeklyStats.daysTracked}
                subtitle="Out of 7 days"
                icon="📊"
                color="purple"
              />
            </div>
            <div className="mt-6 p-4 bg-gray-50 rounded-lg">
              <p className="text-sm text-gray-600">
                Weekly report aggregates data from the last 7 days. 
                In production, this would load actual weekly data from Firestore.
              </p>
            </div>
          </div>
        )}
        
        {/* Monthly Report */}
        {activeTab === 'monthly' && (
          <div className="bg-white rounded-lg shadow p-6">
            <h2 className="text-2xl font-bold mb-6">Monthly Goal Progress</h2>
            <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
              <HeaderCard
                title="Monthly Productive Time"
                value={`${monthlyStats.productiveTime} min`}
                subtitle={`${monthlyStats.daysTracked} days tracked`}
                icon="📅"
                color="blue"
              />
              <HeaderCard
                title="Goal Progress"
                value={`${monthlyStats.goalProgress}%`}
                subtitle="This month"
                icon="🎯"
                color="green"
              />
              <HeaderCard
                title="Days Active"
                value={monthlyStats.daysTracked}
                subtitle="This month"
                icon="📊"
                color="purple"
              />
            </div>
            <div className="mt-6 p-4 bg-gray-50 rounded-lg">
              <p className="text-sm text-gray-600">
                Monthly report aggregates data from the current month. 
                In production, this would load actual monthly data from Firestore.
              </p>
            </div>
          </div>
        )}
      </main>
    </div>
  );
}

export default AppUsageTracker;

