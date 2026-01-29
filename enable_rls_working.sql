-- =====================================================
-- RE-ENABLE RLS WITH WORKING POLICIES
-- =====================================================
-- Run this entire script to fix RLS properly
-- =====================================================

-- Step 1: Re-enable RLS
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

-- Step 2: Drop ALL existing policies
DO $$ 
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE schemaname = 'public' AND tablename = 'bookings') LOOP
        EXECUTE 'DROP POLICY IF EXISTS ' || quote_ident(r.policyname) || ' ON public.bookings';
    END LOOP;
END $$;

-- Step 3: Create INSERT policy WITHOUT role restriction
-- This is the key - don't specify TO clause, it applies to all roles
CREATE POLICY "allow_all_inserts"
ON public.bookings
FOR INSERT
WITH CHECK (true);

-- Step 4: Create SELECT policy for authenticated users
CREATE POLICY "allow_auth_select"
ON public.bookings
FOR SELECT
TO authenticated
USING (true);

-- Step 5: Create UPDATE policy for authenticated users
CREATE POLICY "allow_auth_update"
ON public.bookings
FOR UPDATE
TO authenticated
USING (true)
WITH CHECK (true);

-- Step 6: Create DELETE policy for authenticated users
CREATE POLICY "allow_auth_delete"
ON public.bookings
FOR DELETE
TO authenticated
USING (true);

-- Step 7: Verify policies are created correctly
SELECT 
    policyname,
    COALESCE(array_to_string(roles, ', '), 'ALL ROLES') as applies_to,
    cmd as operation
FROM pg_policies
WHERE schemaname = 'public' AND tablename = 'bookings'
ORDER BY cmd;

-- Expected output:
-- allow_all_inserts  | ALL ROLES       | INSERT
-- allow_auth_select  | authenticated   | SELECT
-- allow_auth_update  | authenticated   | UPDATE
-- allow_auth_delete  | authenticated   | DELETE
