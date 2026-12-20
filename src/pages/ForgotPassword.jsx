import { useState } from 'react'
import { Link } from 'react-router-dom'
import { siteUrl, supabase } from '../lib/supabase'
import { friendlyAuthError } from '../auth/errors'

export default function ForgotPassword() {
  const [email, setEmail] = useState('')
  const [busy, setBusy] = useState(false)
  const [sent, setSent] = useState(false)
  const [error, setError] = useState('')

  async function handleSubmit(event) {
    event.preventDefault()
    setBusy(true); setError('')
    const { error: resetError } = await supabase.auth.resetPasswordForEmail(email.trim(), {
      redirectTo: siteUrl('/reset-password'),
    })
    setBusy(false)
    if (resetError) { setError(friendlyAuthError(resetError)); return }
    setSent(true)
  }

  return (
    <section className="center-layout">
      <div className="auth-card narrow-card">
        <div className="eyebrow">PASSWORD HELP</div>
        <h2>Reset your password</h2>
        {sent ? (
          <p className="notice" role="status">If an account exists for <strong>{email.trim()}</strong>, a password-reset link is on its way. The link can be used once.</p>
        ) : (
          <>
            <p className="muted">Enter the email address you registered with and we&rsquo;ll send you a reset link.</p>
            <form onSubmit={handleSubmit}>
              <label>Email address<input type="email" value={email} onChange={e => setEmail(e.target.value)} required autoComplete="email" placeholder="you@example.com" /></label>
              <button className="primary-btn" disabled={busy}>{busy ? 'Sending…' : 'Send reset link'}</button>
            </form>
            {error && <p className="notice error" role="alert">{error}</p>}
          </>
        )}
        <div className="switch-mode">Remembered it? <Link to="/login">Sign in</Link></div>
      </div>
    </section>
  )
}
