-- =====================================================
-- DIAGNOSTIC: Check Current RLS Configuration
-- =====================================================
-- Run this first to see what's actually configured
-- =====================================================

-- 1. Check if RLS is enabled
SELECT 
    tablename,
    rowsecurity as rls_enabled
FROM pg_tables
WHERE schemaname = 'public' AND tablename = 'bookings';

-- 2. Check ALL policies on bookings table
SELECT 
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd as operation,
    qual as using_expression,
    with_check as check_expression
FROM pg_policies
WHERE schemaname = 'public' AND tablename = 'bookings'
ORDER BY cmd, policyname;

-- 3. Check table owner
SELECT 
    t.tablename,
    t.tableowner,
    pg_catalog.has_table_privilege('anon', 'public.bookings', 'INSERT') as anon_can_insert,
    pg_catalog.has_table_privilege('authenticated', 'public.bookings', 'SELECT') as auth_can_select
FROM pg_tables t
WHERE t.schemaname = 'public' AND t.tablename = 'bookings';

-- =====================================================
-- SOLUTION 1: Try with PUBLIC role instead of ANON
-- =====================================================
-- Sometimes Supabase needs PUBLIC instead of ANON

DROP POLICY IF EXISTS "bookings_insert_anon" ON public.bookings;
DROP POLICY IF EXISTS "bookings_insert_public" ON public.bookings;

CREATE POLICY "bookings_insert_public"
ON public.bookings
FOR INSERT
TO public
WITH CHECK (true);

-- =====================================================
-- SOLUTION 2: If that doesn't work, try PERMISSIVE policy
-- =====================================================
-- This is more explicit about allowing the action

DROP POLICY IF EXISTS "bookings_insert_public" ON public.bookings;

CREATE POLICY "bookings_insert_public"
ON public.bookings
AS PERMISSIVE
FOR INSERT
TO public
WITH CHECK (true);

-- =====================================================
-- SOLUTION 3: Nuclear option - Disable RLS temporarily
-- =====================================================
-- ONLY use this for testing! Re-enable after confirming insert works

-- Uncomment to disable RLS:
-- ALTER TABLE public.bookings DISABLE ROW LEVEL SECURITY;

-- Test your insert, then re-enable:
-- ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- VERIFY AFTER EACH SOLUTION
-- =====================================================
SELECT 
    policyname,
    roles,
    cmd,
    permissive
FROM pg_policies
WHERE schemaname = 'public' AND tablename = 'bookings';
