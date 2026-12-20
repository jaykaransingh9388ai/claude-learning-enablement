import { BrowserRouter, Route, Routes } from 'react-router-dom'
import { AuthProvider } from './auth/AuthProvider'
import { RedirectIfSignedIn, RequireAdmin, RequireAuth } from './auth/guards'
import Layout from './components/Layout'
import SetupNotice from './components/SetupNotice'
import { isSupabaseConfigured } from './lib/supabase'
import Admin from './pages/Admin'
import AuthCallback from './pages/AuthCallback'
import CheckEmail from './pages/CheckEmail'
import CourseDetail from './pages/CourseDetail'
import Courses from './pages/Courses'
import Dashboard from './pages/Dashboard'
import ForgotPassword from './pages/ForgotPassword'
import Home from './pages/Home'
import Login from './pages/Login'
import NotFound from './pages/NotFound'
import ResetPassword from './pages/ResetPassword'
import Signup from './pages/Signup'

export default function App() {
  if (!isSupabaseConfigured) return <SetupNotice />
  return (
    <BrowserRouter>
      <AuthProvider>
        <Routes>
          <Route element={<Layout />}>
            {/* Public */}
            <Route index element={<Home />} />
            <Route path="courses" element={<Courses />} />
            <Route path="courses/:slug" element={<CourseDetail />} />

            {/* Account */}
            <Route path="login" element={<RedirectIfSignedIn><Login /></RedirectIfSignedIn>} />
            <Route path="signup" element={<RedirectIfSignedIn><Signup /></RedirectIfSignedIn>} />
            <Route path="check-email" element={<CheckEmail />} />
            <Route path="forgot-password" element={<ForgotPassword />} />
            <Route path="reset-password" element={<ResetPassword />} />
            <Route path="auth/callback" element={<AuthCallback />} />

            {/* Signed-in learners */}
            <Route path="dashboard" element={<RequireAuth><Dashboard /></RequireAuth>} />

            {/* Administrator */}
            <Route path="admin" element={<RequireAdmin><Admin /></RequireAdmin>} />

            <Route path="*" element={<NotFound />} />
          </Route>
        </Routes>
      </AuthProvider>
    </BrowserRouter>
  )
}
