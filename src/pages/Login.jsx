import { useState } from 'react'
import { Link, useLocation, useNavigate } from 'react-router-dom'
import { supabase } from '../lib/supabase'
import { friendlyAuthError, isEmailNotConfirmed } from '../auth/errors'
import ResendVerification from '../components/ResendVerification'
import FlashNotice from '../components/Notice'

export default function Login() {
  const navigate = useNavigate()
  const location = useLocation()
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState(null)

  async function handleSubmit(event) {
    event.preventDefault()
    setBusy(true); setError(null)
    const { error: signInError } = await supabase.auth.signInWithPassword({ email: email.trim(), password })
    setBusy(false)
    if (signInError) { setError(signInError); return }
    navigate(location.state?.from || '/dashboard', { replace: true })
  }

  return (
    <section className="center-layout">
      <div className="auth-card narrow-card">
        <div className="eyebrow">WELCOME BACK</div>
        <h2>Sign in to continue</h2>
        <p className="muted">Use your email address to access your learning dashboard.</p>
        <FlashNotice />
        <form onSubmit={handleSubmit}>
          <label>Email address<input type="email" value={email} onChange={e => setEmail(e.target.value)} required autoComplete="email" placeholder="you@example.com" /></label>
          <label>Password<input type="password" value={password} onChange={e => setPassword(e.target.value)} required autoComplete="current-password" /></label>
          <button className="primary-btn" disabled={busy}>{busy ? 'Signing in…' : 'Sign in'}</button>
        </form>
        {error && <p className="notice error" role="alert">{friendlyAuthError(error)}</p>}
        {isEmailNotConfirmed(error) && <ResendVerification initialEmail={email.trim()} compact />}
        <Link className="text-btn" to="/forgot-password">Forgot password?</Link>
        <div className="switch-mode">New here? <Link to="/signup">Create an account</Link></div>
      </div>
    </section>
  )
}
