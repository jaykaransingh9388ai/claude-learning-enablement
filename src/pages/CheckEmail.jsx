import { Link, useLocation } from 'react-router-dom'
import ResendVerification from '../components/ResendVerification'

export default function CheckEmail() {
  const { state } = useLocation()
  const email = state?.email || ''
  return (
    <section className="center-layout">
      <div className="auth-card narrow-card">
        <div className="eyebrow">ONE MORE STEP</div>
        <h2>Check your inbox</h2>
        <p className="muted">
          {email ? <>We&rsquo;ve sent a verification link to <strong>{email}</strong>.</> : 'We’ve sent you a verification link.'}
          {' '}Open it to activate your account. It may take a few minutes to arrive; check your spam folder too.
        </p>
        <p className="muted">Didn&rsquo;t get it?</p>
        <ResendVerification initialEmail={email} />
        <div className="switch-mode">Already verified? <Link to="/login">Sign in</Link></div>
      </div>
    </section>
  )
}
