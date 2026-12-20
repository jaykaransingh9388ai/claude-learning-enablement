import { useEffect } from 'react'
import { Link, NavLink, Outlet, useLocation, useNavigate } from 'react-router-dom'
import { useAuth } from '../auth/AuthProvider'
import { authRedirect } from '../lib/supabase'

/**
 * If Supabase sent the user to a page other than the one we asked for
 * (for example the Site URL, when a redirect URL isn't allow-listed),
 * forward them to the page that handles that kind of email link.
 */
function AuthRedirectHandler() {
  const navigate = useNavigate()
  const { pathname } = useLocation()
  useEffect(() => {
    if (!authRedirect) return
    if (authRedirect.type === 'recovery' || pathname === '/reset-password') {
      if (pathname !== '/reset-password') navigate('/reset-password', { replace: true })
    } else if (pathname !== '/auth/callback') {
      navigate('/auth/callback', { replace: true })
    }
    // Run once, for the URL the site was opened with.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [])
  return null
}

export default function Layout() {
  const { session, isAdmin, signOut } = useAuth()
  const navigate = useNavigate()

  async function handleSignOut() {
    await signOut()
    navigate('/', { state: { notice: 'You have signed out.' } })
  }

  return (
    <main className="page-shell">
      <AuthRedirectHandler />
      <header className="topbar">
        <Link className="brand" to="/"><span className="brand-mark">C</span><span>Claude <b>Learning Hub</b></span></Link>
        <nav className="nav" aria-label="Main">
          <NavLink to="/courses">Courses</NavLink>
          {session ? (
            <>
              <NavLink to="/dashboard">My learning</NavLink>
              {isAdmin && <NavLink to="/admin">Admin</NavLink>}
              <button className="outline-btn small" onClick={handleSignOut}>Sign out</button>
            </>
          ) : (
            <>
              <NavLink to="/login">Sign in</NavLink>
              <Link className="solid-link" to="/signup">Create account</Link>
            </>
          )}
        </nav>
      </header>
      <Outlet />
      <footer>Claude Learning Hub <span>Independent learning resource • Not affiliated with Anthropic</span></footer>
    </main>
  )
}
