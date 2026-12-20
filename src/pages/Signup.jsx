import { useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { siteUrl, supabase } from '../lib/supabase'
import { friendlyAuthError } from '../auth/errors'

export const MIN_PASSWORD_LENGTH = 8

export default function Signup() {
  const navigate = useNavigate()
  const [displayName, setDisplayName] = useState('')
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [confirm, setConfirm] = useState('')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')

  async function handleSubmit(event) {
    event.preventDefault()
    setError('')
    if (password !== confirm) { setError('The two passwords do not match.'); return }
    setBusy(true)
    const cleanEmail = email.trim()
    const { data, error: signUpError } = await supabase.auth.signUp({
      email: cleanEmail,
      password,
      options: {
        // Read by the database trigger that creates the learner's profile.
        data: { display_name: displayName.trim() },
        emailRedirectTo: siteUrl('/auth/callback'),
      },
    })
    setBusy(false)
    if (signUpError) { setError(friendlyAuthError(signUpError)); return }
    // If email confirmation is switched off in Supabase, the user is signed in already.
    if (data.session) { navigate('/dashboard', { replace: true }); return }
    // Otherwise always show the same screen, so the form never reveals
    // whether an address is already registered.
    navigate('/check-email', { replace: true, state: { email: cleanEmail } })
  }

  return (
    <section className="center-layout">
      <div className="auth-card narrow-card">
        <div className="eyebrow">GET STARTED</div>
        <h2>Create your account</h2>
        <p className="muted">Free to join. We&rsquo;ll email you a link to verify your address.</p>
        <form onSubmit={handleSubmit}>
          <label>Full name<input value={displayName} onChange={e => setDisplayName(e.target.value)} required maxLength={100} autoComplete="name" placeholder="Your name" /></label>
          <label>Email address<input type="email" value={email} onChange={e => setEmail(e.target.value)} required autoComplete="email" placeholder="you@example.com" /></label>
          <label>Password<input type="password" minLength={MIN_PASSWORD_LENGTH} value={password} onChange={e => setPassword(e.target.value)} required autoComplete="new-password" placeholder={`At least ${MIN_PASSWORD_LENGTH} characters`} /></label>
          <label>Confirm password<input type="password" minLength={MIN_PASSWORD_LENGTH} value={confirm} onChange={e => setConfirm(e.target.value)} required autoComplete="new-password" /></label>
          <button className="primary-btn" disabled={busy}>{busy ? 'Creating account…' : 'Create account'}</button>
        </form>
        {error && <p className="notice error" role="alert">{error}</p>}
        <div className="switch-mode">Already registered? <Link to="/login">Sign in</Link></div>
      </div>
    </section>
  )
}
