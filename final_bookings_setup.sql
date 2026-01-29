-- =====================================================
-- COMPLETE BOOKINGS TABLE SETUP - FINAL VERSION
-- =====================================================
-- This is the definitive script to create the bookings table
-- Run this ONLY if diagnostics show the table doesn't exist
-- =====================================================

-- STEP 1: Drop existing table if it exists (CAUTION: Deletes all data!)
-- Uncomment if you need to start fresh:
-- DROP TABLE IF EXISTS public.bookings CASCADE;

-- STEP 2: Create the bookings table
CREATE TABLE IF NOT EXISTS public.bookings (
    id BIGSERIAL PRIMARY KEY,
    customer_name TEXT NOT NULL,
    email TEXT NOT NULL,
    phone TEXT NOT NULL,
    event_type TEXT NOT NULL,
    event_date DATE NOT NULL,
    time_slot TEXT NOT NULL,
    venue TEXT,
    details TEXT NOT NULL,
    status TEXT DEFAULT 'pending' NOT NULL,
    admin_notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- STEP 3: Enable Row Level Security
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

-- STEP 4: Drop any existing policies to avoid conflicts
DROP POLICY IF EXISTS "Allow anonymous inserts" ON public.bookings;
DROP POLICY IF EXISTS "Allow authenticated read" ON public.bookings;
DROP POLICY IF EXISTS "Allow authenticated update" ON public.bookings;
DROP POLICY IF EXISTS "Allow authenticated delete" ON public.bookings;
DROP POLICY IF EXISTS "Enable insert for everyone" ON public.bookings;
DROP POLICY IF EXISTS "Enable read access for authenticated users" ON public.bookings;
DROP POLICY IF EXISTS "Enable update for authenticated users" ON public.bookings;
DROP POLICY IF EXISTS "Enable delete for authenticated users" ON public.bookings;

-- STEP 5: Create INSERT policy for anonymous users (public booking form)
CREATE POLICY "Allow anonymous inserts"
ON public.bookings
FOR INSERT
TO anon, authenticated
WITH CHECK (true);

-- STEP 6: Create SELECT policy for authenticated users (admin dashboard)
CREATE POLICY "Allow authenticated read"
ON public.bookings
FOR SELECT
TO authenticated
USING (true);

-- STEP 7: Create UPDATE policy for authenticated users (admin dashboard)
CREATE POLICY "Allow authenticated update"
ON public.bookings
FOR UPDATE
TO authenticated
USING (true)
WITH CHECK (true);

-- STEP 8: Create DELETE policy for authenticated users (admin dashboard)
CREATE POLICY "Allow authenticated delete"
ON public.bookings
FOR DELETE
TO authenticated
USING (true);

-- =====================================================
-- VERIFICATION
-- =====================================================
-- Run these queries to verify everything is set up correctly:

-- Check table exists:
SELECT EXISTS (
    SELECT FROM information_schema.tables 
    WHERE table_schema = 'public' 
    AND table_name = 'bookings'
) as table_exists;

-- Check RLS is enabled:
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE schemaname = 'public' AND tablename = 'bookings';

-- Check policies:
SELECT policyname, roles, cmd 
FROM pg_policies 
WHERE schemaname = 'public' AND tablename = 'bookings';

-- Expected output:
-- table_exists: true
-- rowsecurity: true
-- 4 policies: INSERT (anon, authenticated), SELECT (authenticated), UPDATE (authenticated), DELETE (authenticated)

-- =====================================================
-- SUCCESS MESSAGE
-- =====================================================
-- If all verification queries pass, your bookings table is ready!
-- You should now be able to:
-- 1. Submit bookings from the public form (index.html)
-- 2. View/manage bookings from the admin dashboard (dashboard.html)
