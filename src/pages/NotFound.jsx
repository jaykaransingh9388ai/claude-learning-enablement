import { Link } from 'react-router-dom'

export default function NotFound() {
  return (
    <section className="page-section narrow">
      <div className="eyebrow">404</div>
      <h1 className="page-title">Page not found</h1>
      <p className="muted">The page you were looking for doesn&rsquo;t exist or has moved.</p>
      <Link className="solid-link large" to="/">Back to home</Link>
    </section>
  )
}
