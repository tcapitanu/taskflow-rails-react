import { useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { useAuth } from '../../context/AuthContext'
import { register } from '../../api/auth'
import toast from 'react-hot-toast'
import './Auth.css'

export default function RegisterPage() {
  const [form, setForm]       = useState({ name: '', email: '', password: '', password_confirmation: '' })
  const [loading, setLoading] = useState(false)
  const { loginUser }         = useAuth()
  const navigate              = useNavigate()

  const handleChange = (e) => {
    setForm({ ...form, [e.target.name]: e.target.value })
  }

  const handleSubmit = async (e) => {
    e.preventDefault()
    if (form.password !== form.password_confirmation) {
      toast.error('Passwords do not match')
      return
    }
    setLoading(true)
    try {
      const response = await register(form)
      const token    =
        response?.data?.data?.token ||
        response?.headers?.['authorization']?.replace(/^Bearer\s+/i, '')
      const user     = response.data.data.user
      loginUser(token, user)
      toast.success(`Welcome to TaskFlow, ${user.name}!`)
      navigate('/dashboard')
    } catch (err) {
      const errors = err.response?.data?.errors || ['Registration failed']
      errors.forEach(e => toast.error(e))
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="auth-wrapper">
      <div className="auth-left">
        <div className="auth-brand">
          <div className="auth-logo">TF</div>
          <h1>TaskFlow</h1>
          <p>Join thousands of teams delivering better software, faster.</p>
        </div>
        <div className="auth-features">
          <div className="auth-feature"><span>🚀</span> Set up in minutes</div>
          <div className="auth-feature"><span>👥</span> Invite your team instantly</div>
          <div className="auth-feature"><span>🔒</span> Secure JWT authentication</div>
        </div>
      </div>

      <div className="auth-right">
        <div className="auth-card">
          <h2>Create your account</h2>
          <p className="auth-subtitle">Start managing your projects today</p>

          <form onSubmit={handleSubmit} className="auth-form">
            <div className="form-group">
              <label>Full name</label>
              <input
                type="text"
                name="name"
                value={form.name}
                onChange={handleChange}
                placeholder="John Doe"
                required
              />
            </div>

            <div className="form-group">
              <label>Email address</label>
              <input
                type="email"
                name="email"
                value={form.email}
                onChange={handleChange}
                placeholder="you@company.com"
                required
              />
            </div>

            <div className="form-group">
              <label>Password</label>
              <input
                type="password"
                name="password"
                value={form.password}
                onChange={handleChange}
                placeholder="Min. 6 characters"
                required
              />
            </div>

            <div className="form-group">
              <label>Confirm password</label>
              <input
                type="password"
                name="password_confirmation"
                value={form.password_confirmation}
                onChange={handleChange}
                placeholder="••••••••"
                required
              />
            </div>

            <button type="submit" className="btn-primary" disabled={loading}>
              {loading ? 'Creating account...' : 'Create account'}
            </button>
          </form>

          <p className="auth-switch">
            Already have an account? <Link to="/login">Sign in</Link>
          </p>
        </div>
      </div>
    </div>
  )
}