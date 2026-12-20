import { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react'
import { authRedirect, supabase } from '../lib/supabase'

const AuthContext = createContext(null)
const RECOVERY_KEY = 'clh-password-recovery'

export function AuthProvider({ children }) {
  const [session, setSession] = useState(null)
  const [loading, setLoading] = useState(true)
  // Profile and role of the user they were loaded for (null until loaded).
  const [account, setAccount] = useState({ userId: null, profile: null, isAdmin: false })
  // True only while the user is signed in through a password-recovery link.
  const [recovering, setRecovering] = useState(() =>
    authRedirect?.type === 'recovery' || sessionStorage.getItem(RECOVERY_KEY) === '1')

  useEffect(() => {
    if (recovering) sessionStorage.setItem(RECOVERY_KEY, '1')
    else sessionStorage.removeItem(RECOVERY_KEY)
  }, [recovering])

  useEffect(() => {
    let active = true
    supabase.auth.getSession().then(({ data }) => {
      if (!active) return
      setSession(data.session)
      setLoading(false)
    })
    const { data: listener } = supabase.auth.onAuthStateChange((event, nextSession) => {
      setSession(nextSession)
      setLoading(false)
      if (event === 'PASSWORD_RECOVERY') setRecovering(true)
      if (event === 'SIGNED_OUT') setRecovering(false)
    })
    return () => { active = false; listener.subscription.unsubscribe() }
  }, [])

  const userId = session?.user?.id
  useEffect(() => {
    let active = true
    async function loadProfile() {
      if (!userId) { setAccount({ userId: null, profile: null, isAdmin: false }); return }
      // The database decides what each user may read (Row Level Security).
      // The admin flag here only controls what the interface shows.
      const [profileResult, roleResult] = await Promise.all([
        supabase.from('profiles').select('display_name').eq('id', userId).maybeSingle(),
        supabase.from('user_roles').select('role').eq('user_id', userId),
      ])
      if (!active) return
      setAccount({
        userId,
        profile: profileResult.error ? null : profileResult.data,
        isAdmin: !roleResult.error && Boolean(roleResult.data?.some(row => row.role === 'admin')),
      })
    }
    loadProfile()
    return () => { active = false }
  }, [userId])

  const signOut = useCallback(async () => {
    setRecovering(false)
    return supabase.auth.signOut()
  }, [])

  const profileLoading = Boolean(userId) && account.userId !== userId
  const profile = profileLoading ? null : account.profile
  const isAdmin = !profileLoading && account.isAdmin

  const value = useMemo(() => ({
    session,
    user: session?.user ?? null,
    loading,
    profile,
    profileLoading,
    isAdmin,
    recovering,
    finishRecovery: () => setRecovering(false),
    displayName: profile?.display_name || session?.user?.user_metadata?.display_name || '',
    signOut,
  }), [session, loading, profile, profileLoading, isAdmin, recovering, signOut])

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>
}

export function useAuth() {
  const context = useContext(AuthContext)
  if (!context) throw new Error('useAuth must be used inside <AuthProvider>')
  return context
}
