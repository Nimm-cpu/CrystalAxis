// auth-config.js
const SUPABASE_URL = 'https://uwjrpomnjqtlbcluxkfj.supabase.co';
const SUPABASE_ANON_KEY = 'sb_publishable_kNNex7ikt8Bl4SJzXA8yLA_W_sy3j5D';
const SUPABASE_SERVICE_ROLE_KEY = 'your-service-role-key-here'; // Get from Supabase dashboard

// Admin users (for simple setup - use Supabase Auth tables in production)
const ADMIN_USERS = [
    {
        email: 'admin@crystalaxis.com',
        password: 'crystal2024',
        name: 'Administrator',
        role: 'admin'
    },
    {
        email: 'manager@crystalaxis.com',
        password: 'manager2024',
        name: 'Manager',
        role: 'manager'
    }
];

// Session management
class AuthManager {
    constructor() {
        this.currentUser = null;
        this.sessionExpiry = 8 * 60 * 60 * 1000; // 8 hours in milliseconds
    }
    
    // Check if user is authenticated
    isAuthenticated() {
        const token = localStorage.getItem('adminToken');
        const expires = localStorage.getItem('adminTokenExpires');
        const user = localStorage.getItem('adminUser');
        
        if (!token || !expires || !user) {
            return false;
        }
        
        if (new Date(expires) <= new Date()) {
            this.clearSession();
            return false;
        }
        
        try {
            this.currentUser = JSON.parse(user);
            return true;
        } catch {
            this.clearSession();
            return false;
        }
    }
    
    // Login user
    async login(email, password) {
        // Simulate API call (replace with Supabase Auth in production)
        return new Promise((resolve, reject) => {
            setTimeout(() => {
                const user = ADMIN_USERS.find(u => 
                    u.email === email && u.password === password
                );
                
                if (user) {
                    // Create session
                    const token = btoa(email + ':' + Date.now() + ':' + Math.random());
                    const expires = new Date(Date.now() + this.sessionExpiry);
                    
                    localStorage.setItem('adminToken', token);
                    localStorage.setItem('adminTokenExpires', expires.toISOString());
                    localStorage.setItem('adminUser', JSON.stringify(user));
                    
                    this.currentUser = user;
                    resolve(user);
                } else {
                    reject(new Error('Invalid email or password'));
                }
            }, 1000); // Simulate network delay
        });
    }
    
    // Logout user
    logout() {
        this.clearSession();
        window.location.href = 'login.html';
    }
    
    // Clear session
    clearSession() {
        localStorage.removeItem('adminToken');
        localStorage.removeItem('adminTokenExpires');
        localStorage.removeItem('adminUser');
        this.currentUser = null;
    }
    
    // Get current user
    getCurrentUser() {
        if (!this.isAuthenticated()) {
            return null;
        }
        return this.currentUser;
    }
    
    // Check permission
    hasPermission(requiredRole) {
        const user = this.getCurrentUser();
        if (!user) return false;
        
        // Simple role hierarchy: admin > manager > staff
        const roles = { 'admin': 3, 'manager': 2, 'staff': 1 };
        const userLevel = roles[user.role] || 0;
        const requiredLevel = roles[requiredRole] || 0;
        
        return userLevel >= requiredLevel;
    }
}

// Create global auth instance
window.authManager = new AuthManager();