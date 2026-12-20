import { Link } from 'react-router-dom'
import { useAuth } from '../auth/AuthProvider'
import { redirectErrorMessage } from '../auth/errors'
import { authRedirect } from '../lib/supabase'
import ResendVerification from '../components/ResendVerification'

/** Landing page for the email-verification link. */
export default function AuthCallback() {
  const { session, loading, displayName } = useAuth()
  const failed = Boolean(authRedirect?.error)

  let body
  if (failed) {
    body = (
      <>
        <div className="eyebrow">LINK NOT VALID</div>
        <h2>We couldn&rsquo;t verify your email</h2>
        <p className="notice error" role="alert">{redirectErrorMessage(authRedirect)}</p>
        <p className="muted">Enter your email address to receive a new verification link.</p>
        <ResendVerification />
        <div className="switch-mode">Already verified? <Link to="/login">Sign in</Link></div>
      </>
    )
  } else if (loading) {
    body = <p className="muted" role="status">Confirming your email…</p>
  } else if (session) {
    body = (
      <>
        <div className="eyebrow">EMAIL VERIFIED</div>
        <h2>Welcome{displayName ? `, ${displayName}` : ''}!</h2>
        <p className="muted">Your email address is confirmed and you&rsquo;re signed in.</p>
        <Link className="solid-link large block" to="/dashboard">Go to my dashboard</Link>
      </>
    )
  } else {
    body = (
      <>
        <div className="eyebrow">SIGN IN</div>
        <h2>Please sign in</h2>
        <p className="muted">If you&rsquo;ve verified your email address, sign in to continue.</p>
        <Link className="solid-link large block" to="/login">Sign in</Link>
      </>
    )
  }

  return <section className="center-layout"><div className="auth-card narrow-card">{body}</div></section>
}
