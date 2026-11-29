/*
  Pin search_path on every function this app defines (Supabase advisor: function_search_path_mutable).
  All of them reference only objects in `public` (and pg_catalog), so `public, pg_temp` is sufficient.
*/
DO $$
DECLARE f record;
BEGIN
  FOR f IN
    SELECT p.oid::regprocedure AS sig
    FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'public'
      AND p.proname IN ('app_tenant', 'dashboard_column', 'dashboard_filter_sql', 'dashboard_aggregate', 'dashboard_records',
                        'contact_duplicate_groups', 'contact_fuzzy_candidates', 'bi_update_updated_at_column',
                        'update_conversation_timestamp')
  LOOP
    EXECUTE format('ALTER FUNCTION %s SET search_path = public, pg_temp', f.sig);
  END LOOP;
END $$;
