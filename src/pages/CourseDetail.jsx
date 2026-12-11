import { Link, useParams } from 'react-router-dom'
import { previewCourses } from '../data/courses'
import NotFound from './NotFound'

export default function CourseDetail() {
  const { slug } = useParams()
  const course = previewCourses.find(c => c.slug === slug)
  if (!course) return <NotFound />
  return (
    <section className="page-section narrow">
      <Link className="back-link" to="/courses">← All courses</Link>
      <div className="eyebrow">{course.level.toUpperCase()} • {course.duration}</div>
      <h1 className="page-title">{course.title}</h1>
      <p className="lead">{course.description}</p>
      <p className="notice">Lessons for this course are being prepared and will appear here soon.</p>
    </section>
  )
}
