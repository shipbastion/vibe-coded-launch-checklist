-- =============================================================================
-- ShipBastion Production Supabase Row-Level Security (RLS) Lockdown Template
-- Source: https://github.com/shipbastion/vibe-coded-launch-checklist
-- Passive RLS & Anon Key Audit: https://shipbastion.com/tools/supabase-rls-checker
-- =============================================================================
-- Remember: NEXT_PUBLIC_SUPABASE_ANON_KEY / VITE_SUPABASE_ANON_KEY is public.
-- Anyone can query your PostgREST endpoint (/rest/v1/<table>) directly with it.
-- Every table in `public` MUST enable RLS and enforce strict per-user policies.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. PRE-LAUNCH AUDIT QUERY: Find public tables WITHOUT Row-Level Security
--    Run this in Supabase SQL Editor — it should return ZERO rows before launch.
-- -----------------------------------------------------------------------------
SELECT
  schemaname,
  tablename,
  rowsecurity AS rls_enabled
FROM pg_tables
WHERE schemaname = 'public'
  AND rowsecurity = false
ORDER BY tablename;

-- -----------------------------------------------------------------------------
-- 2. PRE-LAUNCH AUDIT QUERY: Inspect tables still readable by the `anon` role
--    Review every row returned and revoke unintended `anon` access.
-- -----------------------------------------------------------------------------
SELECT
  table_schema,
  table_name,
  grantee,
  privilege_type
FROM information_schema.role_table_grants
WHERE table_schema = 'public'
  AND grantee = 'anon'
ORDER BY table_name, privilege_type;

-- -----------------------------------------------------------------------------
-- 3. LOCK DOWN `public.profiles` (1-to-1 with auth.users)
--    Uses `(select auth.uid())` so Postgres evaluates the UID once per statement.
-- -----------------------------------------------------------------------------
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles FORCE ROW LEVEL SECURITY;

-- Block unauthenticated anon queries completely on private profiles
REVOKE ALL ON TABLE public.profiles FROM anon;
GRANT SELECT, INSERT, UPDATE ON TABLE public.profiles TO authenticated;

DROP POLICY IF EXISTS "profiles_select_own" ON public.profiles;
CREATE POLICY "profiles_select_own"
  ON public.profiles
  FOR SELECT
  TO authenticated
  USING ((select auth.uid()) = id);

DROP POLICY IF EXISTS "profiles_insert_own" ON public.profiles;
CREATE POLICY "profiles_insert_own"
  ON public.profiles
  FOR INSERT
  TO authenticated
  WITH CHECK ((select auth.uid()) = id);

DROP POLICY IF EXISTS "profiles_update_own" ON public.profiles;
CREATE POLICY "profiles_update_own"
  ON public.profiles
  FOR UPDATE
  TO authenticated
  USING ((select auth.uid()) = id)
  WITH CHECK ((select auth.uid()) = id);

-- -----------------------------------------------------------------------------
-- 4. LOCK DOWN MULTI-ROW USER/TENANT DATA (e.g. `public.projects`)
--    Replace `public.projects` and `user_id` with your own table & owner column.
-- -----------------------------------------------------------------------------
ALTER TABLE public.projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.projects FORCE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.projects FROM anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.projects TO authenticated;

-- Index owner column so RLS predicates stay fast at scale
CREATE INDEX IF NOT EXISTS idx_projects_user_id ON public.projects (user_id);

DROP POLICY IF EXISTS "projects_owner_all" ON public.projects;
CREATE POLICY "projects_owner_all"
  ON public.projects
  FOR ALL
  TO authenticated
  USING ((select auth.uid()) = user_id)
  WITH CHECK ((select auth.uid()) = user_id);

-- -----------------------------------------------------------------------------
-- 5. HARDEN PUBLIC-READ CATALOG TABLES (if intentionally readable by `anon`)
--    Even for public pricing/blog tables, explicitly lock writes to service_role!
-- -----------------------------------------------------------------------------
-- ALTER TABLE public.public_catalog ENABLE ROW LEVEL SECURITY;
-- REVOKE INSERT, UPDATE, DELETE ON TABLE public.public_catalog FROM anon, authenticated;
-- GRANT SELECT ON TABLE public.public_catalog TO anon, authenticated;
-- CREATE POLICY "public_catalog_read_only"
--   ON public.public_catalog
--   FOR SELECT
--   TO anon, authenticated
--   USING (is_published = true);
