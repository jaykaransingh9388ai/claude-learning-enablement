/** Turn Supabase Auth errors into messages a learner can act on. */
export function friendlyAuthError(error) {
  if (!error) return ''
  const code = error.code || ''
  const text = (error.message || '').toLowerCase()

  if (code === 'email_not_confirmed' || text.includes('email not confirmed'))
    return 'Please verify your email address first. Check your inbox for the verification link, or send a new one below.'
  if (code === 'invalid_credentials' || text.includes('invalid login credentials'))
    return 'The email address or password is incorrect.'
  if (code === 'weak_password' || text.includes('password should'))
    return error.message
  if (code === 'same_password')
    return 'Your new password must be different from your current password.'
  if (code === 'over_email_send_rate_limit' || code === 'over_request_rate_limit' || error.status === 429)
    return 'Too many requests. Please wait a minute and try again.'
  if (code === 'otp_expired' || text.includes('expired'))
    return 'This link is invalid or has expired. Please request a new one.'
  if (code === 'signup_disabled')
    return 'New registrations are currently closed.'
  return error.message || 'Something went wrong. Please try again.'
}

export function isEmailNotConfirmed(error) {
  return error?.code === 'email_not_confirmed' || /email not confirmed/i.test(error?.message || '')
}

/** Message for an error that came back in a Supabase email-link redirect. */
export function redirectErrorMessage(redirect) {
  if (!redirect?.error) return ''
  if (redirect.errorCode === 'otp_expired')
    return 'This link is invalid or has expired. Links can only be used once and expire after a while. Please request a new one.'
  return redirect.errorDescription || 'This link could not be used. Please request a new one.'
}
