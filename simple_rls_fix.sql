-- =====================================================
-- SIMPLE FIX: Use PUBLIC role for INSERT
-- =====================================================
-- Run this entire script at once
-- =====================================================

-- Step 1: Drop any existing INSERT policies
DROP POLICY IF EXISTS "bookings_insert_anon" ON public.bookings;
DROP POLICY IF EXISTS "bookings_insert_public" ON public.bookings;
DROP POLICY IF EXISTS "Allow anonymous inserts" ON public.bookings;
DROP POLICY IF EXISTS "Enable insert for everyone" ON public.bookings;

-- Step 2: Create INSERT policy for PUBLIC role (this works for anonymous users)
CREATE POLICY "bookings_insert_public"
ON public.bookings
FOR INSERT
TO public
WITH CHECK (true);

-- Step 3: Verify the policy was created
SELECT 
    policyname,
    roles,
    cmd as operation
FROM pg_policies
WHERE schemaname = 'public' 
  AND tablename = 'bookings'
  AND cmd = 'INSERT';

-- Expected output: bookings_insert_public | {public} | INSERT
