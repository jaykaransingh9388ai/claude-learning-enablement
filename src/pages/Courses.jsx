import { CourseGrid } from './Home'

export default function Courses() {
  return (
    <section className="page-section">
      <div className="eyebrow">COURSE CATALOGUE</div>
      <h1 className="page-title">Explore learning paths</h1>
      <p className="muted">Open to everyone. Sign in to save your progress and earn certificates.</p>
      <CourseGrid />
    </section>
  )
}
