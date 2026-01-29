-- =====================================================
-- FINAL FIX: RLS Policies for Anonymous INSERT
-- =====================================================
-- This will ensure anonymous users can insert bookings
-- =====================================================

-- STEP 1: Check current policies
SELECT 
    policyname,
    roles,
    cmd as operation,
    qual as using_clause,
    with_check as check_clause
FROM pg_policies
WHERE schemaname = 'public' AND tablename = 'bookings'
ORDER BY cmd, policyname;

-- STEP 2: Drop ALL existing policies to start fresh
DROP POLICY IF EXISTS "Allow anonymous inserts" ON public.bookings;
DROP POLICY IF EXISTS "Allow authenticated read" ON public.bookings;
DROP POLICY IF EXISTS "Allow authenticated update" ON public.bookings;
DROP POLICY IF EXISTS "Allow authenticated delete" ON public.bookings;
DROP POLICY IF EXISTS "Enable insert for everyone" ON public.bookings;
DROP POLICY IF EXISTS "Enable read access for authenticated users" ON public.bookings;
DROP POLICY IF EXISTS "Enable update for authenticated users" ON public.bookings;
DROP POLICY IF EXISTS "Enable delete for authenticated users" ON public.bookings;

-- STEP 3: Ensure RLS is enabled
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

-- STEP 4: Create INSERT policy for ANON role (this is critical!)
CREATE POLICY "bookings_insert_anon"
ON public.bookings
FOR INSERT
TO anon
WITH CHECK (true);

-- STEP 5: Create SELECT policy for AUTHENTICATED users
CREATE POLICY "bookings_select_auth"
ON public.bookings
FOR SELECT
TO authenticated
USING (true);

-- STEP 6: Create UPDATE policy for AUTHENTICATED users
CREATE POLICY "bookings_update_auth"
ON public.bookings
FOR UPDATE
TO authenticated
USING (true)
WITH CHECK (true);

-- STEP 7: Create DELETE policy for AUTHENTICATED users
CREATE POLICY "bookings_delete_auth"
ON public.bookings
FOR DELETE
TO authenticated
USING (true);

-- =====================================================
-- VERIFICATION
-- =====================================================
-- Run this to verify policies are correct:
SELECT 
    policyname,
    roles,
    cmd,
    CASE 
        WHEN cmd = 'INSERT' AND 'anon' = ANY(roles) THEN '✅ CORRECT'
        WHEN cmd = 'SELECT' AND 'authenticated' = ANY(roles) THEN '✅ CORRECT'
        WHEN cmd = 'UPDATE' AND 'authenticated' = ANY(roles) THEN '✅ CORRECT'
        WHEN cmd = 'DELETE' AND 'authenticated' = ANY(roles) THEN '✅ CORRECT'
        ELSE '❌ CHECK THIS'
    END as status
FROM pg_policies
WHERE schemaname = 'public' AND tablename = 'bookings'
ORDER BY cmd, policyname;

-- Expected output:
-- bookings_insert_anon  | {anon}          | INSERT | ✅ CORRECT
-- bookings_select_auth  | {authenticated} | SELECT | ✅ CORRECT
-- bookings_update_auth  | {authenticated} | UPDATE | ✅ CORRECT
-- bookings_delete_auth  | {authenticated} | DELETE | ✅ CORRECT
