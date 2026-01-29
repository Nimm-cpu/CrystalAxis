-- =====================================================
-- IDENTIFY AND CLEAN UP DUPLICATE BOOKINGS TABLES
-- =====================================================
-- This script will help you identify which bookings tables exist
-- and clean up the duplicate
-- =====================================================

-- STEP 1: List all bookings tables in your database
-- Run this first to see what you have:
SELECT 
    schemaname,
    tablename,
    tableowner
FROM pg_tables
WHERE tablename LIKE '%booking%'
ORDER BY schemaname, tablename;

-- STEP 2: Check which table has RLS enabled
-- Run this to see RLS status:
SELECT 
    schemaname,
    tablename,
    rowsecurity as rls_enabled
FROM pg_tables
WHERE tablename LIKE '%booking%';

-- STEP 3: Check existing policies on each table
-- Run this to see which table has policies:
SELECT 
    schemaname,
    tablename,
    policyname,
    roles,
    cmd as operation
FROM pg_policies
WHERE tablename LIKE '%booking%'
ORDER BY tablename, policyname;

-- STEP 4: Check if any data exists in the tables
-- Run this to see if there's any data:
-- (Uncomment the appropriate line based on your table names)

-- SELECT COUNT(*) as row_count FROM public.bookings;
-- SELECT COUNT(*) as row_count FROM public.booking;

-- =====================================================
-- RECOMMENDED ACTION: Delete the table WITHOUT policies
-- =====================================================
-- Once you've identified which table to delete, uncomment and run:

-- Option A: If the duplicate is named 'booking' (singular):
-- DROP TABLE IF EXISTS public.booking CASCADE;

-- Option B: If you need to delete 'bookings' and keep another:
-- DROP TABLE IF EXISTS public.bookings CASCADE;

-- =====================================================
-- AFTER CLEANUP: Verify you have only ONE bookings table
-- =====================================================
-- Run this to confirm:
SELECT tablename FROM pg_tables WHERE tablename LIKE '%booking%';
