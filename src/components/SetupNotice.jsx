export default function SetupNotice() {
  return (
    <main className="setup-screen">
      <div className="setup-card">
        <span className="brand-mark">C</span>
        <div className="eyebrow">CONFIGURATION REQUIRED</div>
        <h1>Connect your Supabase project</h1>
        <p>The application is ready. Copy <code>.env.example</code> to <code>.env</code>, add your Supabase project URL and publishable/anon key, then restart the app. On Netlify, set the same two variables under Site configuration → Environment variables.</p>
        <pre>VITE_SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co{'\n'}VITE_SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY</pre>
        <p className="muted">Never place a Supabase service-role key or database password in frontend environment variables.</p>
      </div>
    </main>
  )
}
