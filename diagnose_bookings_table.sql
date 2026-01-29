-- =====================================================
-- COMPREHENSIVE SUPABASE BOOKINGS TABLE DIAGNOSTIC
-- =====================================================
-- Run each section separately and report the results
-- =====================================================

-- =====================================================
-- SECTION 1: Check if bookings table exists
-- =====================================================
SELECT 
    table_schema,
    table_name,
    table_type
FROM information_schema.tables
WHERE table_name LIKE '%booking%'
ORDER BY table_schema, table_name;

-- Expected: Should show 'public' schema and 'bookings' table
-- If empty: Table doesn't exist, need to create it

-- =====================================================
-- SECTION 2: Check table structure (if table exists)
-- =====================================================
SELECT 
    column_name,
    data_type,
    is_nullable,
    column_default
FROM information_schema.columns
WHERE table_schema = 'public' 
  AND table_name = 'bookings'
ORDER BY ordinal_position;

-- Expected: Should show 12 columns (id, customer_name, email, etc.)
-- If empty: Table doesn't exist

-- =====================================================
-- SECTION 3: Check RLS status
-- =====================================================
SELECT 
    schemaname,
    tablename,
    rowsecurity as rls_enabled
FROM pg_tables
WHERE schemaname = 'public' 
  AND tablename = 'bookings';

-- Expected: rls_enabled should be 'true'
-- If 'false': RLS is not enabled

-- =====================================================
-- SECTION 4: Check existing policies
-- =====================================================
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
WHERE schemaname = 'public' 
  AND tablename = 'bookings'
ORDER BY policyname;

-- Expected: Should show 4 policies for INSERT, SELECT, UPDATE, DELETE
-- If empty: No policies exist

-- =====================================================
-- SECTION 5: Test if you can insert data (as superuser)
-- =====================================================
-- This bypasses RLS to test basic table functionality
-- Uncomment to test:
/*
INSERT INTO public.bookings (
    customer_name,
    email,
    phone,
    event_type,
    event_date,
    time_slot,
    details,
    status
) VALUES (
    'Test User',
    'test@example.com',
    '+254700000000',
    'test',
    CURRENT_DATE + INTERVAL '7 days',
    'afternoon',
    'This is a test booking',
    'pending'
) RETURNING *;
*/

-- =====================================================
-- SECTION 6: Check if table is in the correct schema
-- =====================================================
SELECT 
    n.nspname as schema_name,
    c.relname as table_name,
    c.relkind as object_type
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relname LIKE '%booking%'
ORDER BY n.nspname, c.relname;

-- Expected: Should show 'public' schema
-- If different schema: Table is in wrong location

-- =====================================================
-- SECTION 7: Check API schema exposure
-- =====================================================
-- This checks if the table is exposed via PostgREST API
SELECT 
    schema_name,
    table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
  AND table_name = 'bookings';

-- Expected: Should return one row
-- If empty: Table not properly exposed
