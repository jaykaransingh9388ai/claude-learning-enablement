import { Navigate, useLocation } from 'react-router-dom'
import { useAuth } from './AuthProvider'

function Loading() {
  return <section className="page-section"><p className="muted" role="status">Loading…</p></section>
}

/** Signed-in learners only. Sends others to sign in, then back here. */
export function RequireAuth({ children }) {
  const { session, loading } = useAuth()
  const location = useLocation()
  if (loading) return <Loading />
  if (!session) return <Navigate to="/login" replace state={{ from: location.pathname }} />
  return children
}

/**
 * Administrator screens. This only hides the interface: every admin action
 * must also be enforced by the database's Row Level Security policies.
 */
export function RequireAdmin({ children }) {
  const { session, loading, isAdmin, profileLoading } = useAuth()
  const location = useLocation()
  if (loading || (session && profileLoading)) return <Loading />
  if (!session) return <Navigate to="/login" replace state={{ from: location.pathname }} />
  if (!isAdmin) return <Navigate to="/dashboard" replace />
  return children
}

/** Sign-in and sign-up pages: signed-in users go to their dashboard. */
export function RedirectIfSignedIn({ children }) {
  const { session, loading, recovering } = useAuth()
  if (loading) return <Loading />
  if (session) return <Navigate to={recovering ? '/reset-password' : '/dashboard'} replace />
  return children
}
