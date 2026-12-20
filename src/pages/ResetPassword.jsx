import { useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { useAuth } from '../auth/AuthProvider'
import { friendlyAuthError, redirectErrorMessage } from '../auth/errors'
import { authRedirect, supabase } from '../lib/supabase'
import { MIN_PASSWORD_LENGTH } from './Signup'

/** Landing page for the password-recovery email link: choose a new password. */
export default function ResetPassword() {
  const { session, loading, recovering, finishRecovery } = useAuth()
  const navigate = useNavigate()
  const [password, setPassword] = useState('')
  const [confirm, setConfirm] = useState('')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')

  async function handleSubmit(event) {
    event.preventDefault()
    setError('')
    if (password !== confirm) { setError('The two passwords do not match.'); return }
    setBusy(true)
    const { error: updateError } = await supabase.auth.updateUser({ password })
    setBusy(false)
    if (updateError) { setError(friendlyAuthError(updateError)); return }
    finishRecovery()
    navigate('/dashboard', { replace: true, state: { notice: 'Your password has been updated.' } })
  }

  let body
  if (authRedirect?.error) {
    body = (
      <>
        <div className="eyebrow">LINK NOT VALID</div>
        <h2>This reset link can&rsquo;t be used</h2>
        <p className="notice error" role="alert">{redirectErrorMessage(authRedirect)}</p>
        <Link className="solid-link large block" to="/forgot-password">Request a new link</Link>
      </>
    )
  } else if (loading) {
    body = <p className="muted" role="status">Checking your reset link…</p>
  } else if (!session || !recovering) {
    // Only a fresh recovery link may set a password without the current one.
    body = (
      <>
        <div className="eyebrow">PASSWORD HELP</div>
        <h2>Open the link from your email</h2>
        <p className="muted">To choose a new password, request a reset link and open it from your inbox.</p>
        <Link className="solid-link large block" to="/forgot-password">Request a reset link</Link>
      </>
    )
  } else {
    body = (
      <>
        <div className="eyebrow">PASSWORD HELP</div>
        <h2>Choose a new password</h2>
        <form onSubmit={handleSubmit}>
          <label>New password<input type="password" minLength={MIN_PASSWORD_LENGTH} value={password} onChange={e => setPassword(e.target.value)} required autoComplete="new-password" placeholder={`At least ${MIN_PASSWORD_LENGTH} characters`} /></label>
          <label>Confirm new password<input type="password" minLength={MIN_PASSWORD_LENGTH} value={confirm} onChange={e => setConfirm(e.target.value)} required autoComplete="new-password" /></label>
          <button className="primary-btn" disabled={busy}>{busy ? 'Saving…' : 'Update password'}</button>
        </form>
        {error && <p className="notice error" role="alert">{error}</p>}
      </>
    )
  }

  return <section className="center-layout"><div className="auth-card narrow-card">{body}</div></section>
}
