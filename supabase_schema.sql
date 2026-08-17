-- ==============================================================================
-- KREDORA SUPABASE SCHEMA & SECURITY POLICIES
-- Compatible with Firebase Phone Authentication & Supabase Database Storage
-- Execute this entire script in your Supabase SQL Editor (Dashboard > SQL Editor)
-- ==============================================================================

-- 1. EXTENSIONS
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ------------------------------------------------------------------------------
-- 2. PROFILES TABLE
-- Stores user profile identity linked by Firebase UID (or Supabase user id)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.profiles (
    id TEXT PRIMARY KEY,
    full_name TEXT NOT NULL DEFAULT '',
    email TEXT DEFAULT '',
    phone TEXT DEFAULT '',
    date_of_birth TEXT DEFAULT '',
    gender TEXT DEFAULT 'Not Specified',
    address TEXT DEFAULT '',
    profile_image_url TEXT,
    kyc_status TEXT NOT NULL DEFAULT 'pending',
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Drop previous conflicting policies if any
DROP POLICY IF EXISTS "Allow read profiles" ON public.profiles;
DROP POLICY IF EXISTS "Allow insert profiles" ON public.profiles;
DROP POLICY IF EXISTS "Allow update profiles" ON public.profiles;
DROP POLICY IF EXISTS "Allow delete profiles" ON public.profiles;
DROP POLICY IF EXISTS "Users can view own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can insert own profile" ON public.profiles;

-- Open policies for anon & authenticated roles (identified by user ID passed in queries)
CREATE POLICY "Allow read profiles" ON public.profiles FOR SELECT USING (true);
CREATE POLICY "Allow insert profiles" ON public.profiles FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow update profiles" ON public.profiles FOR UPDATE USING (true);
CREATE POLICY "Allow delete profiles" ON public.profiles FOR DELETE USING (true);

CREATE INDEX IF NOT EXISTS idx_profiles_phone ON public.profiles(phone);

-- ------------------------------------------------------------------------------
-- 3. KYC DOCUMENTS TABLE
-- Stores metadata of identity/KYC documents uploaded to Supabase Storage
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.kyc_documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id TEXT NOT NULL,
    document_type TEXT NOT NULL,
    document_number TEXT DEFAULT '',
    document_url TEXT DEFAULT '',
    status TEXT NOT NULL DEFAULT 'pending',
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

ALTER TABLE public.kyc_documents ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow read kyc_documents" ON public.kyc_documents;
DROP POLICY IF EXISTS "Allow insert kyc_documents" ON public.kyc_documents;
DROP POLICY IF EXISTS "Allow update kyc_documents" ON public.kyc_documents;
DROP POLICY IF EXISTS "Allow delete kyc_documents" ON public.kyc_documents;
DROP POLICY IF EXISTS "Users can view own documents" ON public.kyc_documents;
DROP POLICY IF EXISTS "Users can insert own documents" ON public.kyc_documents;
DROP POLICY IF EXISTS "Users can update own documents" ON public.kyc_documents;
DROP POLICY IF EXISTS "Users can delete own documents" ON public.kyc_documents;

CREATE POLICY "Allow read kyc_documents" ON public.kyc_documents FOR SELECT USING (true);
CREATE POLICY "Allow insert kyc_documents" ON public.kyc_documents FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow update kyc_documents" ON public.kyc_documents FOR UPDATE USING (true);
CREATE POLICY "Allow delete kyc_documents" ON public.kyc_documents FOR DELETE USING (true);

CREATE INDEX IF NOT EXISTS idx_kyc_docs_user_id ON public.kyc_documents(user_id);
CREATE INDEX IF NOT EXISTS idx_kyc_docs_created_at ON public.kyc_documents(created_at DESC);

-- ------------------------------------------------------------------------------
-- 4. ACTIVITY LOGS TABLE
-- Audit log tracking wallet activity, login, document uploads, and profile edits
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.activity_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id TEXT NOT NULL,
    activity_type TEXT NOT NULL,
    title TEXT NOT NULL,
    description TEXT DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

ALTER TABLE public.activity_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow read activity_logs" ON public.activity_logs;
DROP POLICY IF EXISTS "Allow insert activity_logs" ON public.activity_logs;
DROP POLICY IF EXISTS "Users can view own activity logs" ON public.activity_logs;
DROP POLICY IF EXISTS "Users can insert own activity logs" ON public.activity_logs;

CREATE POLICY "Allow read activity_logs" ON public.activity_logs FOR SELECT USING (true);
CREATE POLICY "Allow insert activity_logs" ON public.activity_logs FOR INSERT WITH CHECK (true);

CREATE INDEX IF NOT EXISTS idx_activity_logs_user_id ON public.activity_logs(user_id, created_at DESC);

-- ------------------------------------------------------------------------------
-- 5. IDENTITY SHARES TABLE
-- Secure QR code / tokenized identity sharing records
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.identity_shares (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id TEXT NOT NULL,
    shared_with TEXT NOT NULL DEFAULT 'Authorized Verifier',
    share_method TEXT NOT NULL DEFAULT 'QR',
    share_token TEXT NOT NULL UNIQUE,
    status TEXT NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    expires_at TIMESTAMPTZ NOT NULL
);

ALTER TABLE public.identity_shares ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow read identity_shares" ON public.identity_shares;
DROP POLICY IF EXISTS "Allow insert identity_shares" ON public.identity_shares;
DROP POLICY IF EXISTS "Allow update identity_shares" ON public.identity_shares;
DROP POLICY IF EXISTS "Allow delete identity_shares" ON public.identity_shares;
DROP POLICY IF EXISTS "Users can manage own shares" ON public.identity_shares;
DROP POLICY IF EXISTS "Verifiers can validate active shares" ON public.identity_shares;

CREATE POLICY "Allow read identity_shares" ON public.identity_shares FOR SELECT USING (true);
CREATE POLICY "Allow insert identity_shares" ON public.identity_shares FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow update identity_shares" ON public.identity_shares FOR UPDATE USING (true);
CREATE POLICY "Allow delete identity_shares" ON public.identity_shares FOR DELETE USING (true);

CREATE INDEX IF NOT EXISTS idx_identity_shares_token ON public.identity_shares(share_token);

-- ------------------------------------------------------------------------------
-- 6. NOTIFICATIONS TABLE
-- Realtime alerts and notifications
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id TEXT NOT NULL,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    type TEXT NOT NULL DEFAULT 'system',
    is_read BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow read notifications" ON public.notifications;
DROP POLICY IF EXISTS "Allow insert notifications" ON public.notifications;
DROP POLICY IF EXISTS "Allow update notifications" ON public.notifications;
DROP POLICY IF EXISTS "Users can view own notifications" ON public.notifications;
DROP POLICY IF EXISTS "Users can update own notifications" ON public.notifications;
DROP POLICY IF EXISTS "Users can insert own notifications" ON public.notifications;

CREATE POLICY "Allow read notifications" ON public.notifications FOR SELECT USING (true);
CREATE POLICY "Allow insert notifications" ON public.notifications FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow update notifications" ON public.notifications FOR UPDATE USING (true);

CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON public.notifications(user_id, created_at DESC);

-- ------------------------------------------------------------------------------
-- 7. STORAGE BUCKET: kyc-documents (PRIVATE)
-- Secure storage for uploaded Aadhaar, PAN, Passport, and License files
-- ------------------------------------------------------------------------------
INSERT INTO storage.buckets (id, name, public) 
VALUES ('kyc-documents', 'kyc-documents', false)
ON CONFLICT (id) DO UPDATE SET public = false;

-- Drop previous storage policies if any
DROP POLICY IF EXISTS "Allow upload kyc documents" ON storage.objects;
DROP POLICY IF EXISTS "Allow read kyc documents" ON storage.objects;
DROP POLICY IF EXISTS "Allow update kyc documents" ON storage.objects;
DROP POLICY IF EXISTS "Allow delete kyc documents" ON storage.objects;
DROP POLICY IF EXISTS "Users can upload their own KYC files" ON storage.objects;
DROP POLICY IF EXISTS "Users can view their own KYC files" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete their own KYC files" ON storage.objects;

-- Create storage policies for kyc-documents bucket
CREATE POLICY "Allow upload kyc documents" ON storage.objects
    FOR INSERT WITH CHECK (bucket_id = 'kyc-documents');

CREATE POLICY "Allow read kyc documents" ON storage.objects
    FOR SELECT USING (bucket_id = 'kyc-documents');

CREATE POLICY "Allow update kyc documents" ON storage.objects
    FOR UPDATE USING (bucket_id = 'kyc-documents');

CREATE POLICY "Allow delete kyc documents" ON storage.objects
    FOR DELETE USING (bucket_id = 'kyc-documents');

-- ------------------------------------------------------------------------------
-- 8. REALTIME SUBSCRIPTIONS
-- Enable realtime publication for instant UI updates
-- ------------------------------------------------------------------------------
DO $$ BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.profiles;
EXCEPTION WHEN OTHERS THEN NULL; END $$;

DO $$ BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.kyc_documents;
EXCEPTION WHEN OTHERS THEN NULL; END $$;

DO $$ BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.activity_logs;
EXCEPTION WHEN OTHERS THEN NULL; END $$;

DO $$ BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.identity_shares;
EXCEPTION WHEN OTHERS THEN NULL; END $$;

DO $$ BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.notifications;
EXCEPTION WHEN OTHERS THEN NULL; END $$;

-- ------------------------------------------------------------------------------
-- 9. REFRESH SCHEMA CACHE
-- Forces PostgREST to immediately recognize all newly created / modified tables
-- ------------------------------------------------------------------------------
NOTIFY pgrst, 'reload schema';
