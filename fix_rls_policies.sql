-- =====================================================
-- FIX RLS PERMISSION ERROR
-- =====================================================
-- This script will drop existing policies and recreate them
-- with the correct configuration for public access
-- =====================================================

-- STEP 1: Drop existing policies (if any)
DROP POLICY IF EXISTS "Enable insert for everyone" ON public.bookings;
DROP POLICY IF EXISTS "Enable read access for authenticated users" ON public.bookings;
DROP POLICY IF EXISTS "Enable update for authenticated users" ON public.bookings;
DROP POLICY IF EXISTS "Enable delete for authenticated users" ON public.bookings;
DROP POLICY IF EXISTS "Allow public inserts" ON public.bookings;
DROP POLICY IF EXISTS "Allow authenticated users to read" ON public.bookings;
DROP POLICY IF EXISTS "Allow authenticated users to update" ON public.bookings;
DROP POLICY IF EXISTS "Allow authenticated users to delete" ON public.bookings;

-- STEP 2: Ensure RLS is enabled
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

-- STEP 3: Create policy for PUBLIC INSERT (anonymous users can create bookings)
-- IMPORTANT: Use 'anon' role instead of 'public' for Supabase
CREATE POLICY "Allow anonymous inserts"
ON public.bookings
FOR INSERT
TO anon, authenticated
WITH CHECK (true);

-- STEP 4: Create policy for AUTHENTICATED SELECT (admins can read all bookings)
CREATE POLICY "Allow authenticated read"
ON public.bookings
FOR SELECT
TO authenticated
USING (true);

-- STEP 5: Create policy for AUTHENTICATED UPDATE (admins can update bookings)
CREATE POLICY "Allow authenticated update"
ON public.bookings
FOR UPDATE
TO authenticated
USING (true)
WITH CHECK (true);

-- STEP 6: Create policy for AUTHENTICATED DELETE (admins can delete bookings)
CREATE POLICY "Allow authenticated delete"
ON public.bookings
FOR DELETE
TO authenticated
USING (true);

-- =====================================================
-- VERIFICATION QUERY
-- =====================================================
-- Run this to verify policies are created correctly:
SELECT schemaname, tablename, policyname, roles, cmd
FROM pg_policies
WHERE tablename = 'bookings';
