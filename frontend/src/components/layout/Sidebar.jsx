import { NavLink, useNavigate } from 'react-router-dom'
import { useAuth } from '../../context/AuthContext'
import { logout } from '../../api/auth'
import { useProjects } from '../../hooks/useProjects'
import toast from 'react-hot-toast'
import {
  LayoutDashboard, FolderKanban,
  LogOut, ChevronRight
} from 'lucide-react'
import './Layout.css'

export default function Sidebar({ open }) {
  const { user, logoutUser } = useAuth()
  const { projects }         = useProjects()
  const navigate             = useNavigate()

  const handleLogout = async () => {
    try {
      await logout()
    } catch {
      // Ignore logout errors; we'll clear local auth state regardless.
    }
    logoutUser()
    toast.success('Logged out successfully')
    navigate('/login')
  }

  if (!open) return null

  return (
    <aside className="sidebar">
      <div className="sidebar-header">
        <div className="sidebar-logo">TF</div>
        <span className="sidebar-brand">TaskFlow</span>
      </div>

      <nav className="sidebar-nav">
        <NavLink to="/dashboard" className={({ isActive }) =>
          `sidebar-link ${isActive ? 'active' : ''}`}>
          <LayoutDashboard size={18} />
          Dashboard
        </NavLink>

        {projects.length > 0 && (
          <div className="sidebar-section">
            <span className="sidebar-section-label">Projects</span>
            {projects.map(project => (
              <NavLink
                key={project.id}
                to={`/projects/${project.id}`}
                className={({ isActive }) =>
                  `sidebar-link sidebar-link-project ${isActive ? 'active' : ''}`}>
                <FolderKanban size={16} />
                <span className="sidebar-project-name">{project.name}</span>
                <ChevronRight size={14} className="sidebar-chevron" />
              </NavLink>
            ))}
          </div>
        )}
      </nav>

      <div className="sidebar-footer">
        <div className="sidebar-user">
          <div className="sidebar-avatar">
            {user?.name?.charAt(0).toUpperCase()}
          </div>
          <div className="sidebar-user-info">
            <span className="sidebar-user-name">{user?.name}</span>
            <span className="sidebar-user-email">{user?.email}</span>
          </div>
        </div>
        <button onClick={handleLogout} className="sidebar-logout">
          <LogOut size={16} />
        </button>
      </div>
    </aside>
  )
}