-- =====================================================
-- ALTERNATIVE APPROACH: Grant table permissions first
-- =====================================================
-- Sometimes RLS needs explicit table grants
-- =====================================================

-- Step 1: Grant table-level permissions
GRANT ALL ON public.bookings TO anon;
GRANT ALL ON public.bookings TO authenticated;
GRANT USAGE ON SEQUENCE bookings_id_seq TO anon;
GRANT USAGE ON SEQUENCE bookings_id_seq TO authenticated;

-- Step 2: Disable RLS temporarily
ALTER TABLE public.bookings DISABLE ROW LEVEL SECURITY;

-- Step 3: Re-enable RLS
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

-- Step 4: Drop all policies
DO $$ 
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE schemaname = 'public' AND tablename = 'bookings') LOOP
        EXECUTE 'DROP POLICY IF EXISTS ' || quote_ident(r.policyname) || ' ON public.bookings';
    END LOOP;
END $$;

-- Step 5: Create PERMISSIVE policy for INSERT (explicitly for anon and authenticated)
CREATE POLICY "bookings_insert_policy"
ON public.bookings
AS PERMISSIVE
FOR INSERT
TO anon, authenticated
WITH CHECK (true);

-- Step 6: Create SELECT policy for authenticated
CREATE POLICY "bookings_select_policy"
ON public.bookings
AS PERMISSIVE
FOR SELECT
TO authenticated
USING (true);

-- Step 7: Create UPDATE policy for authenticated
CREATE POLICY "bookings_update_policy"
ON public.bookings
AS PERMISSIVE
FOR UPDATE
TO authenticated
USING (true)
WITH CHECK (true);

-- Step 8: Create DELETE policy for authenticated
CREATE POLICY "bookings_delete_policy"
ON public.bookings
AS PERMISSIVE
FOR DELETE
TO authenticated
USING (true);

-- Step 9: Verify everything
SELECT 
    'Table Permissions' as check_type,
    has_table_privilege('anon', 'public.bookings', 'INSERT') as anon_can_insert,
    has_table_privilege('authenticated', 'public.bookings', 'SELECT') as auth_can_select
UNION ALL
SELECT 
    'RLS Status',
    (SELECT rowsecurity::text FROM pg_tables WHERE schemaname = 'public' AND tablename = 'bookings'),
    NULL;

-- Step 10: Show policies
SELECT 
    policyname,
    permissive,
    roles,
    cmd as operation
FROM pg_policies
WHERE schemaname = 'public' AND tablename = 'bookings'
ORDER BY cmd;
