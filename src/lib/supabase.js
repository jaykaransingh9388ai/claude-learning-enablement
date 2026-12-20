import { createClient } from '@supabase/supabase-js'

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY

export const isSupabaseConfigured = Boolean(supabaseUrl && supabaseAnonKey)

/**
 * Supabase email links (verification, password recovery) land on this site with
 * details in the URL fragment or query, e.g.
 *   #access_token=…&type=recovery
 *   #error=access_denied&error_code=otp_expired&error_description=…
 * The Supabase client consumes and clears the fragment asynchronously, so we read
 * it once here, before the client is created, so the app can react reliably.
 */
function readAuthRedirect() {
  if (typeof window === 'undefined') return null
  const hash = new URLSearchParams(window.location.hash.replace(/^#/, ''))
  const query = new URLSearchParams(window.location.search)
  const get = key => hash.get(key) ?? query.get(key)
  const type = get('type')
  const error = get('error')
  if (!type && !error) return null
  return {
    type,
    error,
    errorCode: get('error_code'),
    errorDescription: get('error_description'),
  }
}

export const authRedirect = readAuthRedirect()

export const supabase = isSupabaseConfigured
  ? createClient(supabaseUrl, supabaseAnonKey, {
      auth: {
        // Implicit flow: email links work even when opened on a different
        // device or browser from the one used to sign up.
        flowType: 'implicit',
        autoRefreshToken: true,
        persistSession: true,
        detectSessionInUrl: true,
      },
    })
  : null

/** Where Supabase should send people after they click an email link. */
export function siteUrl(path) {
  return `${window.location.origin}${path}`
}
