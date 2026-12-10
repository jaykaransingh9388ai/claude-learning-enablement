import { useEffect, useState } from 'react'
import { isSupabaseConfigured, supabase } from './supabase'

const sampleCourses = [
  { title: 'Claude Fundamentals', level: 'Beginner', duration: '45 min', description: 'Understand Claude, its capabilities, and how to get started.' },
  { title: 'Prompt Engineering', level: 'Beginner to Intermediate', duration: '60 min', description: 'Write clearer instructions and improve the quality of responses.' },
  { title: 'Projects and Knowledge', level: 'Intermediate', duration: '50 min', description: 'Organise ongoing work and use reference material effectively.' },
  { title: 'Advanced Workflows', level: 'Advanced', duration: '75 min', description: 'Explore structured workflows, analysis, and responsible automation.' },
]

export default function App() {
  const [session, setSession] = useState(null)
  const [profile, setProfile] = useState(null)
  const [mode, setMode] = useState('login')
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [fullName, setFullName] = useState('')
  const [busy, setBusy] = useState(false)
  const [message, setMessage] = useState('')
  const [isAdmin, setIsAdmin] = useState(false)

  useEffect(() => {
    if (!supabase) return
    supabase.auth.getSession().then(({ data }) => setSession(data.session))
    const { data: listener } = supabase.auth.onAuthStateChange((_event, nextSession) => {
      setSession(nextSession)
    })
    return () => listener.subscription.unsubscribe()
  }, [])

  useEffect(() => {
    async function loadProfile() {
      if (!session?.user) { setProfile(null); setIsAdmin(false); return }
      const { data } = await supabase.from('profiles').select('full_name').eq('id', session.user.id).maybeSingle()
      setProfile(data)
      const { data: roleRows } = await supabase.from('user_roles').select('role').eq('user_id', session.user.id)
      setIsAdmin(Boolean(roleRows?.some(row => row.role === 'admin')))
    }
    loadProfile()
  }, [session])

  async function handleAuth(event) {
    event.preventDefault()
    setBusy(true); setMessage('')
    try {
      if (mode === 'signup') {
        const { error } = await supabase.auth.signUp({
          email, password,
          options: { data: { full_name: fullName }, emailRedirectTo: window.location.origin },
        })
        if (error) throw error
        setMessage('Registration submitted. Check your email to verify your account before signing in.')
      } else {
        const { error } = await supabase.auth.signInWithPassword({ email, password })
        if (error) throw error
        setMessage('Signed in successfully.')
      }
    } catch (error) {
      setMessage(error.message || 'Authentication could not be completed.')
    } finally { setBusy(false) }
  }

  async function resetPassword() {
    if (!email) { setMessage('Enter your email address first.'); return }
    setBusy(true); setMessage('')
    const { error } = await supabase.auth.resetPasswordForEmail(email, {
      redirectTo: `${window.location.origin}/`,
    })
    setMessage(error ? error.message : 'Password reset instructions have been sent if the account exists.')
    setBusy(false)
  }

  async function signOut() {
    const { error } = await supabase.auth.signOut()
    setMessage(error ? error.message : 'You have signed out.')
  }

  if (!isSupabaseConfigured) return <SetupNotice />

  return (
    <main className="page-shell">
      <header className="topbar">
        <a className="brand" href="#"><span className="brand-mark">C</span><span>Claude <b>Learning Hub</b></span></a>
        <span className="top-note">Learn • Practise • Apply</span>
      </header>

      {!session ? (
        <section className="auth-layout">
          <div className="intro">
            <div className="eyebrow">YOUR AI LEARNING SPACE</div>
            <h1>Build confidence.<br /><em>Work smarter with Claude.</em></h1>
            <p>A structured learning space to understand Claude, practise effective prompting, and build useful AI workflows at your own pace.</p>
            <div className="feature-row"><span>01</span> Guided learning paths</div>
            <div className="feature-row"><span>02</span> Practical exercises and quizzes</div>
            <div className="feature-row"><span>03</span> Personal learning progress</div>
          </div>
          <div className="auth-card">
            <div className="eyebrow">{mode === 'login' ? 'WELCOME BACK' : 'GET STARTED'}</div>
            <h2>{mode === 'login' ? 'Sign in to continue' : 'Create your account'}</h2>
            <p className="muted">Use your email address to access your learning dashboard.</p>
            <form onSubmit={handleAuth}>
              {mode === 'signup' && <label>Full name<input value={fullName} onChange={e => setFullName(e.target.value)} required placeholder="Your name" /></label>}
              <label>Email address<input type="email" value={email} onChange={e => setEmail(e.target.value)} required placeholder="you@example.com" /></label>
              <label>Password<input type="password" minLength="8" value={password} onChange={e => setPassword(e.target.value)} required placeholder="At least 8 characters" /></label>
              <button className="primary-btn" disabled={busy}>{busy ? 'Please wait…' : mode === 'login' ? 'Sign in' : 'Create account'}</button>
            </form>
            {mode === 'login' && <button className="text-btn" onClick={resetPassword} disabled={busy}>Forgot password?</button>}
            <div className="switch-mode">{mode === 'login' ? 'New here?' : 'Already registered?'} <button onClick={() => {setMode(mode === 'login' ? 'signup' : 'login'); setMessage('')}}>{mode === 'login' ? 'Create an account' : 'Sign in'}</button></div>
            {message && <p className="notice" role="status">{message}</p>}
          </div>
        </section>
      ) : (
        <section className="dashboard">
          <div className="dashboard-head">
            <div><div className="eyebrow">LEARNER DASHBOARD</div><h1>Welcome{profile?.full_name ? `, ${profile.full_name}` : ''}.</h1><p className="muted">Choose a learning path and keep building your AI skills.</p></div>
            <div className="account-actions">{isAdmin && <span className="admin-pill">Administrator</span>}<button className="outline-btn" onClick={signOut}>Sign out</button></div>
          </div>
          <div className="stats-grid"><div className="stat-card"><strong>04</strong><span>Learning paths</span></div><div className="stat-card"><strong>At your pace</strong><span>Learning schedule</span></div><div className="stat-card"><strong>Track</strong><span>Your progress as you learn</span></div></div>
          <h2 className="section-title">Explore learning paths</h2>
          <div className="course-grid">{sampleCourses.map((course, index) => <article className="course-card" key={course.title}><div className="course-number">0{index + 1}</div><div className="course-meta">{course.level} <span>•</span> {course.duration}</div><h3>{course.title}</h3><p>{course.description}</p><span className="coming-soon">Course content setup in progress</span></article>)}</div>
          <p className="notice">Your account is connected. Course content, quizzes, progress tracking and certificates will be enabled as the next implementation phase is completed.</p>
        </section>
      )}
      <footer>Claude Learning Hub <span>Independent learning resource • Not affiliated with Anthropic</span></footer>
    </main>
  )
}

function SetupNotice() {
  return <main className="setup-screen"><div className="setup-card"><span className="brand-mark">C</span><div className="eyebrow">CONFIGURATION REQUIRED</div><h1>Connect your Supabase project</h1><p>The application starter is ready. Add your Supabase project URL and publishable/anon key to a local <code>.env</code> file, then run the app.</p><pre>VITE_SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co{"\n"}VITE_SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY</pre><p className="muted">Never place a Supabase service-role key or database password in frontend environment variables.</p></div></main>
}
