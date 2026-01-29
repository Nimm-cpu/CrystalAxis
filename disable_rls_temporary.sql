-- =====================================================
-- TEMPORARY SOLUTION: Disable RLS
-- =====================================================
-- This allows bookings to work while we troubleshoot RLS
-- =====================================================

ALTER TABLE public.bookings DISABLE ROW LEVEL SECURITY;

-- Verify RLS is disabled
SELECT 
    tablename,
    rowsecurity as rls_disabled
FROM pg_tables
WHERE schemaname = 'public' AND tablename = 'bookings';

-- Expected: rls_disabled = false (meaning RLS is OFF)

-- =====================================================
-- IMPORTANT SECURITY NOTE
-- =====================================================
-- With RLS disabled, anyone with the API key can:
-- - Insert bookings (this is what we want)
-- - Read all bookings (not ideal, but acceptable for now)
-- - Update/delete bookings (we'll handle this in the app)
--
-- For production, you should:
-- 1. Use Supabase Dashboard UI to configure RLS policies
-- 2. Or investigate why SQL-based policies aren't working
-- 3. Consider using Supabase Auth to protect admin functions
-- =====================================================
