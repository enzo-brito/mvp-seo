import { createClient } from "@supabase/supabase-js";

import type { Database } from "@/types/database";

import { getSupabaseSecretKey, getSupabaseUrl } from "./config";

/**
 * Cliente admin — bypassa RLS. Usar apenas em Server Actions, Route Handlers
 * ou scripts server-side. Nunca importar em Client Components.
 */
export function createAdminClient() {
  return createClient<Database>(getSupabaseUrl(), getSupabaseSecretKey(), {
    auth: {
      autoRefreshToken: false,
      persistSession: false,
    },
  });
}
