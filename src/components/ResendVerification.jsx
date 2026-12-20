import { useEffect, useState } from 'react'
import { siteUrl, supabase } from '../lib/supabase'
import { friendlyAuthError } from '../auth/errors'

const COOLDOWN_SECONDS = 60

/** Lets a learner request a fresh email-verification link. */
export default function ResendVerification({ initialEmail = '', compact = false }) {
  const [email, setEmail] = useState(initialEmail)
  const [busy, setBusy] = useState(false)
  const [message, setMessage] = useState('')
  const [cooldown, setCooldown] = useState(0)

  useEffect(() => { setEmail(initialEmail) }, [initialEmail])
  useEffect(() => {
    if (cooldown <= 0) return
    const timer = setTimeout(() => setCooldown(c => c - 1), 1000)
    return () => clearTimeout(timer)
  }, [cooldown])

  async function resend(event) {
    event.preventDefault()
    setBusy(true); setMessage('')
    const { error } = await supabase.auth.resend({
      type: 'signup',
      email,
      options: { emailRedirectTo: siteUrl('/auth/callback') },
    })
    setBusy(false)
    if (error) { setMessage(friendlyAuthError(error)); return }
    setCooldown(COOLDOWN_SECONDS)
    setMessage('If this address has an unverified account, a new verification link is on its way.')
  }

  return (
    <form className={compact ? 'resend compact' : 'resend'} onSubmit={resend}>
      {!compact && <label>Email address<input type="email" value={email} onChange={e => setEmail(e.target.value)} required autoComplete="email" placeholder="you@example.com" /></label>}
      <button className={compact ? 'text-btn' : 'outline-btn full'} disabled={busy || cooldown > 0 || !email}>
        {busy ? 'Sending…' : cooldown > 0 ? `Resend available in ${cooldown}s` : 'Resend verification email'}
      </button>
      {message && <p className="notice" role="status">{message}</p>}
    </form>
  )
}
