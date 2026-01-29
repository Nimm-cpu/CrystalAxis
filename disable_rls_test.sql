-- =====================================================
-- TEMPORARY: Disable RLS to test if table works
-- =====================================================
-- This will help us confirm if the issue is RLS or something else
-- =====================================================

-- Step 1: Temporarily disable RLS
ALTER TABLE public.bookings DISABLE ROW LEVEL SECURITY;

-- Step 2: Verify RLS is disabled
SELECT 
    tablename,
    rowsecurity as rls_enabled
FROM pg_tables
WHERE schemaname = 'public' AND tablename = 'bookings';

-- Expected: rls_enabled = false

-- =====================================================
-- NOW TEST YOUR BOOKING FORM
-- =====================================================
-- After running this, go to test-supabase-bookings.html
-- and try Test 3 (Insert Booking) again
-- 
-- If it works now, the issue is definitely the RLS policies
-- If it still fails, there's a different problem
-- =====================================================

-- =====================================================
-- AFTER TESTING: Re-enable RLS with correct policies
-- =====================================================
-- IMPORTANT: Run this after confirming insert works!

-- Re-enable RLS
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

-- Create policies that actually work
-- Drop all existing policies first
DO $$ 
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE schemaname = 'public' AND tablename = 'bookings') LOOP
        EXECUTE 'DROP POLICY IF EXISTS ' || quote_ident(r.policyname) || ' ON public.bookings';
    END LOOP;
END $$;

-- Create INSERT policy for everyone (anon + authenticated)
CREATE POLICY "allow_all_inserts"
ON public.bookings
FOR INSERT
WITH CHECK (true);

-- Create SELECT policy for authenticated users only
CREATE POLICY "allow_auth_select"
ON public.bookings
FOR SELECT
TO authenticated
USING (true);

-- Create UPDATE policy for authenticated users only
CREATE POLICY "allow_auth_update"
ON public.bookings
FOR UPDATE
TO authenticated
USING (true)
WITH CHECK (true);

-- Create DELETE policy for authenticated users only
CREATE POLICY "allow_auth_delete"
ON public.bookings
FOR DELETE
TO authenticated
USING (true);

-- Verify policies
SELECT 
    policyname,
    roles,
    cmd as operation
FROM pg_policies
WHERE schemaname = 'public' AND tablename = 'bookings'
ORDER BY cmd;
