import { useAuth } from '../auth/AuthProvider'
import FlashNotice from '../components/Notice'
import { previewCourses } from '../data/courses'
import { CourseGrid } from './Home'

export default function Dashboard() {
  const { displayName, isAdmin } = useAuth()
  return (
    <section className="dashboard">
      <FlashNotice />
      <div className="dashboard-head">
        <div>
          <div className="eyebrow">LEARNER DASHBOARD</div>
          <h1>Welcome{displayName ? `, ${displayName}` : ''}.</h1>
          <p className="muted">Choose a learning path and keep building your AI skills.</p>
        </div>
        {isAdmin && <span className="admin-pill">Administrator</span>}
      </div>
      <div className="stats-grid">
        <div className="stat-card"><strong>{String(previewCourses.length).padStart(2, '0')}</strong><span>Learning paths</span></div>
        <div className="stat-card"><strong>At your pace</strong><span>Learning schedule</span></div>
        <div className="stat-card"><strong>Track</strong><span>Your progress as you learn</span></div>
      </div>
      <h2 className="section-title">Explore learning paths</h2>
      <CourseGrid />
      <p className="notice">Lessons, quizzes, progress tracking and certificates are being added in the next phases.</p>
    </section>
  )
}
