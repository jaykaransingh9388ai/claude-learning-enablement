import { Link } from 'react-router-dom'
import { useAuth } from '../auth/AuthProvider'
import FlashNotice from '../components/Notice'
import { previewCourses } from '../data/courses'

export default function Home() {
  const { session } = useAuth()
  return (
    <>
      <section className="auth-layout">
        <div className="intro">
          <FlashNotice />
          <div className="eyebrow">YOUR AI LEARNING SPACE</div>
          <h1>Build confidence.<br /><em>Work smarter with Claude.</em></h1>
          <p>A structured learning space to understand Claude, practise effective prompting, and build useful AI workflows at your own pace.</p>
          <div className="cta-row">
            <Link className="solid-link large" to={session ? '/dashboard' : '/signup'}>{session ? 'Continue learning' : 'Start learning free'}</Link>
            <Link className="outline-link" to="/courses">Browse courses</Link>
          </div>
        </div>
        <div className="auth-card">
          <div className="eyebrow">WHAT YOU GET</div>
          <div className="feature-row"><span>01</span> Guided learning paths</div>
          <div className="feature-row"><span>02</span> Practical exercises and quizzes</div>
          <div className="feature-row"><span>03</span> Personal learning progress</div>
          <div className="feature-row"><span>04</span> Certificates of completion</div>
          <p className="muted small-print">Courses are free to read. Create an account to track your progress.</p>
        </div>
      </section>
      <section className="page-section">
        <h2 className="section-title">Learning paths</h2>
        <CourseGrid />
      </section>
    </>
  )
}

export function CourseGrid() {
  return (
    <div className="course-grid">
      {previewCourses.map((course, index) => (
        <Link className="course-card" to={`/courses/${course.slug}`} key={course.slug}>
          <div className="course-number">0{index + 1}</div>
          <div className="course-meta">{course.level} <span>•</span> {course.duration}</div>
          <h3>{course.title}</h3>
          <p>{course.description}</p>
          <span className="coming-soon">Lessons coming soon</span>
        </Link>
      ))}
    </div>
  )
}
