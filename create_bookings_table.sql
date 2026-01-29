-- =====================================================
-- STEP 1: CREATE THE TABLE FIRST
-- =====================================================
-- You must create the table before you can apply policies to it!

CREATE TABLE public.bookings (
    id BIGSERIAL PRIMARY KEY,
    customer_name TEXT NOT NULL,
    email TEXT NOT NULL,
    phone TEXT NOT NULL,
    event_type TEXT NOT NULL,
    event_date DATE NOT NULL,
    time_slot TEXT NOT NULL,
    venue TEXT,
    details TEXT NOT NULL,
    status TEXT DEFAULT 'pending',
    admin_notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- STEP 2: ENABLE ROW LEVEL SECURITY
-- =====================================================

ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- STEP 3: CREATE POLICIES
-- =====================================================

-- Policy to allow anyone (visitors) to create bookings
CREATE POLICY "Enable insert for everyone"
ON "public"."bookings"
FOR INSERT
TO public
WITH CHECK (true);

-- Policy to allow authenticated users (Admin) to view all bookings
CREATE POLICY "Enable read access for authenticated users"
ON "public"."bookings"
FOR SELECT
TO authenticated
USING (true);

-- Policy to allow authenticated users (Admin) to update bookings
CREATE POLICY "Enable update for authenticated users"
ON "public"."bookings"
FOR UPDATE
TO authenticated
USING (true);

-- Policy to allow authenticated users (Admin) to delete bookings
CREATE POLICY "Enable delete for authenticated users"
ON "public"."bookings"
FOR DELETE
TO authenticated
USING (true);

-- =====================================================
-- SUCCESS! Your bookings table is now ready to use.
-- =====================================================
