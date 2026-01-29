// Supabase Configuration
const SUPABASE_URL = 'https://uwjrpomnjqtlbcluxkfj.supabase.co';
const SUPABASE_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InV3anJwb21uanF0bGJjbHV4a2ZqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjkyNzM3MzIsImV4cCI6MjA4NDg0OTczMn0.AvuptE3-3S-XbmHLAnJluIyK6iW_fZUqAwGOvdDZiW4';

console.log('🔄 Initializing Supabase client...');
console.log('URL:', SUPABASE_URL);
console.log('Key length:', SUPABASE_KEY.length);

try {
    // Initialize Supabase client
    window.supabaseClient = window.supabase.createClient(SUPABASE_URL, SUPABASE_KEY, {
        auth: {
            persistSession: true,
            autoRefreshToken: true,
            detectSessionInUrl: true
        }
    });
    
    console.log('✅ Supabase client initialized successfully');
    console.log('Client object:', window.supabaseClient);
} catch (error) {
    console.error('❌ Failed to initialize Supabase client:', error);
    window.supabaseClient = null;
}